# opencode-astron 1.0 详细功能地图

生成日期：2026-06-30

本文档基于当前代码仓库状态生成，目标是把 opencode-astron 1.0 的产品功能、运行链路、核心模块、模型接入、HTTP/ACP/API 能力和所有 harness 的职责说明清楚。它不是上游 opencode 的通用说明，而是当前 AstronCode 分支的功能地图。

## 1. 产品定位

opencode-astron 1.0 是基于 opencode monorepo 改造的 AstronCode 原型版本。当前版本保留上游 opencode 的核心 CLI、TUI、HTTP API、工具调用、会话管理、插件和 MCP 能力，同时新增/改造了以下 AstronCode 方向能力：

- AstronCode 品牌展示：TUI 首页 logo 和 Electron 窗口标题已从 opencode 改为 AstronCode。
- MASS Coding Plan 接入：通过 `mass-coding` provider 接入讯飞星辰 MaaS Coding Plan。
- 多模型切换：预置 Spark-X2-Flash、GLM-5、GLM-5.1 和 `astron-code-latest`。
- 独立窗口运行：通过 Electron + PTY + Ghostty Web Terminal 将原本 terminal 内运行的 TUI 拉到独立大窗口。
- API key 外部加载：从本机 AstronCode 启动脚本读取 MASS 配置，不把密钥写入仓库。
- 窗口模式性能优化：窗口运行时跳过上游插件后台安装，避免请求前卡顿。
- 文档骨架：按产品上下文、接口、规格、计划、任务、缺陷、日志等目录组织文档。

## 2. 1.0 总体架构

```mermaid
flowchart TD
  U["用户"]
  W["AstronCode 独立窗口"]
  T["TUI / OpenTUI 界面"]
  C["packages/opencode CLI"]
  S["本地 Worker + HTTP API"]
  P["Provider 层"]
  M["MASS Coding Plan"]
  DB["SQLite / 本地状态"]
  Tools["内置工具 + 插件工具"]

  U --> W
  U --> T
  W -->|"node-pty"| C
  T --> C
  C --> S
  S --> P
  P --> M
  S --> DB
  S --> Tools
  Tools --> DB
```

核心运行链路：

1. 用户执行 `bun run dev:astron-window:spark`、`bun run dev:astron-window:glm` 或 `bun run dev:astron-window:glm51`。
2. 根脚本调用 `scripts/run-astroncode-window.sh`。
3. Electron 启动 `scripts/astroncode-window/main.cjs`。
4. `main.cjs` 通过 `node-pty` 启动 `scripts/run-opencode-mass.sh bun run dev --model ...`。
5. `scripts/run-opencode-mass.sh` 加载 MASS 环境变量后进入 `packages/opencode/src/index.ts`。
6. CLI 默认进入 `TuiThreadCommand`，启动本地 Worker、内部 HTTP API 和 OpenTUI 界面。
7. TUI 调用会话、文件、工具、权限、模型等 API。
8. Provider 层通过 `@ai-sdk/openai-compatible` 访问 MASS `/v2` OpenAI-compatible 接口。

## 3. 运行入口地图

| 入口 | 文件 | 作用 | 1.0 用途 |
| --- | --- | --- | --- |
| `bun run dev` | `package.json` | 直接启动 opencode TUI | 上游开发入口，仍保留 |
| `bun run dev:mass` | `package.json` | 加载 MASS 环境后启动 TUI | AstronCode terminal 模式默认入口 |
| `bun run dev:mass:spark` | `package.json` | 使用 `mass-coding/xsparkx2flash` 启动 | Spark-X2-Flash terminal 测试 |
| `bun run dev:mass:glm` | `package.json` | 使用 `mass-coding/xopglm5` 启动 | GLM-5 terminal 测试 |
| `bun run dev:mass:glm51` | `package.json` | 使用 `mass-coding/xopglm51` 启动 | GLM-5.1 terminal 测试 |
| `bun run dev:astron-window` | `package.json` | 独立窗口默认模型启动 | AstronCode GUI 原型入口 |
| `bun run dev:astron-window:spark` | `package.json` | 独立窗口 Spark-X2-Flash | 1.0 推荐窗口入口 |
| `bun run dev:astron-window:glm` | `package.json` | 独立窗口 GLM-5 | GLM 切换验证 |
| `bun run dev:astron-window:glm51` | `package.json` | 独立窗口 GLM-5.1 | GLM-5.1 切换验证 |
| `bun run --cwd packages/opencode src/index.ts run ...` | `packages/opencode/src/cli/cmd/run.ts` | 非交互 CLI run | 自动化、smoke test、脚本集成 |
| `opencode serve` | `packages/opencode/src/cli/cmd/serve.ts` | 启动 HTTP API server | Web/外部客户端/API 调试 |
| `opencode acp` | `packages/opencode/src/cli/cmd/acp.ts` | 启动 Agent Client Protocol 服务 | IDE/Agent 协议集成 |

## 4. MASS 模型接入地图

配置入口：`.opencode/opencode.jsonc`

当前 provider：

- Provider ID：`mass-coding`
- Provider 名称：`MASS Coding Plan`
- SDK：`@ai-sdk/openai-compatible`
- API key 环境变量：`ASTRONCODE_API_KEY`
- Base URL：`https://maas-coding-api.cn-huabei-1.xf-yun.com/v2`
- Thinking 配置：`thinking.type = disabled`
- Header/流超时：
  - `timeout = 600000`
  - `chunkTimeout = 120000`

预置模型：

