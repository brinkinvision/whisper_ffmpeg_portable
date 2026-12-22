@echo off
REM Check GPU capabilities and CUDA support

cd /d "%~dp0"

set PATH=%~dp0python;%~dp0python\Scripts;%PATH%

echo ============================================
echo   GPU Detection and CUDA Check
echo ============================================
echo.

echo [1] Checking for NVIDIA GPU...
where nvidia-smi >nul 2>nul
if errorlevel 1 (
    echo NVIDIA GPU driver NOT detected
    echo.
    echo If you have an NVIDIA GPU:
    echo   - Install latest drivers from nvidia.com/drivers
    echo   - Restart your computer
    echo.
) else (
    echo NVIDIA GPU driver detected!
    echo.
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv
    echo.
)

echo [2] Checking PyTorch and CUDA...
"%~dp0python\python.exe" -c "import torch; print('PyTorch version:', torch.__version__); print('CUDA compiled:', torch.version.cuda if hasattr(torch.version, 'cuda') else 'No'); print('CUDA available:', torch.cuda.is_available()); print('CUDA device count:', torch.cuda.device_count() if torch.cuda.is_available() else 0); print('Current device:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'CPU only')"

echo.
echo ============================================
echo   Summary
echo ============================================
echo.
echo If CUDA is available: You can use GPU acceleration!
echo If CUDA is NOT available: Run upgrade_to_gpu.bat
echo.
pause
