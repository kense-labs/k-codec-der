namespace codec_der_core;

import std;

fn is_valid_der_int_body(body: const u8[:]) -> bool {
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