| 模型 ID | UI 名称 | 上下文 | 输出 | 作用 |
| --- | --- | ---: | ---: | --- |
| `xsparkx2flash` | `Spark-X2-Flash` | 256k | 32768 | 1.0 默认推荐模型，响应快，适合主力 coding |
| `xopglm5` | `GLM-5` | 200k | 32768 | GLM 接入验证和备用主力模型 |
| `xopglm51` | `GLM-5.1` | 200k | 32768 | GLM 新版本预留/切换 |
| `astron-code-latest` | `Astron Code Latest / Console Selected` | 200k | 32000 | 控制台当前选中模型映射 |

环境变量加载：

- `scripts/load-astron-maas-env.sh` 默认从仓库本地 `.env.astroncode` 读取，也支持 `ASTRONCODE_MAAS_ENV_FILE` 指向其他本地配置文件：
  - `ASTRONCODE_API_KEY`
  - `ASTRONCODE_BASE_URL`
  - `ASTRONCODE_MODEL`
  - `ASTRONCODE_PROVIDER_API`
- 该脚本不会打印 API key。
- 它会把同一份 AstronCode 配置转换为：
  - `MASS_CODING_API_KEY`
  - `MASS_CODING_BASE_URL`
  - `MASS_CODING_MODEL_SPARK`
  - `MASS_CODING_MODEL_GLM`
  - `MASS_CODING_MODEL_GLM51`
  - `MASS_GLM_API_KEY`
  - `MASS_GLM_BASE_URL`
  - `MASS_GLM_MODEL`

## 5. 用户可见功能地图

### 5.1 AstronCode 独立窗口

代码位置：

- `scripts/run-astroncode-window.sh`
- `scripts/install-electron-binary.sh`
- `scripts/astroncode-window/main.cjs`
- `scripts/astroncode-window/preload.cjs`
- `scripts/astroncode-window/renderer.html`
- `scripts/astroncode-window/renderer.js`

功能：

- 用 Electron 打开独立桌面窗口。
- 窗口标题为 `AstronCode`。
- 使用 `node-pty` 启动真实 TUI 进程，不重写 TUI 业务逻辑。
- 使用 Ghostty Web Terminal 渲染终端画面。
- 支持输入、输出、窗口 resize、窗口关闭时清理子进程。
- 设置窗口模式环境变量：
  - `ASTRONCODE_WINDOW=1`
  - `ASTRONCODE_SKIP_PLUGIN_INSTALL=1`
  - `ASTRONCODE_WELCOME_DISABLE=1`
- 跳过上游插件后台安装，降低首次请求卡顿。

### 5.2 TUI 首页和问答界面

代码位置：

- `packages/tui/src/routes/home.tsx`
- `packages/tui/src/component/astron-code-logo.tsx`
- `packages/tui/src/component/prompt`
- `packages/tui/src/routes/session`
- `packages/tui/src/plugin`

功能：

- 首页显示 AstronCode ASCII logo。
- Prompt 输入框支持普通问答、命令、agent 选择、model 选择、命令面板。
- 支持 `--prompt` 自动填充并在 sync/model ready 后自动提交。
- 支持插件 slot 替换：
  - `home_logo`
  - `home_prompt`
  - `home_prompt_right`
  - `home_bottom`
  - `home_footer`
- 支持 session 页、消息流、工具调用展示、diff 展示、toast 和状态栏。

### 5.3 CLI 命令能力

CLI 主入口：`packages/opencode/src/index.ts`

已注册命令：

| 命令 | 代码 | 功能 |
| --- | --- | --- |
| 默认 `$0 [project]` | `cli/cmd/tui.ts` | 启动 TUI，支持项目目录、模型、继续会话、指定 session、fork、prompt、agent |
| `run` | `cli/cmd/run.ts` | 非交互运行一个 prompt，支持 JSON event 输出 |
| `serve` | `cli/cmd/serve.ts` | 启动 HTTP API server |
| `acp` | `cli/cmd/acp.ts` | 启动 Agent Client Protocol |
| `mcp` | `cli/cmd/mcp.ts` | MCP 相关管理 |
| `attach` | `cli/cmd/attach.ts` | 附加到已有会话/进程 |
| `generate` | `cli/cmd/generate.ts` | 生成辅助内容 |
| `debug` | `cli/cmd/debug` | 调试配置、agent、LSP、ripgrep、snapshot、startup、v2 等 |
| `account` | `cli/cmd/account.ts` | 账户/控制台相关 |
| `providers` | `cli/cmd/providers.ts` | provider 列表和认证信息 |
| `models` | `cli/cmd/models.ts` | 模型列表 |
| `agent` | `cli/cmd/agent.ts` | agent 管理 |
| `upgrade` | `cli/cmd/upgrade.ts` | 升级检查/升级流程 |
| `uninstall` | `cli/cmd/uninstall.ts` | 卸载 |
| `web` | `cli/cmd/web.ts` | Web 相关入口 |
| `stats` | `cli/cmd/stats.ts` | 统计相关入口 |
| `export` | `cli/cmd/export.ts` | 导出会话/数据 |
| `import` | `cli/cmd/import.ts` | 导入会话/数据 |
| `github` | `cli/cmd/github.ts` | GitHub 集成 |
| `pr` | `cli/cmd/pr.ts` | PR 辅助 |
| `session` | `cli/cmd/session.ts` | session 管理 |
| `plug` | `cli/cmd/plug.ts` | plugin 管理 |
| `db` | `cli/cmd/db.ts` | 数据库路径/维护 |

### 5.4 会话能力

主要代码：

