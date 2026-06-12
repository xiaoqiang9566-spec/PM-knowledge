#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT_PATH="$ROOT_DIR/_scripts/playwright_link_archive.js"
FIXTURE_PATH="$ROOT_DIR/_scripts/fixtures/feishu-docx-client-vars-sample.json"

CODEX_NODE_PATH="${CODEX_NODE_PATH:-/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node}"

if [[ ! -x "$CODEX_NODE_PATH" ]]; then
  printf 'CODEX_NODE_PATH is not executable: %s\n' "$CODEX_NODE_PATH" >&2
  exit 1
fi

"$CODEX_NODE_PATH" - <<'NODE' "$SCRIPT_PATH" "$FIXTURE_PATH"
const fs = require("fs");
const [scriptPath, fixturePath] = process.argv.slice(2);
const archive = require(scriptPath);
const fixture = JSON.parse(fs.readFileSync(fixturePath, "utf8"));

if (typeof archive.renderFeishuDocxDocument !== "function") {
  throw new Error("Expected renderFeishuDocxDocument export");
}

const rendered = archive.renderFeishuDocxDocument({
  docId: fixture.docId,
  sourceUrl: fixture.sourceUrl,
  chunks: fixture.chunks,
});

if (rendered.title !== "样例产品文档") {
  throw new Error(`Expected title to be 样例产品文档, received ${rendered.title}`);
}

if (!rendered.markdown.includes("# 一、概述")) {
  throw new Error("Expected rendered markdown to include heading output");
}

if (!rendered.markdown.includes("这是一段正文，用来验证 Feishu Docx 正文抽取。")) {
  throw new Error("Expected rendered markdown to include paragraph text");
}

if (!rendered.markdown.includes("- 支持日历事件展示")) {
  throw new Error("Expected rendered markdown to include bullet text");
}

if (!rendered.markdown.includes("| 版本 | 变更内容 |")) {
  throw new Error("Expected rendered markdown to include markdown table header");
}

if (!rendered.markdown.includes("| v1.0 | 初版 |")) {
  throw new Error("Expected rendered markdown to include markdown table body");
}

if (!rendered.markdown.includes("[图片]")) {
  throw new Error("Expected rendered markdown to include image placeholder");
}

console.log("feishu_docx_extract test passed");
NODE
