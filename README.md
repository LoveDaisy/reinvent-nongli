# 重新发明农历

如果对已有历法一无所知，只从日月的观测结果出发，我们能设计出怎样的日历？本系列以现代视角，从日、月、年的自然周期出发，逐步推导周期测量、置闰与天球模型。

本仓库是系列正文的唯一可编辑源，按章维护导演剪辑版，并向 [Wonderloom](https://wonderloom.space/writing/calendar/) 单向同步。正文的 `firstPublished` 记录原始发表时间，`revised` 记录修订时间，`url` 保留知乎首发地址。

## 章节目录

五章均已发表，正文与配图可直接在 GitHub 或 Obsidian 中阅读。

| 章节 | 内容 |
| --- | --- |
| [1 · 重要的自然周期](01-important-periods/重要的自然周期.md) | 从日出日落、月相与季节认识日、月、年。 |
| [2 · 测算回归年长度](02-measuring-tropical-year/测算回归年长度.md) | 多年平均、插值拟合与谱分析。 |
| [3 · 月的周期与置闰](03-synodic-month/月的周期与置闰.md) | 测量朔望月，调和月相与四季。 |
| [4 · 天体运动复杂性](04-complex-motion/天体运动复杂性.md) | 沿白道、黄道分析日月运行的速度变化。 |
| [5 · 唯象的天球模型](05-celestial-sphere/唯象的天球模型.md) | 建立天球上的运动模型，改进朔望时刻预测。 |

## 计算与绘图

[`matlab/`](matlab/) 保留 46 个 MATLAB 脚本与辅助函数。从该目录运行入口脚本，以便解析 `../data/` 和 `../img/` 相对路径；各入口默认 `config.export_image = false`，需要导出时在本地开启。

| 入口脚本 | 用途 |
| --- | --- |
| `main_sun_altitude.m`、`main_sun_transit.m`、`main_moon_phase.m` | 太阳高度、中天时刻与月相的观测曲线。 |
| `main_year_period.m`、`main_synodic.m` | 回归年与朔望月的周期估计。 |
| `main_moon_path.m`、`main_sun_path.m` | 日月轨迹与球面坐标分析。 |
| `main_complex_motion_moon.m`、`main_complex_motion_sun.m` | 日月运动速度变化与周期分析。 |
| `main_celestial_model.m` | 天球运动模型拟合与位置误差分析。 |

其余文件提供数据读取与转换、坐标转换、FFT/MUSIC 谱分析、拟合和绘图等共用功能。`read_data.m` 读取 CSV，缺失时尝试从同名 XLSX 转换。运行需自行准备相应星历数据及 MATLAB 所需工具箱。

[`img/`](img/) 保存正文配图、作者封面 `cover01-large.jpg` 至 `cover05-large.jpg` 以及三个 Mathematica `.nb` 绘图 notebook。PNG/JPG 由 Git LFS 管理，克隆后请安装 Git LFS 并运行 `git lfs pull` 获取完整图片。北京古观象台圭表照片由 Kallgan 在 Wikimedia Commons 释入公有领域，署名与原图链接见第一章图注。

[`docs/`](docs/) 保留历史研究说明，其中提到的 Python 分析工具不在本仓库内。

## 本地数据

`data/*.xlsx` 和 `data/*.csv` 为本地星历数据，已由 `.gitignore` 排除，不随仓库发布。仓库保留成图，阅读文章无需下载原始数据或运行计算脚本。
