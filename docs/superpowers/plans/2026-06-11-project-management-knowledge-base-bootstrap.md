# Project Management Knowledge Base Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bootstrap the Obsidian vault into a project-management-oriented knowledge base with the approved directory structure, system pages, templates, and a reusable sample project scaffold.

**Architecture:** The vault stays Markdown-first and filesystem-native. Core project records live under `10_Projects/`, cross-project navigation and standards live under `90_System/`, reusable note blueprints live under `80_Templates/`, and a draft sample project demonstrates the expected structure without becoming a live project. Verification is handled by a local shell script that asserts required directories and key files exist.

**Tech Stack:** Markdown, Obsidian wikilinks and frontmatter, optional Dataview code blocks, POSIX shell verification.

---

## File Structure

**Create directories**

- `00_Inbox/`
- `10_Projects/项目样板/00_Project Home/`
- `10_Projects/项目样板/01_Context/`
- `10_Projects/项目样板/02_Meetings/`
- `10_Projects/项目样板/03_Decisions/`
- `10_Projects/项目样板/04_Docs/`
- `10_Projects/项目样板/05_Reviews/`
- `10_Projects/项目样板/06_References/`
- `10_Projects/项目样板/_attachments/`
- `20_Areas/`
- `30_Knowledge/`
- `40_Literature/`
- `50_Permanent/`
- `80_Templates/`
- `90_System/`
- `99_Archive/`
- `_attachments/`
- `_scripts/`

**Create files**

- `_scripts/verify_vault_structure.sh`
- `90_System/00_Home.md`
- `90_System/01_Projects Dashboard.md`
- `90_System/02_Meetings Index.md`
- `90_System/03_Decisions Index.md`
- `90_System/04_Reviews Index.md`
- `90_System/05_Knowledge Index.md`
- `90_System/06_Areas Index.md`
- `90_System/07_Tags Guide.md`
- `90_System/08_Metadata Guide.md`
- `90_System/09_Workflow Guide.md`
- `80_Templates/项目总览模板.md`
- `80_Templates/会议纪要模板.md`
- `80_Templates/决策记录模板.md`
- `80_Templates/复盘模板.md`
- `80_Templates/知识笔记模板.md`
- `10_Projects/项目样板/00_Project Home/项目总览.md`
- `10_Projects/项目样板/00_Project Home/项目索引.md`
- `10_Projects/项目样板/01_Context/项目背景.md`
- `10_Projects/项目样板/01_Context/目标与范围.md`
- `10_Projects/项目样板/01_Context/干系人与协作方式.md`
- `10_Projects/项目样板/01_Context/术语与缩写.md`
- `10_Projects/项目样板/02_Meetings/2026-06-11 启动会.md`
- `10_Projects/项目样板/03_Decisions/ADR-001 使用项目内归档结构.md`
- `10_Projects/项目样板/04_Docs/需求理解.md`
- `10_Projects/项目样板/04_Docs/方案比较.md`
- `10_Projects/项目样板/04_Docs/风险与依赖.md`
- `10_Projects/项目样板/04_Docs/上线说明.md`
- `10_Projects/项目样板/05_Reviews/2026-06 阶段复盘.md`
- `10_Projects/项目样板/06_References/外部资料摘录.md`
- `10_Projects/项目样板/06_References/内部系统链接.md`

**Modify files**

- `欢迎.md`

## Task 1: Add Acceptance Verification and Bootstrap the Top-Level Skeleton

**Files:**
- Create: `_scripts/verify_vault_structure.sh`
- Modify: `欢迎.md`
- Create directories: `00_Inbox/`, `10_Projects/`, `20_Areas/`, `30_Knowledge/`, `40_Literature/`, `50_Permanent/`, `80_Templates/`, `90_System/`, `99_Archive/`, `_attachments/`, `_scripts/`
- Test: `_scripts/verify_vault_structure.sh`

- [ ] **Step 1: Write the failing acceptance verifier**

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SECTION=${1:-all}
FAILED=0

