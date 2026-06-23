# 配置助手

帮助用户完成首次配置，引导设置各项功能。

## 何时使用

- 用户说"帮我配置"
- 用户说"怎么设置"
- 用户说"配置助手"
- 用户说"检查配置"

## 配置流程

### 第 1 步：检查现有配置

检查 `config/douyin.json` 是否存在，以及哪些已配置、哪些缺失。

**配置文件查找顺序：**
1. `{当前项目}/config/douyin.json` — 项目目录优先
2. `{skill_dir}/config/douyin.json` — Skill 安装目录兜底

**检查内容：**
- 基础配置：author、default_style、card_style
- Obsidian 集成：obsidian_vault_path、obsidian素材库_folder
- 卡片配置：max_cards、chars_per_card、default_tags_count
- 代理配置：proxy
- 信源配置：topic_sources
- API Key：agnes_api_key、sensenova_api_key
- DraftPush：draftpush.enabled、draftpush.sync_dir

### 第 2 步：选择保存位置

询问用户配置文件保存位置：
- **当前项目目录**：`{项目}/config/douyin.json`（推荐）
- **Skill 目录**：skill 安装位置下的 `config/douyin.json`

### 第 3 步：基础配置

**author（作者昵称）：**
- 询问用户的抖音昵称
- 用于图文的作者标识

**default_style（默认风格）：**
- 询问用户偏好的内容风格
- 选项：干货、知识科普、观点输出、清单合集、对比测评、故事叙事

**card_style（卡片风格）：**
- 询问用户偏好的卡片模板
- 选项：clean（白底简洁）、dark（深色背景）、gradient（渐变背景）
- 默认：clean

### 第 4 步：Obsidian 集成（可选）

询问用户是否需要 Obsidian 集成：
- 用户说"是"：
  - 询问 Obsidian Vault 路径
  - 询问素材库文件夹名称（默认「13-抖音」）
  - 创建目录结构和模板文件
- 用户说"否"：跳过

**DraftPush 集成（可选）：**

询问用户是否安装了 DraftPush Chrome 扩展：
- 「你是否安装了草稿推送 DraftPush Chrome 扩展？」
- 用户说"是"：设置 `draftpush.enabled = true`，`sync_dir` 默认 `"13-抖音/待同步"`
- 用户说"否"或不确定：`draftpush.enabled = false`，不做额外操作

### 第 5 步：卡片配置（可选）

**max_cards（最大卡片数）：**
- 默认 10，建议范围 8-12
- 超过 10 张可能影响完播率

**chars_per_card（每张卡片字数上限）：**
- 默认 150，建议范围 120-180
- 太少信息密度不够，太多影响阅读

**default_tags_count（默认标签数量）：**
- 默认 5，建议范围 3-5
- 抖音图文标签不宜过多

### 第 6 步：代理配置（可选）

询问用户是否需要代理：
- 用户说"是"：
  - 询问代理地址（http 和 https）
- 用户说"否"：跳过

### 第 7 步：API Key 配置（可选）

**agnes_api_key（卡片图生成，优先）：**
- 询问用户是否需要 AI 生成卡片图
- 用户说"是"：询问 Agnes API Key
- 用户说"否"：跳过（会使用 Chrome 截图）

**sensenova_api_key（卡片图生成，备选）：**
- 如果用户配置了 Agnes，询问是否还需要 SenseNova 备用
- 「Agnes 偶尔会失败，要不要配置一个 SenseNova 备用 Key？失败时自动切换」
- 用户说"是"：询问 SenseNova API Key
- 用户说"否"或没配置 Agnes：跳过

> 卡片图生成优先级：Agnes → SenseNova → Chrome 无头截图 → 跳过。详见 `references/douyin-publishing.md`。

### 第 8 步：确认配置

展示配置摘要，让用户确认：

```
📋 配置摘要

基础配置：
- 作者昵称：你的抖音昵称
- 默认风格：干货
- 卡片风格：白底简洁

卡片配置：
- 最大卡片数：10
- 每张字数上限：150
- 默认标签数：5

Obsidian 集成：
- Vault 路径：/path/to/your/obsidian/vault
- 素材库文件夹：13-抖音

DraftPush：
- 启用：是
- 同步目录：13-抖音/待同步

代理配置：未配置

API Key：
- Agnes：未配置
- SenseNova：未配置

确认保存？[Y/n]
```

### 第 9 步：保存配置

保存到 `config/douyin.json`，并提示配置完成。

## 配置状态检查表

```
📋 配置状态检查

| 功能 | 状态 | 配置项 |
|------|------|--------|
| 写卡片、打磨 | ✅ 可用 | 无需配置 |
| 爆款拆解 | ✅ 可用 | anysearch 已安装 |
| 文字卡片图生成 | ✅ 可用 | Chrome 截图（默认） |
| DraftPush 同步 | ⚠️ 需配置 | draftpush.enabled |
| Obsidian 素材库 | ⚠️ 需配置 | obsidian_vault_path |
| AI 生成卡片图 | ⚠️ 需配置 | agnes_api_key（优先）/ sensenova_api_key（备选） |
| 代理访问 | ⚠️ 需配置 | proxy |
```

### AI 自动验证逻辑

用户说"帮我配置"或"检查配置"时，AI 必须执行以下自动检测并输出实时状态报告：

**检测步骤：**

