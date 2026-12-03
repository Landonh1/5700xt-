VIctory for RX 5700 XT (RDNA1) - unofficial build
=================================================

Based on ITzNomadic/VIctory v0.4.0 (branch feat/phase1-2-rdna1-bringup),
which emulates mesh shaders with compute so RDNA1 cards can run it.
NO GAME FILES ARE INCLUDED. You need your own legally obtained dump.

Tested on: RX 5700 XT 8 GB, Ryzen 5 5600GT, 16 GB RAM, Windows 10 22H2.
Game on an SSD strongly recommended (HDD = very slow texture/map loading).

HOW TO USE
1. Extract this folder anywhere (keep the D3D12 folder next to victory.exe).
2. Edit Play.cmd and set GAME= to the full path of your game_scarlett_master.exe.
3. Double-click Play.cmd. F3 shows FPS/VRAM, F1 settings.
   A log of each session is written to the logs folder.

WHAT IS IN THIS REPOSITORY
The release folder: victory.exe, D3D12\D3D12Core.dll, Play.cmd, play-rdna1.cmd,
README.txt, LICENSE, source\, and the cache\ it uses (Play.cmd's
VICTORY_CACHE_DIR), which holds what victory made from your game folder:
- cache\images: victory-image-*.dll, the prepared copies of the game's own
  DLLs (xboxbvhbuilder, libhttpclient.gdk, bink2scarlett, amd_fidelityfx_*).
- cache\shaders: translated shaders, each named by the rest of its hash.
  victory keeps one in a folder of the first two digits of that hash, so an
  entry uploaded without its folder is a miss and is translated again.
Because they are made from the game, they are not part of a release.
What the title writes while it runs is not here, and .gitignore keeps it
from coming back:
- data\ (saves, settings, crashes.log, telemetry) and logs\ (one file per run).
- the game's DLLs and executable.

CHANGES vs upstream ITzNomadic
- Windows 10 fix: victory.exe exports D3D12SDKVersion=620 / D3D12SDKPath so
  it loads the bundled Agility SDK (D3D12\D3D12Core.dll). Without it the game
  crashed at startup on Win10 (root signature flags c01).
- Out-of-memory recovery: if the driver runs out of memory closing a command
  list (0x8007000E), that frame's work is dropped instead of closing the game.
  Disable with VICTORY_LIST_OOM_RECOVER=0.
- Tuned launcher: texture budget 2600 MB, 64 MB uploads/frame, KEEP_SHOWN=1.

KNOWN ISSUES
- No ray tracing on RDNA1: outdoor floors can look dark at night / in areas
  still loading.
- CPU-bound: ~13-30 FPS depending on the scene.

SOURCE / LICENSE
GPL-3.0-or-later (see LICENSE). Source: the upstream repo at the commit in
source\base-commit.txt plus source\changes.patch (git apply) and
source\apps-victory-build.rs (copy to apps\victory\build.rs).
