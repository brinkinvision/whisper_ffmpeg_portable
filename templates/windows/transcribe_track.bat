@echo off
REM Quick transcription of specific audio track
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion
cd /d "%~dp0"

set PATH=%~dp0python;%~dp0python\Scripts;%~dp0ffmpeg;%PATH%
set HOME=%~dp0
set USERPROFILE=%~dp0
set PYTHONIOENCODING=utf-8

if "%~1"=="" (
    echo ============================================
    echo   Transcribe Specific Audio Track
    echo ============================================
    echo.
    echo Usage: transcribe_track.bat VIDEO TRACK [--language LANG] [--model MODEL]
    echo.
    echo Examples:
    echo   transcribe_track.bat video.mp4 0
    echo   transcribe_track.bat video.mp4 1 --language en
    echo   transcribe_track.bat video.mp4 2 --language ru --model base
    echo.
    echo First use list_tracks.bat to see available tracks
    echo.
    pause
    exit /b 0
)

if "%~2"=="" (
    echo [ERROR] Track number required!
    echo.
    echo Usage: transcribe_track.bat VIDEO TRACK [OPTIONS]
    echo.
    echo Use list_tracks.bat to see available tracks
    pause
    exit /b 1
)

set VIDEO=%~1
set VIDEO_NAME=%~nx1
set AUDIO_TRACK=%~2
shift
shift

REM Collect remaining parameters
set PARAMS=
:loop
if not "%~1"=="" (
    set PARAMS=!PARAMS! %1
    shift
    goto loop
)

if not exist "%VIDEO%" (
    echo [ERROR] Video file not found: %VIDEO%
    pause
    exit /b 1
)

echo ============================================
echo   Transcribe Audio Track
echo ============================================
echo.
echo Video: %VIDEO_NAME%
echo Audio track: %AUDIO_TRACK%
echo Options: %PARAMS%
echo.

REM Find the actual stream index for the audio track
echo [1/3] Finding stream index...
set STREAM_INDEX=
set /a COUNT=0
for /f "tokens=*" %%i in ('ffmpeg\ffprobe.exe -v error -select_streams a -show_entries stream^=index -of csv^=p^=0 "%VIDEO%"') do (
    if !COUNT! EQU %AUDIO_TRACK% (
        set STREAM_INDEX=%%i
    )
    set /a COUNT+=1
)

if not defined STREAM_INDEX (
    echo [ERROR] Audio track %AUDIO_TRACK% not found!
    echo Total audio tracks: !COUNT!
    pause
    exit /b 1
)

echo [OK] Audio track %AUDIO_TRACK% = stream %STREAM_INDEX%
echo.

REM Extract audio track using absolute stream index
set TEMP_AUDIO=%~dp0temp_track_%AUDIO_TRACK%_%RANDOM%.wav
echo [2/3] Extracting audio...

ffmpeg\ffmpeg.exe -i "%VIDEO%" -map 0:%STREAM_INDEX% -acodec pcm_s16le -ar 16000 -ac 1 "%TEMP_AUDIO%" -y -hide_banner -loglevel error

if not exist "%TEMP_AUDIO%" (
    echo [ERROR] Failed to extract audio!
    echo.
    echo Debug info:
    ffmpeg\ffprobe.exe -v error -select_streams %STREAM_INDEX% -show_entries stream=codec_name,channels "%VIDEO%"
    pause
    exit /b 1
)

echo [OK] Audio extracted: %TEMP_AUDIO%
echo.

REM Run Whisper
echo [3/3] Running Whisper (GPU accelerated)...
echo.

python\python.exe -m whisper "%TEMP_AUDIO%" %PARAMS% --model_dir "%~dp0models" --verbose True

if errorlevel 1 (
    echo.
    echo [ERROR] Whisper failed!
    del "%TEMP_AUDIO%" 2>nul
    pause
    exit /b 1
)

REM Rename output files with track suffix
set VIDEO_BASE=%VIDEO_NAME:~0,-4%
echo.
echo Renaming output files...
for %%E in (txt srt vtt json tsv) do (
    if exist "%TEMP_AUDIO:~0,-4%.%%E" (
        move "%TEMP_AUDIO:~0,-4%.%%E" "%VIDEO_BASE%_track%AUDIO_TRACK%.%%E" >nul 2>&1
        echo [OK] Created: %VIDEO_BASE%_track%AUDIO_TRACK%.%%E
    )
)

REM Cleanup
del "%TEMP_AUDIO%" 2>nul

echo.
echo ============================================
echo   Done!
echo ============================================
echo.
pause
