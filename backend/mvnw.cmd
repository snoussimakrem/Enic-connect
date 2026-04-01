@REM ============================================================
@REM Maven Wrapper for Windows
@REM If Maven is installed (mvn in PATH): uses it directly
@REM If not: downloads Maven 3.9.6 automatically
@REM ============================================================
@echo off
setlocal EnableDelayedExpansion

set MAVEN_HOME_CACHE=%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.6
set MAVEN_DOWNLOAD_URL=https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.6/apache-maven-3.9.6-bin.zip
set MAVEN_ZIP=%TEMP%\apache-maven-3.9.6-bin.zip

@REM Try system Maven first
where mvn >nul 2>&1
if !ERRORLEVEL! == 0 (
    mvn %*
    goto :eof
)

@REM Try cached Maven
if exist "%MAVEN_HOME_CACHE%\bin\mvn.cmd" (
    echo Using cached Maven: %MAVEN_HOME_CACHE%
    set "PATH=%MAVEN_HOME_CACHE%\bin;%PATH%"
    mvn %*
    goto :eof
)

@REM Download Maven
echo Maven not found. Downloading Maven 3.9.6...
echo This will only happen once.
echo.

if not exist "%USERPROFILE%\.m2\wrapper\dists" mkdir "%USERPROFILE%\.m2\wrapper\dists"

powershell -Command "& { [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; Invoke-WebRequest -Uri '%MAVEN_DOWNLOAD_URL%' -OutFile '%MAVEN_ZIP%' -UseBasicParsing }"

if !ERRORLEVEL! NEQ 0 (
    echo.
    echo [ERREUR] Telechargement echoue. Verifiez votre connexion internet.
    echo Ou installez Maven manuellement:  winget install Apache.Maven
    pause
    exit /b 1
)

echo Extracting Maven...
powershell -Command "Expand-Archive -Path '%MAVEN_ZIP%' -DestinationPath '%USERPROFILE%\.m2\wrapper\dists' -Force"
del "%MAVEN_ZIP%"

set "PATH=%MAVEN_HOME_CACHE%\bin;%PATH%"
echo Maven 3.9.6 installed to %MAVEN_HOME_CACHE%
echo.
mvn %*
