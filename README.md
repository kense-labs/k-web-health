# k-web-health

K0453 · 存活就绪探针 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

服务存活与就绪探针聚合器：区分关键/可选依赖健康、延迟 SLA 预算、停服排空覆盖及 200/503 HTTP 状态映射。

## 架构与安装

根门面 [`web_health.k`](web_health.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import web_health;`：

```sh
k add kense-labs/k-web-health --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](web_health.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：关键依赖失败数、可选依赖降级数、排空标志与最大延迟预算组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
