# Link Catalog Playwright Archive Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a project-local workflow that reads a manually maintained Markdown link catalog, captures linked pages with Playwright, archives cleaned Markdown excerpts into the same project, and rewrites the catalog page with links to the latest captures.

**Architecture:** The implementation stays filesystem-native and project-scoped. A single Node script under `_scripts/` parses `10_Projects/<project>/06_References/内部系统链接.md`, opens each link with Playwright using a persistent Chromium profile, writes one Markdown excerpt per link into `06_References/摘录/`, and rewrites the `## 最近抓取` block on the catalog page. Shell tests continue to be the acceptance layer; the Playwright script exposes internal test hooks through CLI options and deterministic fixtures so behavior can be verified without real network dependencies.

**Tech Stack:** Node.js runtime bundled with Codex, Playwright, Markdown files, POSIX shell verification, `rg`.

---

## File Structure

**Create files**

- `_scripts/playwright_link_archive.js`
- `_scripts/test_playwright_link_archive.sh`
- `_scripts/fixtures/link-capture-sample.html`
- `90_System/12_Link Capture Workflow Guide.md`

**Modify files**

- `_scripts/verify_vault_structure.sh`
- `10_Projects/项目样板/06_References/内部系统链接.md`
- `10_Projects/NG3 Bug消减计划/06_References/内部系统链接.md`

## Task 1: Define the Link Catalog Contract and Fixture-Based Acceptance Test

**Files:**
- Create: `_scripts/test_playwright_link_archive.sh`
- Create: `_scripts/fixtures/link-capture-sample.html`
- Modify: `10_Projects/项目样板/06_References/内部系统链接.md`
- Modify: `10_Projects/NG3 Bug消减计划/06_References/内部系统链接.md`
- Test: `_scripts/test_playwright_link_archive.sh`

- [ ] **Step 1: Write the failing fixture HTML page**

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <title>本地抓取测试页面</title>
  </head>
  <body>
    <main>
      <h1>本地抓取测试页面</h1>
      <p>这是 Playwright 抓取流程的本地测试正文。</p>
      <p>第二段文本用于验证正文拼接和空白清洗。</p>
    </main>
  </body>
</html>
```

- [ ] **Step 2: Write the failing end-to-end test script**

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT_PATH="$ROOT_DIR/_scripts/playwright_link_archive.js"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

KB_ROOT="$TMP_DIR/kb"
PROJECT_DIR="$KB_ROOT/10_Projects/测试项目/06_References"
CAPTURE_DIR="$PROJECT_DIR/摘录"
FIXTURE_SOURCE="$ROOT_DIR/_scripts/fixtures/link-capture-sample.html"
FIXTURE_COPY="$TMP_DIR/link-capture-sample.html"
STATE_DIR="$TMP_DIR/browser-state"

mkdir -p "$PROJECT_DIR"
cp "$FIXTURE_SOURCE" "$FIXTURE_COPY"

cat > "$PROJECT_DIR/内部系统链接.md" <<EOF
# 内部系统链接

## 链接清单

| 名称 | URL | 类型 | 备注 |
| --- | --- | --- | --- |
| 本地测试页 | file://$FIXTURE_COPY | web | 校验本地抓取流程 |

## 最近抓取

- 暂无
EOF

CODEX_NODE_PATH="${CODEX_NODE_PATH:?CODEX_NODE_PATH must be set}"
PLAYWRIGHT_NODE_MODULES="${PLAYWRIGHT_NODE_MODULES:?PLAYWRIGHT_NODE_MODULES must be set}"

NODE_PATH="$PLAYWRIGHT_NODE_MODULES" \
"$CODEX_NODE_PATH" "$SCRIPT_PATH" \
  --project "测试项目" \
  --root-dir "$KB_ROOT" \
  --headless true \
  --browser-state-dir "$STATE_DIR"

OUTPUT_FILE=$(find "$CAPTURE_DIR" -maxdepth 1 -type f -name '*.md' | head -n 1)

if [[ -z "$OUTPUT_FILE" ]]; then
  printf 'Expected a captured markdown file in %s\n' "$CAPTURE_DIR" >&2
  exit 1
fi

if ! rg -Fq 'title: 本地抓取测试页面' "$OUTPUT_FILE"; then
  printf 'Expected captured note to contain the fixture title.\n' >&2
  exit 1
fi

if ! rg -Fq 'source_type: web' "$OUTPUT_FILE"; then
  printf 'Expected captured note to persist source_type metadata.\n' >&2
  exit 1
fi

if ! rg -Fq '这是 Playwright 抓取流程的本地测试正文。' "$OUTPUT_FILE"; then
  printf 'Expected captured note to contain cleaned page body text.\n' >&2
  exit 1
fi

if ! rg -Fq '## 最近抓取' "$PROJECT_DIR/内部系统链接.md"; then
  printf 'Expected catalog file to keep the 最近抓取 section.\n' >&2
  exit 1
fi

if ! rg -Fq '[本地测试页]' "$PROJECT_DIR/内部系统链接.md"; then
  printf 'Expected catalog file to link to the captured markdown note.\n' >&2
  exit 1
fi

printf 'playwright_link_archive test passed\n'
```

