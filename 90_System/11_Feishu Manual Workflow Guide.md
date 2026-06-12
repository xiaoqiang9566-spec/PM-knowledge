---
type: system-note
title: 飞书无权限依赖工作流
tags: []
status: active
created: 2026-06-11
updated: 2026-06-11
summary: 在无法申请飞书文档 API 权限时，如何通过链接、手工摘录和剪贴板脚本完成知识沉淀。
---

# 飞书无权限依赖工作流

## 结论

这是 `无权限依赖` 的备用方案：不依赖飞书文档搜索或读取 API，只依赖你手动打开飞书页面、复制内容，再落到本地知识库。

## 适用场景

- 管理员不批准 `search:docs:read` 或其他文档权限
- 你只能访问飞书前台页面，不能通过 API 读取正文
- 你希望先把沉淀流程跑起来，而不是继续卡在权限审批上

## 三层分工

- 飞书：原始资料库、协作现场
- `00_Inbox/`：链接入口和待处理摘录
- 项目目录 / 知识区：最终沉淀

## 推荐做法

### 1. 只需要保留入口

直接用 [[../80_Templates/飞书链接 Inbox 模板|飞书链接 Inbox 模板]] 记一条链接笔记。

适合：

- 知识库导航页
- 待阅读材料
- 暂时不需要全文进入 Obsidian 的页面

### 2. 需要保存关键正文

手动复制飞书里的关键段落，使用 [[../80_Templates/飞书手工摘录模板|飞书手工摘录模板]] 记录。

适合：

- 会议结论
- 决策依据
- 方案比较
- 复盘片段
- 会被反复检索的重要说明

### 3. 需要提效

在 macOS 上可以用 `_scripts/feishu_clipboard_to_inbox.sh`，把当前剪贴板内容直接生成一条 Inbox 笔记。

脚本支持两项提效能力：

- 如果剪贴板里包含飞书链接，会自动识别并写入 `source_url`
- 设置 `FEISHU_AUTO_OPEN=1` 时，生成后会自动打开新笔记
- 传 `--move-to-project "<项目名>"` 时，会直接整理进 `10_Projects/<项目名>/06_References/`

## 推荐处理路径

`飞书页面 -> 复制链接/正文 -> 00_Inbox -> 项目目录或 30_Knowledge`

## 什么时候转成正式笔记

- 你已经确认这段内容属于某个项目
- 它会在一周后仍然值得查阅
- 它能支持会议、决策、方案或复盘
- 它可能被下一个项目复用

## 不建议继续停留在 Inbox 的内容

- 已经明确属于某个项目的正式结论
- 需要被 Dataview、搜索或 AI 处理的正文
- 只有飞书链接、但链接权限未来可能变化的关键资料

## 实操建议

1. 入口页或目录页：只记链接
2. 重要正文：复制片段并写一句自己的理解
3. 重要结论：尽快迁移到项目目录
4. 跨项目经验：继续提炼到 `30_Knowledge/`

## 剪贴板脚本示例

```bash
FEISHU_AUTO_OPEN=1 /Users/xiaoqiang/Documents/Knowledge/Knowledge-Base/_scripts/feishu_clipboard_to_inbox.sh \
  --project "NG3 Bug消减计划" \
  --area "质量治理" \
  --owner "肖强"
```

如果剪贴板第一行是标题、正文里包含飞书链接，脚本会自动补齐标题和 `source_url`。

## 一键整理进项目目录

```bash
FEISHU_AUTO_OPEN=1 /Users/xiaoqiang/Documents/Knowledge/Knowledge-Base/_scripts/feishu_clipboard_to_inbox.sh \
  --area "质量治理" \
  --owner "肖强" \
  --move-to-project "NG3 Bug消减计划"
```

这会跳过 `00_Inbox/` 停留阶段，直接把新笔记放进目标项目的 `06_References/`。
