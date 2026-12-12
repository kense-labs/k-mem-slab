# 有限域契约验证

- 实现提交 `4a555b79e6275bf7a06dbe3cd06a86e6ea3aae70`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为在 4096 字节缓冲区内划分最多 64 个定长槽，按相对偏移对齐。首次适配、清零、峰值统计、跨池与旧代检查。调用方提供唯一标识。无指针或并发共享。
- [独立判据及枚举](model.k) 生成 224 个观察值，期望为真的有 155 个，为假的有 69 个。
- 输入边界为五槽的 32 个释放子集和 0 至 6 字节的请求，共 224 项。核对最小空槽、峰值、复用后拒绝旧句柄及失败不改状态。
- 契约文件 SHA-256 为 `9fbcf89fa5154b748fce564f236577de360c00fb89d18919424e01d0ef21ce5e`。

## 结果

```text
states: 447 generated, 224 distinct, 0 left on queue, depth 2
actions (times enabled): Done=223 Evaluate=223
VERDICT: PASS
states: 449 generated, 225 distinct, 0 left on queue, depth 2
actions (times enabled): Done=224 Evaluate=224
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `s.generation == p.generations[s.index]` 改为 `s.generation <= p.generations[s.index]` 后，第 10 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