- `packages/opencode/src/session/session.ts`
- `packages/opencode/src/session/message.ts`
- `packages/opencode/src/session/message-v2.ts`
- `packages/opencode/src/session/processor.ts`
- `packages/opencode/src/session/llm.ts`
- `packages/opencode/src/session/tools.ts`
- `packages/opencode/src/session/todo.ts`
- `packages/opencode/src/session/revert.ts`
- `packages/opencode/src/session/summary.ts`
- `packages/opencode/src/session/compaction.ts`

功能：

- 创建会话。
- 列出会话。
- 获取会话详情。
- 获取子会话。
- fork 会话。
- 归档/取消归档。
- 删除会话。
- 设置标题。
- 设置 metadata。
- 设置 permission ruleset。
- 记录模型、agent、版本、成本、token、summary、revert 状态。
- prompt 提交。
- prompt async 提交。
- abort 当前运行。
- share/unshare。
- summarize。
- command/shell 作为会话事件输入。
- revert/unrevert。
- 删除 message。
- 删除 part。
- 更新 part。
- 维护 todo 状态。
- 支持 V2 session core：durable prompt admission、SessionExecution、SessionRunner、EventV2 replay 和 projected history。

### 5.5 工具调用能力

注册入口：`packages/opencode/src/tool/registry.ts`

工具定义协议：`packages/opencode/src/tool/tool.ts`

内置工具：

| 工具 | 文件 | 功能 |
| --- | --- | --- |
| `invalid` | `tool/invalid.ts` | 处理无效工具调用 |
| `question` | `tool/question.ts` | 向用户提问，适用于 CLI/TUI/desktop/app 客户端 |
| `shell` | `tool/shell.ts` | 执行 shell 命令，支持权限请求和输出截断 |
| `read` | `tool/read.ts` | 读取文件 |
| `glob` | `tool/glob.ts` | 文件路径匹配 |
| `grep` | `tool/grep.ts` | 文本搜索 |
| `edit` | `tool/edit.ts` | 编辑文件 |
| `write` | `tool/write.ts` | 写文件 |
| `apply_patch` | `tool/apply_patch.ts` | 应用 patch |
| `task` | `tool/task.ts` | 启动子 agent / 子任务 |
| `todo` | `tool/todo.ts` | 写入/更新待办状态 |
| `webfetch` | `tool/webfetch.ts` | 抓取网页内容 |
| `websearch` | `tool/websearch.ts` | Web 搜索 |
| `skill` | `tool/skill.ts` | 读取和使用 skill |
| `lsp` | `tool/lsp.ts` | 实验性 LSP 工具 |
| `plan` | `tool/plan.ts` | 实验性 plan mode 退出工具 |

工具注册规则：

- 内置工具按运行 flags、客户端类型和配置动态启用。
- 插件工具来自：
  - `{tool,tools}/*.{js,ts}`
  - 已安装 plugin 的 `tool` export
- 插件工具支持 Zod 参数和 legacy JSON Schema 参数。
- 工具输出统一走 truncation 层，避免超长结果冲垮上下文。
- 工具执行时记录 tracing span，包含 tool name、session id、message id、call id。

### 5.6 Provider 和模型能力

主要代码：

- `packages/opencode/src/provider/provider.ts`
- `packages/opencode/src/provider/auth.ts`
- `packages/opencode/src/provider/error.ts`
- `packages/opencode/src/provider/model-status.ts`
- `packages/opencode/src/provider/transform.ts`

功能：

- 加载配置中的 provider。
- 支持上游内置 AI SDK provider：
  - Anthropic
  - OpenAI
  - OpenAI-compatible
  - Azure
  - Google
  - Vertex
  - Bedrock
  - xAI
  - Mistral
  - Groq
  - DeepInfra
  - Cerebras
  - Cohere
  - Gateway
  - TogetherAI
  - Perplexity
  - Vercel
  - Alibaba
  - GitHub Copilot
  - OpenRouter 等
- 支持从 npm 动态加载 provider。
- 支持 provider auth、env、config options 合并。
- 支持 model status 和 models.dev 发现。
- 支持 SSE chunk timeout 包装，避免流长时间无响应时界面无限卡住。
- AstronCode 1.0 使用 `@ai-sdk/openai-compatible` 接 MASS Coding Plan。

### 5.7 配置能力

主要代码：

- `packages/opencode/src/config/config.ts`
- `packages/opencode/src/config/tui.ts`
- `packages/opencode/src/config/agent.ts`
- `packages/opencode/src/config/command.ts`
- `packages/opencode/src/config/plugin.ts`
- `packages/opencode/src/config/markdown.ts`
- `packages/opencode/src/config/variable.ts`

功能：

- 读取 JSONC 配置。
- 合并全局配置、项目配置、内联测试配置。
- 管理 provider、model、permission、tools、mcp、references。
- 管理 TUI 配置、keybind、theme、plugin。
- 支持 `ASTRONCODE_SKIP_PLUGIN_INSTALL=1` 跳过插件依赖安装。
- 支持 `OPENCODE_PURE=1` 跳过外部插件。
- 支持 config update API 写回配置。

### 5.8 HTTP API 能力

根定义：`packages/opencode/src/server/routes/instance/httpapi/api.ts`

API groups：

