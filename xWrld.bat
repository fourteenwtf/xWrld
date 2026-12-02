@echo off
chcp 65001 >nul
setlocal EnableExtensions
title xWrld - por @bkkzito
cd /d "%~dp0"

rem Tira a marca "baixado da internet" dos arquivos do xWrld (só desta pasta).
rem Sem isso o Windows mostra o aviso de arquivo perigoso a cada script.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -File | Unblock-File" >nul 2>nul

rem "xWrld.bat atualizar" (ou o Atualizar.bat) instala direto, sem menu.
if /i "%~1"=="atualizar" goto quickupdate

:menu
cls
echo.
echo    xWrld  -  por @bkkzito
echo    ==================================
echo.
echo    [1] Instalar / atualizar no Discord
echo    [2] Desinstalar do Discord
echo    [3] Abrir a SEGUNDA CONTA (sandbox)
echo    [4] Abrir pasta de dados do xWrld
echo    [5] Sair
echo.
set "op="
set /p op="   Escolha uma opcao (1-5): "
if "%op%"=="1" goto install
if "%op%"=="2" goto uninstall
if "%op%"=="3" goto second
if "%op%"=="4" goto data
if "%op%"=="5" goto end
goto menu

:checknode
where node >nul 2>nul
if errorlevel 1 (
    echo.
    echo    [!] Node.js nao encontrado.
    echo        Instale a versao LTS em https://nodejs.org e rode este arquivo de novo.
    start "" "https://nodejs.org"
    echo.
    pause
    exit /b 1
)
exit /b 0

:closediscord
echo.
echo    O Discord sera FECHADO para aplicar as mudancas.
set "ok="
set /p ok="   Continuar? (S/N): "
if /i not "%ok%"=="S" exit /b 1
echo    Fechando o Discord...
taskkill /IM Discord.exe /F >nul 2>nul
taskkill /IM DiscordPTB.exe /F >nul 2>nul
taskkill /IM DiscordCanary.exe /F >nul 2>nul
timeout /t 2 /nobreak >nul
exit /b 0

:opendiscord
echo    Abrindo o Discord...
set "UPD=" & set "EXE=" & set "LNKNAME="
if exist "%LOCALAPPDATA%\Discord\Update.exe" (
    set "UPD=%LOCALAPPDATA%\Discord\Update.exe" & set "EXE=Discord.exe" & set "LNKNAME=Discord"
) else if exist "%LOCALAPPDATA%\DiscordPTB\Update.exe" (
    set "UPD=%LOCALAPPDATA%\DiscordPTB\Update.exe" & set "EXE=DiscordPTB.exe" & set "LNKNAME=Discord PTB"
) else if exist "%LOCALAPPDATA%\DiscordCanary\Update.exe" (
    set "UPD=%LOCALAPPDATA%\DiscordCanary\Update.exe" & set "EXE=DiscordCanary.exe" & set "LNKNAME=Discord Canary"
)
if not defined UPD exit /b 0
rem Se este .bat estiver como ADMINISTRADOR, o Discord nao pode herdar isso:
rem o Windows bloqueia arrastar arquivos do Explorer para programas de administrador.
net session >nul 2>nul
if errorlevel 1 (
    start "" "%UPD%" --processStart %EXE%
    exit /b 0
)
echo    (abrindo o Discord como usuario normal, para arrastar arquivos funcionar)
set "LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Discord Inc\%LNKNAME%.lnk"
if exist "%LNK%" (
    start "" explorer.exe "%LNK%"
    exit /b 0
)
runas /trustlevel:0x20000 "\"%UPD%\" --processStart %EXE%" >nul 2>nul
exit /b 0

:quickupdate
call :checknode || goto end
echo.
echo    Atualizando o xWrld (o Discord sera fechado e aberto de novo)...
taskkill /IM Discord.exe /F >nul 2>nul
taskkill /IM DiscordPTB.exe /F >nul 2>nul
taskkill /IM DiscordCanary.exe /F >nul 2>nul
timeout /t 2 /nobreak >nul
node "scripts\check.js"
if errorlevel 1 goto fail
node "scripts\install.js"
if errorlevel 1 goto fail
call :opendiscord
echo.
echo    Pronto! Dentro do Discord, aperte Ctrl+Shift+X para abrir o xWrld.
timeout /t 4 >nul
goto end

:install
call :checknode || goto menu
call :closediscord || goto menu
echo.
echo    Verificando os arquivos do xWrld...
node "scripts\check.js"
if errorlevel 1 goto fail
echo.
node "scripts\install.js"
if errorlevel 1 goto fail
call :opendiscord
echo.
echo    Pronto! Dentro do Discord, aperte Ctrl+Shift+X para abrir o xWrld.
echo.
pause
goto menu

:uninstall
call :checknode || goto menu
call :closediscord || goto menu
node "scripts\uninstall.js"
if errorlevel 1 goto fail
call :opendiscord
echo.
pause
goto menu

:second
rem Abre um segundo Discord com pasta de dados separada (login proprio).
set "APPDIR="
for /f "delims=" %%d in ('dir /b /ad /o-n "%LOCALAPPDATA%\Discord\app-*" 2^>nul') do if not defined APPDIR set "APPDIR=%%d"
if not defined APPDIR (
    echo    [!] Discord nao encontrado em %LOCALAPPDATA%\Discord
    pause
    goto menu
)
set "DISCORD_USER_DATA_DIR=%APPDATA%\xWrld\sandbox\conta2\discord-data"
set "XWRLD_DATA_DIR=%APPDATA%\xWrld\sandbox\conta2\xwrld-data"
set "XWRLD_INSTANCE=conta2"
if not exist "%DISCORD_USER_DATA_DIR%" mkdir "%DISCORD_USER_DATA_DIR%"
if not exist "%XWRLD_DATA_DIR%" mkdir "%XWRLD_DATA_DIR%"
echo    Abrindo a segunda conta... (na primeira vez, faca login com a outra conta)
start "" "%LOCALAPPDATA%\Discord\%APPDIR%\Discord.exe" --multi-instance
set "DISCORD_USER_DATA_DIR="
set "XWRLD_DATA_DIR="
set "XWRLD_INSTANCE="
timeout /t 2 /nobreak >nul
goto menu

:data
if exist "%APPDATA%\xWrld" (start "" "%APPDATA%\xWrld") else (echo    A pasta ainda nao existe - abra o Discord com o xWrld instalado primeiro. & pause)
goto menu

:fail
echo.
echo    [!] Algo deu errado. Leia a mensagem acima e, se precisar, mande um print.
echo.
pause
goto menu

:end
endlocal
exit /b 0
