# k-mem-slab

K1002 · 定长槽分配器 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在 4096 字节缓冲区内划分最多 64 个定长槽，按相对偏移对齐。首次适配、清零、峰值统计、跨池与旧代检查。调用方提供唯一标识。无指针或并发共享。

## 架构与安装

公开接口与实现位于 [`mem_slab.k`](mem_slab.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mem_slab;`：

```sh
k add kense-labs/k-mem-slab --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mem_slab.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五槽的 32 个释放子集和 0 至 6 字节的请求，共 224 项。核对最小空槽、峰值、复用后拒绝旧句柄及失败不改状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
