@echo off
rem Night test: double-click this instead of Play.cmd for one session.
rem For "shadows are missing at night and the night sky is black".
rem
rem This build replaces the title's indirect light with a flat stand-in it
rem estimates from the frame (its log line: "a stand-in for the indirect light
rem active role=Radiance level=1.1 floor=0.6 bounce=3.6"). At night the
rem indirect light is nearly the whole image, so that stand-in is what fills
rem the shade (no shadow left to see) and rewrites the sky. Three switches,
rem each set only if you have not set it yourself, hand that back to the title:
rem
rem   VICTORY_AMBIENT=0      the title's own indirect light, not the stand-in
rem   VICTORY_SHADOW_LIFT=0   no tone lift on the display, so the composer
rem                           does not brighten what shadow is drawn
rem   VICTORY_AMBIENT_AIR=0   no cap on the inscattered air, so the sky keeps
rem                           its own haze at night
rem
rem Everything else (texture budget 2600 MB, 64 MB uploads per frame,
rem KEEP_SHOWN, damage models, KBM, F3 panel, logs\play-<stamp>.log) is
rem exactly what Play.cmd runs. If outdoor floors then go black, that is the
rem trade-off this build's README names for night; the next test is
rem   set "VICTORY_AMBIENT=constant:1"
rem in this file instead (upstream's constant), not a return to Play.cmd.
setlocal
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=0"
if not defined VICTORY_SHADOW_LIFT set "VICTORY_SHADOW_LIFT=0"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0"
call "%~dp0Play.cmd"
exit /b %errorlevel%
