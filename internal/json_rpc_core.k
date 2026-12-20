namespace json_rpc_core;

import std;

fn valid_method_chars(m: const u8[:]) -> bool {
    if m.len == 0 || m.len > 48 {
        return false;
    }
    for i in m.len {
        let b = m[i];
        let ok = (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 95 || b == 46 || b == 45;
        if !ok {
            return false;
        }
    }
    return true;
}

fn valid_params_shape(p: const u8[:]) -> bool {
    if p.len < 2 {
        return false;
    }
    return (p[0] == 91 && p[p.len - 1] == 93) || (p[0] == 123 && p[p.len - 1] == 125);
}

fn append_i64(buf: u8[>..]&, n: i64) {
    var v = n;
    if v == 0 {
        buf.push(48);
        return;
    }
    if v < 0 {
        buf.push(45);
        v = -v;
    }
    var digits: u8[24] = [0; 24];
    var len:    i64    = 0;
    while v > 0 {
        digits[len] = (48 + (v % 10)) as! u8;
        v /= 10;
        len += 1;
    }
    for i in len {
        buf.push(digits[len - 1 - i]);
    }
}
