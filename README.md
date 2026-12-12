<div align=center>
    <img src="./folia.png">
    <br /><br />
    <p>A fork of <a href="https://github.com/PaperMC/Folia">PaperMC/Folia</a> with the fixes and features a real server needs.</p>
</div>

# YT-Folia

YTFolia is a fork of PaperMC/Folia. Upstream Folia gives you regionised
multithreading, but it is built for vanilla-only English servers: the server GUI is
partly broken, redstone contraptions that cross region borders stop working,
/save-all throws thread errors, /setworldspawn cannot give you an exact respawn
point, and many commands are simply disabled.

YTFolia fixes those and adds what a production server expects, while keeping
everything else identical to upstream Folia.

Every version comes in two builds: a Chinese build (中文版) and an English build.
They share the same features; the Chinese build additionally uses Chinese
configuration file names and Chinese in-game messages, while the English build keeps
the upstream English configuration file names and English messages.

YTFolia 是 PaperMC/Folia 的分支，面向实际开服场景。Folia 的区域化多线程很强，但它是按
“纯原版 + 英文服”设计的：服务端 GUI 的玩家列表和 MSPT 显示不对、跨区域的红石机器失效、
/save-all 会报线程错误、/setworldspawn 做不到精确复活点、大量原版指令被禁用。YTFolia
把这些补齐，其余保持和上游 Folia 一致。

每个版本都有中文版和英文版两个分支，功能相同：中文版用中文配置文件名（全局配置.yml 等）
和中文提示；英文版沿用上游英文配置文件名（paper-global.yml 等），提示和注释全部英文。
两个版本的服务端图标都用 Folia 官方图标。

## Branches

| Branch | Minecraft | Language | Java | Notes |
| --- | --- | --- | --- | --- |
| ver/1.21.11-zh | 1.21.11 | 中文 | 21 | 中文配置文件名、中文提示 |
| ver/1.21.11-en | 1.21.11 | English | 21 | upstream config names, English messages |
| ver/26.3-zh | 26.3 | 中文 | 25 | 26.3 源码布局，含 /plugins reload |
| ver/26.3-en | 26.3 | English | 25 | same, English |

Each branch has its own README with the full feature list, configuration reference
and build instructions. Prebuilt jars are attached to the Releases page.

## What is inside

- Server GUI fixes: the Players panel is no longer always empty, and Avg tick (MSPT)
  and TPS show real values
- Per-region MSPT: /regionmspt on the action bar, region border particles, and the
  YTFoliaTab placeholder API for plugins
- Redstone machines: carpet duplicators, bedrock breakers and headless pistons
  (switchable per machine type)
- Region thread-safe /save-all and /save-all flush
- 23 vanilla commands that Folia disables are restored, and console commands that
  need world context are dispatched to the region thread
- Command blocks execute again
- Exact respawn point with /setworldspawn (respawn_radius set to 0 automatically,
  executor rotation recorded)
- /tick freeze actually freezes mobs, arrows and dropped items
- Scoreboard operations work across regions
- World unload and runtime world creation fixed
- 26.3 builds also have /plugins reload (see below)

## 包含的功能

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
- 26.3 版另有 /plugins reload（见下）

## /plugins reload (26.3 builds only)

Folia disables the vanilla /reload and Bukkit.reload() (they throw
UnsupportedOperationException), so normally the only way to swap a plugin jar is a
full server restart. The 26.3 builds add a /plugins reload subcommand that reloads
every enabled plugin in place.

Usage:

    /plugins reload

Permission: operator, or the ytfolia.pluginsreload permission.

What it does, in order:

1. Runs the work on the global region thread instead of a player's region thread.
2. For every enabled plugin: disables it, removes the old instance from Paper's
   plugin instance registry, removes its commands from the command map and
   unregisters its event listeners.
3. Finds the plugin jar again in the plugins folder (matched by the name in
   plugin.yml) and loads and enables it, so a replaced jar with the same name is
   picked up as new code.
4. If a plugin fails to reload, it tries to re-enable the previous instance and logs
   the failure; the rest of the batch keeps going.

It reports how many plugins were reloaded and how many failed, and logs one line per
plugin in the console.

This is an unload and reload, not a true hot swap. Static state, references held by
other plugins, Bukkit services or recipes registered by the plugin, and world data it
created are not cleaned up automatically. Plugins that use native code, thread pools
or database connections may not survive a reload. Datapacks and recipes are still not
reloaded, and the reload runs serially on the global thread, so it pauses the server
for a moment.

## /plugins reload（仅 26.3 版）

Folia 把原版 /reload 和 Bukkit.reload() 都禁掉了（直接抛
UnsupportedOperationException），所以平时想换插件 jar 只能重启服务端。26.3 版加了一个
/plugins reload 子指令，把已启用的插件全部原地卸载再重新加载。

用法：

    /plugins reload

权限：OP，或者 ytfolia.pluginsreload 权限。

它执行时依次做这些事：

1. 把任务放到全局区域线程执行，不在玩家所在区域的线程里操作插件管理器。
2. 对每个已启用的插件：先禁用，从 Paper 的插件实例注册表里摘掉旧实例，从命令表删掉它的
   命令，并注销它注册的事件监听。
3. 按 plugin.yml 里的名字在 plugins 目录重新找同名 jar，重新加载并启用，所以换过的同名
   jar 会加载到新代码。
4. 某个插件失败时会尝试把旧实例重新启用，并记录失败原因，其余插件继续处理。

执行完会回显成功和失败的数量，控制台里每个插件各有一行日志。

要注意：这是“卸载再加载”，不是真正的热替换。插件的 static 状态、其他插件持有的旧对象
引用、插件注册到 Bukkit 的服务和配方、它生成的世界数据，都不会自动清理。用了 native
库、线程池或数据库连接的插件重载后可能出问题。数据包和配方仍然不会重载；重载在全局线程
上串行执行，插件多的服会卡一下。

## Building

See the README of the branch you want. In short:

    ./gradlew applyAllPatches
    ./gradlew createMojmapPaperclipJar

Use Java 21 for 1.21.11 and Java 25 for 26.3, and run the two steps separately.

## License

GPL-3.0, inherited from Paper and Folia.
