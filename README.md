# Resolume Arena 6 简体中文汉化

> 给 **Resolume Arena 6** 补上一套完整的简体中文界面。不改程序本体、不打补丁、不注入 dylib，
> 只替换官方内置的语言资源文件，随时可一键还原。

![Resolume Arena 6 中文界面](docs/images/preview.png)

## 特性

- **760 条界面字符串全部重译**（官方自带的 `简体字.txt` 繁简混杂、机翻痕迹重，本项目整体重做）
- 统一 VJ 术语：合成 / 转盘 / 图层 / 列 / 片段 / 特效 / 遮罩 / 切片 / 光域 …（见 [术语表](docs/术语表.md)）
- 底部**悬停帮助面板**也译成中文
- 中文字体指定 PingFang SC / 微软雅黑，不出方框
- **macOS** 与 **Windows** 双平台一键安装脚本，自动备份、自动还原
- 附带「界面放大」脚本（Resolume 6 没有字号设置，只能靠屏幕缩放放大 UI）

## 安装

完整图文说明见 **[docs/使用说明.md](docs/使用说明.md)**，下面是速览：

### macOS

```bash
# 双击也可
./macos/install.command
./macos/uninstall.command      # 还原英文
./macos/display-scale/scale.command   # 界面放大 1.25x / 1.33x / 还原
```

备份位置 `~/Library/Application Support/ResolumeZhBackup/`。

### Windows

双击 `windows\安装汉化.bat`（会请求管理员权限），还原用 `windows\恢复英文.bat`。

备份位置 `%LOCALAPPDATA%\ResolumeZh\backup\`。

## 原理

Resolume 6 的界面文字来自程序目录下的两个资源文件：

```
Resolume Arena 6/
└── docs/
    ├── gui/    English.txt, 简体字.txt, Deutsch.txt, …   # "英文原文"="译文"
    └── help/   English.xml, 简体字.xml, …                # 悬停帮助
```

启动时程序按系统语言挑文件，找不到就回落到 `English.txt`。本项目把 `English.txt`
（以及语言菜单里的 `简体字.txt`）替换为重译版本，帮助面板同理替换 `English.xml`。
全部操作都在 `docs/` 目录内，**程序二进制、授权逻辑、渲染管线一律不动**。

> 附带结论：语言文件里只有字体族（`FontToRenderThisLanguageInOSX`）和基线偏移
> （`FontToRenderBaseHeightOSX`）两项，**没有字号**，实测把基线偏移改到 2.0 字号也不变，
> 程序内也没有 DPI / 缩放参数 —— 所以"界面字太小"只能靠显示器缩放解决。

## 仓库结构

```
.
├── macos/
│   ├── install.command          # 安装
│   ├── uninstall.command        # 还原
│   ├── display-scale/scale.command
│   ├── fix-preview-hidpi.command   # Retina 下预览四分屏的修复
│   └── tools/setmode.swift      # 切换分辨率的小工具（源码，产物不入库）
├── windows/
│   ├── 安装汉化.bat / 恢复英文.bat
│   └── scripts/*.ps1
├── translations/
│   ├── gui/zh-CN.txt            # 界面翻译（唯一源文件）
│   └── help/zh-CN.xml           # 帮助面板翻译
├── docs/
│   ├── 使用说明.md / 术语表.md
│   └── images/
└── scripts/
    ├── build-dmg.sh             # 打包 macOS DMG
    ├── build-windows-zip.sh     # 打包 Windows zip
    └── build-setmode.sh
```

## 构建发行包

```bash
./scripts/build-dmg.sh          # → dist/ResolumeArena6-zh-CN.dmg
./scripts/build-windows-zip.sh  # → dist/ResolumeArena6-zh-CN-Windows.zip
```

发行包内容与仓库文件一致，只是把 ASCII 文件名换成了中文（`install.command` → `安装汉化.command`）。
产物在 `dist/`，已被 `.gitignore` 忽略；正式版本见 GitHub Releases。

## 注意

- 升级 / 重装 Resolume 会覆盖 `docs/`，汉化会失效，重跑一次安装脚本即可。
- 兼容 Resolume Arena **6.x**（语言文件格式一致）；7.x 未验证。
- 合成名、文件名、第三方插件名、日志等动态文本不走翻译表，仍显示英文，属正常现象。

## 免责声明

本项目与 Resolume（Resolume B.V.）没有任何隶属关系，也未获得其背书。
仓库中仅包含翻译文本与安装脚本，**不包含 Resolume 的任何程序文件**；
请在已合法安装并授权的 Resolume 上使用。Resolume、Arena、Avenue 等名称归其各自所有者。

## 许可

脚本与文档以 [MIT](LICENSE) 许可发布；翻译文本可按同样条款自由使用、修改、再分发。
