@echo off
REM Whisper Portable - Web Interface Launcher (English)
cd /d "%~dp0"

echo ============================================
echo   Whisper Portable - Web Interface
echo ============================================
echo.
echo Starting web interface...
echo The browser will open automatically.
echo.
echo Interface address: http://127.0.0.1:7860
echo Press Ctrl+C to stop the server
echo.
echo ============================================
echo.

REM Setup paths
set PATH=%~dp0python;%~dp0python\Scripts;%~dp0ffmpeg;%PATH%
set HOME=%~dp0
set USERPROFILE=%~dp0

REM Check for Gradio
echo Checking dependencies...
python\python.exe -c "import gradio" 2>nul
if errorlevel 1 (
    echo.
    echo [!] Gradio not installed. Installing...
    echo.
    python\python.exe -m pip install gradio --quiet
    if errorlevel 1 (
        echo.
        echo [ERROR] Failed to install Gradio
        pause
        exit /b 1
    )
    echo [OK] Gradio installed successfully!
    echo.
)

REM Launch web interface
echo Launching web interface...
echo.
echo Browser will open automatically.
echo Press Ctrl+C to stop
echo.

python\python.exe web_interface.py

if errorlevel 1 (
    echo.
    echo [ERROR] Error launching interface
    pause
    exit /b 1
)