1. **配置文件检测**：
   ```bash
   test -f config/douyin.json && echo "✅ 配置文件存在" || echo "❌ 配置文件不存在，需要创建"
   ```

2. **anysearch 检测**：
   ```bash
   if [ -d "$HOME/.agents/skills/anysearch" ] || [ -d "./.agents/skills/anysearch" ]; then
     echo "✅ anysearch 已安装"
   else
     echo "⚠️ anysearch 未安装（推荐）: npx skills add pinkpromise/anysearch"
   fi
   ```

3. **Chrome 检测（卡片截图）**：
   ```bash
   CHROME=$(which google-chrome 2>/dev/null || echo "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
   test -x "$CHROME" && echo "✅ Chrome 可用" || echo "⚠️ Chrome 不可用，卡片截图需手动"
   ```

4. **Obsidian Vault 路径检测**：
   从 `config/douyin.json` 读取 `obsidian_vault_path`：
   - 如果为空 → ⚠️ 未设置
   - 如果有值但路径不存在 → ❌ 路径无效
   - 如果有值且路径存在 → ✅ 可用

5. **依赖检查脚本**（如果存在）：
   ```bash
   bash scripts/douyin-check-deps.sh
   ```

**输出格式 — 实时配置状态报告：**

```
📋 配置状态报告

┌─────────────────────────────────────────────────┐
│ 功能              状态      说明                  │
├─────────────────────────────────────────────────┤
│ ✅ 写卡片/打磨     开箱即用  无需任何配置            │
│ ✅ 爆款拆解        已就绪    anysearch 已安装        │
│ ✅ 卡片图生成      已就绪    Chrome 可用             │
│ ❌ DraftPush 同步  未启用    draftpush.enabled=false │
│ ⚠️ 素材库          未配置    obsidian_vault_path 为空  │
│ ⚠️ AI 卡片图       未配置    agnes_api_key 为空       │
└─────────────────────────────────────────────────┘

下一步建议：
1. 如需自动同步：安装 DraftPush 扩展并开启 draftpush.enabled
2. 如需 Obsidian 素材库：设置 obsidian_vault_path
```

**配置状态标记规则：**
- ✅ 已就绪：功能可用，配置完整
- ⚠️ 可选未配置：功能可选但未配置，不影响核心使用
- ❌ 不可用：必要依赖缺失，功能无法使用

## 配置文件示例

```json
{
  "author": "你的抖音昵称",
  "obsidian_vault_path": "/path/to/your/obsidian/vault",
  "obsidian素材库_folder": "13-抖音",
  "default_style": "干货",
  "card_style": "clean",
  "max_cards": 10,
  "chars_per_card": 150,
  "default_tags_count": 5,
  "anysearch_platforms": ["douyin"],
  "proxy": {
    "http": "",
    "https": ""
  },
  "topic_sources": {
    "tech": ["抖音热榜", "知乎热榜", "微博热搜"],
    "knowledge": ["抖音知识区", "B站热门", "得到"],
    "lifestyle": ["抖音生活区", "小红书热搜", "微博热搜"],
    "career": ["抖音职场区", "脉脉", "LinkedIn"]
  },
  "agnes_api_key": "",
  "sensenova_api_key": "",
  "image_api_keys": [
    { "provider": "agnes", "key_field": "agnes_api_key" },
    { "provider": "sensenova", "key_field": "sensenova_api_key" }
  ],
  "output_dir": "output",
  "draftpush": {
    "enabled": false,
    "sync_dir": "13-抖音/待同步"
  }
}
```

## 配置验证

配置完成后，验证各项功能是否正常：

| 功能 | 验证命令 | 预期结果 |
|------|---------|---------|
| anysearch | 调用 anysearch skill 搜索 | 返回搜索结果 |
| Chrome 截图 | `bash scripts/douyin-generate-cards.sh` | 生成 PNG 卡片图 |
| Obsidian | 检查 Vault 路径是否存在 | 目录存在 |
| 代理 | `curl -x {proxy} https://google.com` | 能访问 |

## 常见问题

### Q: 配置文件在哪里？

配置文件支持两个位置（当前目录优先）：
1. `{当前项目}/config/douyin.json`
2. `{skill_dir}/config/douyin.json`

### Q: 如何修改配置？

直接编辑 `config/douyin.json` 文件，或重新运行配置助手。

### Q: 配置文件会泄露吗？

不会。`config/douyin.json` 已在 `.gitignore` 中排除，不会提交到 Git。

### Q: 和 xhs-workflow 共用 API Key 吗？

可以。`douyin.example.json` 中 `agnes_api_key` 和 `sensenova_api_key` 字段名与 xhs-workflow 一致，可以共用同一套 Key。同样可以共用同一个 Obsidian vault 路径。

### Q: 如何生成文字卡片图？

默认使用 Chrome 无头截图。在浏览器中打开 HTML 文件，截图保存即可。也可以配置 Agnes/SenseNova API 进行 AI 生成。

### Q: DraftPush 同步怎么用？

1. 安装 [DraftPush](https://github.com/jovian-zhibai/draftpush) Chrome 扩展
2. 在配置中开启 `draftpush.enabled: true`
3. Skill 写完卡片后，图片自动出现在扩展面板，一键推送

### Q: Obsidian 集成是什么？

将爆款素材库存储在 Obsidian Vault 中，支持可视化浏览和知识积累。存储在 `13-抖音/` 目录下，与小红书（`12-小红书/`）同级但独立。
