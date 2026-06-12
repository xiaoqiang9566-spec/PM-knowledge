---
type: system-note
title: 决策索引
tags: []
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

## 录入要求

- 文件名使用 `ADR-001 决策主题.md`
- 每条决策至少写明背景、结论和影响

