# Building Whisper Portable

This guide explains how to build a portable Whisper installation for Windows or Linux.

## Overview

The build process creates a self-contained installation with:
- Embedded Python 3.11
- OpenAI Whisper
- PyTorch with GPU support (CUDA 12.1)
- FFmpeg for audio extraction
- Pre-downloaded Whisper models
- Ready-to-use scripts

## Windows Build

### Requirements

- Windows 10/11 x64
- PowerShell 5.1+
- Internet connection for downloading components
- ~5 GB free disk space

### Pre-download Models (Optional but Recommended)

Before building, download models to `models/` folder:

```cmd
# Download all models
python scripts\download_models.py --output models

# Or download specific models
python scripts\download_models.py --output models --models tiny base small
```

Models will be copied instead of downloaded during build.

### Build Command

```cmd
cd scripts
build_windows.bat
```

### Build Process

The script will:

1. **Create directory structure**
   - `whisper_portable_YYYYMMDD/`

2. **Download Python 3.11.6 Embedded** (~50 MB)
   - Extracts to `python/`
   - Configures `python311._pth` for site-packages

3. **Download FFmpeg** (~150 MB)
   - Static build with shared libraries
   - Extracts to `ffmpeg/`
   - DLLs copied to `python/` for runtime

4. **Install Python packages**
   - Downloads and installs pip
   - Installs PyTorch with CUDA 12.1 (~2.5 GB)
   - Installs OpenAI Whisper
   - All packages go to `python/Lib/site-packages`

5. **Copy Whisper models** (~5 GB)
   - From `models/` if available
   - Otherwise downloads automatically

6. **Copy scripts and documentation**
   - `transcribe.bat` - Main transcription script
   - `transcribe_track.bat` - Multi-track support
   - `list_tracks.bat` - Show audio tracks
   - `check_gpu.bat` - GPU verification
   - `upgrade_to_gpu.bat` - CPU to GPU upgrade
   - Documentation files (README, USAGE, CHEATSHEET)

### Build Output

```
whisper_portable_20261221/
├── python/              # Embedded Python + packages
├── ffmpeg/              # FFmpeg executables
├── models/              # Whisper models (*.pt)
├── .cache/              # Whisper cache
├── transcribe.bat       # Main script
├── transcribe_track.bat # Multi-track script
├── list_tracks.bat      # Show tracks
├── check_gpu.bat        # Check GPU
├── upgrade_to_gpu.bat   # Upgrade to GPU
├── README.txt           # Quick start
├── USAGE.txt            # Full documentation
└── CHEATSHEET.txt       # Command reference
```

Total size: ~8 GB (including all models)

---

## Linux Build

### Requirements

- Ubuntu 18.04+ / Debian 10+ / Fedora 30+ / Arch Linux
- bash
- wget or curl
- Python 3.8+
- ~5 GB free disk space

### Build Command

```bash
cd scripts
bash build_linux.sh
```

### Build Process

Similar to Windows but with:
- Python portable installation via pyenv or system Python
- FFmpeg static build for Linux
- Shell scripts instead of batch files

---

## Customizing the Build

### Select Specific Models

Edit `scripts/build_windows.bat` before building:

```batch
REM In the models section, modify to copy only specific models
xcopy "%ROOT_DIR%\models\tiny.pt" "%DIST_DIR%\models\" /Y /Q
xcopy "%ROOT_DIR%\models\base.pt" "%DIST_DIR%\models\" /Y /Q
```

Or pre-download only needed models:

```cmd
python scripts\download_models.py --output models --models base small
```

### Change Python Version

Edit `scripts/build_windows.bat`:

```batch
set PYTHON_VERSION=3.11.6
set PYTHON_EMBED_URL=https://www.python.org/ftp/python/%PYTHON_VERSION%/python-%PYTHON_VERSION%-embed-amd64.zip
```

### CPU-Only Build

To build without GPU support (smaller size, ~1 GB less):

Edit `scripts/build_windows.bat` and change:

```batch
REM Install PyTorch CPU version instead
"%DIST_DIR%\python\python.exe" -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu --target "%DIST_DIR%\python\Lib\site-packages"
```

### Add Custom Scripts

Place your scripts in `templates/windows/` before building:

```
templates/
└── windows/
    ├── transcribe.bat
    ├── your_custom_script.bat
    └── ...
```

They will be automatically copied during build.

---

## Build Script Details

### Directory Structure

```
whisper_portable_git/
├── scripts/
│   ├── build_windows.bat      # Main build script
│   ├── build_linux.sh          # Linux build script
│   └── download_models.py      # Model downloader
├── templates/
│   ├── windows/                # Windows scripts & docs
│   └── linux/                  # Linux scripts & docs
├── models/                     # Pre-downloaded models
└── docs/                       # Documentation
```

### Build Script Options

The build script automatically:
- Checks for existing builds (renames to `_old`)
- Creates temporary directory for downloads
- Verifies installations
- Cleans up temporary files