- [ ] **Step 3: Run the new test and confirm it fails because the script is missing**

Run: `CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules bash _scripts/test_playwright_link_archive.sh`

Expected: FAIL with a Node error indicating `_scripts/playwright_link_archive.js` does not exist yet.

- [ ] **Step 4: Upgrade the sample project catalog files to the new table format**

```md
# 内部系统链接

## 链接清单

| 名称 | URL | 类型 | 备注 |
| --- | --- | --- | --- |
| Jira 看板 | https://jira.example.com/board/123 | internal | 迭代缺陷总入口 |
| 飞书项目页 | https://example.feishu.cn/wiki/project-demo | feishu | 项目协作文档 |
| 代码仓库 | https://git.example.com/project-demo | internal | 代码入口 |
| 发布记录 | https://deploy.example.com/releases/project-demo | internal | 发布历史 |

## 最近抓取

- 暂无
```

Apply the same structure to `10_Projects/NG3 Bug消减计划/06_References/内部系统链接.md`, but keep the note names project-specific:

```md
# 内部系统链接

## 链接清单

| 名称 | URL | 类型 | 备注 |
| --- | --- | --- | --- |
| Jira 看板 | https://jira.example.com/board/ng3 | internal | NG3 缺陷治理总入口 |
| 飞书项目页 | https://example.feishu.cn/wiki/ng3 | feishu | 项目协作文档 |
| 代码仓库 | https://git.example.com/ng3-bug-reduction | internal | 仓库入口 |
| 发布记录 | https://deploy.example.com/releases/ng3 | internal | 发布历史 |

## 最近抓取

- 暂无
```

- [ ] **Step 5: Re-run the failing acceptance test to keep the red state**

Run: `CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules bash _scripts/test_playwright_link_archive.sh`

Expected: FAIL for the same missing implementation reason, proving the catalog format changes did not accidentally satisfy the test.

## Task 2: Implement Catalog Parsing, Capture, Markdown Generation, and Index Rewriting

**Files:**
- Create: `_scripts/playwright_link_archive.js`
- Test: `_scripts/test_playwright_link_archive.sh`

- [ ] **Step 1: Write the minimal implementation script**

