# YTFolia（26.3，中文版）

基于 [PaperMC/Folia](https://github.com/PaperMC/Folia) ver/26.3.x 的自用分支。
26.3 版把 1.21.11 版 YTFolia 的全部自有改动都移植了过来，再补上 /plugins reload 这类
26.3 才有的新东西；配置路径按 26.3 的维度化目录做了调整。

英文版在分支 ver/26.3-en。

## 运行环境

- Java 25（必须）。26.3 的构建和运行都用 Java 25，Java 21 或更低版本启动会直接报错。
- 建议内存 4G 起步，按玩家数量调整。
- 不加 nogui 启动才会有服务端 GUI 窗口，窗口标题自定义只对 GUI 生效。

启动示例：

    java -Xms4G -Xmx8G -jar YTFolia-26.3-zh.jar

## 快速开始

1. 到 Releases 页面下载 YTFolia-26.3-zh.jar。
2. 放到一个空目录，按上面的命令启动。
3. 想改服务端行为，改根目录的 YTFolia.properties；想改 Paper 配置，改
   config/全局配置.yml、config/世界默认配置.yml，以及各维度的世界配置.yml。

## 配置文件

### YTFolia.properties（中文注释）

- window-title：服务端 GUI 窗口标题，支持中文，默认 ytfolia 表示保持原版。
- allow-non-ascii-names：是否允许中文等非 ASCII 玩家名，默认 false。
- region-mspt-refresh-ticks / region-mspt-show-border / region-mspt-border-radius：
  /regionmspt 的刷新间隔、是否画区域边界粒子、边界绘制半径。
- redstone-machines-enabled 及三个分项：生电机器支持总开关和小开关。

### Paper 配置文件（已改成中文名）

- config/全局配置.yml（对应上游 paper-global.yml）
- config/世界默认配置.yml（对应上游 paper-world-defaults.yml）
- 26.3 原版把世界配置放进了按维度分的目录，所以世界配置路径是：

    world/dimensions/minecraft/overworld/世界配置.yml
    world/dimensions/minecraft/the_nether/世界配置.yml
    world/dimensions/minecraft/the_end/世界配置.yml

旧存档里如果还是英文名，首次启动会自动改名成中文名，不会覆盖已经手改过的中文配置。

## 功能清单

1. 窗口标题自定义：YTFolia.properties 的 window-title，支持中文。
2. 中文配置文件：全局配置.yml / 世界默认配置.yml / 世界配置.yml，旧英文名自动迁移。
3. 服务端 GUI 修复：Players 面板不再永远为空；Avg tick(MSPT) 和 TPS 显示真实数值。
4. 计分板解锁：跨区域操作计分板不再抛线程错误。
5. 生电机器：刷地毯机、破基岩机、无头活塞（跨区域方块更新转发 + 活塞原版时序），
   在 YTFolia.properties 里按需开关，默认关闭。
6. 区域 MSPT：
   - /regionmspt 在动作栏显示玩家所在区域的 MSPT、TPS、负载、区域编号、区块数、
     玩家数、实体数，并用金色粒子画出区域边界（脚下区块另用青色描一圈）。
   - GUI 玩家列表页也带区域信息。
   - 对外提供 YTFoliaTab 占位符接口（%yttab_region_mspt% 等），给 YTtab 插件用。
7. /save-all 与 /save-all flush 的区域线程安全实现，多线程下不会报线程错误，
   flush 会等写入完成。
8. 恢复 23 条被 Folia 上游禁用的原版指令：
   bossbar、clone、compute、data、datapack、debug、dialog、function、item、loot、
   reload、return、schedule、scoreboard、spectate、spreadplayers、tag、team、teammsg、
   test、tick、trigger、waypoint。
9. 控制台执行需要世界上下文的指令时，自动排到指令源坐标所在区域线程执行，
   不再因为全局线程拿不到世界数据而空指针崩服。
10. 命令方块恢复执行：Folia 上游把命令方块的执行禁掉了，这里恢复。
11. /debug、/reload 崩溃防护：Folia 不支持原版时间分析和数据包重载，
    现在给中文提示而不是抛异常崩服。
12. 中文玩家名：allow-non-ascii-names=true 时可以进服（默认关闭，保持原版校验）。
13. 出生点行为（/setworldspawn 精确复活点）：
    - 执行 /setworldspawn 后自动把本世界 respawn_radius 设为 0，并提示已设置。
    - respawn_radius=0 时，新玩家登录与无床复活严格使用 /setworldspawn 的坐标和高度。
    - /setworldspawn 记录执行者朝向，复活后面向该方向（控制台执行记 0.0, 0.0）。
14. /tick freeze 真正生效：上游漏掉了冻结状态的每 tick 更新，这里补上，
    冻结后生物 AI、箭、掉落物都会真正停住，/tick unfreeze、/tick step 正常。
15. /plugins reload：重载所有插件（含插件的数据和配置），不用重启服务端。
16. 世界卸载与创建：区域化实现下卸载世界、运行时创建世界不再直接抛
    UnsupportedOperationException。

## 和上游 Folia 的关系

源码树是 Folia ver/26.3.x 加下面这些自有补丁，其余全部是上游内容：

- folia-server/minecraft-patches/features/0012 到 0022
- folia-server/paper-patches/features/0007 到 0014

其中 0001 到 0011（minecraft）和 0001 到 0006（paper）是上游 Folia 自带的补丁，
没有改动。图标、README、构建脚本等是仓库层面的改动，不影响服务端行为。

## 从源码编译

需要 Java 25，并且机器能访问 GitHub 和 PaperMC 的 Maven 仓库。
两步要分开执行（合成一条命令会触发 Gradle 9 对嵌套构建依赖的校验而失败）：

    set JAVA_HOME=C:\Program Files\Java\jdk-25.0.4.1
    gradlew.bat applyAllPatches
    gradlew.bat createMojmapPaperclipJar

产物在 folia-server/build/libs/ 下的 folia-paperclip-*-mojmap.jar。

Linux / macOS 用 ./gradlew 即可。

## 已知限制

- 控制台（含 RCON）执行 clone、data、item、loot、tag、function、schedule、return、
  spectate、spreadplayers、trigger、test、dialog、waypoint 这些需要世界上下文的指令时，
  会排到出生点所在区域线程执行，RCON 回显可能为空；游戏内玩家执行回显正常。
- /debug 在 Folia 下没有原版时间分析，请用 /profiler 或 /perf。
- /reload 不支持重载数据包和配方，只重载插件请用 /bukkit:reload。
- 跨区域方块更新转发打开后，极端情况下跨区域红石会比原版晚 1 tick 生效。

## 许可

继承 Paper / Folia 的 GPL-3.0 许可；补丁部分的授权说明见 PATCHES-LICENSE。
