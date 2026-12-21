namespace json_rpc;

import std;
import .internal.json_rpc_core;

const ERR_PARSE:            i64 = -32700;
const ERR_INVALID_REQUEST:  i64 = -32600;
const ERR_METHOD_NOT_FOUND: i64 = -32601;
const ERR_INVALID_PARAMS:   i64 = -32602;
const ERR_INTERNAL:         i64 = -32603;

struct RpcCall {
    payload: u8[..255] = "",
    id:      i64       = 0,
    valid:   bool      = false,
}

inline fn rpc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_method";
    }
    if rc == 2 {
        return "reserved_method";
    }
    if rc == 3 {
        return "invalid_params";
    }
    return "invalid_id";
}

inline fn buf_append(buf: u8[256]&, blen: i64&, s: const u8[:]) -> bool {
    let n = s.len;
    if blen + n > 255 {
        return false;
    }
    for i in n {
        buf[blen + i] = s[i];
    }
    blen += n;
    return true;
}

inline fn buf_append_i64(buf: u8[256]&, blen: i64&, n: i64) -> bool {
    var v = n;
    if v < 0 {
        if blen >= 255 { return false; }
        buf[blen] = 45;
        blen += 1;
        v = -v;
    }
    if v == 0 {
        if blen >= 255 { return false; }
        buf[blen] = 48;
        blen += 1;
        return true;
    }
    var digits: u8[24] = [0; 24];
    var len: i64 = 0;
    while v > 0 {
        digits[len & 23] = (48 + (v % 10)) as! u8;
        v /= 10;
        len += 1;
    }
    if blen + len > 255 {
        return false;
    }
    for i in len {
        buf[blen + i] = digits[(len - 1 - i) & 23];
    }
    blen += len;
    return true;
}

inline fn make_call(id: i64, method: const u8[:], params: const u8[:], out: RpcCall&) -> i64 {
    out.valid = false;
    if id <= 0 {
        return 4;
    }
    if !json_rpc_core::valid_method_chars(method) {
        return 1;
    }
    if method.len >= 4 && method[0..4] == "rpc." {
        return 2;
    }
    if !json_rpc_core::valid_params_shape(params) {
        return 3;
    }
    var buf: u8[256] = [0; 256];
    var blen: i64 = 0;
    if !buf_append(buf, blen, "{\"jsonrpc\":\"2.0\",\"method\":\"")
        || !buf_append(buf, blen, method)
        || !buf_append(buf, blen, "\",\"params\":")
        || !buf_append(buf, blen, params)
        || !buf_append(buf, blen, ",\"id\":")
        || !buf_append_i64(buf, blen, id)
        || !buf_append(buf, blen, "}") {
        return 3;
    }
    out = RpcCall { payload: buf[0..blen], id: id, valid: true };
    return 0;
}

inline fn make_notification(method: const u8[:], params: const u8[:], out: RpcCall&) -> i64 {
    out.valid = false;
    if !json_rpc_core::valid_method_chars(method) {
        return 1;
    }
    if method.len >= 4 && method[0..4] == "rpc." {
        return 2;
    }
    if !json_rpc_core::valid_params_shape(params) {
        return 3;
    }
    var buf: u8[256] = [0; 256];
    var blen: i64 = 0;
    if !buf_append(buf, blen, "{\"jsonrpc\":\"2.0\",\"method\":\"")
        || !buf_append(buf, blen, method)
        || !buf_append(buf, blen, "\",\"params\":")
        || !buf_append(buf, blen, params)
        || !buf_append(buf, blen, "}") {
        return 3;
    }
    out = RpcCall { payload: buf[0..blen], id: 0, valid: true };
    return 0;
}

inline fn make_result(id: i64, result_json: const u8[:], out: RpcCall&) -> i64 {
    out.valid = false;
    if id <= 0 {
        return 4;
    }
    if result_json.len == 0 {
        return 3;
    }
    var buf: u8[256] = [0; 256];
    var blen: i64 = 0;
    if !buf_append(buf, blen, "{\"jsonrpc\":\"2.0\",\"result\":")
        || !buf_append(buf, blen, result_json)
        || !buf_append(buf, blen, ",\"id\":")
        || !buf_append_i64(buf, blen, id)
        || !buf_append(buf, blen, "}") {
        return 3;
    }
    out = RpcCall { payload: buf[0..blen], id: id, valid: true };
    return 0;
}

inline fn make_error(id: i64, code: i64, message: const u8[:], out: RpcCall&) -> i64 {
    out.valid = false;
    if id <= 0 {
        return 4;
    }
    var buf: u8[256] = [0; 256];
    var blen: i64 = 0;
    if !buf_append(buf, blen, "{\"jsonrpc\":\"2.0\",\"error\":{\"code\":")
        || !buf_append_i64(buf, blen, code)
        || !buf_append(buf, blen, ",\"message\":\"")
        || !buf_append(buf, blen, message)
        || !buf_append(buf, blen, "\"},\"id\":")
        || !buf_append_i64(buf, blen, id)
        || !buf_append(buf, blen, "}") {
        return 3;
    }
    out = RpcCall { payload: buf[0..blen], id: id, valid: true };
    return 0;
}
