# AGENTS.md

## 项目概述

《重新发明农历》系列文章（GitHub：`LoveDaisy/reinvent-nongli`）的写作与研究工程：以现代视角从日月观测数据出发重新推导历法，包含各章导演剪辑版正文、配图、MATLAB 计算/绘图脚本与说明文档。

本仓位于 `~/Codes/Writing-Lab/日月运行与历法/`，通过软链 `Projects/日月运行与历法` 接入主 Obsidian vault，并作为 Wonderloom 网站 `calendar` 系列的唯一可编辑正文源单向同步上线。跨仓写作规范见 `~/Virtual-Jiajie/Jiajie-Knowledge/WRITING-WORKFLOW.md`。

## 目录规范

```text
.
├── README.md                  # 系列目录、各章状态与脚本说明
├── AGENTS.md
├── .gitattributes             # 图片走 Git LFS
├── 01-<slug>/                 # 一章一目录（NN-kebab-slug），与 Wonderloom 同步器对齐
│   └── <中文副标题>.md          # 导演剪辑版正文（不带系列前缀，避免 Obsidian 冲突）
├── ...
├── img/                       # 系列共享成图（正文以 ../img/... 相对路径引用）
├── matlab/                    # 跨章共用的 MATLAB 计算与绘图脚本
├── docs/                      # 辅助说明文档
└── data/                      # 本地星历数据（*.xlsx / *.csv 已在 .gitignore 中排除，不入库）
```

## 正文与发布约定

- 每章正文带 YAML frontmatter：`type: directors-cut`、`status: outline | draft | published`、`summary`、`firstPublished`、`revised`、`url`（仅旧文保留原发链接）。
- 正文第一行 H1 为完整章节标题。
- 图片使用标准 Markdown 相对路径（`![alt](../img/...)`），带图注时紧接下一行（同一段落，无空行）以斜体书写：`*图注正文...*`。
- `data/*.xlsx`、`data/*.csv` 与 `scratchpad/` 不入 Git；图片等二进制走 Git LFS。
- 移动或重命名已入 Obsidian 索引的 `.md` 时注意核对反链（优先走 Obsidian CLI）。
