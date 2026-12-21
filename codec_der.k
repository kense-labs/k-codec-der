namespace codec_der;

import std;
import .internal.codec_der_core;

struct DerElement {
    tag:     u8  = 0,
    val_off: i64 = 0,
    val_len: i64 = 0,
}

inline fn der_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "indefinite_length_forbidden"; }
    if rc == 2 { return "non_canonical_length"; }
    if rc == 3 { return "length_mismatch_or_trailing"; }
    return "non_canonical_integer";
}

inline fn decode_der(buf: const u8[:], out: DerElement&) -> i64 {
    out = DerElement { .. };
    if buf.len < 2 {
        return 3;
    }
    let tag = buf[0];
    let l0 = buf[1] as i64;
    var vlen: i64 = 0;
    var off:  i64 = 2;
    if l0 == 0x80 {
        return 1;
    }
    if (l0 & 0x80) == 0 {
        vlen = l0;
    } else {
        let n = l0 & 0x7f;
        if n > 2 || 2 + n > buf.len {
            return 3;
        }
        if buf[2] == 0 {
            return 2;
        }
        for i in n {
            vlen = (vlen << 8) | (buf[2 + i]);
        }
        if n == 1 && vlen < 128 {
            return 2;
        }
        off = 2 + n;
    }
    if off + vlen != buf.len {
        return 3;
    }
    if tag == 0x02 && !codec_der_core::is_valid_der_int_body(codec_der_core::_k_sub(buf[..], off, off + vlen)) {
        return 4;
    }
    out = DerElement { tag: tag, val_off: off, val_len: vlen };
    return 0;
}
