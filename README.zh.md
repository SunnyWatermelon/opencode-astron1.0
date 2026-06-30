# AstronCode

## 1. 填写 MASS API key

创建本地环境配置：

```sh
cp .env.astroncode.example .env.astroncode
```

编辑 `.env.astroncode`：

```sh
ASTRONCODE_API_KEY=你的_MASS_API_KEY
ASTRONCODE_BASE_URL=https://maas-coding-api.cn-huabei-1.xf-yun.com/v2
ASTRONCODE_MODEL=xsparkx2flash
ASTRONCODE_PROVIDER_API=openai-compatible
```

通常只需要修改 `ASTRONCODE_API_KEY`。

## 2. 安装依赖

```sh
bun install
```

## 3. 运行

独立窗口：

```sh
bun run dev:astron-window:spark
# 也支持GLM，让codex根据预留接口配置即可
```

terminal 模式：

```sh
bun run dev:mass:spark
```

## 4. 开发文档规范

项目功能文档统一放在 `docs/progress-map/`。

- 想了解当前功能，看 `docs/progress-map/1.0/feature-map.md`。
- 后续新增功能或优化，统一追加到 `docs/progress-map/optimization-log.md`。
- 写优化记录时，参考 `docs/progress-map/templates/optimization-record.md`。

每条优化记录需要说明：

- 改了什么
- 为什么改
- 改完后的效果是什么
- 怎么验证
