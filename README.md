# k-codec-der

K0271 · 规范编码 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

严格 ASN.1 DER 规范解码器，拒绝不定长 0x80、非最短长度编码、冗余前导零与尾随多余字节。

## 架构与安装

根门面 [`codec_der.k`](codec_der.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_der;`：

```sh
k add kense-labs/k-codec-der --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_der.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖短长度、长长度最小编码、非最小长长度（如 0x81 0x05）、不定长 0x80 与尾随垃圾共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