| Group | 文件 | 功能 |
| --- | --- | --- |
| `global` | `groups/global.ts` | 健康检查、全局事件、全局配置、dispose、upgrade |
| `event` | `groups/event.ts` | SSE event subscribe |
| `config` | `groups/config.ts` | 本地配置读取、更新、provider 配置 |
| `instance` | `groups/instance.ts` | path、VCS、diff、apply、command、agent、skill、LSP、formatter |
| `project` | `groups/project.ts` | 项目列表、当前项目、git init、更新项目、项目目录 |
| `project-copy` | `groups/project-copy.ts` | 实验性项目拷贝命名 |
| `provider` | `groups/provider.ts` | provider 列表、auth、OAuth authorize/callback |
| `session` | `groups/session.ts` | session list/get/create/fork/prompt/abort/share/revert/delete/update |
| `file` | `groups/file.ts` | 查文本、查文件、查符号、列表、内容、状态 |
| `permission` | `groups/permission.ts` | 权限请求列表和回复 |
| `question` | `groups/question.ts` | 问题列表、回复、拒绝 |
| `mcp` | `groups/mcp.ts` | MCP status/add/auth/connect/disconnect |
| `pty` | `groups/pty.ts` | shell 列表、PTY 创建/读取/更新/删除/connect token/WebSocket connect |
| `tui` | `groups/tui.ts` | TUI 控制：append prompt、open help/sessions/themes/models、submit/clear、execute command、toast、select session |
| `workspace` | `groups/workspace.ts` | workspace adapter、list、create、sync、status、remove、warp |
| `sync` | `groups/sync.ts` | sync start/replay/steal/history |
| `experimental` | `groups/experimental.ts` | console、tools、worktree、background session、resource |
| `control` | `groups/control.ts` | auth set/remove、log |
| `control-plane` | `groups/control-plane.ts` | move session |

### 5.9 ACP 能力

主要代码：

- `packages/opencode/src/acp/agent.ts`
- `packages/opencode/src/acp/config-option.ts`
- `packages/opencode/src/acp/content.ts`
- `packages/opencode/src/acp/directory.ts`
- `packages/opencode/src/acp/error.ts`
- `packages/opencode/src/acp/event.ts`
- `packages/opencode/src/acp/permission.ts`
- `packages/opencode/src/acp/profile.ts`
- `packages/opencode/src/acp/service.ts`
- `packages/opencode/src/acp/session.ts`
- `packages/opencode/src/acp/tool.ts`
- `packages/opencode/src/acp/usage.ts`

功能：

- 提供 Agent Client Protocol 服务端能力。
- 将 opencode session 映射到 ACP session。
- 将 opencode message/text/reasoning/tool event 映射到 ACP session update。
- 将 permission.asked 映射为 ACP requestPermission。
- 将用户选择结果回写到 opencode permission reply。
- 维护目录、profile、agent、tool、usage 等协议对象。

### 5.10 插件、MCP、Skill 能力

插件：

- `packages/opencode/src/plugin`
- `packages/opencode/src/plugin/tui`
- `packages/plugin`

MCP：

- `packages/opencode/src/mcp`
- HTTP API group：`groups/mcp.ts`

Skill：

- `packages/opencode/src/skill`
- 工具入口：`tool/skill.ts`

功能：

- 支持 TUI plugin runtime。
- 支持 plugin tool 注册。
- 支持 plugin keymap、attention notify、slot、KV、theme、dialog。
- 支持 MCP server 添加、认证、连接和断开。
- 支持 skill 发现和调用。

### 5.11 数据、存储和事件能力

主要代码：

- `packages/core/src`
- `packages/opencode/src/storage`
- `packages/opencode/src/session`
- `packages/opencode/src/server/event.ts`
- `packages/opencode/src/server/tui-event.ts`
- `packages/opencode/src/server/projectors.ts`
- `packages/opencode/src/sync`

功能：

- 使用 SQLite/Drizzle 存储 session、message、part、project、event 等数据。
- 支持 EventV2 持久化、pub/sub、replay、sync version 和 owner claim。
- 支持 session projected history。
- 支持 sync replay/history。
- 支持 TUI event bridge。

### 5.12 Git、diff、snapshot、worktree 能力

主要代码：

- `packages/opencode/src/git`
- `packages/opencode/src/patch`
- `packages/opencode/src/snapshot`
- `packages/opencode/src/worktree`

功能：

- 读取 VCS 状态。
- 生成 diff。
- 应用 patch。
- 记录 snapshot。
- 支持 revert/unrevert。
- 支持 experimental worktree create/remove/reset。

## 6. Monorepo 包地图

| 包 | 作用 |
| --- | --- |
| `packages/opencode` | 核心 CLI、TUI worker、HTTP API、session、provider、tool、config、ACP |
| `packages/tui` | OpenTUI/Solid 终端 UI 组件、路由、主题、插件 runtime |
| `packages/core` | 数据库、Effect runtime、V2 session/event/project/workspace 核心 |
| `packages/llm` | LLM request/response schema、协议适配、cache policy |
| `packages/plugin` | 插件 API 类型和构建 |
| `packages/app` | 上游 Web app |
| `packages/desktop` | 上游完整 Electron desktop app |
| `packages/ui` | 共享 Web UI 资源和工具 |
| `packages/web` | 上游文档站点 |
| `packages/server` | 生成/共享 server API 类型 |
| `packages/cli` | 单独 CLI 包构建入口 |
| `packages/http-recorder` | Effect HTTP 录制/回放工具 |
| `packages/effect-drizzle-sqlite` | Effect + Drizzle SQLite 支持 |
| `packages/effect-sqlite-node` | Node SQLite Effect 支持 |
| `packages/slack` | Slack 集成 |
| `packages/stats` | stats/model catalog 应用 |
| `packages/storybook` | UI storybook |
| `packages/enterprise` | enterprise web package |
| `packages/function` | 函数运行包 |
| `packages/script` | 共享脚本包 |

## 7. Harness 总地图

本文档把 harness 分为三类：

