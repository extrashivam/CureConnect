@echo off
echo ===================================================
echo   CureConnect Environment Setup & Server Launcher
echo ===================================================
echo.

:: Set environment variables
set "JAVA_HOME=C:\Program Files\Microsoft\jdk-11.0.31.11-hotspot"
set "PATH=C:\Program Files\Microsoft\jdk-11.0.31.11-hotspot\bin;C:\apache-maven-3.9.15\bin;%PATH%"

echo [+] Verifying Java Installation...
java -version
if %errorlevel% neq 0 (
    echo [ERROR] Java 11 could not be found! Please make sure it is installed.
    pause
    exit /b 1
)
echo.

echo [+] Verifying Maven Installation...
call mvn -version
if %errorlevel% neq 0 (
    echo [ERROR] Maven could not be found! Please make sure it is installed.
    pause
    exit /b 1
)
echo.

echo [+] Checking and clearing port 8080 (if occupied)...
powershell -Command "$conn = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue; if ($conn) { echo '[+] Stopping process occupying port 8080...'; Stop-Process -Id $conn.OwningProcess -Force -Confirm:$false }"
echo.

echo [+] Rebuilding and launching CureConnect...
call mvn clean tomcat7:run
pause
