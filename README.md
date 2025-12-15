# asset-pack

一款面向“素材投放 / 内容运营 / 前端资源”的 **批量图片处理命令行工具**：在保持观感的前提下，自动完成 **缩放 + 压缩到目标体积 + 输出报告**，并对 PNG 截图/图标做了保真策略（不糊、不脏边）。

* ✅ 兼容 macOS 自带 Bash 3.2（无需升级 Bash）
* ✅ 依赖极少：只需要 ImageMagick（`magick`）
* ✅ 照片类支持“压到指定 KB”（自动寻找合适质量）
* ✅ PNG 截图/图标（透明/颜色少）默认保持 PNG（避免边缘发灰/发糊）
* ✅ 支持并行处理、保持目录结构、生成 `report.csv` / `report.json` / `report.html`

---

## 安装

### 依赖：ImageMagick

macOS：

```bash
brew install imagemagick
```

### 安装 asset-pack

```bash
git clone <your-repo-url> asset-pack
cd asset-pack
bash scripts/install.sh
```

安装完成后：

```bash
asset-pack --help
```

说明：安装脚本会同时安装内置资源（`presets/`、`templates/`），用于 `preset list/show`、`config init`、`report.html` 等功能。

如果你在仓库里直接运行脚本遇到 `permission denied`，可以用：

```bash
bash bin/asset-pack --help
```

---

## 快速开始

默认输入 `./in`，默认输出 `./out`。也可以显式指定 `--in/--out`。

### 1) Web/H5 通用（内置 preset：`web`）

```bash
asset-pack --in ./in --out ./out --preset web
```

### 2) 微信投放（内置 preset：`wechat`）

```bash
asset-pack --in ./in --out ./out --preset wechat
```

### 3) 海报投放 700×1200（内置 preset：`poster-700x1200`）

```bash
asset-pack --in ./in --out ./out --preset poster-700x1200
```

### 4) 照片输出 WebP/AVIF（CLI 覆盖 preset）

```bash
asset-pack --in ./in --out ./out --preset web --format webp --kb 220
```

### 5) 只看计划不生成（dry-run）

```bash
asset-pack --in ./in --out ./out --preset web --dry-run
```

---

## 命令一览

* `asset-pack [pack] [options]`：批量处理（`pack` 可省略）
* `asset-pack preset <list|show|validate>`：预设管理
* `asset-pack config <init|show>`：配置文件
* `asset-pack doctor`：环境检查
* `asset-pack report open [--out DIR]`：打开 `report.html`（macOS）

---

## pack 参数说明

支持输入格式：`jpg/jpeg/png/webp/heic/heif/tif/tiff`（大小写不敏感）。

* `--in DIR`：输入目录（递归处理）
* `--out DIR`：输出目录（保持目录结构）
* `--preset NAME|PATH`：预设 id 或 preset JSON 路径（见下方）
* `--config PATH`：配置文件路径（默认：优先 `./.assetpackrc`，否则 `~/.assetpackrc`）
* `--no-config`：忽略配置文件
* `--max / --maxw / --maxh`：最大宽高（等比缩放，不拉伸）
* `--kb`：照片类目标体积（KB）
* `--format`：照片输出格式（`jpg|webp|avif`）
* `--parallel`：并行数（默认 4）
* `--report`：`none|csv|json|html|all`（默认 `all`）
* `--open-report`：处理完自动打开 `report.html`（macOS）
* `--strict`：存在超限文件则退出码为 1（适合 CI/卡点）
* `--dry-run`：只打印计划，不生成文件

---

## 配置文件（.assetpackrc）

你可以把常用策略固化成配置文件，避免每次敲一堆参数：

```bash
asset-pack config init     # 在当前目录生成 .assetpackrc
asset-pack config show     # 查看合并后的生效配置（preset + config + CLI）
```

配置文件字段可参考 `templates/config.assetpackrc.json`。常用字段：

* `preset`：默认使用的 preset id
* `maxWidth` / `maxHeight` / `parallel`
* `photo.format` / `photo.targetKB`
* `png.policy` / `png.colorThreshold` / `png.maxKB`
* `strict` / `report`

---

## 预设（preset）

### 内置 preset

```bash
asset-pack preset list
```

当前仓库内置（见 `presets/`）：

* `web`：Web/H5 通用（最大边 1600，照片<=320KB）
* `wechat`：微信投放（最大边 1920，照片<=500KB）
* `poster-700x1200`：海报 700×1200（照片<=300KB）

### 自定义 preset（推荐）

preset 的查找顺序：

1. `--preset` 传入的 JSON 文件路径
2. 项目内：`./.asset-pack/presets/<id>.json`
3. 用户级：`~/.asset-pack/presets/<id>.json`
4. 内置：`presets/<id>.json`

示例：把 `presets/web.json` 拷贝到 `~/.asset-pack/presets/web.json` 后改一份自己的策略即可。

查看/校验：

```bash
asset-pack preset show web
asset-pack preset validate ./your-preset.json
```

---

## 输出与报告

工具会在输出目录生成：

* `report.csv`：表格统计（适合用 Excel/Numbers 打开）
* `report.json`：结构化数据（适合二次加工/上传）
* `report.html`：可视化报告（本地打开）

可以用 `--report none|csv|json|html|all` 控制生成哪些文件。

`report.csv` 字段：

* `file`：相对路径
* `type`：`photo` / `png` / `png_screenshot`
* `origin_kb` / `output_kb`：压缩前后体积
* `saved_pct`：节省百分比
* `quality`：最终照片质量（PNG 为 `NA`）
* `format`：输出格式
* `status`：`ok` / `warn`
* `overLimit`：是否超限（`true/false`）

打开报告（macOS）：

```bash
asset-pack report open --out ./out
```

---

## PNG 处理策略（非常重要）

PNG 分两类：

1. **截图/UI/图标**（透明通道 或 颜色少）

   * 默认保持 PNG，只做缩放 + 无损压缩，避免边缘发灰/发糊
2. **非截图型 PNG（更像照片）**

   * 默认也保持 PNG（安全），做缩放 + 无损压缩

策略由 `png.policy` 控制：

* `keep`：始终保持 PNG（默认）
* `auto`：截图保持 PNG；非截图允许转照片格式（更省体积）
* `force-webp`：强制 PNG 转 WebP（更激进）

阈值可调：

* `png.colorThreshold`：颜色数 ≤ 阈值更像截图/图标（默认 256）

---

## 常见问题

### 1) 为什么有些 PNG 没压到指定 KB？

`--kb` 仅对“照片类”（JPG/HEIC 等）生效；PNG 默认优先保真（尤其透明图）。如需更小体积，建议对 PNG 使用 `png.policy=auto/force-webp`（通过 preset 或 config 配置）。

### 2) 处理很慢怎么办？

加大并行：

```bash
asset-pack --in ./in --out ./out --preset web --parallel 8
```

### 3) 为什么输出图片方向变了？

工具默认会 `-auto-orient`，以修正手机拍摄的 EXIF 方向信息，这是预期行为。

### 4) 如何确认环境依赖齐全？

```bash
asset-pack doctor
```

---

## License

MIT