check_path() {
  local kind=$1
  local relative_path=$2
  local absolute_path="$ROOT_DIR/$relative_path"

  if [[ "$kind" == "dir" && ! -d "$absolute_path" ]]; then
    printf 'MISSING DIR  %s\n' "$relative_path"
    FAILED=1
  fi

  if [[ "$kind" == "file" && ! -f "$absolute_path" ]]; then
    printf 'MISSING FILE %s\n' "$relative_path"
    FAILED=1
  fi
}

run_top_level() {
  check_path dir "00_Inbox"
  check_path dir "10_Projects"
  check_path dir "20_Areas"
  check_path dir "30_Knowledge"
  check_path dir "40_Literature"
  check_path dir "50_Permanent"
  check_path dir "80_Templates"
  check_path dir "90_System"
  check_path dir "99_Archive"
  check_path dir "_attachments"
  check_path dir "_scripts"
  check_path file "欢迎.md"
}

run_system() {
  check_path file "90_System/00_Home.md"
  check_path file "90_System/01_Projects Dashboard.md"
  check_path file "90_System/02_Meetings Index.md"
  check_path file "90_System/03_Decisions Index.md"
  check_path file "90_System/04_Reviews Index.md"
  check_path file "90_System/05_Knowledge Index.md"
  check_path file "90_System/06_Areas Index.md"
  check_path file "90_System/07_Tags Guide.md"
  check_path file "90_System/08_Metadata Guide.md"
  check_path file "90_System/09_Workflow Guide.md"
}

run_templates() {
  check_path file "80_Templates/项目总览模板.md"
  check_path file "80_Templates/会议纪要模板.md"
  check_path file "80_Templates/决策记录模板.md"
  check_path file "80_Templates/复盘模板.md"
  check_path file "80_Templates/知识笔记模板.md"
}

run_sample_project() {
  check_path dir "10_Projects/项目样板"
  check_path dir "10_Projects/项目样板/00_Project Home"
  check_path dir "10_Projects/项目样板/01_Context"
  check_path dir "10_Projects/项目样板/02_Meetings"
  check_path dir "10_Projects/项目样板/03_Decisions"
  check_path dir "10_Projects/项目样板/04_Docs"
  check_path dir "10_Projects/项目样板/05_Reviews"
  check_path dir "10_Projects/项目样板/06_References"
  check_path dir "10_Projects/项目样板/_attachments"
  check_path file "10_Projects/项目样板/00_Project Home/项目总览.md"
  check_path file "10_Projects/项目样板/00_Project Home/项目索引.md"
  check_path file "10_Projects/项目样板/01_Context/项目背景.md"
  check_path file "10_Projects/项目样板/01_Context/目标与范围.md"
  check_path file "10_Projects/项目样板/01_Context/干系人与协作方式.md"
  check_path file "10_Projects/项目样板/01_Context/术语与缩写.md"
  check_path file "10_Projects/项目样板/02_Meetings/2026-06-11 启动会.md"
  check_path file "10_Projects/项目样板/03_Decisions/ADR-001 使用项目内归档结构.md"
  check_path file "10_Projects/项目样板/04_Docs/需求理解.md"
  check_path file "10_Projects/项目样板/04_Docs/方案比较.md"
  check_path file "10_Projects/项目样板/04_Docs/风险与依赖.md"
  check_path file "10_Projects/项目样板/04_Docs/上线说明.md"
  check_path file "10_Projects/项目样板/05_Reviews/2026-06 阶段复盘.md"
  check_path file "10_Projects/项目样板/06_References/外部资料摘录.md"
  check_path file "10_Projects/项目样板/06_References/内部系统链接.md"
}

case "$SECTION" in
  top-level) run_top_level ;;
  system) run_system ;;
  templates) run_templates ;;
  sample-project) run_sample_project ;;
  all)
    run_top_level
    run_system
    run_templates
    run_sample_project
    ;;
  *)
    printf 'Unknown section: %s\n' "$SECTION" >&2
    exit 2
    ;;
esac

if [[ "$FAILED" -eq 1 ]]; then
  exit 1
fi

