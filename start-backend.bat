@echo off
:: ================================================================
::  ENIC Connect — Démarrage Backend (Windows CMD)
::  Double-cliquez OU lancez depuis CMD:
::    start-backend.bat          -> H2 local
::    start-backend.bat aiven    -> Aiven MySQL
:: ================================================================

set PROFILE=%~1
if "%PROFILE%"=="" set PROFILE=local

echo.
echo  =========================================
echo   ENIC Connect Backend v2.0
echo  =========================================
echo   API  : http://localhost:8080/api
echo   Mode : %PROFILE%
echo  =========================================
echo.

:: Go to backend directory (relative to this .bat file)
cd /d "%~dp0backend"
echo Repertoire: %CD%
echo.

:: Check Maven in PATH first
where mvn >nul 2>&1
if %ERRORLEVEL% == 0 (
    echo Maven installe detecte.
    set MVN_CMD=mvn
    goto :run
)

:: Try mvnw.cmd wrapper
if exist "mvnw.cmd" (
    echo Utilisation du wrapper mvnw.cmd
    set MVN_CMD=mvnw.cmd
    goto :run
)

:: Maven not found
echo.
echo  [ERREUR] Maven n'est pas installe.
echo.
echo  Installez Maven avec l'une de ces commandes :
echo.
echo    winget install Apache.Maven
echo.
echo  Puis fermez et rouvrez ce terminal.
echo.
pause
exit /b 1

:run
echo Demarrage avec profil: %PROFILE%
echo Ctrl+C pour arreter
echo.

set SPRING_PROFILES_ACTIVE=%PROFILE%
%MVN_CMD% spring-boot:run -Dspring-boot.run.profiles=%PROFILE%

echo.
echo Serveur arrete.
pause
