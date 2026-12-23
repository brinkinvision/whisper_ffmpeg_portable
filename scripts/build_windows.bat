@echo off
REM Build Whisper Portable for Windows
REM This script downloads all necessary components and creates a portable distribution

setlocal enabledelayedexpansion

echo ============================================
echo   Whisper Portable Builder for Windows
echo ============================================
echo.

REM Configuration
set PYTHON_VERSION=3.11.6
set PYTHON_EMBED_URL=https://www.python.org/ftp/python/%PYTHON_VERSION%/python-%PYTHON_VERSION%-embed-amd64.zip
set FFMPEG_URL=https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl-shared.zip
set WHISPER_VERSION=20231117

REM Get script directory
set SCRIPT_DIR=%~dp0
set ROOT_DIR=%SCRIPT_DIR%..
set DIST_DIR=%ROOT_DIR%\whisper_portable_%date:~-4%%date:~3,2%%date:~0,2%
set TEMP_DIR=%ROOT_DIR%\temp_build

REM Create directories
echo [1/6] Creating directories...
if exist "%DIST_DIR%" (
    echo Distribution directory exists. Renaming to _old...
    rename "%DIST_DIR%" whisper_portable_%date:~-4%%date:~3,2%%date:~0,2%_old
)
mkdir "%DIST_DIR%"
mkdir "%DIST_DIR%\python"
mkdir "%DIST_DIR%\ffmpeg"
mkdir "%DIST_DIR%\models"
mkdir "%DIST_DIR%\.cache\whisper"
mkdir "%TEMP_DIR%"

REM Download Python Embedded
echo.
echo [2/6] Downloading Python %PYTHON_VERSION% Embedded...
if not exist "%TEMP_DIR%\python_embed.zip" (
    echo Downloading from: %PYTHON_EMBED_URL%
    powershell -Command "Invoke-WebRequest -Uri '%PYTHON_EMBED_URL%' -OutFile '%TEMP_DIR%\python_embed.zip'"
)
echo Extracting Python...
powershell -Command "Expand-Archive -Path '%TEMP_DIR%\python_embed.zip' -DestinationPath '%DIST_DIR%\python' -Force"

REM Configure Python to enable pip and site-packages
echo Configuring Python environment...
(
    echo python311.zip
    echo .
    echo Lib\site-packages
    echo.
    echo import site
) > "%DIST_DIR%\python\python311._pth"

REM Download FFmpeg
echo.
echo [3/6] Downloading FFmpeg...
if not exist "%TEMP_DIR%\ffmpeg.zip" (
    echo Downloading from: %FFMPEG_URL%
    powershell -Command "Invoke-WebRequest -Uri '%FFMPEG_URL%' -OutFile '%TEMP_DIR%\ffmpeg.zip'"
)
echo Extracting FFmpeg...
powershell -Command "Expand-Archive -Path '%TEMP_DIR%\ffmpeg.zip' -DestinationPath '%TEMP_DIR%\ffmpeg_temp' -Force"
xcopy "%TEMP_DIR%\ffmpeg_temp\ffmpeg-master-latest-win64-gpl-shared\bin\*.exe" "%DIST_DIR%\ffmpeg\" /Y /Q
xcopy "%TEMP_DIR%\ffmpeg_temp\ffmpeg-master-latest-win64-gpl-shared\bin\*.dll" "%DIST_DIR%\python\" /Y /Q

REM Setup Python environment
echo.
echo [4/6] Setting up Python environment...

REM Create site-packages directory
if not exist "%DIST_DIR%\python\Lib\site-packages" mkdir "%DIST_DIR%\python\Lib\site-packages"

REM Install pip
if not exist "%TEMP_DIR%\get-pip.py" (
    echo Downloading get-pip.py...
    powershell -Command "Invoke-WebRequest -Uri 'https://bootstrap.pypa.io/get-pip.py' -OutFile '%TEMP_DIR%\get-pip.py'"
)
echo Installing pip...
"%DIST_DIR%\python\python.exe" "%TEMP_DIR%\get-pip.py" --no-warn-script-location

REM Verify pip installation
echo Verifying pip installation...
"%DIST_DIR%\python\python.exe" -m pip --version
if errorlevel 1 (
    echo ERROR: Failed to install pip
    pause
    exit /b 1
)

