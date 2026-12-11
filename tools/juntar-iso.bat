@echo off
chcp 65001 >nul
title Gustamac - juntando a ISO
echo.
echo  Juntando as partes da ISO do Gustamac... (pode levar 1-2 minutos)
echo.
cd /d "%~dp0"
set ISO=@ISO@
setlocal enabledelayedexpansion
set LISTA=
for /f "delims=" %%f in ('dir /b /on "%ISO%.parte*"') do (
  if defined LISTA (set "LISTA=!LISTA!+"%%f"") else (set "LISTA="%%f"")
)
if not defined LISTA (
  echo  ERRO: nao achei os arquivos %ISO%.parte0, .parte1...
  echo  Coloque todos na mesma pasta deste arquivo e tente de novo.
  pause & exit /b 1
)
copy /b !LISTA! "%ISO%" >nul
echo  Conferindo integridade...
for /f "skip=1 tokens=* delims=" %%h in ('certutil -hashfile "%ISO%" SHA256 ^| findstr /v "CertUtil"') do (set HASH=%%h & goto :got)
:got
set HASH=%HASH: =%
set /p ESPERADO=<"%ISO%.sha256"
set ESPERADO=%ESPERADO:~0,64%
if /i "%HASH%"=="%ESPERADO%" (
  echo.
  echo  PRONTO! A ISO foi criada e esta perfeita: %ISO%
  echo  Agora grave no pendrive com o Rufus ou Ventoy.
) else (
  echo.
  echo  ATENCAO: a ISO foi criada mas a verificacao nao bateu.
  echo  Baixe de novo as partes e o arquivo .sha256.
)
echo.
pause
