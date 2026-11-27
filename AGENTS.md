# Personal Skills Repository

个人自定义 Agent Skills 仓库，仅存放我自己维护的 skills，兼容 `npx skills` 标准发现协议。

## 结构约定

- 所有 skill 统一放在平铺目录 `skills/<skill-name>/` 下，确保 `npx skills add <repo>` 自动发现。
- 每个 skill 必须包含 `SKILL.md`（带 `name` 和 `description` YAML frontmatter，`name` 与目录名一致），按需通过 `references/`、`scripts/`、`assets/` 做渐进式展开。

## 编写与校验

- 新增或大幅重构 skill 时，优先使用 `skill-creator` 流程打磨指令与触发描述。
- 提交或发布前运行 `./scripts/validate-skills.sh` 校验 frontmatter、目录命名与相对链接，并用 `npx skills add . --list` 确认 CLI 可正常识别。
