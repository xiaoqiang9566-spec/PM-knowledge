# 工作项目知识沉淀型个人知识库设计

## 背景

当前知识库用于单一公司或团队下的多个内部工作项目。Obsidian 不承担正式任务管理职责，只负责知识沉淀、项目留痕、决策追溯、方法复用与长期归档。

这意味着知识库需要服务两类场景：

1. 在单个项目内部，快速回看背景、会议、决策、文档和复盘。
2. 在多个项目之间，抽取共性经验、建立可复用知识，并形成跨项目索引。

## 设计目标

这套知识库应满足以下目标：

1. 项目上下文完整，重要过程和结论可追溯。
2. 项目资料与长期知识分层清晰，避免混放。
3. 会议纪要和决策原始记录保留在项目内部，同时支持跨项目集中检索。
4. 项目结束后可以归档，但知识资产不随项目一起沉没。
5. 后续可平滑接入 Dataview、Templater、QuickAdd、AI 脚本和 Git，而不要求首日全部启用。

## 范围边界

### 本库负责

- 项目背景、目标、范围与术语说明
- 会议纪要与决策记录
- 需求理解、方案文档、风险说明、资料汇总
- 阶段复盘与上线复盘
- 跨项目方法论、经验、术语和永久笔记
- 项目归档与系统索引

### 本库不负责

- 正式任务流转
- 看板与排期管理
- 多人实时协作状态同步
- 审批流或权限流

这些内容继续留在 Jira、飞书、Trello 或其他正式项目管理系统中。Obsidian 只记录“为什么、怎么做、做完学到了什么”。

## 信息架构

整体采用“项目内归档 + 系统层索引”的结构。

### 顶层目录

```text
Knowledge-Base/
├─ 00_Inbox/
├─ 10_Projects/
├─ 20_Areas/
├─ 30_Knowledge/
├─ 40_Literature/
├─ 50_Permanent/
├─ 80_Templates/
├─ 90_System/
├─ 99_Archive/
├─ _attachments/
└─ _scripts/
```

### 目录职责

- `00_Inbox/`：临时输入、待整理内容。
- `10_Projects/`：项目原始上下文与过程留痕。
- `20_Areas/`：长期责任域，例如团队管理、技术治理、质量、招聘。
- `30_Knowledge/`：跨项目可复用的方法论、经验、术语、流程与模式。
- `40_Literature/`：外部材料摘录，例如文章、书籍、规范、内部链接汇总。
- `50_Permanent/`：稳定、长期有效、值得反复引用的结论性笔记。
- `80_Templates/`：模板文件。
- `90_System/`：系统首页、索引页、规范页、工作流说明。
- `99_Archive/`：已归档项目与历史资料。
- `_attachments/`：全局附件。
- `_scripts/`：自动化脚本。

## 项目目录标准结构

每个项目都使用一致的内部骨架：

```text
10_Projects/项目A/
├─ 00_Project Home/
│  ├─ 项目总览.md
│  └─ 项目索引.md
├─ 01_Context/
│  ├─ 项目背景.md
│  ├─ 目标与范围.md
│  ├─ 干系人与协作方式.md
│  └─ 术语与缩写.md
├─ 02_Meetings/
├─ 03_Decisions/
├─ 04_Docs/
├─ 05_Reviews/
├─ 06_References/
└─ _attachments/
```

### 项目内各层职责

- `00_Project Home/`：项目入口和导航。
- `01_Context/`：项目背景、目标、范围、角色、术语。
- `02_Meetings/`：会议纪要。
- `03_Decisions/`：决策记录，推荐使用 ADR 风格。
- `04_Docs/`：需求理解、方案比较、风险说明、上线文档等。
- `05_Reviews/`：阶段复盘、上线复盘、里程碑总结。
- `06_References/`：外部材料、内部系统链接、规范摘录。
- `_attachments/`：项目专属附件。

### 项目内核心页面

#### 项目总览

项目总览是项目的单一入口页，应包含：

- 项目简介
- 背景与目标
- 范围边界
- 外部系统链接
- 关键资料
- 近期重要会议
- 关键决策
- 阶段复盘
- 相关知识沉淀

#### 项目索引

项目索引用于汇总项目内会议、决策、文档和复盘，可以先使用普通链接，后续再用 Dataview 自动化展示。

## 系统层页面设计

`90_System/` 只承担导航、索引、规则三类职责，不存放项目正文。

建议包含以下页面：

```text
90_System/
├─ 00_Home.md
├─ 01_Projects Dashboard.md
├─ 02_Meetings Index.md
├─ 03_Decisions Index.md
├─ 04_Reviews Index.md
├─ 05_Knowledge Index.md
├─ 06_Areas Index.md
├─ 07_Tags Guide.md
├─ 08_Metadata Guide.md
└─ 09_Workflow Guide.md
```

### 核心页面职责