- 运行 harness：真实启动 AstronCode/opencode 的外壳。
- 测试 harness：为 CLI、HTTP、TUI、ACP、LLM、插件等提供隔离环境和可控输入输出。
- 元数据/外部 harness 引用：代码里出现 `harness` 字样，但不是本仓库可执行夹具。

### 7.1 运行 harness

#### H-01 `scripts/load-astron-maas-env.sh`

类型：运行环境 harness

功能：

- 从本机 AstronCode command 文件读取 MASS 配置。
- 支持默认读取仓库本地 `.env.astroncode`。
- 支持通过 `ASTRONCODE_MAAS_ENV_FILE` 指定外部本地配置文件。
- 支持用 `ASTRONCODE_MAAS_ENV_FILE` 覆盖配置来源。
- 只解析 `ASTRONCODE_API_KEY`、`ASTRONCODE_BASE_URL`、`ASTRONCODE_MODEL`、`ASTRONCODE_PROVIDER_API`。
- 校验 API key、base URL、model 必须存在。
- 根据输入 base URL 同时生成 OpenAI-compatible 和 Anthropic-compatible base URL。
- 导出 MASS provider 所需环境变量。
- 输出来源模型和 base URL，但不输出 API key。

输入：

- shell 环境变量。
- 外部 command 文件。

输出：

- 当前 shell 进程中的 MASS 相关 env。

风险覆盖：

- API key 不入仓。
- `/anthropic` 与 `/v2` base URL 可以互相归一化。

#### H-02 `scripts/run-opencode-mass.sh`

类型：运行启动 harness

功能：

- 将 `$HOME/.local/bin` 放到 PATH 前面，优先找到用户安装的 Bun。
- source `load-astron-maas-env.sh`。
- 切换 cwd 到仓库根目录。
- 无参数时默认执行 `bun run dev`。
- 有参数时直接 `exec "$@"`。

输入：

- 用户传入的命令，例如 `bun run dev --model mass-coding/xsparkx2flash`。

输出：

- 一个带 MASS 环境变量的 opencode/AstronCode 进程。

#### H-03 `scripts/run-opencode-mass-glm.sh`

类型：兼容运行 harness

功能：

- 直接转发到 `run-opencode-mass.sh`。
- 保留 GLM 旧入口名，避免已有命令失效。

#### H-04 `scripts/install-electron-binary.sh`

类型：Electron 安装 harness

功能：

- 根据 `electron/package.json` 获取 Electron 版本。
- 根据平台和架构生成下载文件名。
- 默认使用 `https://npmmirror.com/mirrors/electron/`。
- 优先复用系统 Electron cache。
- 下载并缓存到 `$HOME/Library/Caches/electron-astron`。
- 解压 Electron 到 package dist。
- 写入 `path.txt`。
- 校验 Electron binary 可执行。

输入：

- `ELECTRON_INSTALL_PLATFORM`
- `ELECTRON_INSTALL_ARCH`
- `ELECTRON_MIRROR`

输出：

- 可执行 Electron binary。

解决的问题：

- 上游 Electron wrapper 在国内网络下可能下载失败。
- 该 harness 直接准备 binary，让窗口脚本绕过 wrapper 下载逻辑。

#### H-05 `scripts/run-astroncode-window.sh`

类型：独立窗口启动 harness

功能：

- 校验 `packages/desktop/node_modules/.bin/electron` 存在。
- 设置 Electron 所需 `NODE_PATH`。
- 调用 `install-electron-binary.sh`。
- 解析真实 Electron binary 路径。
- 执行 `scripts/astroncode-window/main.cjs`。

输入：

- 可选 `--model mass-coding/...`。

输出：

- AstronCode 独立窗口进程。

#### H-06 `scripts/astroncode-window/main.cjs`

类型：Electron + PTY harness

功能：

- 创建 1600x960、最小 1000x650 的 Electron BrowserWindow。
- 设置窗口标题 `AstronCode`。
- 使用 preload 隔离 IPC。
- 通过 `@lydell/node-pty` 启动真实 shell 子进程。
- 子进程命令为：
  - `sh scripts/run-opencode-mass.sh bun run dev ...`
- 设置窗口模式环境变量。
- 处理 PTY start、input、resize、data、exit。
- 窗口关闭时 kill 子进程。

输入：

- Electron argv。
- renderer 发来的 cols/rows/input。

输出：

- PTY 数据流给 renderer。

#### H-07 `scripts/astroncode-window/preload.cjs`

类型：安全 IPC harness

功能：

- 在 `contextIsolation` 下暴露 `window.astron`。
- API 包括：
  - `paths()`
  - `start(size)`
  - `input(data)`
  - `resize(size)`
  - `onData(callback)`
  - `onExit(callback)`

作用：

- renderer 不直接访问 Node/Electron API。
- 限定窗口 UI 和主进程之间的通信面。

#### H-08 `scripts/astroncode-window/renderer.js`

类型：终端渲染 harness

功能：

- 加载 `ghostty-web`。
- 创建 Terminal。
- 设置字体、颜色、scrollback、光标。
- 使用 FitAddon 自适应窗口大小。
- 将 PTY 输出写入 terminal。
- 将用户输入转发给 PTY。
- 监听 resize、visibilitychange、beforeunload。
- 显示进程退出状态。

### 7.2 核心测试 harness

#### H-09 `packages/opencode/test/lib/llm-server.ts`

类型：LLM 模拟服务器 harness

功能：

