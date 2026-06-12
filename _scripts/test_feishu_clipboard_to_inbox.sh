#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT_PATH="$ROOT_DIR/_scripts/feishu_clipboard_to_inbox.sh"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

STUB_BIN="$TMP_DIR/bin"
KB_ROOT="$TMP_DIR/kb"
INBOX_DIR="$KB_ROOT/00_Inbox"
PROJECT_DIR="$KB_ROOT/10_Projects/NG3 Bug消减计划/06_References"
mkdir -p "$STUB_BIN" "$INBOX_DIR" "$PROJECT_DIR"

cat > "$STUB_BIN/pbpaste" <<'EOF'
#!/usr/bin/env bash
cat <<'TEXT'
飞书资料标题
这是从飞书复制的一段正文。
链接：https://example.feishu.cn/docx/AbCdEf123
TEXT
EOF

cat > "$STUB_BIN/date" <<'EOF'
#!/usr/bin/env bash
if [[ "${1:-}" == "+%Y-%m-%d-%H%M%S" ]]; then
  printf '2026-06-11-230000\n'
elif [[ "${1:-}" == "+%Y-%m-%d" ]]; then
  printf '2026-06-11\n'
else
  /bin/date "$@"
fi
EOF

cat > "$STUB_BIN/open" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$1" > "$TMP_DIR/open.log"
EOF

chmod +x "$STUB_BIN/pbpaste" "$STUB_BIN/date" "$STUB_BIN/open"

PATH="$STUB_BIN:$PATH" \
FEISHU_ROOT_DIR="$KB_ROOT" \
FEISHU_INBOX_DIR="$INBOX_DIR" \
FEISHU_AUTO_OPEN=1 \
"$SCRIPT_PATH" \
  --project "NG3 Bug消减计划" \
  --area "质量治理" \
  --owner "肖强" \
  --move-to-project "NG3 Bug消减计划"

OUTPUT_FILE="$PROJECT_DIR/2026-06-11-230000-飞书资料标题.md"

if [[ ! -f "$OUTPUT_FILE" ]]; then
  printf 'Expected output file missing: %s\n' "$OUTPUT_FILE" >&2
  exit 1
fi

if find "$INBOX_DIR" -maxdepth 1 -type f | grep -q .; then
  printf 'Expected Inbox directory to be empty after moving note into project.\n' >&2
  exit 1
fi

if ! rg -Fq 'source_url: https://example.feishu.cn/docx/AbCdEf123' "$OUTPUT_FILE"; then
  printf 'Expected source_url to be auto-detected from clipboard.\n' >&2
  exit 1
fi

if ! rg -Fq '# 飞书资料标题' "$OUTPUT_FILE"; then
  printf 'Expected title to be derived from the first non-empty clipboard line.\n' >&2
  exit 1
fi

if [[ ! -f "$TMP_DIR/open.log" ]]; then
  printf 'Expected note to be opened automatically when FEISHU_AUTO_OPEN=1.\n' >&2
  exit 1
fi

if ! rg -Fq "$OUTPUT_FILE" "$TMP_DIR/open.log"; then
  printf 'Expected open command to receive generated file path.\n' >&2
  exit 1
fi

printf 'feishu_clipboard_to_inbox test passed\n'
