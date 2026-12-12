# k-mem-slab

K1002 · 定长槽分配器 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在 4096 字节缓冲区内划分最多 64 个定长槽，按相对偏移对齐。首次适配、清零、峰值统计、跨池与旧代检查。调用方提供唯一标识。无指针或并发共享。

## 使用与验证

在消费项目运行 `k add kense-labs/k-mem-slab` 和 `k lock`，然后在源码中使用 `import mem_slab;`。

[实现](mem_slab.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五槽的 32 个释放子集和 0 至 6 字节的请求，共 224 项。核对最小空槽、峰值、复用后拒绝旧句柄及失败不改状态。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
