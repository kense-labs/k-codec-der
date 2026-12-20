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
    print("E2E OK");
}
