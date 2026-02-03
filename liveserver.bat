@echo off
setlocal enabledelayedexpansion

REM בדיקה אם Python מותקן
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH!
    echo.
    echo Please install Python from: https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation.
    echo.
    pause
    exit /b
)

REM בדיקה אם גררו קובץ על הסקריפט
if "%~1"=="" (
    echo Please drag and drop an HTML file onto this script.
    echo.
    pause
    exit /b
)

REM שמירת נתיב הקובץ המלא
set "FILE_PATH=%~1"
set "FILE_DIR=%~dp1"
set "FILE_NAME=%~nx1"

REM בדיקה שהקובץ קיים
if not exist "%FILE_PATH%" (
    echo ERROR: File not found: %FILE_PATH%
    echo.
    pause
    exit /b
)

echo ============================================
echo Starting live server for: %FILE_NAME%
echo Directory: %FILE_DIR%
echo ============================================
echo.

REM מציאת פורט פנוי (נשתמש ב-8080 כברירת מחדל)
set PORT=8080

REM מעבר לתיקיית הקובץ
cd /d "%FILE_DIR%"

REM הרצת Python HTTP Server
echo Starting server on port %PORT%...
start /b python -m http.server %PORT% 2>nul

REM המתנה קצרה כדי שהשרת יעלה
timeout /t 2 /nobreak >nul

REM יצירת כתובת ה-URL
set "URL=http://localhost:%PORT%/%FILE_NAME%"

REM ניסיון לפתוח ב-Chrome, אחר כך ב-Edge
echo Opening in browser...
where chrome >nul 2>&1
if %errorlevel%==0 (
    start chrome "%URL%"
    echo ^> Opened in Chrome
) else (
    where msedge >nul 2>&1
    if %errorlevel%==0 (
        start msedge "%URL%"
        echo ^> Opened in Edge
    ) else (
        start "" "%URL%"
        echo ^> Opened in default browser
    )
)

echo.
echo ============================================
echo Live server is running!
echo URL: %URL%
echo.
echo Press any key or close this window to stop the server
echo ============================================
echo.

REM המתנה ללחיצת מקש - כשסוגרים את הקונסול, התהליך יסתיים
pause >nul

REM סגירת השרת
echo.
echo Stopping server...
taskkill /f /im python.exe /fi "MEMUSAGE gt 1" >nul 2>&1

echo Server stopped.
timeout /t 1 /nobreak >nul