#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SECTION=${1:-all}
FAILED=0

check_path() {
  local kind=$1
  local relative_path=$2
  local absolute_path="$ROOT_DIR/$relative_path"

  if [[ "$kind" == "dir" && ! -d "$absolute_path" ]]; then
    printf 'MISSING DIR  %s\n' "$relative_path"
    FAILED=1
  fi

  if [[ "$kind" == "file" && ! -f "$absolute_path" ]]; then
    printf 'MISSING FILE %s\n' "$relative_path"
    FAILED=1
  fi
}

check_text() {
  local relative_path=$1
  local expected_text=$2
  local absolute_path="$ROOT_DIR/$relative_path"

  if [[ ! -f "$absolute_path" ]]; then
    printf 'MISSING FILE %s\n' "$relative_path"
    FAILED=1
    return
  fi

  if ! rg -Fq "$expected_text" "$absolute_path"; then
    printf 'MISSING TEXT %s -> %s\n' "$relative_path" "$expected_text"
    FAILED=1
  fi
}

run_top_level() {
  check_path dir "00_Inbox"
  check_path dir "10_Projects"
  check_path dir "20_Areas"
  check_path dir "30_Knowledge"
  check_path dir "40_Literature"
  check_path dir "50_Permanent"
  check_path dir "80_Templates"
  check_path dir "90_System"
  check_path dir "99_Archive"
  check_path dir "_attachments"
  check_path dir "_scripts"
  check_path file "欢迎.md"
  check_text "欢迎.md" "[[90_System/00_Home]]"
}

run_system() {
  check_path file "90_System/00_Home.md"
  check_path file "90_System/01_Projects Dashboard.md"
  check_path file "90_System/02_Meetings Index.md"
  check_path file "90_System/03_Decisions Index.md"
  check_path file "90_System/04_Reviews Index.md"
  check_path file "90_System/05_Knowledge Index.md"
  check_path file "90_System/06_Areas Index.md"
  check_path file "90_System/07_Tags Guide.md"
  check_path file "90_System/08_Metadata Guide.md"
  check_path file "90_System/09_Workflow Guide.md"
  check_path file "90_System/11_Feishu Manual Workflow Guide.md"
  check_path file "90_System/12_Link Capture Workflow Guide.md"
  check_text "90_System/00_Home.md" "# 知识库首页"
  check_text "90_System/01_Projects Dashboard.md" "TABLE project, owner, area, updated"
  check_text "90_System/02_Meetings Index.md" "type = \"meeting-note\""
  check_text "90_System/03_Decisions Index.md" "type = \"decision-note\""
  check_text "90_System/04_Reviews Index.md" "type = \"review-note\""
  check_text "90_System/05_Knowledge Index.md" "type = \"knowledge-note\""
  check_text "90_System/07_Tags Guide.md" "type/project"
  check_text "90_System/08_Metadata Guide.md" "type: project-note"
  check_text "90_System/09_Workflow Guide.md" "输入 -> 项目沉淀 -> 跨项目提炼 -> 长期知识 -> 归档"
  check_text "90_System/11_Feishu Manual Workflow Guide.md" "无权限依赖"
  check_text "90_System/12_Link Capture Workflow Guide.md" "链接抓取归档工作流"
  check_text "90_System/12_Link Capture Workflow Guide.md" "06_References/摘录/"
}

run_templates() {
  check_path file "80_Templates/项目总览模板.md"
  check_path file "80_Templates/会议纪要模板.md"
  check_path file "80_Templates/决策记录模板.md"
  check_path file "80_Templates/复盘模板.md"
  check_path file "80_Templates/知识笔记模板.md"
  check_path file "80_Templates/飞书手工摘录模板.md"
  check_text "80_Templates/项目总览模板.md" "# 项目总览"
  check_text "80_Templates/会议纪要模板.md" "type: meeting-note"
  check_text "80_Templates/决策记录模板.md" "decision_status: accepted"
  check_text "80_Templates/复盘模板.md" "review_type: phase-review"
  check_text "80_Templates/知识笔记模板.md" "type: knowledge-note"
  check_text "80_Templates/飞书手工摘录模板.md" "type: feishu-excerpt"
}

