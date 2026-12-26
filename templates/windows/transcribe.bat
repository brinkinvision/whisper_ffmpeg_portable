@echo off
REM Portable Whisper transcription
cd /d "%~dp0"

set PATH=%~dp0python;%~dp0python\Scripts;%~dp0ffmpeg;%PATH%
set HOME=%~dp0
set USERPROFILE=%~dp0
set PYTHONIOENCODING=utf-8

if "%~1"=="" (
    echo Usage: transcribe.bat VIDEO [--language LANG] [--model MODEL]
    echo.
    echo Examples:
    echo   transcribe.bat video.mp4
    echo   transcribe.bat video.mp4 --language en
    echo   transcribe.bat video.mp4 --language en --model base
    echo.
    pause
    exit /b 0
)

echo ============================================
echo   Whisper Transcription (GPU Accelerated)
echo ============================================
echo.
echo File: %~1
echo.

python\python.exe -m whisper %* --model_dir "%~dp0models" --verbose True

if errorlevel 1 (
    echo.
    echo [ERROR] Failed!
    pause
    exit /b 1
)

echo.
echo ============================================
echo   Done!
echo ============================================
echo.
echo Output files are in the current folder.
echo.
pause