- 在测试进程内启动 OpenAI-compatible fake server。
- 支持 `/v1/chat/completions`。
- 支持 `/v1/responses`。
- 支持 SSE 响应。
- 自动识别 title generation 请求并返回 `E2E Title`。
- 无匹配响应时默认返回 `ok`。
- 可排队响应：
  - text
  - reasoning_content
  - tool call
  - pending tool call
  - usage
  - HTTP error
  - stream error
  - hang
  - reset
  - hold/wait
- 记录 hits、inputs、calls、misses、pending。
- 支持按 request 匹配不同响应。

验证价值：

- 可控地复现真实 provider 流式输出、工具调用、错误和卡死场景。
- 支撑 CLI run、serve、ACP 等跨层集成测试。

#### H-10 `packages/opencode/test/lib/cli-process.ts`

类型：CLI 子进程集成 harness

功能：

- 在测试中启动真实 `bun run --conditions=browser src/index.ts ...`。
- 每个测试创建隔离 home/tmpdir。
- 设置：
  - `OPENCODE_TEST_HOME`
  - `HOME`
  - `XDG_CONFIG_HOME`
  - `XDG_DATA_HOME`
  - `XDG_STATE_HOME`
  - `XDG_CACHE_HOME`
  - `OPENCODE_CONFIG_CONTENT`
  - `OPENCODE_DISABLE_PROJECT_CONFIG`
  - `OPENCODE_PURE`
  - `OPENCODE_DISABLE_AUTOUPDATE`
  - `OPENCODE_DISABLE_AUTOCOMPACT`
  - `OPENCODE_DISABLE_MODELS_FETCH`
  - `OPENCODE_AUTH_CONTENT`
- 提供 typed builder：
  - `opencode.run(message, opts)`
  - `opencode.serve(opts)`
  - `opencode.acp(opts)`
  - `opencode.spawn(args, opts)`
  - `opencode.expectExit(result, expected)`
  - `opencode.parseJsonEvents(stdout)`
- 对 long-lived serve/acp 提供 scope-tied cleanup。

验证价值：

- 覆盖 argv parsing、server boot、SDK call、event consumption、exit code。
- 能发现普通 in-process unit test 抓不到的真实进程级问题。

#### H-11 `packages/opencode/test/server/httpapi-exercise/index.ts`

类型：HTTP API 路由覆盖 harness

功能：

- 启动 Effect HttpApi 路由覆盖演练。
- 隔离 `OPENCODE_DB`，避免污染开发者真实数据库。
- DSL 支持：
  - `http.protected.get/post/...`
  - `.seeded(...)`
  - `.at(...)`
  - `.json(...)`
  - `.jsonEffect(...)`
  - `.mutating()`
  - `.stream()`
  - `.status(...)`
- 覆盖 global、path、vcs、config、project、session、file、permission、question、mcp、pty、workspace、sync、experimental 等路由。
- 支持 coverage/auth/effect 模式。
- 支持 fail-on-missing 和 fail-on-skip。

验证价值：

- 确认每个公开 HTTP route 都能 decode request、加载正确 instance context、按预期读写 storage、返回正确 response shape。

#### H-12 `packages/opencode/script/bench-test-suite.ts`

类型：测试性能 harness

功能：

- 按配置多次运行完整 test suite。
- 支持：
  - `BENCH_WARMUPS`
  - `BENCH_RUNS`
- 输出每次运行耗时。
- 计算 median、mean、best、worst。
- 输出 metrics：
  - `METRIC test_suite_seconds`
  - `METRIC test_suite_best_seconds`
  - `METRIC test_suite_worst_seconds`

使用场景：

- 周期性观察测试套件速度。
- 配合 `perf/test-suite.md` 做性能回归判断。

### 7.3 ACP harness

#### H-13 `packages/opencode/test/acp/event.test.ts`

类型：ACP event routing harness

功能：

- 构造 fake `OpencodeClient`。
- 构造 fake `AgentSideConnection`。
- 构造 fake global event async stream。
- 使用真实 `ACPEvent.Subscription`。
- 使用真实 `ACPSession.defaultLayer`。
- 提供：
  - `createHarness(messages)`
  - `createEventStream()`
  - `textDelta(...)`
  - `partUpdated(...)`
  - `createKnownSession(...)`
- 记录：
  - `updates`
  - `calls.eventSubscribe`
  - `calls.message`

覆盖功能：

- `message.part.delta` 按 sessionID 路由，避免跨 session 污染。
- text delta 映射为 `agent_message_chunk`。
- reasoning delta 映射为 `agent_thought_chunk`。
- 多 session 交错事件保持隔离。
- 重复 loadSession 不创建多重 subscription。
- 已知 part metadata 时不重复请求 SDK message。
- 未知 part metadata 只抓取一次并复用。
- replay loaded session messages。
- tool call / tool update / complete / error / attachment 映射。

#### H-14 `packages/opencode/test/acp/permission.test.ts`

类型：ACP permission harness

功能：

- 构造 fake permission SDK。
- 构造 fake ACP connection。
- 使用真实 `ACPEvent.Subscription` 和 `ACPSession`。
- 提供：
  - `createHarness(requestPermission?)`
  - `createSession(...)`
  - `createKnownTextPart(...)`
  - `permissionAsked(...)`
  - `textDelta(...)`
  - `textFromUpdates(...)`
- 记录：
  - permission requests
  - permission replies
  - session updates

覆盖功能：

- `permission.asked` 转为 ACP `requestPermission`。
- selected `once`/`always` 回写 opencode permission reply。
- `external_directory` metadata 转换为 locations。
- cancelled outcome 转 reject。
- requestPermission 抛错时转 reject。
- session A 的阻塞 permission 不阻塞 session B 的消息更新。
- 同一个 session 内 permission 请求串行化。

