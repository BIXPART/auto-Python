@echo off
setlocal enabledelayedexpansion

set REPO_URL=https://github.com/BIXPART/Save-cyberpunk2077.git
set STEAM_APP_ID=2499350060
set GAME_NAME=Cyberpunk 2077
set SAVE_PATH=%USERPROFILE%\Saved Games\CD Projekt Red\%GAME_NAME%
set REPO_DIR=%~dp0Save-cyberpunk2077

echo ==================================================
echo   SAVE-PUSH - %GAME_NAME%
echo ==================================================
echo.
echo   SO detectado: Windows
echo   Pasta de saves: %SAVE_PATH%

if not exist "%SAVE_PATH%" (
    echo.
    echo [ERRO] Pasta de saves nao encontrada:
    echo        %SAVE_PATH%
    echo        Verifique se o jogo ja foi aberto pelo menos uma vez.
    exit /b 1
)

echo.

if exist "%REPO_DIR%" (
    echo [1/5] Repositorio ja existe. Atualizando...
    git -C "%REPO_DIR%" pull
) else (
    echo [1/5] Clonando repositorio: %REPO_URL%
    git clone "%REPO_URL%" "%REPO_DIR%"
)
echo       Repositorio pronto.
echo.

echo [2/5] Copiando saves atuais para o repositorio...
set DEST=%REPO_DIR%\Saved Games\CD Projekt Red\%GAME_NAME%
if exist "%DEST%" rmdir /s /q "%DEST%"
mkdir "%DEST%" 2>nul
xcopy "%SAVE_PATH%\*" "%DEST%\" /E /I /Q >nul
echo       Saves copiados de:
echo        %SAVE_PATH%
echo       Para:
echo        %DEST%
echo.

echo [3/5] Verificando alteracoes...
git -C "%REPO_DIR%" add .
set CHANGES=
for /f "delims=" %%i in ('git -C "%REPO_DIR%" status --porcelain') do set CHANGES=%%i

if "%CHANGES%"=="" (
    echo       Nenhuma alteracao detectada. Nada para enviar.
    echo.
    echo ==================================================
    echo   Saves ja estavam atualizados.
    echo ==================================================
    exit /b 0
)

set TIMESTAMP=%date:~0,2%/%date:~3,2%/%date:~6,4% %time:~0,2%:%time:~3,2%
set MESSAGE=Save atualizado - %TIMESTAMP%

echo [4/5] Fazendo commit: "%MESSAGE%"
git -C "%REPO_DIR%" commit -m "%MESSAGE%"

echo [5/5] Fazendo push...
git -C "%REPO_DIR%" push
if errorlevel 1 (
    echo [ERRO] Falha no push.
    exit /b 1
)
echo       Push concluido!

echo.
echo ==================================================
echo   Saves enviados com sucesso!
echo ==================================================
