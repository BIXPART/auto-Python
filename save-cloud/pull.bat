@echo off
setlocal enabledelayedexpansion

set REPO_URL=https://github.com/BIXPART/Save-cyberpunk2077.git
set STEAM_APP_ID=2499350060
set GAME_NAME=Cyberpunk 2077
set SAVE_PATH=%USERPROFILE%\Saved Games\CD Projekt Red\%GAME_NAME%
set TMPDIR=%TEMP%\save-cloud-%RANDOM%

echo ==================================================
echo   SAVE-CLOUD - %GAME_NAME%
echo ==================================================
echo.
echo   SO detectado: Windows
echo   Destino dos saves: %SAVE_PATH%
echo.

echo [1/4] Clonando repositorio: %REPO_URL%
git clone "%REPO_URL%" "%TMPDIR%\Save-cyberpunk2077" 2>nul
if errorlevel 1 (
    echo [ERRO] Falha ao clonar repositorio.
    echo        Verifique se o repositorio existe e se voce tem acesso.
    rmdir /s /q "%TMPDIR%" 2>nul
    exit /b 1
)
echo       Repositorio clonado com sucesso.

set SOURCE=%TMPDIR%\Save-cyberpunk2077\Saved Games\CD Projekt Red\%GAME_NAME%
if not exist "%SOURCE%" set SOURCE=%TMPDIR%\Save-cyberpunk2077
echo        Saves encontrados em: %SOURCE%

if exist "%SAVE_PATH%" (
    echo.
    set /p RESP="Ja existem saves em '%SAVE_PATH%'. Substituir? (s/N): "
    if /i not "!RESP!"=="s" (
        echo Operacao cancelada.
        rmdir /s /q "%TMPDIR%" 2>nul
        exit /b 0
    )
) else (
    mkdir "%SAVE_PATH%" 2>nul
)

echo [2/4] Substituindo saves em:
echo        %SAVE_PATH%

if exist "%SAVE_PATH%" (
    set BACKUP=%SAVE_PATH%.backup
    if exist "!BACKUP!" rmdir /s /q "!BACKUP!"
    xcopy "%SAVE_PATH%" "!BACKUP!\" /E /I /Q >nul
    echo       Backup salvo em: !BACKUP!
)

xcopy "%SOURCE%\*" "%SAVE_PATH%\" /E /Y /Q >nul
echo       Saves substituidos com sucesso.
echo.

echo [3/4] Iniciando %GAME_NAME% via Steam...
set STEAM_PATH=
if exist "C:\Program Files (x86)\Steam\steam.exe" set STEAM_PATH=C:\Program Files (x86)\Steam\steam.exe
if exist "C:\Program Files\Steam\steam.exe" set STEAM_PATH=C:\Program Files\Steam\steam.exe

if "%STEAM_PATH%"=="" (
    echo [ERRO] Steam nao encontrado.
    rmdir /s /q "%TMPDIR%" 2>nul
    exit /b 1
)

start "" "%STEAM_PATH%" -applaunch %STEAM_APP_ID%
echo [4/4] Jogo iniciado! Boa jogatina, V!
echo.
echo ==================================================
echo   Operacao concluida!
echo ==================================================

rmdir /s /q "%TMPDIR%" 2>nul
