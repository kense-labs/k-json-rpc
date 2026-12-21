import std;
import json_rpc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for id_ok in 2 {
        for m_kind in 4 {
            for p_kind in 4 {
                let id = if id_ok == 1 { 42 } else { 0 };
                let method = if m_kind == 0 {
                    "user.get"
                } else if m_kind == 1 {
                    "rpc.discover"
                } else if m_kind == 2 {
                    ""
                } else {
                    "bad method"
                };
                let params = if p_kind == 0 {
                    "[1,2]"
                } else if p_kind == 1 {
                    "{\"k\":1}"
                } else if p_kind == 2 {
                    "123"
                } else {
                    "[1"
                };
                let expected = id_ok == 1 && m_kind == 0 && (p_kind == 0 || p_kind == 1);
                var call = json_rpc::RpcCall { .. };
                let rc = json_rpc::make_call(id, method, params, call);
                let actual = rc == 0;
                let post = if expected {
                    var resp = json_rpc::RpcCall { .. };
                    call.valid && call.id == 42 && starts_with(call.payload[..], "{\"jsonrpc\":\"2.0\"")
                        && json_rpc::make_result(id, "true", resp) == 0 && resp.valid
                } else {
                    !call.valid && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
