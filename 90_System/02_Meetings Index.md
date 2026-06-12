---
type: system-note
title: 会议索引
tags: []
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

## 录入要求

- 文件名使用 `YYYY-MM-DD 会议主题.md`
- 关键结论不要只留在纪要里，必要时补成独立 ADR