REM Install PyTorch with CUDA support (GPU)
echo.
echo Installing PyTorch with CUDA support (this may take several minutes)...
echo Downloading from PyTorch repository...
"%DIST_DIR%\python\python.exe" -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121 --no-warn-script-location --target "%DIST_DIR%\python\Lib\site-packages"
if errorlevel 1 (
    echo WARNING: Failed to install PyTorch with CUDA. Trying CPU version...
    "%DIST_DIR%\python\python.exe" -m pip install torch torchvision torchaudio --no-warn-script-location --target "%DIST_DIR%\python\Lib\site-packages"
)

REM Install Whisper
echo.
echo Installing OpenAI Whisper...
"%DIST_DIR%\python\python.exe" -m pip install openai-whisper --no-warn-script-location --target "%DIST_DIR%\python\Lib\site-packages"
if errorlevel 1 (
    echo WARNING: Failed to install whisper. You may need to install it manually.
)

REM Install Gradio for web interface
echo.
echo Installing Gradio for web interface...
"%DIST_DIR%\python\python.exe" -m pip install gradio --no-warn-script-location --target "%DIST_DIR%\python\Lib\site-packages"
if errorlevel 1 (
    echo WARNING: Failed to install Gradio. Web interface will not work.
)

REM Copy models
echo.
echo [5/6] Copying Whisper models...
if exist "%ROOT_DIR%\models" (
    echo Copying pre-downloaded models from %ROOT_DIR%\models...
    xcopy "%ROOT_DIR%\models\*.pt" "%DIST_DIR%\models\" /Y /Q
    echo Models copied successfully.
) else (
    echo Downloading Whisper models...
    "%DIST_DIR%\python\python.exe" "%ROOT_DIR%\scripts\download_models.py" --output "%DIST_DIR%\models" --cache "%DIST_DIR%\.cache\whisper"
)

REM Copy essential scripts only
echo.
echo [6/6] Copying scripts and documentation...

REM Main transcription scripts
copy "%ROOT_DIR%\templates\windows\transcribe.bat" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\transcribe_track.bat" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\list_tracks.bat" "%DIST_DIR%\" /Y >nul

REM Utility scripts
copy "%ROOT_DIR%\templates\windows\check_gpu.bat" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\upgrade_to_gpu.bat" "%DIST_DIR%\" /Y >nul

REM Web interface files
copy "%ROOT_DIR%\templates\windows\web_interface.py" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\start.bat" "%DIST_DIR%\" /Y >nul

REM Documentation
copy "%ROOT_DIR%\templates\windows\README.txt" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\USAGE.txt" "%DIST_DIR%\" /Y >nul
copy "%ROOT_DIR%\templates\windows\CHEATSHEET.txt" "%DIST_DIR%\" /Y >nul

echo.
echo Copied essential files:
echo   Scripts:
echo     - transcribe.bat (single audio)
echo     - transcribe_track.bat (multi-track)
echo     - list_tracks.bat (show tracks)
echo     - check_gpu.bat (verify GPU)
echo     - upgrade_to_gpu.bat (CPU to GPU)
echo   Web Interface:
echo     - start.bat (web interface launcher)
echo     - web_interface.py (Gradio web UI)
echo   Documentation:
echo     - README.txt
echo     - USAGE.txt
echo     - CHEATSHEET.txt

REM Create config
echo [DEFAULT] > "%DIST_DIR%\config.ini"
echo model = base >> "%DIST_DIR%\config.ini"
echo language = auto >> "%DIST_DIR%\config.ini"

REM Cleanup
echo.
echo Cleaning up temporary files...
rmdir /s /q "%TEMP_DIR%"

echo.
echo ============================================
echo   Build Complete!
echo ============================================
echo.
echo Distribution created: %DIST_DIR%
echo.
echo Total size:
for /f "tokens=3" %%a in ('dir "%DIST_DIR%" /s /-c ^| find "File(s)"') do set size=%%a
echo   !size! bytes
echo.
echo Next steps:
echo   1. Navigate to: %DIST_DIR%
echo   2. Console mode: run.bat video.mp4 --language ru
echo   3. Web Interface: start.bat (opens in browser)
echo.
pause