```javascript
#!/usr/bin/env node

const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { chromium } = require("playwright");

function parseArgs(argv) {
  const args = {
    headless: false,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const current = argv[i];
    if (current === "--project") args.project = argv[++i];
    else if (current === "--root-dir") args.rootDir = argv[++i];
    else if (current === "--headless") args.headless = argv[++i] === "true";
    else if (current === "--limit") args.limit = Number(argv[++i]);
    else if (current === "--browser-state-dir") args.browserStateDir = argv[++i];
    else throw new Error(`Unknown argument: ${current}`);
  }

  if (!args.project) {
    throw new Error("--project is required");
  }

  return args;
}

function readCatalogRows(markdown) {
  const lines = markdown.split(/\r?\n/);
  const start = lines.findIndex((line) => line.trim() === "## 链接清单");
  if (start === -1) {
    throw new Error("Could not find ## 链接清单");
  }

  const rows = [];
  for (let index = start + 1; index < lines.length; index += 1) {
    const line = lines[index].trim();
    if (!line) continue;
    if (line.startsWith("## ") && line !== "## 链接清单") break;
    if (!line.startsWith("|")) continue;

    const cells = line
      .split("|")
      .slice(1, -1)
      .map((cell) => cell.trim());

    if (cells[0] === "名称" || /^-+$/.test(cells[0])) continue;
    if (cells.length < 4 || !cells[1]) continue;

    rows.push({
      name: cells[0],
      url: cells[1],
      type: cells[2] || "web",
      note: cells[3] || "",
    });
  }

  return rows;
}

function slugify(value) {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9\u4e00-\u9fa5]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 40) || "capture";
}

function cleanText(input) {
  return input
    .replace(/\r/g, "")
    .replace(/[ \t]+\n/g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

function replaceRecentSection(markdown, entries) {
  const replacement = [
    "## 最近抓取",
    "",
    ...entries,
    "",
  ].join("\n");

  if (markdown.includes("## 最近抓取")) {
    return markdown.replace(/## 最近抓取[\s\S]*$/u, replacement);
  }

  return `${markdown.trim()}\n\n${replacement}\n`;
}

async function extractPage(page) {
  return page.evaluate(() => {
    const primary = document.querySelector("main, article");
    const bodyText = primary ? primary.innerText : document.body.innerText;
    return {
      title: document.title || "未命名页面",
      bodyText,
      finalUrl: window.location.href,
    };
  });
}

function renderMarkdown({ project, row, captureDate, captureIso, title, finalUrl, bodyText }) {
  return `---
type: reference-note
title: ${title}
aliases: []
tags:
  - status/draft
  - source/web
status: draft
created: ${captureDate}
updated: ${captureDate}
project: ${project}
area:
team:
owner:
source_type: ${row.type}
source_url: ${row.url}
source_title: ${row.name}
captured_at: ${captureIso}
related:
  -
confidentiality: internal
summary:
---

# ${title}

## 抓取信息

- 来源名称：${row.name}
- 来源链接：${finalUrl}
- 抓取时间：${captureIso}
- 链接类型：${row.type}
- 备注：${row.note}

## 页面摘录

${bodyText}

## 我的摘要

## 后续处理

