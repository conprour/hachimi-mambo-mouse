# 哈基米曼波鼠鼠 · Hachimi Mambo Mouse

把鼠标停在鼠鼠身上，看它眨眨眼，一边比划一边讲道理。在 Windows 或 Mac 上点它一下，它就会拍手、侧踢、走交叉步，最后张开双臂。

| 想怎么玩 | 下载 | 适用环境 |
| --- | --- | --- |
| 悬停讲道理，单击跳完整舞蹈 | [下载 Windows 5.1 预览版](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/windows/Shushu-Windows-x64-5.1.zip) | Windows 10（1703 起）或 Windows 11，x64 |
| 悬停讲道理，单击跳完整舞蹈 | [下载 Mac 5.1 正式版](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/mac/Shushu-Mac-5.1.zip) | Apple 芯片 Mac，macOS 13 或更高版本 |
| 让鼠鼠陪你在 Codex 里工作，随时切换四种悬停动作 | [Codex 四版合集](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/codex/Shushu-Codex.zip) | 支持自定义桌宠的 Codex 桌面客户端 |

Windows 和 Mac 独立版都可以单独运行，无需安装 Codex。Codex 四版可以同时安装。

## Windows 5.1 预览版

1. 下载 [Shushu-Windows-x64-5.1.zip](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/windows/Shushu-Windows-x64-5.1.zip)，右键选择 **全部解压**。
2. 双击 **Shushu.exe**，鼠鼠会出现在主屏幕右下角。动画已内置，不需要安装其他运行库。
3. 把鼠标停在鼠鼠身上看它讲道理，单击跳舞，再点一次停止。按住左键可拖动，右键可切换讲解、大小或循环跳舞。
4. 右键选择 **退出鼠鼠** 即可关闭。下次仍然双击 **Shushu.exe**。卸载时退出并删除解压后的文件即可。

程序未做代码签名。若 Windows 提示发布者未知，先核实下载来源和 [SHA-256 校验值](SHA256SUMS)，只运行你信任的文件。

Windows 版复用 Mac 5.1 的全身动画、帧时长和收手过渡。下方动图取自 Mac 版，两端使用同一套动画。Windows 版暂列为预览版，尚未在实体 Windows 桌面上手动验收。

## Mac 5.1 正式版

**新版默认使用「原 GIF 讲解」。** 鼠鼠先笑着停顿，再眨眼、抬起一只手，接着摊开双手、轻捏指尖。讲解保留了原 GIF 的 107 帧和每帧的停留时间，一轮 13.4 秒。原图只拍到腹部，桌宠接上了原有的腿脚。

<p align="center">
  <a href="previews/mac-talk.gif"><img src="previews/mac-talk.gif" width="240" height="260" alt="鼠鼠眨眼、单手比划，再摊开双手讲道理"></a>
</p>

[查看讲解同步对照视频](previews/mac-talk.mp4) · 左边是原 GIF，右边是 Mac 5.1 桌宠。

喜欢上一版的动作？右键单击鼠鼠，选择 **5.0 讲解** 即可切换，无需安装旧版。选择 **原 GIF 讲解** 可切回新版。每次启动默认使用新版，单击跳舞的动作和节奏保持不变。

## 跳舞预览

| Mac 5.1 · 单击跳舞 | Codex 四版 · 工作时跳舞 |
| :---: | :---: |
| [![Mac 单击后完整的拍手、侧踢、抬腿、交叉步和展臂动作](previews/mac-dance.gif)](previews/mac-dance.gif) | [![Codex 工作时循环播放的拍手、踢腿和展臂舞步](previews/working.gif)](previews/working.gif) |
| 单击鼠鼠跳完一支舞，再点一次可中途停止。 | 开始工作时自动跳舞，四个版本共用这套动作。 |
| 完整原舞 · 167 帧 · 11.14 秒 | 精简舞步 · 6 帧 · 每轮 0.82 秒 |

两张动图会自动循环，点击可单独查看。Windows 和 Mac 桌宠默认只跳一遍，想连续看可以右键选择 **循环跳舞**。

[查看跳舞同步对照视频](previews/mac-dance.mp4) · 左边是原 GIF，右边是桌宠。完整舞蹈沿用原片的 167 帧和每一帧的时长，共 11.14 秒。原图边缘裁掉的脚和部分指尖做了补全。

## Mac 安装与使用

