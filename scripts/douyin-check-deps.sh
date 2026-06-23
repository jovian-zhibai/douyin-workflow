#!/bin/bash
# douyin-check-deps.sh — 一键检查所有 douyin-workflow 依赖是否安装
set -euo pipefail

echo "=== douyin-workflow 依赖检查 ==="
echo ""

HAS_ISSUE=0

# 检查 anysearch skill
echo -n "anysearch skill ............ "
if [ -d "$HOME/.agents/skills/anysearch" ] || [ -d "./.agents/skills/anysearch" ]; then
  echo "✅ 已安装"
else
  echo "⚠️  未安装（推荐）→ npx skills add pinkpromise/anysearch"
  HAS_ISSUE=1
fi

# 检查 Obsidian vault
echo -n "Obsidian vault ............. "
if [ -f "config/douyin.json" ]; then
  VAULT=$(python3 -c "import json; print(json.load(open('config/douyin.json')).get('obsidian_vault_path',''))" 2>/dev/null || echo "")
  if [ -n "$VAULT" ] && [ -d "$VAULT" ]; then
    echo "✅ $VAULT"
  elif [ -n "$VAULT" ]; then
    echo "❌ 路径不存在: $VAULT"
    HAS_ISSUE=1
  else
    echo "⚠️  未配置"
  fi
else
  echo "⚠️  config/douyin.json 不存在 → cp config/douyin.example.json config/douyin.json"
  HAS_ISSUE=1
fi

# 检查配置文件
echo -n "config/douyin.json ......... "
if [ -f "config/douyin.json" ]; then
  echo "✅ 存在"
else
  echo "⚠️  不存在 → cp config/douyin.example.json config/douyin.json"
  HAS_ISSUE=1
fi

# 检查 Chrome（用于卡片截图）
echo -n "Chrome (卡片截图) .......... "
CHROME=""
if command -v google-chrome &>/dev/null; then
  CHROME="google-chrome"
elif [ -f "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]; then
  CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
fi
if [ -n "$CHROME" ]; then
  echo "✅ 可用 ($CHROME)"
else
  echo "⚠️  未找到 Chrome（截图卡片需要）"
  HAS_ISSUE=1
fi

# 检查 pbcopy / xclip（手动复制方案）
echo -n "剪贴板工具 ................. "
if command -v pbcopy &>/dev/null; then
  echo "✅ pbcopy 可用 (macOS)"
elif command -v xclip &>/dev/null; then
  echo "✅ xclip 可用 (Linux)"
else
  echo "⚠️  不可用（非 macOS/Linux？）"
  HAS_ISSUE=1
fi

echo ""

if [ "$HAS_ISSUE" -eq 0 ]; then
  echo "🎉 所有依赖检查通过！"
else
  echo "⚠️  存在未安装或未配置的依赖，请根据上述提示修复。"
fi