- 如果只是导航资料，保留在 \`06_References/摘录/\`
- 如果有明确结论，迁移到 \`04_Docs/\`、\`02_Meetings/\` 或 \`03_Decisions/\`
- 如果有跨项目复用价值，提炼到 \`30_Knowledge/\`
`;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const rootDir = args.rootDir || path.resolve(__dirname, "..");
  const projectDir = path.join(rootDir, "10_Projects", args.project, "06_References");
  const catalogPath = path.join(projectDir, "内部系统链接.md");
  const captureDir = path.join(projectDir, "摘录");
  const browserStateDir = args.browserStateDir || path.join(rootDir, ".tmp", "playwright-link-archive");

  if (!fs.existsSync(catalogPath)) {
    throw new Error(`Catalog file not found: ${catalogPath}`);
  }

  const originalCatalog = fs.readFileSync(catalogPath, "utf8");
  const rows = readCatalogRows(originalCatalog);
  if (rows.length === 0) {
    throw new Error("No valid catalog rows found");
  }

  fs.mkdirSync(captureDir, { recursive: true });
  fs.mkdirSync(browserStateDir, { recursive: true });

  const browser = await chromium.launchPersistentContext(browserStateDir, {
    headless: args.headless,
  });

  try {
    const targets = Number.isFinite(args.limit) ? rows.slice(0, args.limit) : rows;
    const recentEntries = [];

    for (const row of targets) {
      const page = await browser.newPage();
      await page.goto(row.url, { waitUntil: "domcontentloaded", timeout: 30000 });
      const extracted = await extractPage(page);
      await page.close();

      const captureDate = new Date().toISOString().slice(0, 10);
      const captureIso = new Date().toISOString();
      const cleanedBody = cleanText(extracted.bodyText).slice(0, 12000);
      const hash = crypto.createHash("sha1").update(`${row.url}|${captureIso}`).digest("hex").slice(0, 6);
      const fileName = `${captureDate}-${slugify(row.name)}-${hash}.md`;
      const outputPath = path.join(captureDir, fileName);
      const content = renderMarkdown({
        project: args.project,
        row,
        captureDate,
        captureIso,
        title: extracted.title,
        finalUrl: extracted.finalUrl,
        bodyText: cleanedBody,
      });

      fs.writeFileSync(outputPath, content, "utf8");
      recentEntries.push(`- [${row.name}](摘录/${fileName}) - ${captureDate}`);
    }

    const updatedCatalog = replaceRecentSection(originalCatalog, recentEntries.length > 0 ? recentEntries : ["- 暂无"]);
    fs.writeFileSync(catalogPath, updatedCatalog, "utf8");
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
```

- [ ] **Step 2: Run the end-to-end test and confirm it passes**

Run: `CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules bash _scripts/test_playwright_link_archive.sh`

Expected: PASS with `playwright_link_archive test passed`

- [ ] **Step 3: Refactor only if needed and keep the test green**

Run: `CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules bash _scripts/test_playwright_link_archive.sh`

Expected: PASS again after any small cleanup.

## Task 3: Document the Workflow and Extend Structural Verification

**Files:**
- Create: `90_System/12_Link Capture Workflow Guide.md`
- Modify: `_scripts/verify_vault_structure.sh`
- Modify: `10_Projects/项目样板/06_References/内部系统链接.md`
- Test: `_scripts/verify_vault_structure.sh scripts`
- Test: `_scripts/verify_vault_structure.sh system`
- Test: `_scripts/verify_vault_structure.sh sample-project`

- [ ] **Step 1: Write the workflow guide**

```md
---
type: system-note
title: 链接抓取归档工作流
tags: []
status: active
created: 2026-06-11
updated: 2026-06-11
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
```

- [ ] **Step 2: Extend the structural verifier**

Update `_scripts/verify_vault_structure.sh` so these checks exist:

```bash
run_system() {
  check_path file "90_System/12_Link Capture Workflow Guide.md"
  check_text "90_System/12_Link Capture Workflow Guide.md" "链接抓取归档工作流"
}

run_scripts() {
  check_path file "_scripts/playwright_link_archive.js"
  check_path file "_scripts/test_playwright_link_archive.sh"
  check_path file "_scripts/fixtures/link-capture-sample.html"
  check_text "_scripts/playwright_link_archive.js" "launchPersistentContext"
  check_text "_scripts/playwright_link_archive.js" "## 最近抓取"
  check_text "_scripts/test_playwright_link_archive.sh" "playwright_link_archive test passed"
}

run_sample_project() {
  check_text "10_Projects/项目样板/06_References/内部系统链接.md" "| 名称 | URL | 类型 | 备注 |"
  check_text "10_Projects/项目样板/06_References/内部系统链接.md" "## 最近抓取"
}
```

- [ ] **Step 3: Run the structural verification for scripts and confirm it fails until the changes are in place**

Run: `bash _scripts/verify_vault_structure.sh scripts`

Expected: FAIL with missing file or missing text lines for the new Playwright workflow files.

- [ ] **Step 4: Apply the guide and verifier changes, then run targeted verification**

Run: `bash _scripts/verify_vault_structure.sh scripts`

Expected: PASS with `Verification passed for section: scripts`

Run: `bash _scripts/verify_vault_structure.sh system`

Expected: PASS with `Verification passed for section: system`

Run: `bash _scripts/verify_vault_structure.sh sample-project`

Expected: PASS with `Verification passed for section: sample-project`

## Task 4: Final Verification Sweep

**Files:**
- Test: `_scripts/test_playwright_link_archive.sh`
- Test: `_scripts/test_feishu_clipboard_to_inbox.sh`
- Test: `_scripts/verify_vault_structure.sh`

- [ ] **Step 1: Run the new Playwright archive test**

Run: `CODEX_NODE_PATH=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node PLAYWRIGHT_NODE_MODULES=/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules bash _scripts/test_playwright_link_archive.sh`

Expected: PASS with `playwright_link_archive test passed`

- [ ] **Step 2: Re-run the existing clipboard workflow test to prevent regression**

Run: `bash _scripts/test_feishu_clipboard_to_inbox.sh`

Expected: PASS with `feishu_clipboard_to_inbox test passed`

- [ ] **Step 3: Run the full vault verification**

Run: `bash _scripts/verify_vault_structure.sh all`

Expected: PASS with `Verification passed for section: all`

- [ ] **Step 4: Record the git limitation if still applicable**

Run: `git -C /Users/xiaoqiang/Documents/Knowledge/Knowledge-Base rev-parse --show-toplevel`

Expected: FAIL with `fatal: not a git repository`, so no commit step is required in this workspace.