printf 'Verification passed for section: %s\n' "$SECTION"
```

- [ ] **Step 2: Run the top-level verification and confirm it fails**

Run: `bash _scripts/verify_vault_structure.sh top-level`

Expected: FAIL with `MISSING DIR` lines for the top-level folders because the vault has not been bootstrapped yet.

- [ ] **Step 3: Create the top-level folders and replace the default welcome note**

```bash
mkdir -p \
  "00_Inbox" \
  "10_Projects" \
  "20_Areas" \
  "30_Knowledge" \
  "40_Literature" \
  "50_Permanent" \
  "80_Templates" \
  "90_System" \
  "99_Archive" \
  "_attachments" \
  "_scripts"
chmod +x "_scripts/verify_vault_structure.sh"
```

```markdown
# 欢迎

这个 Obsidian vault 已按“工作项目知识沉淀型个人知识库”方案初始化。

## 从这里开始

- 打开 [[90_System/00_Home]] 查看导航与系统说明。
- 打开 [[90_System/01_Projects Dashboard]] 查看活跃项目总览页。
- 复制 `10_Projects/项目样板/` 后重命名，作为新项目的起点。

## 使用顺序

1. 先把零散内容收进 `00_Inbox/`。
2. 再把内容整理到对应项目目录。
3. 当经验具备复用价值时，提炼到 `30_Knowledge/` 或 `50_Permanent/`。

## 规范入口

