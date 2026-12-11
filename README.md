<div align=center>
    <img src="./folia.png">
    <br /><br />
    <p>A fork of <a href="https://github.com/PaperMC/Folia">PaperMC/Folia</a> with the fixes and features a real server needs.</p>
</div>

# YT-Folia

This repository hosts YTFolia, a fork of PaperMC/Folia. Upstream Folia gives you
regionised multithreading, but it is built for vanilla-only English servers: the
server GUI is partly broken, redstone contraptions that cross region borders stop
working, /save-all throws thread errors, /setworldspawn cannot give you an exact
respawn point, and many commands are simply disabled.

YTFolia fixes those and adds the things a production server expects, while keeping
everything else identical to upstream Folia.

There are two builds of every version: a Chinese build (中文版) and an English build.
They share the same features; the Chinese build additionally uses Chinese
configuration file names and Chinese in-game messages, while the English build keeps
the upstream English configuration file names and English messages.

## Branches

| Branch | Minecraft | Language | Java | Notes |
| --- | --- | --- | --- | --- |
| ver/1.21.11-zh | 1.21.11 | 中文 | 21 | 中文配置文件名、中文提示 |
| ver/1.21.11-en | 1.21.11 | English | 21 | upstream config names, English messages |
| ver/26.3-zh | 26.3 | 中文 | 25 | 26.3 源码布局，含 /plugins reload |
| ver/26.3-en | 26.3 | English | 25 | same, English |

Each branch has its own README with the full feature list, configuration reference
and build instructions. Prebuilt jars are attached to the Releases page.

## 中文说明

YTFolia 是 PaperMC/Folia 的分支，面向实际开服场景。Folia 的区域化多线程很强，
但它是按“纯原版 + 英文服”设计的：服务端 GUI 的玩家列表和 MSPT 显示不对、跨区域的
红石机器失效、/save-all 会报线程错误、/setworldspawn 做不到精确复活点、
大量原版指令被禁用。YTFolia 把这些补齐，其余保持和上游 Folia 一致。

每个版本都有中文版和英文版两个分支，功能相同：

- 中文版用中文配置文件名（全局配置.yml 等）和中文提示。
- 英文版沿用上游英文配置文件名（paper-global.yml 等），提示、注释全部英文。

两个版本的服务端图标都用 Folia 官方图标，没有换成 YT 的图标。

## What is in the box

- 服务端 GUI 修复：Players 面板、Avg tick(MSPT)、TPS 显示真实数据
- 区域 MSPT：/regionmspt 动作栏 + 区域边界粒子 + YTFoliaTab 占位符接口
- 生电机器：刷地毯机、破基岩机、无头活塞，可开关
- 区域线程安全的 /save-all 与 /save-all flush
- 恢复 23 条被上游禁用的原版指令，控制台执行自动排到区域线程
- 命令方块恢复执行
- /setworldspawn 精确复活点（自动 respawn_radius=0，记录执行者朝向）
- /tick freeze 真正生效
- 计分板跨区域解锁
- 世界卸载 / 运行时创建世界修复
- 26.3 版另有 /plugins reload

## Building

See the README of the branch you want. In short:

    ./gradlew applyAllPatches
    ./gradlew createMojmapPaperclipJar

Use Java 21 for 1.21.11 and Java 25 for 26.3, and run the two steps separately.

## License

GPL-3.0, inherited from Paper and Folia.
