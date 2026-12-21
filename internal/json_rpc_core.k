namespace json_rpc_core;

import std;

inline fn _k_idx(i: i64, n: i64) -> i64 {
    return if i < 0 { 0 } else if i >= n { n - 1 } else { i };
}
inline fn valid_method_chars(m: const u8[:]) -> bool {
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

inline fn valid_params_shape(p: const u8[:]) -> bool {
    if p.len < 2 {
        return false;
    }
    return (p[0] == 91 && p[p.len - 1] == 93) || (p[0] == 123 && p[p.len - 1] == 125);
}

inline fn append_i64(buf: u8[>..]&, n: i64) {
    var v = n;
    var digits: u8[24] = [0; 24];
    var len:    i64    = 0;
    while v > 0 {
        digits[_k_idx(len, 24)] = (48 + (v % 10)) as! u8;
        v /= 10;
        len += 1;
    }
    for i in len {
        buf.push(digits[_k_idx(len - 1 - i, 24)]);
    }
}
