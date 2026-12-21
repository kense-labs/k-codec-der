# 规范编码接口草案

建议导入名为 `codec_der`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_der(buf: const u8[:], out: DerElement&) -> i64
decode_der_at(buf: const u8[:], offset: i64, out: DerElement&, next_off: i64&) -> i64
encode_der_tlv(tag: u8, val: const u8[:], out: u8[>..]&) -> bool
encode_der_int(val: i64, out: u8[>..]&)
decode_der_int(buf: const u8[:], out: i64&) -> i64
der_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为规范编码构造最小有效模式与二进制片段，调用 decode_der。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
