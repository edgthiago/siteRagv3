@echo off
rem RagnaVerse - ativar os NPCs listados em server\npc\ativos.txt
title RagnaVerse - ativar os NPCs listados em server\npc\ativos.txt
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Administrator\siteRagv3\ragnarok-vps\install-npcs.ps1" 
echo.
pause
