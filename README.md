# .prompt

可移植的 Agent Skills 集合。每个 Skill 都是自包含目录，存放在 `skills/<skill-name>/`；仓库本身不绑定 Cursor、Codex 或任何特定 IDE 的隐藏目录。

## 使用方式

### Clone 后按需安装

```bash
git clone https://github.com/hi-iamai/.prompt.git
cd .prompt
```

将所有 Skill 链接到 Cursor 的个人 Skills 目录：

```powershell
.\scripts\install-skills.ps1
```

```bash
bash scripts/install-skills.sh
```

默认目标为 `~/.cursor/skills`。可传入 Skill 名称及目标目录，将它们安装到其他兼容 Agent 的 Skills 目录：

```powershell
.\scripts\install-skills.ps1 -Skill architecture-task-breakdown -TargetDir ~/.codex/skills
```

```bash
bash scripts/install-skills.sh architecture-task-breakdown ~/.codex/skills
```

安装脚本只创建符号链接；若目标已经存在，会在修改任何内容前停止，不会覆盖已有 Skill。Windows 创建符号链接可能需要开启开发者模式或以管理员身份运行终端。
可先使用 PowerShell 的 `-WhatIf` 或 Bash 的 `--dry-run` 检查将要创建的链接。

### 通过链接交给 Agent

把仓库链接或具体 Skill 目录链接交给 Agent；Agent 可克隆仓库后读取对应 `SKILL.md`，或按上面的安装方式挂载到自己的 Skills 目录：

- 仓库：<https://github.com/hi-iamai/.prompt>
- 架构任务拆分：[目录](https://github.com/hi-iamai/.prompt/tree/main/skills/architecture-task-breakdown) / [SKILL.md](https://raw.githubusercontent.com/hi-iamai/.prompt/main/skills/architecture-task-breakdown/SKILL.md)
- Autoresearch：[目录](https://github.com/hi-iamai/.prompt/tree/main/skills/autoresearch-everything) / [SKILL.md](https://raw.githubusercontent.com/hi-iamai/.prompt/main/skills/autoresearch-everything/SKILL.md)

`SKILL.md` 可以被直接读取；带有 `scripts/` 或 `references/` 的 Skill 应克隆整个仓库或整个 Skill 目录，以保留相对路径资源。

## Skills

| Skill | 用途 |
| --- | --- |
| [`architecture-task-breakdown`](skills/architecture-task-breakdown/) | 基于架构、设计或需求文档生成可独立实施、可验证且支持并行协作的任务拆分文档。 |
| [`autoresearch-everything`](skills/autoresearch-everything/) | 根据研究目标构建可度量的 autoresearch 工作区、`program.md`、支持性技能和子 Agent 分工。 |

## 目录约定

```text
skills/
└── <skill-name>/
    ├── SKILL.md          # 必需：YAML frontmatter 与主指令
    ├── references/       # 可选：按需读取的参考资料
    ├── scripts/          # 可选：与 Skill 一起分发的工具
    └── agents/           # 可选：特定 Agent 的元数据
```

Skill 内部资源必须使用相对 Skill 根目录的路径。新增 Skill 时，`name` 使用小写字母、数字和连字符，`description` 必须同时说明能力与触发场景。

## 贡献

1. 在 `skills/<skill-name>/` 创建自包含目录。
2. 添加带有 `name` 和 `description` frontmatter 的 `SKILL.md`。
3. 将长篇背景放入同级 `references/`，并从 `SKILL.md` 直接引用。
4. 验证 README 中的路径、脚本和链接仍与仓库结构一致。
