# k-codec-capnp

K0266 · 数据布局读取 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取 https://capnproto.org/encoding.html 的非压缩分段帧，定位根结构数据区与指针区，支持单跳远根指针、整数默认掩码和同段 Text 范围。缺失字段返回默认值。未解析双重远指针、跨段文本、压缩帧或递归验证全部指针。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-capnp` 和 `k lock`，然后在源码中使用 `import codec_capnp;`。

[实现](codec_capnp.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种段大小、四种数据字数、三种指针数与三种前置空隙，检查精确布局和界外拒绝。另测 pycapnp 2.2.4 空结构、整数与文本固定向量、逐前缀截断、远根指针、缺省值、终止符和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
