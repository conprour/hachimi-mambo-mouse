# 哈基米曼波鼠鼠 · Hachimi Mambo Mouse

鼠标停一停，听鼠鼠比划着讲道理。想看它拍手、踢腿、交叉步再张开双臂？在 Mac 上点它一下，就能看完整的一支舞。

| 想怎么玩 | 下载 | 适用环境 |
| --- | --- | --- |
| 悬停讲道理，单击跳完整舞蹈 | [Mac 独立版 5.0](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/mac/Shushu-Mac-5.0.zip) | Apple 芯片 Mac，macOS 13 或更高版本 |
| 让鼠鼠陪你在 Codex 里工作，随时切换四种悬停动作 | [Codex 四版合集](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/codex/Shushu-Codex.zip) | 支持自定义桌宠的 Codex 桌面客户端 |

两种桌宠可以独立使用。Mac 目录只提供最新的 5.0 版，Codex 四版可以同时安装。

## Mac 独立版 5.0

[查看跳舞同步对照视频](previews/mac-dance.mp4) · 左边是原 GIF，右边是桌宠。完整舞蹈沿用原片的 167 帧和每一帧的时长，共 11.14 秒。原图边缘裁掉的脚和部分指尖做了补全。

### 安装与启动

1. 如果旧版正在运行，先右键单击鼠鼠，选择 **退出鼠鼠**。
2. 下载并解压 `Shushu-Mac-5.0.zip`，把 **鼠鼠原舞版.app** 拖到「应用程序」。
3. 双击应用。鼠鼠会出现在桌面右下角，可以拖到喜欢的位置。它没有单独的 Dock 图标，也不需要打开 Codex。

应用采用本地签名，未经过 Apple 公证。如果 macOS 拦截首次启动，请先核实来源和下方的校验值。确认信任后，可在「系统设置 → 隐私与安全性」中查看该应用的打开选项。

### 鼠鼠怎么玩

| 操作 | 效果 |
| --- | --- |
| 鼠标悬停 | 从单手比划过渡到双手摊开、指尖轻捏，移开后恢复待机 |
| 单击 | 跳一支完整的舞。跳舞中再次单击可停止 |
| 跳舞时移开鼠标 | 继续跳完。结束时鼠标还在鼠鼠身上就接着讲道理，移开了就休息 |
| 按住拖动 | 移动桌宠，松开后留在新位置 |
| 右键 → 循环跳舞 | 连续播放，再选一次取消循环 |
| 右键 → 切换大小 | 在标准和小号之间切换 |
| 右键 → 退出鼠鼠 | 关闭应用。下次从「应用程序」重新启动 |

按住 **Control** 再单击也能打开菜单。菜单还可以直接选择讲道理、跳一支舞、休息、打招呼、蹦一下、摊手、打拍子、仔细看和泄气。

## Codex 内置桌宠

四版的区别在于**鼠标悬停时的动作**。喜欢先单手比划、再双手摊开的演讲动作，选「鼠鼠·单手到双手」。

| 鼠鼠 | 鼠鼠·讲道理 | 鼠鼠·演讲版 | 鼠鼠·单手到双手 |
| :---: | :---: | :---: | :---: |
| ![原地蹦跳](previews/shushu.gif) | ![单手讲道理](previews/shushu-talk.gif) | ![双手演讲](previews/shushu-speech.gif) | ![单手转双手](previews/shushu-lecture.gif) |
| 原地蹦跳 | 张嘴、竖起手指再摊手 | 双手在胸前轻捏，向外摊开再收回 | 先单手比划，再摊开双手、轻捏指尖 |
| [shushu](codex/shushu/) | [shushu-talk](codex/shushu-talk/) | [shushu-speech](codex/shushu-speech/) | [shushu-lecture](codex/shushu-lecture/) |

四版共用[工作时的舞步](previews/working.gif)。Codex 根据工作状态切换动作，悬停动作用 5 帧表现。要单击播放 11.14 秒的原舞或循环跳舞，请使用 Mac 独立版。

### 安装与切换

1. 解压 `Shushu-Codex.zip`。也可以直接从仓库的 [codex 目录](codex/) 取出上表中想用的文件夹。
2. 在 Mac 的访达按 **⌘⇧G**，输入 `~/.codex/pets/`。如果没有这个目录，在终端执行 `mkdir -p ~/.codex/pets` 后重新打开。自定义了 `CODEX_HOME` 的用户请使用该目录下的 `pets` 文件夹。
3. 把整个 `shushu`、`shushu-talk`、`shushu-speech`、`shushu-lecture` 文件夹放进去。只装其中一个也可以。若已有同名的自定义版本，请先备份。
4. 完全退出并重新打开 Codex。在设置中找到「桌宠 / Pets」，打开桌宠显示，选择表格里的中文名称。以后在同一个选择器中切换即可。

**找不到鼠鼠？** 检查文件层级。以「鼠鼠·单手到双手」为例，目录应该是这样：

```text
~/.codex/pets/
└── shushu-lecture/
    ├── pet.json
    └── spritesheet.webp
```

如果中间多了一层 `Shushu-Codex`，把四个版本文件夹移到 `pets` 下面。若客户端没有桌宠选项，请确认当前版本支持自定义桌宠。

**卸载某一版** 时，先在 Codex 切换到另一只桌宠或关闭显示，再移走对应的版本文件夹，重启客户端即可。其余版本不受影响。

## 校验与源码

两个下载包的 SHA-256 值见 [SHA256SUMS](SHA256SUMS)。下载单个压缩包后，可在下载目录执行 `shasum -a 256 文件名.zip` 并逐字比对。下载整个仓库后，在仓库根目录运行以下命令可以同时检查两个包。

```sh
shasum -a 256 -c SHA256SUMS
```

[Mac 5.0 的 Swift 源码](mac/src/) 包含桌宠交互和舞蹈渲染。动画资源随应用打包。若要本地重新编译，安装 Xcode 命令行工具后，在仓库根目录执行以下命令。脚本会在 `mac/build/` 下解压资源、编译、签名并检查交互，不会替换「应用程序」中的桌宠。

```sh
bash mac/build.sh
```