- [[90_System/07_Tags Guide]]
- [[90_System/08_Metadata Guide]]
- [[90_System/09_Workflow Guide]]
```

- [ ] **Step 4: Re-run the top-level verification**

Run: `bash _scripts/verify_vault_structure.sh top-level`

Expected: PASS with `Verification passed for section: top-level`

- [ ] **Step 5: Note the git limitation for this workspace**

Run: `git rev-parse --show-toplevel`

Expected: FAIL with `fatal: not a git repository`, which means commit steps are intentionally omitted for this bootstrap run.

## Task 2: Create System Navigation and Index Pages

**Files:**
- Create: `90_System/00_Home.md`
- Create: `90_System/01_Projects Dashboard.md`
- Create: `90_System/02_Meetings Index.md`
- Create: `90_System/03_Decisions Index.md`
- Create: `90_System/04_Reviews Index.md`
- Create: `90_System/05_Knowledge Index.md`
- Create: `90_System/06_Areas Index.md`
- Test: `_scripts/verify_vault_structure.sh system`

- [ ] **Step 1: Run the system-page verification and confirm it fails**

Run: `bash _scripts/verify_vault_structure.sh system`

Expected: FAIL with `MISSING FILE` lines for `90_System/*.md`.

- [ ] **Step 2: Create the system home page**

```markdown
---
type: system-note
title: 知识库首页
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 工作项目知识沉淀型知识库的统一导航入口。
---

# 知识库首页

## 快速入口

- [[01_Projects Dashboard]]
- [[02_Meetings Index]]
- [[03_Decisions Index]]
- [[04_Reviews Index]]
- [[05_Knowledge Index]]
- [[06_Areas Index]]
- [[07_Tags Guide]]
- [[08_Metadata Guide]]
- [[09_Workflow Guide]]

## 目录职责

- `00_Inbox/`：临时收集、待整理内容。
- `10_Projects/`：项目原始记录与过程留痕。
- `20_Areas/`：长期责任域。
- `30_Knowledge/`：跨项目可复用知识。
- `40_Literature/`：外部资料摘录。
- `50_Permanent/`：长期稳定结论。
- `80_Templates/`：模板。
- `90_System/`：索引、规范、工作流。
- `99_Archive/`：已归档项目与历史资料。

## 推荐起步动作

1. 从 `10_Projects/项目样板/` 复制一份并重命名为真实项目名。
2. 在项目总览里补齐负责人、范围、背景和外部系统链接。
3. 在首次会议后把纪要放到 `02_Meetings/`，重要结论沉淀为 `03_Decisions/`。
```

- [ ] **Step 3: Create the project and meeting index pages**

```markdown
---
type: system-note
title: 项目总览
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 查看当前知识库中处于 active 状态的项目。
---

# 项目总览

这个页面只关注知识库中的项目档案，不替代 Jira、飞书或其他任务系统。

## 当前约定

- 活跃项目：`status: active`
- 样板项目：`status: draft`
- 已归档项目：移动到 `99_Archive/`

## Dataview 视图

```dataview
TABLE project, owner, area, updated
FROM "10_Projects"
WHERE type = "project-note" AND status = "active"
SORT updated DESC
```

## 起步提示

- 当前已提供一个草稿样板：[[../10_Projects/项目样板/00_Project Home/项目总览|项目样板]]
```

```markdown
---
type: system-note
title: 会议索引
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 按项目和日期汇总会议纪要。
---

# 会议索引

会议纪要原文保留在各项目的 `02_Meetings/` 下，这里只做跨项目检索。

```dataview
TABLE project, date, owner, file.link
FROM "10_Projects"
WHERE type = "meeting-note" AND status != "archived"
SORT date DESC
```
```

- [ ] **Step 4: Create the decision, review, knowledge, and area index pages**

```markdown
---
type: system-note
title: 决策索引
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 跨项目查看 ADR 和关键决策记录。
---

# 决策索引

所有决策原文保留在各项目的 `03_Decisions/` 下，这里负责追溯“为什么这样做”。

```dataview
TABLE project, decision_status, date, file.link
FROM "10_Projects"
WHERE type = "decision-note" AND status != "archived"
SORT date DESC
```
```

```markdown
---
type: system-note
title: 复盘索引
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 汇总阶段复盘和上线复盘。
---

# 复盘索引

复盘原文保留在各项目的 `05_Reviews/` 下，这里用于跨项目回顾共性问题和经验。

```dataview
TABLE project, review_type, date, file.link
FROM "10_Projects"
WHERE type = "review-note" AND status != "archived"
SORT date DESC
```
```

```markdown
---
type: system-note
title: 知识索引
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 汇总跨项目可复用知识与永久笔记。
---

# 知识索引

`30_Knowledge/` 放方法、流程、经验和术语；`50_Permanent/` 放长期稳定的结论。

```dataview
TABLE area, updated, file.folder
FROM "30_Knowledge" OR "50_Permanent"
WHERE type = "knowledge-note" AND status != "archived"
SORT updated DESC
```
```

```markdown
---
type: system-note
title: 责任域索引
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 统一查看团队长期责任域。
---

# 责任域索引

建议把长期稳定但不归属于某一个项目的主题放到 `20_Areas/`，例如：

- 团队管理
- 技术治理
- 质量体系
- 招聘与培养
- 流程优化

当某个责任域开始形成固定文档时，在 `20_Areas/` 下新建对应笔记或子目录。
```

- [ ] **Step 5: Re-run the system-page verification**

Run: `bash _scripts/verify_vault_structure.sh system`

Expected: FAIL because `07_Tags Guide.md`、`08_Metadata Guide.md`、`09_Workflow Guide.md` are still missing; this is acceptable because the current task only covers navigation pages. The full `system` section will pass after Task 3.

## Task 3: Create Standards and Workflow Pages Under 90_System

**Files:**
- Create: `90_System/07_Tags Guide.md`
- Create: `90_System/08_Metadata Guide.md`
- Create: `90_System/09_Workflow Guide.md`
- Test: `_scripts/verify_vault_structure.sh system`

- [ ] **Step 1: Run the system-page verification and confirm only standards pages are missing**

Run: `bash _scripts/verify_vault_structure.sh system`

Expected: FAIL with `MISSING FILE` lines only for `07_Tags Guide.md`、`08_Metadata Guide.md` and `09_Workflow Guide.md`.

- [ ] **Step 2: Create the tag guide**

```markdown
---
type: system-note
title: 标签规范
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 定义允许使用的标签前缀和示例。
---

# 标签规范

## 使用原则

1. 标签只承担横切主题，不替代目录。
2. 一个标签前缀只表达一个维度。
3. 优先少而稳，避免自由发挥导致体系失控。

## 允许使用的前缀

- `status/`
  - `status/draft`
  - `status/active`
  - `status/archived`
- `type/`
  - `type/project`
  - `type/meeting`
  - `type/decision`
  - `type/review`
  - `type/knowledge`
- `theme/`
  - `theme/auth`
  - `theme/data-platform`
  - `theme/process`
- `source/`
  - `source/internal`
  - `source/web`
  - `source/book`

## 不建议的用法

- 不要把每个项目名都做成标签。
- 不要同时用目录和标签表达同一层分类。
- 不要使用语义重复的标签，例如 `status/active` 与 `进行中` 并存。
```

- [ ] **Step 3: Create the metadata guide**

```markdown
---
type: system-note
title: 元数据规范
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 统一定义 frontmatter 字段及各类笔记的最少必填项。
---

# 元数据规范

## 通用 frontmatter

```yaml
---
type: project-note
title:
aliases: []
tags: []
status: active
created: 2026-06-11
updated: 2026-06-11
project:
area:
team:
owner:
source_type: internal
source_url:
related:
  -
confidentiality: internal
summary:
---
```

## 各类笔记最少必填字段

- 项目总览：`type`、`title`、`project`、`status`、`owner`
- 会议纪要：`type: meeting-note`、`project`、`date`、`participants`
- 决策记录：`type: decision-note`、`project`、`decision_status`、`date`
- 复盘：`type: review-note`、`project`、`review_type`、`date`
- 知识笔记：`type: knowledge-note`、`theme`、`related`

## 字段说明

- `project`：笔记所属项目名。
- `area`：长期责任域或管理主题。
- `owner`：主要维护者。
- `related`：应填入最直接相关的内部链接。
- `confidentiality`：推荐使用 `public`、`internal`、`sensitive`。
```

- [ ] **Step 4: Create the workflow guide**

```markdown
---
type: system-note
title: 工作流说明
tags:
  - type/system
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 说明信息如何在 Inbox、项目、知识和归档之间流转。
---

# 工作流说明

## 核心路径

`输入 -> 项目沉淀 -> 跨项目提炼 -> 长期知识 -> 归档`

## 操作规则

1. 与项目明确相关的内容，直接进入对应项目目录。
2. 暂时不确定去向的内容，先放 `00_Inbox/`。
3. 会议纪要进入 `02_Meetings/`，关键结论进入 `03_Decisions/`。
4. 具有复用价值的方法、术语和经验，提炼到 `30_Knowledge/` 或 `50_Permanent/`。
5. 项目结束后，把项目目录移动到 `99_Archive/`，但先抽离长期有价值的知识。

## 建议节奏

- 每天：收集和归类新增材料。
- 每周：整理活跃项目的会议、决策和文档。
- 每两周或每月：提炼一次跨项目经验。
- 项目结束：完成复盘并归档。
```

- [ ] **Step 5: Re-run the system-page verification**

Run: `bash _scripts/verify_vault_structure.sh system`

Expected: PASS with `Verification passed for section: system`

## Task 4: Add Reusable Note Templates

**Files:**
- Create: `80_Templates/项目总览模板.md`
- Create: `80_Templates/会议纪要模板.md`
- Create: `80_Templates/决策记录模板.md`
- Create: `80_Templates/复盘模板.md`
- Create: `80_Templates/知识笔记模板.md`
- Test: `_scripts/verify_vault_structure.sh templates`

- [ ] **Step 1: Run the template verification and confirm it fails**

Run: `bash _scripts/verify_vault_structure.sh templates`

Expected: FAIL with `MISSING FILE` lines for `80_Templates/*.md`.

- [ ] **Step 2: Create the project and meeting templates**

```markdown
---
type: project-note
title: <项目标题>
aliases: []
tags:
  - type/project
  - status/draft
status: draft
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
project: <项目标题>
area: <责任域>
team: <团队名>
owner: <负责人>
source_type: internal
source_url:
related:
  -
confidentiality: internal
summary: <一句话摘要>
---

# 项目总览

## 项目简介
## 背景与目标
## 范围边界
## 外部系统链接
## 关键资料
## 近期重要会议
## 关键决策
## 阶段复盘
## 相关知识沉淀
```

```markdown
---
type: meeting-note
title: <会议主题>
aliases: []
tags:
  - type/meeting
  - status/active
status: active
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
project: <项目标题>
area: <责任域>
team: <团队名>
owner: <记录人>
date: <YYYY-MM-DD>
participants:
  - <参与者 1>
  - <参与者 2>
source_type: internal
source_url:
related:
  - "[[项目总览]]"
confidentiality: internal
summary: <一句话摘要>
---

# <会议主题>

## 会议目标
## 背景信息
## 讨论要点
## 结论
## 后续跟进
## 相关链接
```

- [ ] **Step 3: Create the decision and review templates**

```markdown
---
type: decision-note
title: <决策主题>
aliases: []
tags:
  - type/decision
  - status/active
status: active
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
project: <项目标题>
area: <责任域>
team: <团队名>
owner: <记录人>
date: <YYYY-MM-DD>
decision_status: accepted
source_type: internal
source_url:
related:
  - "[[项目总览]]"
confidentiality: internal
summary: <一句话摘要>
---

# <决策主题>

## 背景
## 决策内容
## 备选方案
## 影响与权衡
## 后续观察点
## 相关链接
```

```markdown
---
type: review-note
title: <复盘主题>
aliases: []
tags:
  - type/review
  - status/active
status: active
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
project: <项目标题>
area: <责任域>
team: <团队名>
owner: <记录人>
date: <YYYY-MM-DD>
review_type: phase-review
source_type: internal
source_url:
related:
  - "[[项目总览]]"
confidentiality: internal
summary: <一句话摘要>
---

# <复盘主题>

## 本阶段发生了什么
## 做得好的地方
## 暴露的问题
## 下次应调整的做法
## 可复用经验
```

- [ ] **Step 4: Create the knowledge-note template**

```markdown
---
type: knowledge-note
title: <知识主题>
aliases: []
tags:
  - type/knowledge
  - status/active
status: active
created: <YYYY-MM-DD>
updated: <YYYY-MM-DD>
project:
area: <责任域>
team:
owner: <维护人>
theme: <主题标签>
source_type: internal
source_url:
related:
  -
confidentiality: internal
summary: <一句话摘要>
---

# <知识主题>

## 核心结论
## 适用场景
## 推荐做法
## 常见风险
## 来源项目
## 相关笔记
```

- [ ] **Step 5: Re-run the template verification**

Run: `bash _scripts/verify_vault_structure.sh templates`

Expected: PASS with `Verification passed for section: templates`

## Task 5: Create the Draft Sample Project Scaffold

**Files:**
- Create: `10_Projects/项目样板/00_Project Home/项目总览.md`
- Create: `10_Projects/项目样板/00_Project Home/项目索引.md`
- Create: `10_Projects/项目样板/01_Context/项目背景.md`
- Create: `10_Projects/项目样板/01_Context/目标与范围.md`
- Create: `10_Projects/项目样板/01_Context/干系人与协作方式.md`
- Create: `10_Projects/项目样板/01_Context/术语与缩写.md`
- Create: `10_Projects/项目样板/02_Meetings/2026-06-11 启动会.md`
- Create: `10_Projects/项目样板/03_Decisions/ADR-001 使用项目内归档结构.md`
- Create: `10_Projects/项目样板/04_Docs/需求理解.md`
- Create: `10_Projects/项目样板/04_Docs/方案比较.md`
- Create: `10_Projects/项目样板/04_Docs/风险与依赖.md`
- Create: `10_Projects/项目样板/04_Docs/上线说明.md`
- Create: `10_Projects/项目样板/05_Reviews/2026-06 阶段复盘.md`
- Create: `10_Projects/项目样板/06_References/外部资料摘录.md`
- Create: `10_Projects/项目样板/06_References/内部系统链接.md`
- Test: `_scripts/verify_vault_structure.sh sample-project`

- [ ] **Step 1: Run the sample-project verification and confirm it fails**

Run: `bash _scripts/verify_vault_structure.sh sample-project`

Expected: FAIL with missing directories and files under `10_Projects/项目样板/`.

- [ ] **Step 2: Create the sample project home and context notes**

```markdown
---
type: project-note
title: 项目样板
aliases: []
tags:
  - type/project
  - status/draft
status: draft
created: 2026-06-11
updated: 2026-06-11
project: 项目样板
area: 团队协作
team: 示例团队
owner: 你
source_type: internal
source_url:
related:
  - "[[项目索引]]"
confidentiality: internal
summary: 复制此目录并重命名后，可作为真实项目的起点。
---

# 项目总览

## 使用方式

1. 复制整个 `项目样板` 目录。
2. 把目录名改成真实项目名。
3. 更新本页 frontmatter、背景、范围和外部链接。

## 背景与目标

这个项目样板用于演示工作项目知识沉淀的标准结构，不参与正式项目管理。

## 范围边界

- 记录项目背景、会议、决策、文档和复盘。
- 不记录正式任务状态和排期流转。

## 外部系统链接

- Jira:
- 飞书文档:
- 代码仓库:

## 关键资料

- [[../01_Context/项目背景]]
- [[../01_Context/目标与范围]]
- [[../04_Docs/需求理解]]

## 近期重要会议

- [[../02_Meetings/2026-06-11 启动会]]

## 关键决策

- [[../03_Decisions/ADR-001 使用项目内归档结构]]

## 阶段复盘

- [[../05_Reviews/2026-06 阶段复盘]]

## 相关知识沉淀

- 暂无，等真实项目运行后提炼到 `30_Knowledge/`
```

```markdown
# 项目索引

## Context

- [[../01_Context/项目背景]]
- [[../01_Context/目标与范围]]
- [[../01_Context/干系人与协作方式]]
- [[../01_Context/术语与缩写]]

## Meetings

- [[../02_Meetings/2026-06-11 启动会]]

## Decisions

- [[../03_Decisions/ADR-001 使用项目内归档结构]]

## Docs

- [[../04_Docs/需求理解]]
- [[../04_Docs/方案比较]]
- [[../04_Docs/风险与依赖]]
- [[../04_Docs/上线说明]]

## Reviews

- [[../05_Reviews/2026-06 阶段复盘]]

## References

- [[../06_References/外部资料摘录]]
- [[../06_References/内部系统链接]]
```

```markdown
# 项目背景

## 项目来源
## 当前痛点
## 为什么现在做
## 与其他项目的关系
```

```markdown
# 目标与范围

## 目标
## 范围内
## 范围外
## 成功标准
```

```markdown
# 干系人与协作方式

## 干系人
- 业务方：
- 技术方：
- 审批方：

## 协作方式
- 例会节奏：
- 决策路径：
- 输出物要求：
```

```markdown
# 术语与缩写

| 术语 | 含义 | 备注 |
| --- | --- | --- |
| ADR | Architecture Decision Record | 用于记录关键决策 |
```

- [ ] **Step 3: Create the sample meeting and decision notes**

```markdown
---
type: meeting-note
title: 启动会
aliases: []
tags:
  - type/meeting
  - status/active
status: active
created: 2026-06-11
updated: 2026-06-11
project: 项目样板
area: 团队协作
team: 示例团队
owner: 你
date: 2026-06-11
participants:
  - 你
  - 示例同事
source_type: internal
source_url:
related:
  - "[[../00_Project Home/项目总览]]"
confidentiality: internal
summary: 用一场启动会演示会议纪要应如何落在项目目录内。
---

# 启动会

## 会议目标

确认项目样板的使用方式和目录边界。

## 讨论要点

- 项目过程记录保留在项目内。
- 跨项目经验后续提炼到 `30_Knowledge/`。
- 正式任务仍保留在外部系统。

## 结论

- 采用 `项目内归档 + 系统层索引`。
- 关键决定要补到 `03_Decisions/`。

## 后续跟进

- 复制该目录作为真实项目起点。
```

```markdown
---
type: decision-note
title: 使用项目内归档结构
aliases: []
tags:
  - type/decision
  - status/active
status: active
created: 2026-06-11
updated: 2026-06-11
project: 项目样板
area: 团队协作
team: 示例团队
owner: 你
date: 2026-06-11
decision_status: accepted
source_type: internal
source_url:
related:
  - "[[../00_Project Home/项目总览]]"
  - "[[../02_Meetings/2026-06-11 启动会]]"
confidentiality: internal
summary: 将会议、决策、文档和复盘保留在项目目录内，再用系统层做跨项目索引。
---

# ADR-001 使用项目内归档结构

## 背景

团队需要在多个内部项目之间保留完整上下文，同时又希望跨项目复用知识。

## 决策内容

项目原始记录保留在项目目录，系统页只负责导航和索引。

## 备选方案

- 方案一：全部按内容类型全局集中存放。
- 方案二：项目内归档，系统层索引。

## 影响与权衡

- 优点：单个项目回看时上下文完整。
- 代价：需要维护系统层索引页。
```

- [ ] **Step 4: Create the sample docs, review, and references**

```markdown
# 需求理解

## 业务目标
## 用户诉求
## 约束条件
## 待确认问题
```

```markdown
# 方案比较

| 方案 | 优点 | 风险 | 结论 |
| --- | --- | --- | --- |
| 方案 A | 结构清晰 | 需要维护目录纪律 | 推荐 |
| 方案 B | 初期上手快 | 后期混乱 | 不推荐 |
```

```markdown
# 风险与依赖

## 主要风险
- 资料只留在聊天工具里，没有沉淀回知识库。
- 决策没有单独记录，后续难以追溯。

## 外部依赖
- 项目管理系统
- 团队协作工具
```

```markdown
# 上线说明

## 启用前检查
- 项目目录已复制并重命名
- 项目总览已补齐负责人和链接
- 标签和元数据规范已阅读

## 启用后动作
- 首次会议后建立会议纪要
- 首次关键结论后建立 ADR
```

```markdown
---
type: review-note
title: 2026-06 阶段复盘
aliases: []
tags:
  - type/review
  - status/active
status: active
created: 2026-06-11
updated: 2026-06-11
project: 项目样板
area: 团队协作
team: 示例团队
owner: 你
date: 2026-06-11
review_type: phase-review
source_type: internal
source_url:
related:
  - "[[../00_Project Home/项目总览]]"
confidentiality: internal
summary: 复盘项目样板是否足够支撑真实项目落地。
---

# 2026-06 阶段复盘

## 本阶段发生了什么

完成知识库的目录、系统页、模板和项目样板初始化。

## 做得好的地方

- 项目上下文结构清晰。
- 系统层与项目层边界明确。

## 暴露的问题

- 真实项目仍需要复制并重命名样板目录。

## 下次应调整的做法

- 后续可加入自动化脚本生成新项目目录。

## 可复用经验

- 先定边界，再建模板，再引入自动化。
```

```markdown
# 外部资料摘录

## 资料列表
- 在这里汇总文章、规范、书籍或外部网页。

## 摘录规则
- 保留最小必要原文。
- 优先记录自己的理解和结论。
```

```markdown
# 内部系统链接

## 链接清单
- Jira:
- 飞书文档:
- 代码仓库:
- 发布记录:
```

- [ ] **Step 5: Re-run the sample-project and full verification**

Run: `bash _scripts/verify_vault_structure.sh sample-project && bash _scripts/verify_vault_structure.sh all`

Expected: PASS twice with `Verification passed for section: sample-project` and `Verification passed for section: all`

## Self-Review

### Spec Coverage

- 顶层目录结构：Task 1 covers all required directories.
- 系统首页、索引页、规范页：Task 2 and Task 3 cover `90_System/`.
- 模板：Task 4 covers all first-phase note templates.
- 示例项目骨架：Task 5 covers the sample project directories and example notes.
- 当前仓库不是 Git 仓库：Task 1 explicitly records this limitation instead of pretending commit steps are available.

### Placeholder Scan

- Plan body contains no `TODO`/`TBD` placeholders.
- Template files intentionally contain angle-bracket placeholders because they are reusable user-facing templates rather than unfinished implementation.

### Type Consistency

- `project-note`, `meeting-note`, `decision-note`, `review-note`, and `knowledge-note` are used consistently across templates and system documentation.
- `decision_status`, `review_type`, `status`, `project`, and `related` field names remain consistent in all planned files.

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-06-11-project-management-knowledge-base-bootstrap.md`.

Two execution options:

1. Subagent-Driven (recommended) - I dispatch a fresh subagent per task, review between tasks, fast iteration
2. Inline Execution - Execute tasks in this session using executing-plans, batch execution with checkpoints

The user explicitly asked to start actual setup immediately, so execute this plan inline in the current session unless they redirect to the subagent-driven path.
