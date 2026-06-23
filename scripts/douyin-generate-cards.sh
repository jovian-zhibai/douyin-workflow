#!/bin/bash
# douyin-generate-cards.sh — 批量生成抖音文字卡片图
# 优先级：Agnes API → SenseNova API → Chrome 无头截图 → 跳过
# 用法: bash scripts/douyin-generate-cards.sh <html_dir> <output_dir>
set -euo pipefail

HTML_DIR="${1:-.}"
OUTPUT_DIR="${2:-output/cards}"

if [ ! -d "$HTML_DIR" ]; then
  echo "❌ HTML 目录不存在: $HTML_DIR" >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

# --- Priority 1 & 2: AI image generation (placeholder) ---
CONFIG_FILE="config/douyin.json"
if [ -f "$CONFIG_FILE" ]; then
  PROVIDERS=$(python3 -c "
import json
with open('$CONFIG_FILE') as f:
    config = json.load(f)
keys = config.get('image_api_keys', [])
for k in keys:
    provider = k.get('provider', '')
    key_field = k.get('key_field', '')
    api_key = config.get(key_field, '')
    if api_key:
        print(f'{provider}:{api_key}')
" 2>/dev/null || echo "")

  if [ -n "$PROVIDERS" ]; then
    while IFS=: read -r provider api_key; do
      echo "🎨 尝试 $provider 生成卡片..." >&2
      case "$provider" in
        agnes)
          echo "⚠️  Agnes API 需在 AI agent 中调用，脚本仅做 Chrome 截图回退" >&2
          ;;
        sensenova)
          echo "⚠️  SenseNova API 需在 AI agent 中调用，脚本仅做 Chrome 截图回退" >&2
          ;;
      esac
    done <<< "$PROVIDERS"
  fi
fi

# --- Priority 3: Chrome headless screenshot ---
CHROME=""
if command -v google-chrome &>/dev/null; then
  CHROME="google-chrome"
elif command -v google-chrome-stable &>/dev/null; then
  CHROME="google-chrome-stable"
elif [ -f "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]; then
  CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
fi

if [ -n "$CHROME" ] && [ -x "$CHROME" ]; then
  echo "📸 Chrome 无头截图：批量生成卡片..." >&2

  # 按文件名排序处理所有 HTML 文件
  for html_file in "$HTML_DIR"/slide-*.html; do
    [ -f "$html_file" ] || continue

    basename=$(basename "$html_file" .html)
    output_png="$OUTPUT_DIR/${basename}.png"
    abs_path=$(cd "$(dirname "$html_file")" && pwd)/$(basename "$html_file")

    echo "   截图: $basename.html → $basename.png" >&2
    "$CHROME" --headless=new --screenshot="$output_png" \
      --window-size=1080,1440 --default-background-color=0 \
      "file://$abs_path" 2>/dev/null

    if [ -f "$output_png" ]; then
      echo "   ✅ $basename.png ($(du -h "$output_png" | cut -f1))" >&2
    else
      echo "   ❌ $basename.png 生成失败" >&2
    fi
  done

  echo "✅ 卡片截图批量生成完成，输出目录: $OUTPUT_DIR" >&2
  exit 0
fi

# --- Priority 4: Skip ---
echo "⚠️  无法生成卡片图片" >&2
echo "   Chrome 不可用，请手动截图每个 HTML 文件：" >&2
for html_file in "$HTML_DIR"/slide-*.html; do
  [ -f "$html_file" ] || continue
  echo "   打开 $html_file → 截图保存为 $(basename "$html_file" .html).png" >&2
done
exit 0
