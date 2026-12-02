@echo off
title KiwoProductions website preview
echo Starting the KiwoProductions website preview...
echo Your browser will open at http://localhost:8080  (close this window to stop the preview)
start "" "http://localhost:8080"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0site-tools\preview-server.ps1"
