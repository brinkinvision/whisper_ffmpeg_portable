@echo off
REM List audio tracks in video file
chcp 65001 >nul 2>&1
cd /d "%~dp0"

REM Setup environment - critical for DLL loading
set PATH=%~dp0python;%~dp0ffmpeg;%PATH%

if "%~1"=="" (
    echo ============================================
    echo   List Audio Tracks
    echo ============================================
    echo.
    echo Usage: list_tracks.bat VIDEO
    echo.
    echo Example:
    echo   list_tracks.bat video.mp4
    echo.
    pause
    exit /b 0
)

set VIDEO=%~1

if not exist "%VIDEO%" (
    echo [ERROR] File not found: %VIDEO%
    pause
    exit /b 1
)

if not exist "%~dp0ffmpeg\ffprobe.exe" (
    echo [ERROR] FFprobe not found in ffmpeg folder!
    pause
    exit /b 1
)

echo ============================================
echo   Audio Tracks in: %~nx1
echo ============================================
echo.
echo Analyzing...
echo.

REM Use absolute paths for reliability
"%~dp0ffmpeg\ffprobe.exe" -v error -select_streams a -show_entries stream=index,codec_name,channels,sample_rate:stream_tags=language,title -of compact=p=0:nk=1 "%VIDEO%" 2>&1

if errorlevel 1 (
    echo.
    echo [ERROR] Failed to analyze video!
    echo.
    echo Possible issues:
    echo - Corrupted video file
    echo - No audio tracks in video
    echo - Missing DLL files
    pause
    exit /b 1
)

echo.
echo ============================================
echo.
echo To transcribe a specific track:
echo   transcribe_track.bat "%VIDEO%" 0
echo   transcribe_track.bat "%VIDEO%" 0 --language en --model base
echo.
echo Or use interactive selection:
echo   select_track.bat "%VIDEO%"
echo.
pause
