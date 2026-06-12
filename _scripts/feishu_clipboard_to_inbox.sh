#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${FEISHU_ROOT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
INBOX_DIR="${FEISHU_INBOX_DIR:-$ROOT_DIR/00_Inbox}"
AUTO_OPEN="${FEISHU_AUTO_OPEN:-0}"

title=""
url=""
project=""
area=""
owner="${USER:-}"
move_to_project=""

usage() {
  cat <<'EOF'
Usage:
  feishu_clipboard_to_inbox.sh [--title "标题"] [--url "飞书链接"] [--project "项目"] [--area "责任域"] [--owner "记录人"] [--move-to-project "项目名"]

Description:
  Read the current macOS clipboard with pbpaste and create an Inbox markdown note under 00_Inbox.

Environment variables:
  FEISHU_ROOT_DIR    Override the knowledge base root directory.
  FEISHU_INBOX_DIR   Override the target Inbox directory.
  FEISHU_AUTO_OPEN   Set to 1 to open the generated note after creation.
EOF
}

extract_feishu_url() {
  printf '%s\n' "$1" | rg -o 'https?://[^[:space:]]*feishu[^[:space:]]*|https?://[^[:space:]]*larksuite[^[:space:]]*|https?://[^[:space:]]*/docx/[^[:space:]]*|https?://[^[:space:]]*/wiki/[^[:space:]]*' -m 1 || true
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --title)
      title=${2:-}
      shift 2
      ;;
    --url)
      url=${2:-}
      shift 2
      ;;
    --project)
      project=${2:-}
      shift 2
      ;;
    --area)
      area=${2:-}
      shift 2
      ;;
    --owner)
      owner=${2:-}
      shift 2
      ;;
    --move-to-project)
      move_to_project=${2:-}
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! command -v pbpaste >/dev/null 2>&1; then
  printf 'pbpaste is required on macOS but was not found.\n' >&2
  exit 1
fi

clipboard_content=$(pbpaste)

if [[ -z "${clipboard_content//$'\n'/}" ]]; then
  printf 'Clipboard is empty. Copy the Feishu content first.\n' >&2
  exit 1
fi

if [[ -z "$title" ]]; then
  title=$(printf '%s\n' "$clipboard_content" | awk 'NF { print; exit }')
fi

if [[ -z "$title" ]]; then
  title="飞书摘录"
fi

if [[ -z "$url" ]]; then
  url=$(extract_feishu_url "$clipboard_content")
fi

if [[ -z "$project" && -n "$move_to_project" ]]; then
  project="$move_to_project"
fi

safe_title=$(printf '%s' "$title" | sed 's#[/:]#-#g; s/[[:space:]]\{1,\}/-/g; s/--\{1,\}/-/g; s/^-//; s/-$//')
timestamp=$(date '+%Y-%m-%d-%H%M%S')
today=$(date '+%Y-%m-%d')
output_path="$INBOX_DIR/${timestamp}-${safe_title}.md"

mkdir -p "$INBOX_DIR"

cat > "$output_path" <<EOF
---
type: feishu-excerpt
title: ${title}
aliases: []
tags:
  - status/draft
  - source/feishu
status: draft
created: ${today}
updated: ${today}
project: ${project}
area: ${area}
team:
owner: ${owner}
source_type: feishu-manual
source_url: ${url}
related:
  -
confidentiality: internal
next_action: 整理到项目目录或知识区
summary: 从飞书页面手工复制到 Inbox 的临时摘录。
---

# ${title}

## 来源说明

- 飞书链接：${url}
- 记录时间：${today}
- 摘录人：${owner}

## 关键摘录

${clipboard_content}

## 我的理解

## 建议落点

- \`02_Meetings/\`
- \`03_Decisions/\`
- \`04_Docs/\`
- \`06_References/\`
- \`30_Knowledge/\`
EOF

if [[ -n "$move_to_project" ]]; then
  target_dir="$ROOT_DIR/10_Projects/$move_to_project/06_References"
  if [[ ! -d "$target_dir" ]]; then
    printf 'Target project references directory not found: %s\n' "$target_dir" >&2
    exit 1
  fi

  moved_output_path="$target_dir/$(basename "$output_path")"
  mv "$output_path" "$moved_output_path"
  output_path="$moved_output_path"
fi

printf 'Created Inbox note: %s\n' "$output_path"

if [[ "$AUTO_OPEN" == "1" ]]; then
  if command -v open >/dev/null 2>&1; then
    open "$output_path"
  else
    printf 'open command not found; skipped auto-open.\n' >&2
  fi
fi
