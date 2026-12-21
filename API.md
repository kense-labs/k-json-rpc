# 远程调用消息接口草案

建议导入名为 `json_rpc`。以下为讨论用伪签名，未承诺 K ABI。

```text
make_call(id, method, params, out) -> i64
make_notification(method, params, out) -> i64
make_result(id, result_json, out) -> i64
make_error(id, code, message, out) -> i64
rpc_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为远程调用消息构造最小有效文档节点与选项，调用 make_call。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
