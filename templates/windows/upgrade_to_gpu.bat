@echo off
REM Upgrade PyTorch from CPU to GPU version with CUDA support
REM This will reinstall PyTorch with CUDA 12.1 support

cd /d "%~dp0"

echo ============================================
echo   Upgrade PyTorch to GPU (CUDA) Version
echo ============================================
echo.
echo This will:
echo   1. Uninstall current CPU-only PyTorch
echo   2. Install PyTorch with CUDA 12.1 support
echo   3. Enable GPU acceleration for Whisper
echo.
echo Requirements:
echo   - NVIDIA GPU (GTX 900 series or newer)
echo   - Latest NVIDIA drivers installed
echo.
echo This may download 2-3 GB of data and take 10-20 minutes.
echo.
pause

set PATH=%~dp0python;%~dp0python\Scripts;%PATH%

echo.
echo [1/3] Checking current PyTorch installation...
"%~dp0python\python.exe" -c "import torch; print('Current PyTorch:', torch.__version__); print('CUDA available:', torch.cuda.is_available())"

echo.
echo [2/3] Uninstalling CPU version of PyTorch...
"%~dp0python\python.exe" -m pip uninstall -y torch torchvision torchaudio

echo.
echo [3/3] Installing PyTorch with CUDA 12.1 support...
echo This may take several minutes, please wait...
"%~dp0python\python.exe" -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121 --target "%~dp0python\Lib\site-packages"

if errorlevel 1 (
    echo.
    echo [ERROR] Installation failed!
    echo.
    echo Possible reasons:
    echo   - No internet connection
    echo   - Not enough disk space (need ~3 GB free)
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================
echo   Verifying GPU Installation
echo ============================================
echo.
"%~dp0python\python.exe" -c "import torch; print('PyTorch version:', torch.__version__); print('CUDA available:', torch.cuda.is_available()); print('CUDA version:', torch.version.cuda if torch.cuda.is_available() else 'N/A'); print('GPU:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'N/A')"

echo.
echo ============================================
echo   Upgrade Complete!
echo ============================================
echo.
echo If CUDA shows as 'available: True', GPU acceleration is working!
echo If CUDA shows as 'available: False', check:
echo   - Your NVIDIA drivers are up to date
echo   - Your GPU supports CUDA (GTX 900+ / RTX series)
echo.
echo Now run: run.bat video.mp4 --language en --model base
echo It should be 10-50x faster!
echo.
pause
