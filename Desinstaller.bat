@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title Crown and Adventure - Desinstallation du patch FR

echo ================================================
echo   Crown and Adventure - Desinstallation patch FR
echo ================================================
echo.
echo Faites glisser le dossier "Crown and Adventure" dans cette fenetre
echo (ou tapez son chemin), puis appuyez sur Entree.
echo.
set "JEU="
set /p "JEU=Dossier du jeu : "
if not defined JEU goto :fin
set "JEU=!JEU:"=!"

if not exist "!JEU!\pak_list.txt" (
    echo [ERREUR] Ce dossier ne contient pas le jeu ^(pak_list.txt absent^).
    goto :fin
)

if exist "!JEU!\mod.pak" del /f /q "!JEU!\mod.pak"
if exist "!JEU!\mod.pak.avant-patch-fr" (
    move /y "!JEU!\mod.pak.avant-patch-fr" "!JEU!\mod.pak" >nul
    echo Ancien mod.pak restaure.
)
if exist "!JEU!\pak_list.txt.avant-patch-fr" (
    move /y "!JEU!\pak_list.txt.avant-patch-fr" "!JEU!\pak_list.txt" >nul
    echo pak_list.txt d'origine restaure.
)

echo.
echo Patch FR desinstalle. Le jeu est revenu en anglais.

:fin
echo.
pause
