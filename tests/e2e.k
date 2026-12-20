import std;
import codec_der from "..";

fn main() {
    var el = codec_der::DerElement { .. };
    let good_int: u8[3] = [0x02, 0x01, 0x2a];
    assert(codec_der::decode_der(good_int, el) == 0 && el.tag == 2 && el.val_len == 1);

    // Non-canonical long length for length 1 (0x81 0x01) MUST be rejected
    let non_canon: u8[4] = [0x04, 0x81, 0x01, 0xaa];
    let rc_nc = codec_der::decode_der(non_canon, el);
    assert(rc_nc == 2 && codec_der::der_diagnostic(rc_nc) == "non_canonical_length");

    // Indefinite length 0x80 rejected
    let indef: u8[4] = [0x30, 0x80, 0x00, 0x00];
    assert(codec_der::decode_der(indef, el) == 1);

    // Redundant leading zero in INTEGER rejected
    let bad_int: u8[4] = [0x02, 0x02, 0x00, 0x05];
    assert(codec_der::decode_der(bad_int, el) == 4);

    // Short buf, oversized len bytes, leading-zero length, valid 128-byte long length, length mismatch, empty/neg-padded int, diagnostics
    let s1: u8[1] = [0x02];
    assert(codec_der::decode_der(s1, el) == 3);
    let l3: u8[5] = [0x04, 0x83, 0x01, 0x00, 0x00];
    assert(codec_der::decode_der(l3, el) == 3);
    let lz: u8[3] = [0x04, 0x81, 0x00];
    assert(codec_der::decode_der(lz, el) == 2);
    var l128: u8[>..] = [];
    l128.push(0x04); l128.push(0x81); l128.push(0x80);
    for i in 128 { l128.push(0xaa); }
    assert(codec_der::decode_der(l128[..], el) == 0 && el.val_len == 128 && el.val_off == 3);
    let trail: u8[4] = [0x04, 0x01, 0xaa, 0xbb];
    assert(codec_der::decode_der(trail, el) == 3);
    let empty_int: u8[2] = [0x02, 0x00];
    assert(codec_der::decode_der(empty_int, el) == 4);
    let neg_pad: u8[4] = [0x02, 0x02, 0xff, 0x80];
    assert(codec_der::decode_der(neg_pad, el) == 4);
    assert(codec_der::der_diagnostic(3) == "length_mismatch_or_trailing");
    assert(codec_der::der_diagnostic(4) == "non_canonical_integer");
    print("E2E OK");
}