### 7.4 CLI subprocess harness 使用点

#### H-15 `packages/opencode/test/cli/run/run-process.test.ts`

类型：CLI run 集成测试 harness 使用点

使用的底层 harness：

- `withCliFixture`
- `TestLLMServer`
- `opencode.run`

覆盖功能：

- 成功 prompt 输出文本并 exit 0。
- unknown model 及时非零退出，不挂死。
- mid-stream LLM error 当前契约为 exit 0。
- `--format json` 输出可解析的 line-delimited JSON events。

#### H-16 `packages/opencode/test/cli/serve/serve-process.test.ts`

类型：CLI serve 集成测试 harness 使用点

使用的底层 harness：

- `withCliFixture`
- `opencode.serve`

覆盖功能：

- `serve` 启动并绑定 OS 分配端口。
- `/global/health` 返回 200。
- scope 关闭时 kill 子进程。
- 防止测试泄漏 long-lived serve 进程。

#### H-17 `packages/opencode/test/cli/help/help-snapshots.test.ts`

类型：CLI help snapshot harness 使用点

功能：

- 在隔离 temp home 下生成 help 输出。
- 对路径做 normalization，避免用户本机 tmp 路径污染 snapshot。
- 锁定 help 文本结构，防止 CLI command/flag 改动无意破坏文档体验。

#### H-18 `packages/opencode/test/cli/smokes/read-only.test.ts`

类型：CLI read-only smoke harness 使用点

功能：

- 在隔离 harness env 下运行只读命令。
- 验证命令 exit 0 并产生基本输出。
- 覆盖如 provider/model/config/db path 等无需真实 provider 调用的命令。

### 7.5 TUI / OpenTUI harness

#### H-19 `packages/opencode/test/cli/run/footer.view.test.tsx`

类型：Run footer render harness

功能：

- 使用 OpenTUI `testRender` 挂载 `RunFooterView`。
- 构造 fake footer state。
- 构造 fake providers、commands、subagents、queued prompts。
- 注册 opencode keymap。
- 捕获 char frame 和 render tree。
- 验证 footer 在不同宽度、高度、运行状态、权限、问题、命令、模型选择、子 agent、队列下的 UI 行为。

覆盖功能：

- prompt footer。
- running footer。
- model/provider 显示和截断。
- command palette。
- permission/question 输入。
- reject field。
- queued prompt 展示。
- responsive truncation。
- keymap return binding。

#### H-20 `packages/opencode/test/cli/tui/plugin-loader.test.ts`

类型：TUI plugin loader harness

功能：

- 创建临时 plugin 文件。
- 使用 test keymap。
- spy `TuiConfig.waitForDependencies` 和 `process.cwd()`。
- 初始化 `TuiPluginRuntime`。
- 验证 plugin 可以：
  - 读取/写入 keymap data。
  - 注册 keymap receiver。
  - 写文件证明运行。
  - 自动 dispose attention sound packs。
  - 解析 sound path。

#### H-21 `packages/tui/test/keymap.test.tsx`

类型：TUI keymap component harness

功能：

- 使用 OpenTUI renderer。
- 创建 default keymap。
- 使用 `registerOpencodeKeymap`。
- 测试 legacy page key alias：
  - `pgup` -> `pageup`
  - `pgdown` -> `pagedown`
- 测试 modeless binding 在 mode 变化时仍然 active。
- 覆盖 base/question/autocomplete mode stack。

#### H-22 `packages/tui/test/cli/tui/prompt-submit-race.test.ts`

类型：Prompt submit race harness

功能：

- 不挂载完整 TUI，只模拟 submit 核心异步形状。
- `createHarness` 提供：
  - fake store
  - delayed `createSession`
  - captured `sendPrompt`
- 验证两个并发 submit：
  - 只提交一次或至少不提交空文本。
  - 不创建 phantom session。
- 验证第一次提交清空后，第二次顺序提交是 no-op。

解决的问题：

- 防止 double Enter 导致一个真实 prompt + 一个空 prompt session。

#### H-23 `packages/tui/test/cli/tui/dialog-prompt.test.tsx`

类型：Dialog prompt mount harness

功能：

- 创建临时 state 目录和 `kv.json`。
- 动态 import dialog、KV、theme、config、toast、keymap。
- 挂载 `DialogPrompt`。
- 提供 `TestTuiContexts`。
- 验证 return/newline keybind 冲突时 submit 优先级正确。
- 验证 dialog prompt 可以单独 rebind。

#### H-24 `packages/tui/test/cli/tui/diff-viewer.test.tsx`

类型：Diff viewer render harness

功能：

- 构造 fake `TuiPluginApi`。
- fake client 提供 `vcs.diff` 和 `session.diff`。
- fake route register/navigate/current。
- 调用 diff viewer plugin 的 `tui(...)`。
- 捕获注册命令。
- 挂载 diff route。
- 验证 diff open/close、hunk navigation、scroll position、VCS diff input。

#### H-25 `packages/tui/test/cli/cmd/tui/notifications.test.ts`

类型：Notification plugin event harness

功能：

- fake attention notify。
- fake event bus。
- fake session state。
- 调用 system notifications plugin。
- 提供 `harness.emit(event)`。
- 捕获 `notifications`。

覆盖功能：

- question.asked 触发通知和声音。
- permission.asked 触发通知和声音。
- pending question/permission 去重，resolved 后允许再次通知。
- active session idle notification。
- subagent session title/parent session 处理。
- abort/timeout/done 等状态通知。

### 7.6 TUI fixture harness

