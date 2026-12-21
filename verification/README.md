# 有限域契约验证

- 实现提交 `7c284c819f3f31657c5bf44e0c13341287db62fb`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为原子流分发器，将输入字节片同步写入两个独立有界缓冲；任一目标容量不足时双端均不修改，保证两路字节严格一致。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 103 个，为假的有 89 个。
- 输入边界为主/备容量 0..6、已占长度 0..容量与追加长度 0..5 的组合，核对写入判定、双端字节完全一致与失败零变更。
- 契约文件 SHA-256 为 `f5f0c21e287a238d3440c42f242c3b20fe47e7b7d17a76d2bb388f44e56f64be`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if need > free_a || need > free_b` 改为 `if need > free_a && need > free_b` 后，第 14 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
