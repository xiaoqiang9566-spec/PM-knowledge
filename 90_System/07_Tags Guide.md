---
type: system-note
title: 标签规范
tags: []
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
- 不要使用语义重复的标签，例如 `status/active` 与“进行中”并存。

