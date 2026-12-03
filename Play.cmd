@echo off
rem VIctory (ITzNomadic fork) tuned for RX 5700 XT (8 GB) + 16 GB RAM, Windows 10/11.
rem 1) Put the full path to YOUR OWN game_scarlett_master.exe below.
set "GAME=C:\Users\Landon\Desktop\GTA6\game_scarlett_master_peer.exe"

rem Cache and data next to this file.
set "VICTORY_CACHE_DIR=%~dp0cache"
set "VICTORY_DATA_DIR=%~dp0data"
rem Texture limit: 2600 MB (3200 ran an 8 GB card out of memory in a car chase).
set "VICTORY_TEXTURE_BUDGET_MB=2600"
rem Texture uploads per frame 24 -> 64 MB: models and map load faster.
set "VICTORY_TEXTURE_STAGE_MB=64"
rem While a texture uploads, show one of the same kind (2 made trees flicker).
set "VICTORY_KEEP_SHOWN=1"

rem --- Night grain test (added by Muse, 2026-12-02). Delete these 2 lines to undo. ---
rem Sharpening 0.95 -> 0.40 and texture bias -0.45 -> 0: both exaggerate noise in dark scenes.
set "VICTORY_SHARPEN=0.40"
set "VICTORY_MIP_BIAS=0"

rem --- Performance test (added by Muse, 2026-12-03). Delete the next line to undo. ---
rem Prepare and send GPU submissions on a separate thread (the submit thread was ~97% busy).
set "VICTORY_ASYNC_SUBMIT=1"

if not exist "%~dp0logs" mkdir "%~dp0logs"
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%t"
call "%~dp0play-rdna1.cmd" "%GAME%" > "%~dp0logs\play-%STAMP%.log" 2>&1
