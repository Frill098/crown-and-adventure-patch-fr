@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Crown and Adventure - Installation du patch FR
cd /d "%~dp0"

echo ==============================================
echo   Crown and Adventure - Patch de traduction FR
echo ==============================================
echo.

if not exist "%~dp0mod.pak" (
    echo [ERREUR] mod.pak est introuvable a cote de ce script.
    echo Decompressez TOUTE l'archive avant de lancer Installer.bat.
    goto :fin
)

set "JEU="

rem 1) Le patch a ete decompresse directement dans le dossier du jeu
call :verifier "%~dp0."
if defined JEU goto :installer
call :verifier "%~dp0.."
if defined JEU goto :installer

rem 2) Version installee avec un programme d'installation (cle de desinstallation)
for %%k in ("HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Crown and Adventure_is1" "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Crown and Adventure_is1" "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Crown and Adventure_is1") do (
    if not defined JEU for /f "tokens=2,*" %%a in ('reg query %%k /v InstallLocation 2^>nul ^| "%SystemRoot%\System32\find.exe" "InstallLocation"') do call :verifier "%%b."
)
if defined JEU goto :confirmer

rem 3) Recherche dans les bibliotheques Steam
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| "%SystemRoot%\System32\find.exe" "SteamPath"') do set "STEAM=%%b"
if defined STEAM (
    set "STEAM=!STEAM:/=\!"
    call :verifier "!STEAM!\steamapps\common\Crown and Adventure"
    if not defined JEU if exist "!STEAM!\steamapps\libraryfolders.vdf" (
        for /f "tokens=1,*" %%a in ('"%SystemRoot%\System32\find.exe" /i "path" ^< "!STEAM!\steamapps\libraryfolders.vdf"') do (
            if not defined JEU (
                set "LIB=%%~b"
                set "LIB=!LIB:\\=\!"
                call :verifier "!LIB!\steamapps\common\Crown and Adventure"
            )
        )
    )
)
if defined JEU goto :confirmer

rem 4) Emplacements courants
for %%l in (C D E F G H) do (
    if not defined JEU call :verifier "%%l:\Games\Crown and Adventure"
    if not defined JEU call :verifier "%%l:\Jeux\Crown and Adventure"
    if not defined JEU call :verifier "%%l:\Program Files\Crown and Adventure"
    if not defined JEU call :verifier "%%l:\Program Files (x86)\Crown and Adventure"
)
if defined JEU goto :confirmer

rem 5) Demande manuelle
:demander
echo Dossier du jeu introuvable automatiquement.
echo Faites glisser le dossier "Crown and Adventure" dans cette fenetre
echo (ou tapez son chemin), puis appuyez sur Entree.
echo C'est le dossier qui contient pak_list.txt et data0.pak.
echo.
set "SAISIE="
set /p "SAISIE=Dossier du jeu : "
if not defined SAISIE goto :fin
set "SAISIE=!SAISIE:"=!"
call :verifier "!SAISIE!"
if defined JEU goto :installer
echo.
echo [ERREUR] Ce dossier ne contient pas le jeu (pak_list.txt absent).
echo Indiquez le dossier ou le jeu est INSTALLE, pas celui du patch.
echo Exemple : D:\Games\Crown and Adventure
echo.
goto :demander

:confirmer
echo Jeu trouve : !JEU!
set "REP="
set /p "REP=Installer le patch dans ce dossier ? (O/N) : "
if /i not "!REP!"=="O" goto :demander

:installer
echo.
echo Installation dans : !JEU!
echo.

rem Sauvegarde d'un eventuel mod.pak d'un autre mod
if exist "!JEU!\mod.pak" (
    fc /b "!JEU!\mod.pak" "%~dp0mod.pak" >nul 2>&1
    if errorlevel 1 if not exist "!JEU!\mod.pak.avant-patch-fr" (
        copy /y "!JEU!\mod.pak" "!JEU!\mod.pak.avant-patch-fr" >nul
        echo Ancien mod.pak sauvegarde sous mod.pak.avant-patch-fr
    )
)

rem Le jeu doit charger mod.pak en premier
findstr /x /i /c:"mod.pak" "!JEU!\pak_list.txt" >nul
if errorlevel 1 (
    if not exist "!JEU!\pak_list.txt.avant-patch-fr" copy /y "!JEU!\pak_list.txt" "!JEU!\pak_list.txt.avant-patch-fr" >nul
    (echo mod.pak& type "!JEU!\pak_list.txt.avant-patch-fr") > "!JEU!\pak_list.txt"
    echo pak_list.txt mis a jour ^(mod.pak ajoute en tete^).
)

copy /y "%~dp0mod.pak" "!JEU!\mod.pak" >nul
if errorlevel 1 (
    echo [ERREUR] Copie impossible. Relancez Installer.bat en tant qu'administrateur
    echo ^(clic droit ^> Executer en tant qu'administrateur^).
    goto :fin
)

echo.
echo  Patch FR installe avec succes.
echo.
echo  IMPORTANT : dans les options du jeu, la langue doit etre reglee
echo  sur ENGLISH. Le patch remplace les textes anglais par le francais.
echo.

:fin
echo.
pause
exit /b

rem Definit JEU si le dossier %1 contient le jeu
:verifier
if exist "%~1\pak_list.txt" if exist "%~1\data0.pak" for %%d in ("%~1") do set "JEU=%%~fd"
exit /b
