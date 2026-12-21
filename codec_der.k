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
    if rc == 5 { return "integer_overflow_or_wrong_tag"; }
    return "non_canonical_integer";
}

inline fn decode_der_at(buf: const u8[:], offset: i64, out: DerElement&, next_off: i64&) -> i64 {
    out = DerElement { .. };
    next_off = offset;
    if offset < 0 || offset + 2 > buf.len {
        return 3;
    }
    let tag = buf[offset];
    let l0 = buf[offset + 1] as i64;
    var vlen: i64 = 0;
    var off:  i64 = offset + 2;
    if l0 == 0x80 {
        return 1;
    }
    if (l0 & 0x80) == 0 {
        vlen = l0;
    } else {
        let n = l0 & 0x7f;
        if n > 2 || offset + 2 + n > buf.len {
            return 3;
        }
        let b0 = buf[offset + 2] as i64;
        if b0 == 0 {
            return 2;
        }
        if n == 1 {
            if b0 < 128 {
                return 2;
            }
            vlen = b0;
        } else {
            vlen = (b0 << 8) | buf[offset + 3];
        }
        off = offset + 2 + n;
    }
    if off + vlen > buf.len {
        return 3;
    }
    if tag == 0x02 && !codec_der_core::is_valid_der_int_at(buf, off, vlen) {
        return 4;
    }
    out = DerElement { tag: tag, val_off: off, val_len: vlen };
    next_off = off + vlen;
    return 0;
}

inline fn decode_der(buf: const u8[:], out: DerElement&) -> i64 {
    var next_off: i64 = 0;
    let rc = decode_der_at(buf, 0, out, next_off);
    if rc != 0 {
        return rc;
    }
    if next_off != buf.len {
        out = DerElement { .. };
        return 3;
    }
    return 0;
}

inline fn encode_der_tlv(tag: u8, val: const u8[:], out: u8[>..]&) -> bool {
    let vlen = val.len;
    if vlen < 0 || vlen > 65535 {
        return false;
    }
    out.push(tag);
    if vlen < 128 {
        out.push(vlen as u8);
    } else if vlen < 256 {
        out.push(0x81);
        out.push(vlen as u8);
    } else {
        out.push(0x82);
        out.push(((vlen >> 8) & 0xff) as u8);
        out.push((vlen & 0xff) as u8);
    }
    for i in vlen {
        out.push(val[i]);
    }
    return true;
}

inline fn encode_der_int(val: i64, out: u8[>..]&) {
    var tmp: u8[8] = [0; 8];
    var v = val;
    var n: i64 = 0;
    while true {
        let b = (v & 0xff) as u8;
        tmp[n] = b;
        n += 1;
        let next = v >> 8;
        if (next == 0 && (b & 0x80) == 0) || (next == -1 && (b & 0x80) != 0) || n == 8 {
            break;
        }
        v = next;
    }
    out.push(0x02);
    out.push(n as u8);
    var i = n - 1;
    while i >= 0 {
        out.push(tmp[i]);
        i -= 1;
    }
}

inline fn decode_der_int(buf: const u8[:], out: i64&) -> i64 {
    out = 0;
    var el = DerElement { .. };
    let rc = decode_der(buf, el);
    if rc != 0 {
        return rc;
    }
    if el.tag != 0x02 || el.val_len > 8 {
        return 5;
    }
    var acc: i64 = if (buf[el.val_off] & 0x80) != 0 { -1 } else { 0 };
    for i in el.val_len {
        acc = (acc << 8) | buf[el.val_off + i];
    }
    out = acc;
    return 0;
}
