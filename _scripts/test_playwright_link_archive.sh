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

## 人工备注

这段内容不应在更新最近抓取时被删除。
EOF

CODEX_NODE_PATH="${CODEX_NODE_PATH:-/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node}"
PLAYWRIGHT_NODE_MODULES="${PLAYWRIGHT_NODE_MODULES:-/Users/xiaoqiang/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules}"

if [[ ! -x "$CODEX_NODE_PATH" ]]; then
  printf 'CODEX_NODE_PATH is not executable: %s\n' "$CODEX_NODE_PATH" >&2
  exit 1
fi

if [[ ! -d "$PLAYWRIGHT_NODE_MODULES/playwright" ]]; then
  printf 'PLAYWRIGHT_NODE_MODULES does not contain playwright: %s\n' "$PLAYWRIGHT_NODE_MODULES" >&2
  exit 1
fi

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

if ! rg -Fq '## 人工备注' "$PROJECT_DIR/内部系统链接.md"; then
  printf 'Expected catalog file to preserve manual content after 最近抓取.\n' >&2
  exit 1
fi

if ! rg -Fq '这段内容不应在更新最近抓取时被删除。' "$PROJECT_DIR/内部系统链接.md"; then
  printf 'Expected catalog file to preserve manual note body after 最近抓取.\n' >&2
  exit 1
fi

printf 'playwright_link_archive test passed\n'
