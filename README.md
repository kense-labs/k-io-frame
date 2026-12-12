# k-io-frame

K0010 · 长度前缀帧 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

两字节大端长度前缀，允许空帧，每次至多消费一个完整帧，保留未读后缀。最多缓存 65535 个载荷字节，流末截断与超限不提交当前分片。没有校验和、重同步或多线程保证。

## 使用与验证

在消费项目运行 `k add kense-labs/k-io-frame` 和 `k lock`，然后在源码中使用 `import io_frame;`。

[实现](io_frame.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

声明长度、可用载荷、容量上限分别 0–5，末尾标志两种。独立核对返回类别、游标、已缓存量与输出内容。端到端覆盖三个连续帧的全部 512 种切分和失败重试。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
