---
type: system-note
title: 知识索引
tags: []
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

## 判断标准

- 脱离某个具体项目后仍然成立
- 值得被下一个项目复用
- 值得单独维护和被反复链接

