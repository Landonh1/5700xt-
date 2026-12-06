@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem Portable v0.4.0 launcher preset for AMD RDNA 1 (RX 5700 XT / 8 GB VRAM) + 16 GB RAM
rem Usage:
rem   scripts\play-rdna1.cmd [safe] [path\to\game_scarlett_master.exe]
rem Default: v0.4.0 Async Compute Relay (15-18.9 FPS moving, HD 720p->1080p CAS 9-tap + 16x AF).
rem Pass "safe" for conservative RELAY=0 mode (~4.57 GB Shared GPU, no Async Compute queue).

set "SAFE_MODE=0"
if /i "%~1"=="safe" (
  set "SAFE_MODE=1"
  shift
)

set "EXE_PATH=%~1"
if not defined EXE_PATH if defined VICTORY_GAME_DIR (
  if exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" set "EXE_PATH=%VICTORY_GAME_DIR%\game_scarlett_master.exe"
)
if not defined EXE_PATH (
  echo Set VICTORY_GAME_DIR or pass the full path to game_scarlett_master.exe. 1>&2
  echo Example: scripts\play-rdna1.cmd "D:\Games\MyDump\game_scarlett_master.exe" 1>&2
  exit /b 2
)
if not exist "%EXE_PATH%" (
  echo Executable not found: "%EXE_PATH%" 1>&2
  exit /b 2
)

set "RUNNER=%~dp0victory.exe"

if not exist "%RUNNER%" (
  echo Build victory first: cargo build --release --locked -p victory 1>&2
  exit /b 2
)

rem --- Windows stability & anti-freeze OOM guard (16 GB RAM / WDDM Shared GPU) ---
if not defined VICTORY_PROCESS_PRIORITY set "VICTORY_PROCESS_PRIORITY=normal"
if not defined VICTORY_HELPER_PRIORITY set "VICTORY_HELPER_PRIORITY=0"
if not defined VICTORY_OOM_ABORT set "VICTORY_OOM_ABORT=1"
if not defined VICTORY_NO_WATCHDOG set "VICTORY_NO_WATCHDOG=1"
if not defined VICTORY_BOOK set "VICTORY_BOOK=0"
if not defined VICTORY_D3D12_BACKGROUND set "VICTORY_D3D12_BACKGROUND=0"

rem --- v0.4.0 HD Visual Quality: native 720p -> 1080p + AMD CAS 9-tap + 16x AF + -0.45 mip bias ---
if not defined VICTORY_OWN_UPSCALER set "VICTORY_OWN_UPSCALER=1"
if not defined VICTORY_DISPLAY_MODE set "VICTORY_DISPLAY_MODE=1920x1080"
if not defined VICTORY_SHARPEN set "VICTORY_SHARPEN=0.95"
if not defined VICTORY_ANISO set "VICTORY_ANISO=16"
if not defined VICTORY_MIP_BIAS set "VICTORY_MIP_BIAS=-0.45"

rem --- Natural GI lighting & contrast (no black indoor props, no washed-out daylight) ---
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=1.1"
if not defined VICTORY_AMBIENT_ONCE set "VICTORY_AMBIENT_ONCE=1"
if not defined VICTORY_AMBIENT_BOUNCE set "VICTORY_AMBIENT_BOUNCE=3.6"
if not defined VICTORY_AMBIENT_FLOOR set "VICTORY_AMBIENT_FLOOR=0.60"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0.15"
if not defined VICTORY_AMBIENT_SPECULAR set "VICTORY_AMBIENT_SPECULAR=0.8"
if not defined VICTORY_AMBIENT_SHADE set "VICTORY_AMBIENT_SHADE=0.75,0.6"
if not defined VICTORY_AMBIENT_MOST set "VICTORY_AMBIENT_MOST=3"
if not defined VICTORY_AMBIENT_SETTLE set "VICTORY_AMBIENT_SETTLE=250,3,1.5"
if not defined VICTORY_SHADOW_LIFT set "VICTORY_SHADOW_LIFT=0.10"

rem --- v0.4.0 Pipeline (Wave 1-4): Async Compute Relay + PreludeBatch + Bounded Async Bury ---
if "%SAFE_MODE%"=="1" (
  set "VICTORY_RELAY=0"
  if not defined VICTORY_LATE_WAIT_LISTS set "VICTORY_LATE_WAIT_LISTS=128"
  if not defined VICTORY_BURY_LAG set "VICTORY_BURY_LAG=12"
) else (
  if not defined VICTORY_RELAY set "VICTORY_RELAY=2"
  if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=2"
  if not defined VICTORY_LATE_WAIT_LISTS set "VICTORY_LATE_WAIT_LISTS=192"
  if not defined VICTORY_BURY_LAG set "VICTORY_BURY_LAG=8"
)
if not defined VICTORY_LATE_WAIT set "VICTORY_LATE_WAIT=3"
if not defined VICTORY_FILL_TITLE set "VICTORY_FILL_TITLE=1"
if not defined VICTORY_WIDE_MERGE set "VICTORY_WIDE_MERGE=1"
if not defined VICTORY_SCOPED_TEX_UAV set "VICTORY_SCOPED_TEX_UAV=1"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=16"
if not defined VICTORY_SUBMIT_FRAMES set "VICTORY_SUBMIT_FRAMES=2"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_HEAP_SYNC_EARLY set "VICTORY_HEAP_SYNC_EARLY=4"
if not defined VICTORY_HEAP_ROUND set "VICTORY_HEAP_ROUND=64"
if not defined VICTORY_VIEW_THREADS set "VICTORY_VIEW_THREADS=4"
if not defined VICTORY_WIDE_THREADS set "VICTORY_WIDE_THREADS=4"
if not defined VICTORY_LAND_THREADS set "VICTORY_LAND_THREADS=3"
if not defined VICTORY_THIN_THREADS set "VICTORY_THIN_THREADS=6"
if not defined VICTORY_BVH_MISS set "VICTORY_BVH_MISS=1"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=0"
if not defined VICTORY_COPY_BESIDE set "VICTORY_COPY_BESIDE=1"
if not defined VICTORY_STORE_BESIDE set "VICTORY_STORE_BESIDE=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_PORT_CONSTANTS set "VICTORY_PORT_CONSTANTS=1"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=0"
if not defined VICTORY_SWEEP_ASYNC set "VICTORY_SWEEP_ASYNC=0"
if not defined VICTORY_BURY_ASYNC set "VICTORY_BURY_ASYNC=1"
if not defined VICTORY_THIN set "VICTORY_THIN=1"
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=0"
if not defined VICTORY_TEXTURE_BACK set "VICTORY_TEXTURE_BACK=1"
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=1"
if not defined VICTORY_WC_NO_BACK set "VICTORY_WC_NO_BACK=1"
if not defined VICTORY_WC_NO_BACK_MIN_KB set "VICTORY_WC_NO_BACK_MIN_KB=1024"

