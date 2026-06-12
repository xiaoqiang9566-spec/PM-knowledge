---
type: system-note
title: 项目总览
tags: []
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

- 当前已提供一个草稿样板：[[10_Projects/项目样板/00_Project Home/项目总览|项目样板]]
- 真实项目建立后，把 `status` 改成 `active`，它就会出现在这里。

