# 文字卡片图生成

将卡片内容生成为 HTML 文字卡片，再通过截图转为 PNG 图片。抖音图文的全部内容都在图片上。

## 设计规范

### 基础规格

- **尺寸**：1080 × 1440 px（3:4 竖版）
- **格式**：PNG（无损）
- **字体**：系统默认中文字体栈
- **样式**：纯内联 CSS，无外部引用

### 字体栈

```
-apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', sans-serif
```

### 配色方案

| 模板 | 背景 | 主文字 | 辅助文字 | 适用内容 |
|------|------|--------|---------|---------|
| 白底简洁 | #FFFFFF | #1A1A1A | #999 | 干货教程、知识科普 |
| 深色背景 | #1A1A1A | #FFFFFF | rgba(255,255,255,0.3) | 科技、职场、观点 |
| 渐变背景 | 紫粉渐变 | #FFFFFF | rgba(255,255,255,0.4) | 生活技巧、工具推荐 |
| 标题卡 | 暗黑渐变 | #FFFFFF | rgba(255,255,255,0.4) | 第一张卡片专用 |

## 生成流程

### 第 1 步：选择模板

根据内容类型自动或手动选择模板：

| 内容类型 | 推荐模板 |
|---------|---------|
| 干货分享、教程 | 白底简洁 (card-clean.html) |
| 科技、AI、职场 | 深色背景 (card-dark.html) |
| 生活技巧、效率工具 | 渐变背景 (card-gradient.html) |
| 所有类型的第一张 | 标题卡 (card-title.html) |

**半自动：** 列出模板选项让用户选择
**全自动：** 根据内容类型自动匹配

### 第 2 步：生成 HTML

为每张卡片生成独立的 HTML 文件，替换模板变量：

- `{{title}}` → 卡片标题
- `{{content}}` → 卡片正文内容
- `{{page}}` → 当前页码（如 "01"）
- `{{total}}` → 总页数（如 "06"）

**输出目录结构：**

```
output/{日期-标题}/
├── slide-01.html    # 标题卡
├── slide-02.html    # 引入卡
├── slide-03.html    # 正文卡
├── slide-04.html    # 正文卡
├── slide-05.html    # 正文卡
├── slide-06.html    # 结尾卡
└── ...
```

### 第 3 步：截图生成 PNG

按优先级选择截图方式：

**优先级 1：Agnes API 文生图**
- 条件：`agnes_api_key` 已配置
- 调用 Agnes API 生成精美卡片图
- 失败时自动切换到下一优先级

**优先级 2：SenseNova API 文生图**
- 条件：`sensenova_api_key` 已配置
- Agnes 失败时自动切换
- 失败时自动切换到下一优先级

**优先级 3：Chrome 无头截图**
- 条件：Chrome 浏览器已安装
- 使用 Chrome headless 模式截图
- 兼容 macOS 和 Linux

```bash
# macOS
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

# Linux
CHROME=$(which google-chrome || which google-chrome-stable)

# 截图命令
"$CHROME" --headless=new --screenshot=slide-01.png \
  --window-size=1080,1440 --default-background-color=0 \
  "file:///absolute/path/to/slide-01.html"
```

**优先级 4：跳过**
- Chrome 也不可用时
- 提示用户手动截图

**批量生成：**

```bash
bash scripts/douyin-generate-cards.sh output/{日期-标题}/ output/{日期-标题}/
```

### 第 4 步：检查卡片质量

生成后检查每张卡片：

- [ ] 文字是否完整显示（没有截断）
- [ ] 字号、间距是否合适
- [ ] 配色是否协调
- [ ] 页码是否正确
- [ ] 文字量是否在 100-150 字

## 卡片设计原则

### 文字层级

- **标题**：48px，加粗，位于卡片上方 80px 处
- **正文**：36px，行高 1.8，舒适阅读
- **页码**：24px，灰色，位于左下角
- **品牌标识**：24px，「抖音图文」位于右下角

### 留白与排版

- 水平内边距：80px
- 标题区：顶部 80px，高度约 140px
- 分隔线：标题下方，宽 60px
- 正文区：从 260px 开始，到底部 140px 结束
- 实际正文可用高度约 1040px，可容纳约 15-18 行文字

### 文字量控制

| 卡片类型 | 建议字数 | 上限 |
|---------|---------|------|
| 标题卡 | 标题 ≤30 字 + 副标题 ≤20 字 | 50 字 |
| 引入卡 | 100-120 字 | 150 字 |
| 正文卡 | 100-150 字 | 150 字 |
| 结尾卡 | 80-100 字 | 120 字 |

## 常见问题

### Q: 卡片文字被截断了怎么办？

减少文字量，或调整 `{{content}}` 的分段方式。每张卡片正文不超过 150 字。

### Q: Chrome 截图字体不一致？

使用系统默认字体栈，涵盖 macOS 和 Windows 常用中文字体。不同系统的字体渲染略有差异，但不影响观感。

### Q: 可以自定义模板吗？

可以。参考 `templates/` 下的现有模板，新建 HTML 文件，保持：
- 1080 × 1440 尺寸
- 纯内联样式
- `{{title}}` `{{content}}` `{{page}}` `{{total}}` 占位符
