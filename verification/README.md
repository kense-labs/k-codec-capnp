# 有限域契约验证

- 实现提交 `80d2e8e1fd8c2b086cc23fa91e6d04e31e6be932`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为读取 https://capnproto.org/encoding.html 的非压缩分段帧，定位根结构数据区与指针区，支持单跳远根指针、整数默认掩码和同段 Text 范围。缺失字段返回默认值。未解析双重远指针、跨段文本、压缩帧或递归验证全部指针。
- [独立判据及枚举](model.k) 生成 180 个观察值，期望为真的有 59 个，为假的有 121 个。
- 输入边界为五种段大小、四种数据字数、三种指针数与三种前置空隙，检查精确布局和界外拒绝。另测 pycapnp 2.2.4 空结构、整数与文本固定向量、逐前缀截断、远根指针、缺省值、终止符和重放。
- 契约文件 SHA-256 为 `716f9dbea3aaab1340a04e561739d0fd2a0f21c50f5a51088d1640015d2d587a`。

## 结果

```text
states: 359 generated, 180 distinct, 0 left on queue, depth 2
actions (times enabled): Done=179 Evaluate=179
VERDICT: PASS
states: 361 generated, 181 distinct, 0 left on queue, depth 2
actions (times enabled): Done=180 Evaluate=180
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `stop > end ||` 改为 `stop >= end ||` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