rem --- 2K/1K Textures + 8 GB VRAM / 16 GB RAM Budgeting (KEEP_SHOWN=2 fixes pop-in/tires) ---
rem Note: leave VICTORY_TEXTURE_KEEP unset so vram_keep retains textures across pauses.
if not defined VICTORY_TEXTURE_MAX_DIM set "VICTORY_TEXTURE_MAX_DIM=2048"
if not defined VICTORY_TEXTURE_MAX_DIM_AUX set "VICTORY_TEXTURE_MAX_DIM_AUX=1024"
if not defined VICTORY_TEXTURE_PRESSURE_CAP set "VICTORY_TEXTURE_PRESSURE_CAP=1"
if not defined VICTORY_TEXTURE_BUDGET_MB set "VICTORY_TEXTURE_BUDGET_MB=2400"
if not defined VICTORY_TEXTURE_ROOM_PERCENT set "VICTORY_TEXTURE_ROOM_PERCENT=88"
if not defined VICTORY_TEXTURE_STAGE_MB set "VICTORY_TEXTURE_STAGE_MB=24"
if not defined VICTORY_TEXTURE_STAGE_MS set "VICTORY_TEXTURE_STAGE_MS=24"
if not defined VICTORY_TEXTURE_CATCHUP set "VICTORY_TEXTURE_CATCHUP=1"
if not defined VICTORY_KEEP_SHOWN set "VICTORY_KEEP_SHOWN=2"
if not defined VICTORY_TARGET_SWEEP set "VICTORY_TARGET_SWEEP=1"
if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=1024"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=640"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=512"
if not defined VICTORY_CARD_WINDOWS_MB set "VICTORY_CARD_WINDOWS_MB=0"
if not defined VICTORY_MEMORY_CARD_MB set "VICTORY_MEMORY_CARD_MB=512"
if not defined VICTORY_WINDOWS_BAR_MB set "VICTORY_WINDOWS_BAR_MB=0"
if not defined VICTORY_WINDOW_KB set "VICTORY_WINDOW_KB=512"
if not defined VICTORY_WINDOW_TAILS set "VICTORY_WINDOW_TAILS=1"
if not defined VICTORY_WINDOW_IDLE_MS set "VICTORY_WINDOW_IDLE_MS=1000"
if not defined VICTORY_SEND_SPARE_MB set "VICTORY_SEND_SPARE_MB=16"
if not defined VICTORY_POOL_BLOCK_MB set "VICTORY_POOL_BLOCK_MB=8"
if not defined VICTORY_KEEP_FREED set "VICTORY_KEEP_FREED=0"
if not defined VICTORY_RIPE_BLOCKS set "VICTORY_RIPE_BLOCKS=8"
if not defined VICTORY_RIPE_WAIT set "VICTORY_RIPE_WAIT=1"

rem --- Native GTA KBM controls + live FPS overlay (F3) ---
if not defined VICTORY_KBM_GTA set "VICTORY_KBM_GTA=1"
if not defined VICTORY_PANEL set "VICTORY_PANEL=1"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=warn"

rem --- Optional: keep damage models off. Off by default: with the value forced to
rem false the build came up to a black screen, so it stays a switch to try, not the rule.
rem The title rewrites settings.xml when it exits, so set VICTORY_DAMAGE_MODELS_OFF=1
rem to re-apply it before and after a run.
set "SETTINGS_XML=%VICTORY_DATA_DIR%"
if not defined SETTINGS_XML set "SETTINGS_XML=%~dp0data"
set "SETTINGS_XML=%SETTINGS_XML%\7952987A\storage\settings\settings.xml"
if defined VICTORY_DAMAGE_MODELS_OFF call :ForceDamageModelsOff

"%RUNNER%" run "%EXE_PATH%" --console series-s --execute
set "GAME_EXIT=%errorlevel%"
if defined VICTORY_DAMAGE_MODELS_OFF call :ForceDamageModelsOff
exit /b %GAME_EXIT%

:ForceDamageModelsOff
if not exist "%SETTINGS_XML%" exit /b 0
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='%SETTINGS_XML%'; $q=[char]34; $t=[IO.File]::ReadAllText($p); if($t -match ('damageModelsEnabled value='+$q+'true'+$q)){[IO.File]::WriteAllText($p,($t -replace ('(<damageModelsEnabled value=)'+$q+'true'+$q),('${1}'+$q+'false'+$q))); Write-Host 'damage models: forced off in settings.xml'} elseif($t -notmatch 'damageModelsEnabled'){Write-Host 'damage models: key missing from settings.xml, left unchanged'}"
exit /b 0
