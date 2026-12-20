# k-io-tee

K0013 · 流分发 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

原子流分发器，将输入字节片同步写入两个独立有界缓冲；任一目标容量不足时双端均不修改，保证两路字节严格一致。

## 架构与安装

根门面 [`io_tee.k`](io_tee.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import io_tee;`：

```sh
k add kense-labs/k-io-tee --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](io_tee.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：主/备容量 0..6、已占长度 0..容量与追加长度 0..5 的组合，核对写入判定、双端字节完全一致与失败零变更。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
