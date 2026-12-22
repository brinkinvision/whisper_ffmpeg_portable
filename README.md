# Whisper Portable Builder

Universal build system for creating portable OpenAI Whisper installations for Windows and Linux with GPU acceleration support.

## Features

- ✅ **Fully Portable** - No installation required, runs from any location
- ✅ **GPU Accelerated** - CUDA 12.1 support for 10-50x faster processing
- ✅ **Self-Contained** - Includes Python, FFmpeg, and all dependencies
- ✅ **Multi-Track Support** - Handle videos with multiple audio tracks
- ✅ **Pre-configured** - Ready to use scripts and documentation
- ✅ **Cross-Platform** - Windows and Linux support

## Quick Start

### Build Portable Installation

**Windows:**
```cmd
cd scripts
build_windows.bat
```

**Linux:**
```bash
cd scripts
bash build_linux.sh
```

### Use Portable Installation

```cmd
cd whisper_portable_20261221

# Single audio track
transcribe.bat video.mp4 --language en --model base

# Multiple audio tracks
list_tracks.bat video.mkv
transcribe_track.bat video.mkv 2 --language en --model base
```

## What's Included

### Core Components
- **Python 3.11.6** - Embedded, portable
- **OpenAI Whisper** - Latest version with GPU support
- **PyTorch 2.5.1** - With CUDA 12.1
- **FFmpeg** - For audio extraction
- **5 Whisper Models** - tiny, base, small, medium, large-v3

### Scripts
- **`transcribe.bat`** - Transcribe single-audio videos
- **`transcribe_track.bat`** - Transcribe specific audio track
- **`list_tracks.bat`** - Show all audio tracks in video
- **`check_gpu.bat`** - Verify GPU acceleration
- **`upgrade_to_gpu.bat`** - Upgrade CPU to GPU version

### Documentation
- **`README.txt`** - Quick start guide
- **`USAGE.txt`** - Complete command reference
- **`CHEATSHEET.txt`** - Command examples

## Project Structure

```
whisper_portable_git/
├── README.md                   # This file
├── LICENSE                     # License information
├── scripts/                    # Build scripts
│   ├── build_windows.bat      # Windows build script
│   ├── build_linux.sh         # Linux build script
│   └── download_models.py     # Model downloader
├── docs/                       # Documentation
│   ├── BUILDING.md            # Build instructions
│   ├── USAGE_WINDOWS.md       # Windows usage guide
│   ├── USAGE_LINUX.md         # Linux usage guide
│   └── GPU_SETUP.md           # GPU setup guide
├── templates/                  # Script templates
│   ├── windows/               # Windows scripts
│   └── linux/                 # Linux scripts
└── models/                     # Pre-downloaded models (optional)
```

## System Requirements

### Windows
- Windows 10/11 x64
- PowerShell 5.1+
- For GPU: NVIDIA GPU (GTX 900+ or RTX series) with latest drivers
- 8-10 GB free disk space

### Linux
- Ubuntu 18.04+ / Debian 10+ / Fedora 30+ / Arch Linux
- bash, wget/curl
- For GPU: NVIDIA GPU with CUDA support
- 8-10 GB free disk space

## Usage Examples

### Basic Transcription

```cmd
# Auto-detect language
transcribe.bat video.mp4

# Specify language for better accuracy
transcribe.bat movie.mp4 --language en --model base

# Fast processing
transcribe.bat video.mp4 --language ru --model tiny

# High quality
transcribe.bat video.mp4 --language de --model medium
```

### Multi-Track Videos

```cmd
# Step 1: See available audio tracks
list_tracks.bat series.mkv

# Output:
# 1|ac3|48000|2|rus|Russian DVO    ← Track 0
# 2|ac3|48000|2|rus|Russian Dub    ← Track 1  
# 3|ac3|48000|2|eng|English        ← Track 2

# Step 2: Transcribe specific tracks
transcribe_track.bat series.mkv 0 --language ru --model base  # Russian
transcribe_track.bat series.mkv 2 --language en --model base  # English
```

