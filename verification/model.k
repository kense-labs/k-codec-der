import std;
import codec_der from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    // 4 length modes: 0=short(2), 1=non-canon(0x81,2), 2=indef(0x80), 3=valid-long(0x81,128)
    for lmode in 4 {
        for trailing in 2 {
            for is_int in 2 {
                for bad_pad in 2 {
                    var buf: u8[>..] = [];
                    buf.push(if is_int == 1 { 0x02 } else { 0x04 });
                    var vlen: i64 = 2;
                    if lmode == 0 {
                        buf.push(2);
                    } else if lmode == 1 {
                        buf.push(0x81);
                        buf.push(2);
                    } else if lmode == 2 {
                        buf.push(0x80);
                    } else {
                        buf.push(0x81);
                        buf.push(128);
                        vlen = 128;
                    }
                    for j in vlen {
                        if j == 0 && bad_pad == 1 {
                            buf.push(0x00);
                        } else {
                            buf.push(0x05);
                        }
                    }
                    if trailing == 1 {
                        buf.push(0x00);
                    }
                    let canon_len = lmode == 0 || lmode == 3;
                    let int_ok = is_int == 0 || bad_pad == 0;
                    let expected = canon_len && trailing == 0 && int_ok;
                    var el = codec_der::DerElement { .. };
                    let rc = codec_der::decode_der(buf[..], el);
                    let actual = rc == 0;
                    let post = if expected { el.val_len == vlen } else { el.val_len == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
