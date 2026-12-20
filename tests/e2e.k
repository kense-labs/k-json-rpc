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
    print("E2E OK");
}
