# 有限域契约验证

- 实现提交 `51955c416224516b5b22a2dce7c80f803fcedfb9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为原子流分发器，将输入字节片同步写入两个独立有界缓冲；任一目标容量不足时双端均不修改，保证两路字节严格一致。
- [独立判据及枚举](model.k) 生成 197 个观察值，期望为真的有 108 个，为假的有 89 个。
- 输入边界为主/备容量 0..6、已占长度 0..容量与追加长度 0..5 的组合，核对写入判定、双端字节完全一致与失败零变更。
- 契约文件 SHA-256 为 `38f55fcbb9093cd419516fc03299397a6fe768a471e243bf8a38b4edda7d52df`。

## 结果

```text
states: 393 generated, 197 distinct, 0 left on queue, depth 2
actions (times enabled): Done=196 Evaluate=196
VERDICT: PASS
states: 395 generated, 198 distinct, 0 left on queue, depth 2
actions (times enabled): Done=197 Evaluate=197
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if need > free_a || need > free_b` 改为 `if need > free_a && need > free_b` 后，第 14 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
