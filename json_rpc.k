namespace json_rpc;

import std;
import .internal.json_rpc_core;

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

inline fn make_call(id: i64, method: const u8[:], params: const u8[:], out: RpcCall&) -> i64 {
    out = RpcCall { .. };
    if id <= 0 {
        return 4;
    }
    if !json_rpc_core::valid_method_chars(method) {
        return 1;
    }
    if starts_with(method, "rpc.") {
        return 2;
    }
    if !json_rpc_core::valid_params_shape(params) {
        return 3;
    }
    var buf = str("{\"jsonrpc\":\"2.0\",\"method\":\"");
    buf.append(method);
    buf.append("\",\"params\":");
    buf.append(params);
    buf.append(",\"id\":");
    json_rpc_core::append_i64(buf, id);
    buf.push(125);
    if buf.len > 255 {
        return 3;
    }
    out = RpcCall { payload: buf[..], id: id, valid: true };
    return 0;
}
