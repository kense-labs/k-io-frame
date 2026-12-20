# k-io-frame

K0010 · 长度前缀帧 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

两字节大端长度前缀，允许空帧，每次至多消费一个完整帧，保留未读后缀。最多缓存 65535 个载荷字节，流末截断与超限不提交当前分片。没有校验和、重同步或多线程保证。

## 架构与安装

公开接口与实现位于 [`io_frame.k`](io_frame.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_frame;`：

```sh
k add kense-labs/k-io-frame --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_frame.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：声明长度、可用载荷、容量上限分别 0–5，末尾标志两种。独立核对返回类别、游标、已缓存量与输出内容。端到端覆盖三个连续帧的全部 512 种切分和失败重试。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
