import std;
import json_rpc from "..";

fn main() {
    var call = json_rpc::RpcCall { .. };
    assert(json_rpc::make_call(7, "math.add", "[1,2]", call) == 0);
    assert(call.valid && call.id == 7);
    assert(call.payload[..] == "{\"jsonrpc\":\"2.0\",\"method\":\"math.add\",\"params\":[1,2],\"id\":7}");

    // Reserved rpc.* namespace rejected
    let rc_res = json_rpc::make_call(8, "rpc.internal", "[]", call);
    assert(rc_res == 2 && json_rpc::rpc_diagnostic(rc_res) == "reserved_method" && !call.valid);

    // Invalid params rejected
    let rc_p = json_rpc::make_call(9, "ping", "42", call);
    assert(rc_p == 3 && json_rpc::rpc_diagnostic(rc_p) == "invalid_params");

    // Invalid id, method, short/oversized params & diagnostics
    assert(json_rpc::make_call(0, "ping", "[]", call) == 4);
    assert(json_rpc::make_call(1, "", "[]", call) == 1);
    assert(json_rpc::make_call(1, "bad!", "[]", call) == 1);
    assert(json_rpc::make_call(1, "ping", "[", call) == 3);
    assert(json_rpc::make_call(1, "ping", "[\"01234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\"]", call) == 3);
    assert(json_rpc::rpc_diagnostic(0) == "ok");
    assert(json_rpc::rpc_diagnostic(1) == "invalid_method");
    assert(json_rpc::rpc_diagnostic(4) == "invalid_id");
    var notif = json_rpc::RpcCall { .. };
    assert(json_rpc::make_notification("log.emit", "{\"lvl\":\"info\"}", notif) == 0 && notif.valid && notif.id == 0);
    assert(notif.payload[..] == "{\"jsonrpc\":\"2.0\",\"method\":\"log.emit\",\"params\":{\"lvl\":\"info\"}}");
    var resp = json_rpc::RpcCall { .. };
    assert(json_rpc::make_result(7, "3", resp) == 0 && resp.valid && resp.payload[..] == "{\"jsonrpc\":\"2.0\",\"result\":3,\"id\":7}");
    assert(json_rpc::make_error(7, json_rpc::ERR_METHOD_NOT_FOUND, "not found", resp) == 0 && resp.valid);
    assert(resp.payload[..] == "{\"jsonrpc\":\"2.0\",\"error\":{\"code\":-32601,\"message\":\"not found\"},\"id\":7}");
    print("E2E OK");
}
