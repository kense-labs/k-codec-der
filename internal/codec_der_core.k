namespace codec_der_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn is_valid_der_int_body(body: const u8[:]) -> bool {
    if body.len == 0 {
        return false;
    }
    if body.len > 1 {
        if body[0] == 0x00 && (body[1] & 0x80) == 0 {
            return false;
        }
        if body[0] == 0xff && (body[1] & 0x80) != 0 {
            return false;
        }
    }
    return true;
}