1. 如果旧版正在运行，先右键单击鼠鼠，选择 **退出鼠鼠**。
2. 下载并解压 [Shushu-Mac-5.1.zip](https://github.com/conprour/hachimi-mambo-mouse/raw/refs/heads/main/mac/Shushu-Mac-5.1.zip)，把 **鼠鼠原帧讲解版.app** 拖到「应用程序」。
3. 双击应用。鼠鼠会出现在桌面右下角，可以拖到喜欢的位置。它没有单独的 Dock 图标，也不需要打开 Codex。

应用采用本地签名，未经过 Apple 公证。如果 macOS 拦截首次启动，请先核实来源和下方的校验值。确认信任后，可在「系统设置 → 隐私与安全性」中查看该应用的打开选项。

## Windows 和 Mac 鼠鼠怎么玩

| 操作 | 效果 |
| --- | --- |
| 鼠标悬停 | 循环讲解，移开后放下双手、恢复待机 |
| 右键 → 原 GIF 讲解 / 5.0 讲解 | 切换悬停动作并立即预览，当前选项旁会显示勾号 |
| 单击 | 跳一支完整的舞。跳舞中再次单击可停止 |
| 跳舞时移开鼠标 | 继续跳完。结束时鼠标还在鼠鼠身上就接着讲道理，移开了就休息 |
| 按住拖动 | 移动桌宠，松开后留在新位置 |
| 右键 → 循环跳舞 | 连续播放，再选一次取消循环 |
| 右键 → 切换大小 | 在标准和小号之间切换 |
| 右键 → 退出鼠鼠 | 关闭应用 |

在 Mac 上按住 **Control** 再单击也能打开菜单。菜单还可以直接选择讲道理、跳一支舞、休息、打招呼、蹦一下、摊手、打拍子、仔细看和泄气。

## Codex 内置桌宠

四版的区别在于**鼠标悬停时的动作**。喜欢先单手比划、再双手摊开的演讲动作，选「鼠鼠·单手到双手」。

| 鼠鼠 | 鼠鼠·讲道理 | 鼠鼠·演讲版 | 鼠鼠·单手到双手 |
| :---: | :---: | :---: | :---: |
| ![原地蹦跳](previews/shushu.gif) | ![单手讲道理](previews/shushu-talk.gif) | ![双手演讲](previews/shushu-speech.gif) | ![单手转双手](previews/shushu-lecture.gif) |
| 原地蹦跳 | 张嘴、竖起手指再摊手 | 双手在胸前轻捏，向外摊开再收回 | 先单手比划，再摊开双手、轻捏指尖 |
| [shushu](codex/shushu/) | [shushu-talk](codex/shushu-talk/) | [shushu-speech](codex/shushu-speech/) | [shushu-lecture](codex/shushu-lecture/) |

Codex 根据工作状态切换动作，悬停动作用 5 帧表现。[回到跳舞预览](#跳舞预览) 可对比两种桌宠的舞步。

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

三个下载包的 SHA-256 值见 [SHA256SUMS](SHA256SUMS)。Windows 用户可在下载目录打开 PowerShell，运行 `Get-FileHash .\Shushu-Windows-x64-5.1.zip -Algorithm SHA256`。Mac 用户可在下载目录执行 `shasum -a 256 文件名.zip` 并逐字比对。下载整个仓库后，在仓库根目录运行以下命令可以同时检查三个包。

```sh
shasum -a 256 -c SHA256SUMS
```

Windows 版采用 [Win32 透明窗口](windows/src/main.c)和[动画播放逻辑](windows/src/player.h)。在安装了 Xcode 命令行工具、Python 3 和 Zig 0.13.0 的 Mac 上，从仓库根目录执行以下命令。脚本借助已收录的 Mac 渲染器导出透明帧，然后运行交互测试并交叉编译。生成的 EXE 和 ZIP 位于 `windows/build/`。

```sh
bash windows/build.sh
```

在 Windows 解压目录中可用 PowerShell 运行自检。程序会逐帧解码并测试透明窗口和尺寸切换，正常退出时返回 0。

```powershell
(Start-Process .\Shushu.exe -ArgumentList '--check' -Wait -PassThru).ExitCode
```

Mac 5.1 的 Swift 源码包括[桌宠交互](mac/src/main.swift)、[讲解动画](mac/src/Talk.swift)和[舞蹈动画](mac/src/Dance.swift)。动画资源随应用打包。若要本地重新编译，安装 Xcode 命令行工具后，在仓库根目录执行以下命令。脚本会在 `mac/build/` 下解压资源、编译、签名并检查交互，不会替换「应用程序」中的桌宠。

```sh
bash mac/build.sh
```
