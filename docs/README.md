# AstronCode Docs

This directory keeps AstronCode project knowledge separate from upstream opencode source files.

```text
docs/
|- api/                         # 外部服务 API、桌面与嵌入式工作区桥接协议等接口参考。
|  `- module-xxx/               # 模块 xxx 的 API 文档。
|- progress-map/                # 版本对比、进展可视化、功能状态矩阵和 harness 覆盖矩阵。
|- product-context/             # 产品上下文层。
|  |- constitution/             # 长期生效的规则约束，如设计系统、i18n、代码规范。
|  |- features/                 # 需求列表，用稳定 feature ID 串联 spec、plan、task。
|  |- specs/                    # 系统、子系统、集成边界和功能当前真实契约。
|  |  `- feature-xxx/           # feature 级长期规格。
|  |- plans/                    # 有日期的实现方案、重构方案、阶段计划和技术取舍记录。
|  |- tasks/                    # 具体 feature 或主题的实时执行状态。
|  |  |- active/                # 正在做。
|  |  |- recent/                # 刚完成，仍常被参考。
|  |  `- archive/               # 历史归档。
|  |- defects/                  # 跨 session 缺陷追踪。
|  |  |- active/                # 当前仍需处理或验证的缺陷。
|  |  `- resolved/              # 已修复并完成记录归档的缺陷。
|  `- journal/                  # session handoff 和历史 rollup。
|     |- sessions/              # 当前主要的逐 session 交接记录。
|     `- rollups/               # 历史每日汇总，作为回溯资料。
`- ../iterations/               # 按周期组织这一轮迭代的目标、范围、验收和节奏。
```

The upstream opencode repository also contains root-level `specs/` and `packages/docs/`. Keep those in place unless a framework migration explicitly requires moving them.
