# 有限域契约验证

- 实现提交 `86075be86ec50f0d9350f2e2ab2b86bf5006c1d6`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为严格 ASN.1 DER 规范解码器，拒绝不定长 0x80、非最短长度编码、冗余前导零与尾随多余字节。
- [独立判据及枚举](model.k) 生成 39 个观察值，期望为真的有 13 个，为假的有 26 个。
- 输入边界为覆盖短长度、长长度最小编码、非最小长长度（如 0x81 0x05）、不定长 0x80 与尾随垃圾共 32 组样本。
- 契约文件 SHA-256 为 `1b9e866085d3bbea5c493e6d95aec540ac44a6286b913c6a9db5c219c8bfb12d`。

## 结果

```text
states: 77 generated, 39 distinct, 0 left on queue, depth 2
actions (times enabled): Done=38 Evaluate=38
VERDICT: PASS
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if vlen < 128 {` 改为 `if vlen < 0 {` 后，第 38 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