### Batch Processing

```cmd
# Process all MP4 files
for %f in (*.mp4) do transcribe.bat "%f" --language en --model base

# Process all MKV files, specific track
for %f in (*.mkv) do transcribe_track.bat "%f" 2 --language en --model base
```

## Model Performance

Processing time for 10-minute video:

| Model | Quality | GPU Time | CPU Time | Use Case |
|-------|---------|----------|----------|----------|
| tiny | Basic | 10-20 sec | 2-5 min | Quick tests |
| base | Good | 30-60 sec | 10-15 min | **Recommended** |
| small | Better | 1-2 min | 20-40 min | Better accuracy |
| medium | High | 3-5 min | 1-2 hours | Professional |
| large-v3 | Best | 5-10 min | 3-5 hours | Maximum quality |

**GPU provides 10-50x speedup!**

## Documentation

- **[BUILDING.md](docs/BUILDING.md)** - How to build portable installation
- **[USAGE_WINDOWS.md](docs/USAGE_WINDOWS.md)** - Windows usage guide
- **[USAGE_LINUX.md](docs/USAGE_LINUX.md)** - Linux usage guide
- **[GPU_SETUP.md](docs/GPU_SETUP.md)** - GPU acceleration setup

## Building from Source

### Pre-download Models (Optional)

Download models before building to avoid re-downloading:

```cmd
python scripts\download_models.py --output models
```

### Windows Build

```cmd
cd scripts
build_windows.bat
```

Creates: `whisper_portable_YYYYMMDD/` with everything included.

### Customization

Edit `scripts/build_windows.bat` to:
- Select specific models
- Change Python version
- Add custom scripts
- Modify configuration

See [BUILDING.md](docs/BUILDING.md) for details.

## GPU Acceleration

### Automatic Setup

Build script automatically installs PyTorch with CUDA 12.1 support.

### Manual Upgrade

If you have CPU-only version:

```cmd
cd whisper_portable_YYYYMMDD
upgrade_to_gpu.bat
```

### Verification

```cmd
check_gpu.bat
```

Should show:
- `CUDA available: True`
- GPU name and CUDA version

See [GPU_SETUP.md](docs/GPU_SETUP.md) for detailed instructions.

## Output Formats

- **TXT** - Plain text transcription
- **SRT** - SubRip subtitles (most compatible)
- **VTT** - WebVTT subtitles (web)
- **JSON** - Full data with word-level timestamps
- **TSV** - Tab-separated values

## Supported Languages

90+ languages including:

| Code | Language | Code | Language |
|------|----------|------|----------|
| `en` | English | `ru` | Русский |
| `es` | Español | `de` | Deutsch |
| `fr` | Français | `it` | Italiano |
| `ja` | 日本語 | `zh` | 中文 |
| `ko` | 한국어 | `pt` | Português |

[See full list in documentation](docs/USAGE_WINDOWS.md#language-codes)

## Distribution

The portable build is:
- **Fully self-contained** - No dependencies
- **Relocatable** - Works from any location
- **USB-friendly** - Run from external drive
- **Multi-instance** - Multiple versions can coexist
- **Clean removal** - Just delete the folder

Package as ZIP or 7z for distribution.

## Contributing

Contributions welcome:
- Bug reports
- Feature requests
- Pull requests
- Documentation improvements
- Translations

## Troubleshooting

### GPU Not Working

```cmd
check_gpu.bat
```

If shows `CUDA available: False`:
1. Update NVIDIA drivers
2. Run `upgrade_to_gpu.bat`
3. Restart computer

### Wrong Audio Track

```cmd
# Always check tracks first
list_tracks.bat video.mkv

# Use correct track number (starts from 0)
transcribe_track.bat video.mkv TRACK_NUMBER --language en
```
