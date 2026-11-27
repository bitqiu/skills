# Personal Skills

我个人的 Agent Skills 仓库，采用标准 `skills/<skill-name>/` 平铺结构，原生支持通过 [`npx skills`](https://skills.sh/) 安装到 Antigravity、Claude Code、Codex、Cursor 等 Agent。

## Skills 目录

| Skill | 简介 | 入口 |
| --- | --- | --- |
| `ai-design` | 网页与应用 UI 设计工作流：双钻 3 阶段 + 8 项方法（真随机种子、具象 Brief、UI 工艺、多模态媒体、真实截图独立盲评、减法、去 AI 痕迹与文案重写） | [skills/ai-design/SKILL.md](skills/ai-design/SKILL.md) |

## 安装方式

### 方式一：`npx skills`（推荐）

从 GitHub 仓库直接安装（推送到 `bitqiu/skills` 后生效）：

```sh
# 查看仓库中可用的 skills
npx skills add bitqiu/skills --list

# 安装单个 skill 到当前项目
npx skills add bitqiu/skills --skill ai-design

# 全局安装单个 skill（所有项目可用）
npx skills add bitqiu/skills --skill ai-design -g

# 全局安装本仓库全部 skills
npx skills add bitqiu/skills --skill "*" -g

# 安装到指定 Agent（如 claude-code、cursor、codex，或 '*' 表示全部）
npx skills add bitqiu/skills --skill ai-design -g -a claude-code cursor
```

本地开发调试（未推送前直接从本机仓库安装）：

```sh
npx skills add . --list
npx skills add . --skill ai-design -g
```

更新与卸载：

```sh
npx skills update ai-design -g
npx skills remove ai-design -g
```

### 方式二：本地脚本（无 Node.js 环境备用）

```sh
# 默认复制到 ~/.agents/skills，可通过 SKILLS_HOME 自定义目录
./scripts/install.sh ai-design

# 覆盖已安装目录
FORCE=1 ./scripts/install.sh ai-design

# 指定其他本地 skills 目录
SKILLS_HOME="$HOME/.gemini/config/skills" ./scripts/install.sh ai-design
```

## 目录结构

```text
.
├── AGENTS.md
├── README.md
├── scripts/
│   ├── install.sh           # 无 Node.js 环境备用的本地复制安装脚本
│   ├── list-skills.sh       # 列出当前仓库中的所有 skill
│   └── validate-skills.sh   # 静态校验 frontmatter、命名与相对链接
└── skills/
    └── ai-design/
        ├── SKILL.md
        └── references/
            ├── review-and-media.md
            └── ui-craft-checklist.md
```

## 本地维护命令

```sh
# 列出当前仓库所有 skill
./scripts/list-skills.sh

# 校验 frontmatter、命名与相对链接
./scripts/validate-skills.sh

# 验证 npx skills 能否正确发现仓库内所有 skill
npx skills add . --list
```

## 参考致谢

- `ai-design` 基于 Anshu Chimala 在 Lenny's Newsletter 的 [How to turn your AI into a world-class designer](https://www.lennysnewsletter.com/p/how-to-turn-your-ai-into-a-world) 完整 8 项技巧提炼，并参考了 [houxin0010/distinctive-ai-design](https://github.com/houxin0010/distinctive-ai-design) 的工程化约束，结合网页/应用 UI 工艺与跨 Agent 协作做了重构。