### Error Handling

If build fails:

1. **Check internet connection** - Required for downloads
2. **Check disk space** - Need ~10 GB free during build
3. **Check antivirus** - May block downloads
4. **Manual cleanup**:
   ```cmd
   rmdir /s /q temp_build
   rmdir /s /q whisper_portable_YYYYMMDD
   ```
5. **Try again** - Re-run build script

---

## GPU Support

### Automatic GPU Detection

Build script automatically installs PyTorch with CUDA 12.1 support.

### Requirements for GPU

- NVIDIA GPU (GTX 900+ or RTX series)
- Latest NVIDIA drivers from nvidia.com/drivers
- CUDA support will be detected at runtime

### Fallback to CPU

If GPU installation fails during build:
- Script automatically falls back to CPU version
- Users can upgrade later with `upgrade_to_gpu.bat`

---

## Distribution

### Creating Archive

After successful build:

```cmd
# Create ZIP archive
powershell Compress-Archive -Path whisper_portable_20261221 -DestinationPath whisper_portable_20261221.zip

# Or use 7-Zip for better compression
7z a -t7z -mx=9 whisper_portable_20261221.7z whisper_portable_20261221\
```

### Portable Installation

The build is fully portable:
- No registry entries
- No system-wide installations
- Can be moved to any location
- Can run from USB drive
- Multiple installations can coexist

### Distribution Checklist

- [ ] All models present (`models/*.pt`)
- [ ] Python configured (`python311._pth`)
- [ ] FFmpeg DLLs in place (`python/*.dll`)
- [ ] Scripts copied (`*.bat`)
- [ ] Documentation included (`*.txt`)
- [ ] Test on clean system

---

## Testing the Build

### Quick Test

```cmd
cd whisper_portable_20261221

# Test Python
python\python.exe --version

# Test pip
python\python.exe -m pip --version

# Test Whisper import
python\python.exe -c "import whisper; print('OK')"

# Test GPU
check_gpu.bat

# Test transcription (requires test video)
transcribe.bat test_video.mp4 --language en --model tiny
```

### Full Test

1. Test all models
2. Test multi-track videos
3. Test all output formats
4. Verify GPU acceleration
5. Check all scripts work

---

## Troubleshooting Build Issues

### Python Installation Fails

**Error:** `No module named pip`

**Solution:**
- Delete `python/` folder
- Re-download Python embedded
- Ensure `python311._pth` has `import site` uncommented

### PyTorch Installation Fails

**Error:** `No matching distribution found`

**Solution:**
- Check internet connection
- Try CPU version first
- Manually install: 
  ```cmd
  python\python.exe -m pip install torch --index-url https://download.pytorch.org/whl/cu121
  ```

### Models Not Copied

**Error:** `Models folder empty`

**Solution:**
- Ensure `models/*.pt` files exist in source
- Check file permissions
- Manually copy:
  ```cmd
  xcopy models\*.pt whisper_portable_20261221\models\ /Y
  ```

### FFmpeg Missing DLLs

**Error:** `avcodec-63.dll not found`

**Solution:**
- Verify DLLs in `python/` folder
- Re-extract FFmpeg
- Manually copy DLLs from `ffmpeg_temp\bin\` to `python\`

---

## Advanced Customization

### Custom Model Location

Modify scripts to use external model directory:

```batch
REM In transcribe.bat
set MODEL_DIR=D:\whisper_models
python\python.exe -m whisper %* --model_dir "%MODEL_DIR%"
```

### Add Pre-commit Hooks

Create `.kiro/hooks/` for automation during development.

### Multi-language Documentation

Add translations in `templates/windows/`:
- `README_RU.txt`
- `README_ES.txt`
- etc.

---

## Build Optimization

### Reduce Size

1. **Remove unused models** - Keep only `tiny` and `base` (~200 MB)
2. **CPU-only build** - Skip CUDA libraries (~1 GB saved)
3. **Compress with 7-Zip** - 30-40% size reduction

### Speed Up Build

1. **Pre-download everything** - Cache downloads in `temp_build/`
2. **Local PyPI mirror** - Use corporate mirror for packages
3. **Skip model download** - Use pre-downloaded models

---

## Continuous Integration

### Automated Builds

Example GitHub Actions workflow:

```yaml
name: Build Whisper Portable
on:
  push:
    branches: [ main ]
jobs:
  build:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build
        run: scripts\build_windows.bat
      - name: Upload artifact
        uses: actions/upload-artifact@v3
        with:
          name: whisper-portable
          path: whisper_portable_*
```

---

## Support

For issues during build:
1. Check this documentation
2. Review build script output
3. Check `temp_build/` for download issues
4. Verify all requirements met

---

## Version History

- **v2.0** - Simplified scripts, GPU support, multi-track
- **v1.5** - Added GPU acceleration
- **v1.0** - Initial portable build
