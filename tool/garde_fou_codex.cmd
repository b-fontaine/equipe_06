@echo off
setlocal
set "CODEX_GARDE_FOU_SCRIPT=%~dp0garde_fou_codex.dart"
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference = 'Stop'; $dart = Get-Command dart.exe -CommandType Application -ErrorAction SilentlyContinue; if ($dart) { $exe = $dart.Source } else { $flutterBin = Split-Path (Get-Command dart.bat -CommandType Application).Source; $exe = Join-Path $flutterBin 'cache/dart-sdk/bin/dart.exe' }; & $exe $env:CODEX_GARDE_FOU_SCRIPT; exit $LASTEXITCODE"
exit /b %errorlevel%
