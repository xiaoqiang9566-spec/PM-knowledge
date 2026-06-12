---
type: system-note
title: 飞书资料接入说明
tags: []
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 说明如何把飞书知识库链接接入到 Obsidian Inbox，并用飞书 CLI 辅助处理。
---

# 飞书资料接入说明

## 结论

可以直接把飞书链接贴进 `00_Inbox/`，但它应被视为“待处理入口”，不是最终沉淀形态。

## 推荐分层

- 飞书：原始资料库和协作源头
- Obsidian Inbox：链接收集、待处理入口
- Obsidian 正式笔记：提炼后的本地 Markdown 沉淀

## 什么时候只贴链接就够

- 只是待阅读资料
- 只是项目入口页或目录页
- 只是为了后续再整理

这类内容建议最终整理到项目的 `06_References/内部系统链接.md`。

## 什么时候必须转成本地笔记

- 会被反复检索
- 需要被 Dataview、搜索或 AI 脚本使用
- 是会议结论、决策、方案比较或复盘内容
- 你担心权限变化导致未来打不开

## Inbox 使用方式

1. 在 `00_Inbox/` 新建一条笔记，使用 [[../80_Templates/飞书链接 Inbox 模板|飞书链接 Inbox 模板]]
2. 粘贴飞书链接到 `source_url`
3. 标注所属项目、下一步动作和一句话摘要
4. 每周整理一次，把内容转移到项目目录或知识区

## 飞书 CLI

本机已安装 `lark-cli` 与 `lark-mcp`，但是否能读取正文仍取决于管理员批准的 scope。

### 验证版本

```bash
lark-cli doctor
lark-mcp -V
```

### 登录

```bash
lark-cli auth status
lark-mcp login -a <your_app_id> -s <your_app_secret>
```

登录过程中通常需要浏览器授权。

### 无全局依赖的备用方式

```bash
npx -y @larksuiteoapi/lark-mcp -V
npx -y @larksuiteoapi/lark-mcp login -a <your_app_id> -s <your_app_secret>
```

## 建议处理规则

- 链接型资料：先收进 Inbox
- 项目入口链接：整理进 `06_References/内部系统链接.md`
- 重要正文：提炼成本地 Markdown
- 长期可复用经验：进一步沉淀到 `30_Knowledge/` 或 `50_Permanent/`

## 当前限制

- 飞书 CLI / MCP 路线更适合云文档场景
- 只贴链接时，Obsidian 无法直接搜索飞书正文
- 真实长期沉淀仍应落到本地 Markdown
- 如果管理员不批准相关文档 scope，请改走 [[11_Feishu Manual Workflow Guide]]
