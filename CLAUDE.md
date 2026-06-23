# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

A Claude Code skill for Douyin (抖音) image-text note creation workflow. It covers the full lifecycle: 爆款拆解 (viral deconstruction) → 选题 (topic discovery) → 调研 (research) → 卡片化写作 (card-based writing) → 生成标签 (tag generation) → 生成文字卡片图 (text card image generation) → 打磨 (polishing) → 输出内容包 (output package) → DraftPush 同步 (sync & publish).

This is **not** a traditional codebase with build/test commands. It's a skill definition that instructs AI agents how to help users create and publish Douyin image-text notes (图文).

## Key Difference from XHS

Douyin image-text notes are fundamentally different from Xiaohongshu:
- Content lives ON images (text cards), not in a body text field
- Users swipe LEFT through cards, not scroll through text
- Each card is 1080×1440px (3:4) with text rendered as HTML/CSS
- Description field is ≤200 chars (summary + tags), not the body
- Tags use `#话题` format (single-sided #, unlike XHS `#话题#`)
- 3-5 tags (vs 5-10 for XHS)
- Title ≤30 chars (vs ≤20 for XHS)
- Style: 干货分享/知识科普/观点输出 (vs 种草/测评/攻略)

## Architecture

**SKILL.md** is the entry point. It defines:
- Frontmatter metadata (name, description, triggers, allowed-tools)
- Intent routing (9 routes based on user input type)
- Two execution modes: 全自动 (unattended) vs 半自动 (interactive with confirmation checkpoints)
- The 9-step workflow overview with pointers to reference docs
- Step status markers (`✅ 步骤 N：步骤名 — 结果`)
- De-AI-flavor checking (4-round scan)

**references/** contains detailed instructions for each workflow phase:
- `douyin-inspiration.md` — Topic discovery + viral deconstruction (3-mode scanning), connectivity cache
- `douyin-research.md` — Research phase: competitor analysis, material collection, structured material packages
- `douyin-writing.md` — Card-based writing: 6 content types, card structure design, title formulas, description writing
- `douyin-cards.md` — Text card image generation: specs, templates, screenshot workflow, quality checks
- `douyin-tools.md` — Enhancement tools: title generator, tag recommender, card health report, opening card generator, card style guide
- `douyin-publishing.md` — Publishing + review: DraftPush auto-sync, data tracking (1h/24h/72h/7d), review report format
- `douyin-setup.md` — Setup assistant: 9-step guided configuration, auto-validation logic, config status report

**templates/** contains 4 text card HTML templates with inline styles:
- `card-clean.html` — white background, clean, professional (tutorials, knowledge)
- `card-dark.html` — dark background, tech feel (AI, career, opinions)
- `card-gradient.html` — purple-pink gradient, modern (lifestyle, tools)
- `card-title.html` — dark gradient, big centered title (first card ONLY)

All templates: 1080×1440px (3:4 ratio), inline styles only, variable support (`{{title}}`, `{{content}}`, `{{page}}`, `{{total}}`).

**scripts/** contains automation scripts:
- `douyin-check-deps.sh` — one-click dependency check (anysearch, Obsidian vault, Chrome, clipboard)
- `douyin-generate-cards.sh` — batch card PNG generation via Chrome headless screenshot

## Key Constraints

- **One conversation, one note** — refuse if user tries to start a second note in the same conversation
- 半自动 mode pauses at key checkpoints: viral deconstruction confirmation, topic selection, card outline review, card content review, title selection, card style confirmation, publish confirmation
- 全自動 mode never asks, auto-decides, skips failed steps and reports at the end
- All card images use HTML inline styles, designed for Chrome headless screenshots
- Every card MUST be 1080×1440px (3:4), max 150 chars per card
- Tags use `#话题` format (Douyin convention, single-sided #)
- Title MUST be ≤30 characters
- Description (描述栏) MUST be ≤200 characters
- Card count: 3-35 allowed, 5-10 recommended

## Configuration

```bash
cp config/douyin.example.json config/douyin.json  # then fill in your settings
```

Config file lookup order (first match wins):
1. `{current_project}/config/douyin.json` — user's project directory
2. `{skill_dir}/config/douyin.json` — skill installation directory

The config file contains secrets and is gitignored. Key fields:
- `author` — Douyin nickname
- `obsidian_vault_path` — Obsidian vault path for material library (optional)
- `obsidian素材库_folder` — folder name in vault (default: "13-抖音")
- `default_style` — default content style (干货/知识科普/观点输出/清单合集/对比测评/故事叙事)
- `card_style` — default card template (clean/dark/gradient)
- `max_cards` — max card count (default: 10)
- `chars_per_card` — max chars per card (default: 150)
- `default_tags_count` — default tag count (default: 5)
- `agnes_api_key` — Agnes AI API key for card image generation (optional, priority 1)
- `sensenova_api_key` — SenseNova API key for card image generation (optional, fallback)
- `image_api_keys` — ordered list of image generation providers with fallback priority
- `draftpush` — DraftPush Chrome extension integration (optional): `enabled` (bool) + `sync_dir` (path)
- `proxy` — proxy config object with `http` and `https` fields

## Dependencies

- **Required**: None — core writing/polishing works out of the box
- **Recommended**: anysearch skill (`npx skills add pinkpromise/anysearch`) — for viral deconstruction and topic discovery
- **Recommended**: Chrome/Chromium — for card PNG generation via headless screenshot
- **Optional**: DraftPush Chrome extension — for auto-sync to Douyin drafts
- **Optional**: Obsidian — for persistent material library
- **Optional**: Agnes AI API / SenseNova API — for AI-generated card images

## Modifying the Skill

When editing SKILL.md or reference files:
- Keep SKILL.md concise; detailed content goes in references/
- Follow the existing frontmatter format (name, description, allowed-tools)
- Reference files should be self-contained — the agent reads them independently
- Use imperative form, explain the "why" not just the "what"
- Do NOT import or depend on xhs-workflow files — this project is fully independent