run_scripts() {
  check_path file "_scripts/feishu_clipboard_to_inbox.sh"
  check_path file "_scripts/test_feishu_clipboard_to_inbox.sh"
  check_path file "_scripts/playwright_link_archive.js"
  check_path file "_scripts/test_playwright_link_archive.sh"
  check_path file "_scripts/test_feishu_docx_extract.sh"
  check_path file "_scripts/fixtures/link-capture-sample.html"
  check_path file "_scripts/fixtures/feishu-docx-client-vars-sample.json"
  check_text "_scripts/feishu_clipboard_to_inbox.sh" "pbpaste"
  check_text "_scripts/feishu_clipboard_to_inbox.sh" "00_Inbox"
  check_text "_scripts/feishu_clipboard_to_inbox.sh" "FEISHU_AUTO_OPEN"
  check_text "_scripts/feishu_clipboard_to_inbox.sh" "extract_feishu_url"
  check_text "_scripts/feishu_clipboard_to_inbox.sh" '[--move-to-project "项目名"]'
  check_text "_scripts/test_feishu_clipboard_to_inbox.sh" "FEISHU_INBOX_DIR"
  check_text "_scripts/playwright_link_archive.js" "launchPersistentContext"
  check_text "_scripts/playwright_link_archive.js" "## 最近抓取"
  check_text "_scripts/playwright_link_archive.js" "captured_at:"
  check_text "_scripts/test_playwright_link_archive.sh" "playwright_link_archive test passed"
  check_text "_scripts/test_feishu_docx_extract.sh" "feishu_docx_extract test passed"
  check_text "_scripts/test_playwright_link_archive.sh" "CODEX_NODE_PATH"
  check_text "_scripts/test_playwright_link_archive.sh" "PLAYWRIGHT_NODE_MODULES"
  check_text "_scripts/fixtures/link-capture-sample.html" "本地抓取测试页面"
  check_text "_scripts/fixtures/feishu-docx-client-vars-sample.json" "\"type\": \"table\""
}

run_sample_project() {
  check_path dir "10_Projects/项目样板"
  check_path dir "10_Projects/项目样板/00_Project Home"
  check_path dir "10_Projects/项目样板/01_Context"
  check_path dir "10_Projects/项目样板/02_Meetings"
  check_path dir "10_Projects/项目样板/03_Decisions"
  check_path dir "10_Projects/项目样板/04_Docs"
  check_path dir "10_Projects/项目样板/05_Reviews"
  check_path dir "10_Projects/项目样板/06_References"
  check_path dir "10_Projects/项目样板/_attachments"
  check_path file "10_Projects/项目样板/00_Project Home/项目总览.md"
  check_path file "10_Projects/项目样板/00_Project Home/项目索引.md"
  check_path file "10_Projects/项目样板/01_Context/项目背景.md"
  check_path file "10_Projects/项目样板/01_Context/目标与范围.md"
  check_path file "10_Projects/项目样板/01_Context/干系人与协作方式.md"
  check_path file "10_Projects/项目样板/01_Context/术语与缩写.md"
  check_path file "10_Projects/项目样板/02_Meetings/2026-06-11 启动会.md"
  check_path file "10_Projects/项目样板/03_Decisions/ADR-001 使用项目内归档结构.md"
  check_path file "10_Projects/项目样板/04_Docs/需求理解.md"
  check_path file "10_Projects/项目样板/04_Docs/方案比较.md"
  check_path file "10_Projects/项目样板/04_Docs/风险与依赖.md"
  check_path file "10_Projects/项目样板/04_Docs/上线说明.md"
  check_path file "10_Projects/项目样板/05_Reviews/2026-06 阶段复盘.md"
  check_path file "10_Projects/项目样板/06_References/外部资料摘录.md"
  check_path file "10_Projects/项目样板/06_References/内部系统链接.md"
  check_text "10_Projects/项目样板/00_Project Home/项目总览.md" '复制整个 `项目样板` 目录。'
  check_text "10_Projects/项目样板/00_Project Home/项目索引.md" "## Context"
  check_text "10_Projects/项目样板/02_Meetings/2026-06-11 启动会.md" "项目内归档 + 系统层索引"
  check_text "10_Projects/项目样板/03_Decisions/ADR-001 使用项目内归档结构.md" "项目原始记录保留在项目目录"
  check_text "10_Projects/项目样板/05_Reviews/2026-06 阶段复盘.md" "先定边界，再建模板，再引入自动化。"
  check_text "10_Projects/项目样板/06_References/内部系统链接.md" "| 名称 | URL | 类型 | 备注 |"
  check_text "10_Projects/项目样板/06_References/内部系统链接.md" "## 最近抓取"
}

case "$SECTION" in
  top-level)
    run_top_level
    ;;
  system)
    run_system
    ;;
  templates)
    run_templates
    ;;
  sample-project)
    run_sample_project
    ;;
  scripts)
    run_scripts
    ;;
  all)
    run_top_level
    run_system
    run_templates
    run_sample_project
    run_scripts
    ;;
  *)
    printf 'Unknown section: %s\n' "$SECTION" >&2
    exit 2
    ;;
esac

if [[ "$FAILED" -eq 1 ]]; then
  exit 1
fi

printf 'Verification passed for section: %s\n' "$SECTION"
printf 'Note: this script validates repository structure and expected text only; it does not execute functional tests.\n'
