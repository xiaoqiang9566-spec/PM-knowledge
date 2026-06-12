---
type: system-note
title: 链接抓取归档工作流
tags: []
status: active
created: 2026-06-11
updated: 2026-06-12
summary: 说明如何在项目内维护链接清单，用 Playwright 拉取页面内容，并归档到 Obsidian。
---

# 链接抓取归档工作流

## 适用场景

- 项目资料分散在飞书、Jira、Git、发布系统或内部网页
- 你希望把正文拉回本地，供搜索、Dataview 或 AI 使用
- 你不想依赖飞书 API 或额外权限审批

## 操作步骤

1. 打开项目的 `06_References/内部系统链接.md`
2. 在 `链接清单` 表格中维护名称、URL、类型和备注
3. 首次运行时用非 headless 模式完成登录
4. 执行抓取脚本，把资料写入 `06_References/摘录/`
5. 打开 `最近抓取` 里的结果，继续整理到正式项目笔记

## 示例命令

```bash
CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node
PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules

NODE_PATH="$PLAYWRIGHT_NODE_MODULES" \
"$CODEX_NODE_PATH" /Users/xiaoqiang/Documents/Knowledge/Knowledge-Base/_scripts/playwright_link_archive.js \
  --project "NG3 Bug消减计划" \
  --headless false
```

## 登录页说明

- 脚本使用持久化浏览器目录保存会话
- 首次遇到登录页时，在打开的浏览器里手动登录
- 后续再次运行会复用本地登录态

## 输出位置

- 链接入口：`06_References/内部系统链接.md`
- 抓取结果：`06_References/摘录/`
- 最新导航：`内部系统链接.md` 中的 `最近抓取`