这些文件没有都直接出现 `Harness` 字样，但它们是 TUI 测试 harness 的基础设施：

| 文件 | 功能 |
| --- | --- |
| `packages/tui/test/fixture/tui-plugin.ts` | 生成 fake `TuiPluginApi`，提供 attention、event、keymap、kv、state、theme、dialog |
| `packages/tui/test/fixture/tui-environment.tsx` | 提供测试用 TUI context 环境 |
| `packages/tui/test/fixture/tui-runtime.ts` | 生成 resolved TUI config |
| `packages/tui/test/fixture/tui-sdk.ts` | fake SDK/context 支撑 |
| `packages/tui/test/fixture/fixture.ts` | tmpdir 等测试资源管理 |

### 7.7 元数据/外部 harness 引用

这些位置出现 `harness`，但不是 opencode-astron 内部可执行 harness：

| 文件 | 含义 |
| --- | --- |
| `packages/stats/app/src/routes/model-catalog.ts` | `ModelCatalogBenchmark.harness` 是 benchmark 元数据字段，用于记录某个 benchmark 使用的评测 harness 名称 |
| `packages/llm/src/cache-policy.ts` | 注释提到外部 production agent harnesses，用来解释 cache breakpoint 策略，不是本仓库运行入口 |
| `packages/web/src/content/docs/*/ecosystem.mdx` | 文档站中提到外部 `opencode-workspace` orchestration harness |
| `specs/v2/todo.md` | V2 cleanup 备忘，提到旧 Hono/HttpApi 对照测试 harness |
| `packages/opencode/test/EFFECT_TEST_MIGRATION.md` | 测试迁移说明中提到 test harness |

## 8. 1.0 功能状态矩阵

| 能力 | 状态 | 说明 |
| --- | --- | --- |
| AstronCode 品牌窗口 | 可用 | Electron 独立窗口标题已改，TUI 首页 logo 已改 |
| MASS Spark-X2-Flash | 可用 | `mass-coding/xsparkx2flash` |
| MASS GLM-5 | 可用/待更多实测 | `mass-coding/xopglm5` |
| MASS GLM-5.1 | 可用/待更多实测 | `mass-coding/xopglm51` |
| `astron-code-latest` | 预留 | 用于控制台选中模型映射 |
| 深度思考隐藏 | 已处理 | 不再把 `reasoning_content` 转为普通 `content`；配置层也禁用 thinking |
| 窗口模式防卡顿 | 已处理 | `ASTRONCODE_SKIP_PLUGIN_INSTALL=1` |
| TUI prompt/session | 可用 | 沿用上游成熟能力 |
| CLI run | 可用 | 支持 smoke/integration 测试 |
| HTTP API | 可用 | Effect HttpApi，路由覆盖 harness 已存在 |
| ACP | 可用/持续演进 | 事件和权限 harness 覆盖关键行为 |
| MCP | 可用 | 支持 status/add/auth/connect/disconnect |
| Plugin tools | 可用 | 支持文件和 package plugin 工具 |
| TUI plugins | 可用 | slot/keymap/attention 等能力 |
| LSP tool | 实验性 | 受 runtime flag 控制 |
| Plan mode | 实验性 | CLI experimental flag 下启用 |
| Workspace/sync/control-plane | 实验性 | 代码存在，1.0 不建议作为主卖点 |
| 完整上游 desktop app | 保留 | 当前 AstronCode 窗口是轻壳，不等同 `packages/desktop` 完整 app |

## 9. 1.0 验收建议

最小人工验收：

1. 运行 `bun run dev:astron-window:spark`。
2. 确认弹出独立 AstronCode 窗口。
3. 确认首页显示 AstronCode，而不是 opencode。
4. 输入 `你是什么模型？请用一句话回答。`。
5. 确认回答来自 Spark-X2-Flash，且不显示 reasoning/deep thinking 原文。
6. 运行 `bun run dev:astron-window:glm`。
7. 确认 UI 下方模型显示切到 GLM。
8. 发起简单代码仓库问题，确认能正常返回。
9. 测试 `ctrl+p` 模型/命令面板是否能正常打开。
10. 测试涉及文件读取的问题，确认 read/grep/glob 工具能工作。

建议自动检查：

```sh
bun run --cwd packages/opencode typecheck
bun run --cwd packages/tui typecheck
node --check scripts/astroncode-window/main.cjs
node --check scripts/astroncode-window/preload.cjs
```

可选 harness 验证：

```sh
bun run --cwd packages/opencode test:httpapi
bun run --cwd packages/opencode bench:test
bun test --cwd packages/tui --timeout 30000 --only-failures
```

注意：根目录 `bun test` 被仓库脚本显式禁止，测试需要从 package 目录运行。

## 10. 后续 1.1 建议

优先级建议：

1. 把 package name、CLI scriptName、帮助文本中的 opencode 可见字样逐步替换或包装为 AstronCode。
2. 为 MASS provider 增加显式 reasoning filter 测试，防止模型把 `reasoning_content` 再次进入 UI。
3. 把独立窗口从“PTY 包 TUI”升级为真正的 desktop UI 或 web UI，减少终端依赖。
4. 增加模型切换 UI，避免用户必须通过不同 npm script 切换 Spark/GLM。
5. 增加 AstronCode 专用配置文档，说明 API key、base URL、模型 ID、MASS 控制台配置关系。
6. 对 `packages/opencode`、`packages/tui` 的 harness 跑一轮实测，形成 1.0 release checklist。
7. 清理根 README 中上游 opencode 品牌内容，保留英文/中文两份 AstronCode 文档。