- `00_Home.md`：知识库首页和总导航。
- `01_Projects Dashboard.md`：活跃项目总览。
- `02_Meetings Index.md`：跨项目会议索引。
- `03_Decisions Index.md`：跨项目决策索引。
- `04_Reviews Index.md`：跨项目复盘索引。
- `05_Knowledge Index.md`：跨项目知识索引。
- `06_Areas Index.md`：责任域索引。
- `07_Tags Guide.md`：标签使用规范。
- `08_Metadata Guide.md`：元数据规范。
- `09_Workflow Guide.md`：录入、整理、提炼、归档流程。

如果后续启用 Dataview，所有跨项目查询优先收敛到 `90_System/` 中维护，而不是散落在项目目录里。

## 命名规范

### 文件夹

- 项目目录直接使用正式项目名，例如 `统一认证升级`。

### 核心笔记

- 项目首页：`项目总览.md`
- 项目索引：`项目索引.md`
- 会议纪要：`YYYY-MM-DD 会议主题.md`
- 决策记录：`ADR-001 决策主题.md`
- 复盘记录：`YYYY-MM 阶段复盘.md` 或 `YYYY-MM-DD 上线复盘.md`
- 知识笔记：直接使用人可读标题
- 外部资料摘录：`来源名 - 主题.md`

## 元数据与标签设计

目录负责归档，frontmatter 负责检索，标签负责横切主题，链接负责建立关系。

### 标签前缀

只保留少量固定前缀：

- `status/`：`draft`、`active`、`archived`
- `type/`：`project`、`meeting`、`decision`、`review`、`knowledge`
- `theme/`：业务或技术主题，例如 `theme/auth`
- `source/`：`source/internal`、`source/web`、`source/book`

### 通用 frontmatter 模板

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

### 各类笔记最少必填字段

- 项目总览：`type`、`title`、`project`、`status`、`owner`
- 会议纪要：`type: meeting-note`、`project`、`date`、`participants`
- 决策记录：`type: decision-note`、`project`、`decision_status`、`date`
- 复盘：`type: review-note`、`project`、`review_type`、`date`
- 知识笔记：`type: knowledge-note`、`theme`、`related`

## 工作流设计

知识库采用固定的信息流转路径：

```text
输入 -> 项目沉淀 -> 跨项目提炼 -> 长期知识 -> 归档
```

### 1. 输入层

新信息进入两条路径之一：

- 与某个项目明确相关：直接进入对应项目目录
- 暂时无法归类：先进入 `00_Inbox/`

典型输入包括：

- 会议速记
- 临时想法
- 外部资料链接
- 聊天记录摘录
- 风险提醒
- 待整理截图或附件

### 2. 项目沉淀层

整理后的内容进入项目标准目录：

- 背景类进入 `01_Context/`
- 会议类进入 `02_Meetings/`
- 决策类进入 `03_Decisions/`
- 方案与资料进入 `04_Docs/` 或 `06_References/`
- 复盘类进入 `05_Reviews/`

目标不是形式化写作，而是保证项目上下文完整、可追溯。

### 3. 跨项目提炼层

当某条内容开始具有复用价值，应从项目中抽象到：

- `30_Knowledge/`：方法、流程、经验、术语、模式
- `50_Permanent/`：稳定、长期有效、值得反复引用的结论

提炼判断标准：

1. 这条内容可能被下一个项目复用。
2. 它脱离当前项目背景后仍然成立。
3. 它值得被单独链接和长期维护。

### 4. 归档层

项目结束后：

- 项目目录整体转移到 `99_Archive/`
- 保留项目总览、关键会议、关键决策、最终复盘
- 将长期有价值的内容提前抽取到 `30_Knowledge/` 或 `50_Permanent/`

归档原则：

- 项目材料可以冻结。
- 知识资产不应随项目归档而沉没。

### 推荐节奏

- 每天：收集输入，放入 `00_Inbox/` 或项目目录
- 每周：整理活跃项目的会议、决策和文档
- 每两周或每月：抽取一次跨项目经验
- 项目结束时：做一次系统化复盘和归档

## 设计选择与取舍

本设计明确选择“项目内归档 + 系统层索引”，而不是“按会议、决策、文档类型全局集中存放”。

原因如下：

1. 单个项目回看时上下文完整，不会被跨项目内容打散。
2. 会议和决策的原始上下文天然依附于项目。
3. 跨项目检索需求可以通过系统层索引页解决，不必牺牲项目内聚性。
4. 后续若启用 Dataview，索引层可以自然演进，而项目层无需重构。

## 后续实施范围

第一阶段实施建议直接落地以下内容：

1. 顶层目录结构
2. 示例项目骨架
3. `90_System/` 首页与核心索引页
4. 标签规范与元数据规范页
5. `80_Templates/` 中的项目总览、会议纪要、决策记录、复盘、知识笔记模板

第二阶段再补：

1. Dataview 查询页
2. Templater/QuickAdd 适配模板
3. Git 初始化与忽略规则
4. AI 摘要或问答脚本
