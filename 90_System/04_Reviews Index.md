---
type: system-note
title: 复盘索引
tags: []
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

## 使用建议

- 阶段性复盘可以按月或里程碑记录
- 有长期价值的结论，应继续提炼到 `30_Knowledge/` 或 `50_Permanent/`

