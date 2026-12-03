@echo off
rem RagnaVerse - desfazer mudancas (volta para a foto)
title RagnaVerse - desfazer mudancas (volta para a foto)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Administrator\siteRagv3\ragnarok-vps\registrar-mudancas.ps1" -Restaurar
echo.
pause
