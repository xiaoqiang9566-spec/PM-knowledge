---
type: system-note
title: 元数据规范
tags: []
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
- `related`：最直接相关的内部链接。
- `confidentiality`：推荐使用 `public`、`internal`、`sensitive`。

