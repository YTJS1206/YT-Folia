# YTFolia (26.3, English)

A fork of [PaperMC/Folia](https://github.com/PaperMC/Folia) on the ver/26.3.x branch.
It carries over every YTFolia change from the 1.21.11 build, adapts them to the
26.3 source layout (per-dimension world configuration directories, moved GUI classes)
and adds 26.3-only features such as /plugins reload.

The Chinese build lives on branch ver/26.3-zh.

## Requirements

- Java 25 (required). Both building and running use Java 25; Java 21 or older fails
  to start.
- 4 GB of memory to start with, more for larger player counts.
- Start without --nogui to get the server GUI window; the custom window title only
  applies to the GUI.

Example launch command:

    java -Xms4G -Xmx8G -jar YTFolia-26.3-en.jar

## Quick start

1. Download YTFolia-26.3-en.jar from the Releases page.
2. Put it in an empty folder and start it with the command above.
3. Edit YTFolia.properties in the server root to change YTFolia specific behaviour.

## Configuration

### YTFolia.properties

- window-title: title of the server GUI window. Default ytfolia keeps the vanilla
  title (Minecraft server). Any other value is used as the window title.
- region-mspt-refresh-ticks, region-mspt-show-border, region-mspt-border-radius:
  refresh interval for /regionmspt, whether to draw the region border with
  particles, and the border radius.
- redstone-machines-enabled plus three per-machine switches: redstone contraption
  support (off by default).

### Paper configuration files

The upstream names are kept in this build:

- config/paper-global.yml
- config/paper-world-defaults.yml
- 26.3 stores world configuration per dimension, so world configs live at:

    world/dimensions/minecraft/overworld/paper-world.yml
    world/dimensions/minecraft/the_nether/paper-world.yml
    world/dimensions/minecraft/the_end/paper-world.yml

## Features

1. Custom server GUI window title via window-title in YTFolia.properties.
2. Server GUI fixes: the Players panel is no longer always empty, and the
   Avg tick (MSPT) and TPS values are real (26.3 moved the tick data, this build
   follows the new location).
3. Scoreboard unlock: cross-region scoreboard operations no longer throw thread errors.
4. Redstone machine support: carpet duplicators, bedrock breakers and headless
   pistons work again (cross-region block update forwarding and vanilla piston
   timing). Disabled by default and switchable per machine type in YTFolia.properties.
5. Per-region MSPT:
   - /regionmspt shows the MSPT, TPS, load, region id, chunk count, player count and
     entity count of the region the player stands in on the action bar, and draws the
     region border with gold particles (the chunk under the player gets a cyan outline).
   - The GUI player list page also shows region information.
   - A read-only YTFoliaTab interface exposes placeholders (%yttab_region_mspt% etc.)
     for the YTtab plugin.
6. Region thread-safe /save-all and /save-all flush: no more thread errors under
   Folia, and flush waits for the writes to finish.
7. 23 vanilla commands that Folia disables are restored:
   bossbar, clone, compute, data, datapack, debug, dialog, function, item, loot,
   reload, return, schedule, scoreboard, spectate, spreadplayers, tag, team, teammsg,
   test, tick, trigger, waypoint.
8. Commands that need world context are dispatched to the region owning their source
   position when run from the console, instead of fizzling with a null world.
9. Command blocks execute again (upstream disables them in the regionised server).
10. /debug and /reload crash guards: Folia cannot provide vanilla timings or datapack
    reloads, so these commands now report a clean message instead of throwing.
11. Exact respawn point with /setworldspawn:
    - /setworldspawn sets the world's respawn_radius to 0 automatically, so respawns
      land on that exact block.
    - With respawn_radius=0, first-time joins and bed-less respawns use the exact
      coordinates and Y set by /setworldspawn (no surface correction).
    - /setworldspawn records the executor's rotation; players respawn facing the
      direction the command was run from (console records 0.0, 0.0).
12. /tick freeze actually freezes: upstream dropped the per-tick freeze update, so
    only the client display changed. Mobs, arrows and dropped items now stop, and
    /tick unfreeze and /tick step work as expected.
13. /plugins reload reloads every plugin (including plugin data and configuration)
    without restarting the server.
14. World unload and runtime world creation no longer throw
    UnsupportedOperationException in the regionised implementation.

## Relation to upstream Folia

The source tree is Folia ver/26.3.x plus the following patches; everything else is
upstream:

- folia-server/minecraft-patches/features/0012 through 0022
- folia-server/paper-patches/features/0007 through 0014

Patches 0001 through 0011 (minecraft) and 0001 through 0006 (paper) are the upstream
Folia patches and are unchanged. The icon, README and build scripts are repository
level changes that do not affect server behaviour.

## Building from source

You need Java 25 and network access to GitHub and the PaperMC Maven repository.
Run the two steps separately (chaining them makes Gradle 9 reject the nested build):

    set JAVA_HOME=C:\Program Files\Java\jdk-25.0.4.1
    gradlew.bat applyAllPatches
    gradlew.bat createMojmapPaperclipJar

The result is folia-server/build/libs/folia-paperclip-*-mojmap.jar.

On Linux and macOS use ./gradlew instead.

## Known limitations

- Console (including RCON) execution of clone, data, item, loot, tag, function,
  schedule, return, spectate, spreadplayers, trigger, test, dialog and waypoint is
  dispatched to the region owning the spawn point, so RCON output may be empty;
  in-game execution prints output normally.
- /debug cannot provide vanilla timings on Folia; use /profiler or /perf.
- /reload cannot reload datapacks or recipes; use /bukkit:reload for plugins.
- With cross-region block update forwarding enabled, cross-region redstone can be
  one tick late in extreme cases.

## License

Licensed under GPL-3.0, inherited from Paper and Folia. See PATCHES-LICENSE for the
patch licensing details.
