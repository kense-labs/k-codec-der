namespace codec_der_core;

import std;

inline fn is_valid_der_int_at(buf: const u8[:], off: i64, vlen: i64) -> bool {
    if vlen <= 0 {
        return false;
    }
    if vlen > 1 {
        let b0 = buf[off];
        let b1 = buf[off + 1];
        if b0 == 0x00 && (b1 & 0x80) == 0 {
            return false;
        }
        if b0 == 0xff && (b1 & 0x80) != 0 {
            return false;
        }
    }
    return true;
}

inline fn is_valid_der_int_body(body: const u8[:]) -> bool {
    return is_valid_der_int_at(body, 0, body.len);
}
