# 有限域契约验证

- 实现提交 `0f55a06d7c7b7e04830d9b822182159c23a2d5b6`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为两字节大端长度前缀，允许空帧，每次至多消费一个完整帧，保留未读后缀。最多缓存 65535 个载荷字节，流末截断与超限不提交当前分片。没有校验和、重同步或多线程保证。
- [独立判据及枚举](model.k) 生成 432 个观察值，期望为真的有 182 个，为假的有 250 个。
- 输入边界为声明长度、可用载荷、容量上限分别 0–5，末尾标志两种。独立核对返回类别、游标、已缓存量与输出内容。端到端覆盖三个连续帧的全部 512 种切分和失败重试。
- 契约文件 SHA-256 为 `cab79552d3dba28dc5c450c75e1d573ff8defbc9c0ac65b27357b6bdbf31fa83`。

## 结果

```text
states: 863 generated, 432 distinct, 0 left on queue, depth 2
actions (times enabled): Done=431 Evaluate=431
VERDICT: PASS
states: 865 generated, 433 distinct, 0 left on queue, depth 2
actions (times enabled): Done=432 Evaluate=432
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `header > limit` 改为 `header >= limit` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
