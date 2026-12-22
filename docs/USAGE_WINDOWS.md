# Whisper Portable - Windows Usage Guide

## Overview

Whisper Portable for Windows is a self-contained transcription tool with GPU acceleration support. No installation required - just extract and run.

## Quick Start

### Single Audio Track Video

```cmd
transcribe.bat video.mp4 --language en --model base
```

### Multi-Audio Track Video

```cmd
# Step 1: List available audio tracks
list_tracks.bat video.mkv

# Step 2: Transcribe specific track
transcribe_track.bat video.mkv 2 --language en --model base
```

## Main Scripts

### 1. `transcribe.bat` - Single Audio Videos

**Syntax:**
```cmd
transcribe.bat VIDEO [--language LANG] [--model MODEL] [OPTIONS]
```

**Parameters:**
- `VIDEO` - Path to video file (required)
- `--language` - Language code (optional, auto-detect if omitted)
- `--model` - Model: `tiny`, `base`, `small`, `medium`, `large-v3`
- `--output_format` - Format: `txt`, `srt`, `vtt`, `json`
- `--task` - Task: `transcribe` (default) or `translate` (to English)

**Examples:**

```cmd
# Basic usage with language
transcribe.bat movie.mp4 --language en

# Specify model for quality/speed balance
transcribe.bat video.mp4 --language ru --model base

# Fast processing
transcribe.bat video.mp4 --language en --model tiny

# High quality
transcribe.bat video.mp4 --language de --model medium

# Translate to English
transcribe.bat video.mp4 --task translate

# Only SRT subtitles
transcribe.bat video.mp4 --language en --output_format srt
```

**Output Files:**
- `video.txt` - Plain text transcription
- `video.srt` - SubRip subtitles
- `video.vtt` - WebVTT subtitles
- `video.json` - Full data with timestamps
- `video.tsv` - Tab-separated values

---

### 2. `list_tracks.bat` - Show Audio Tracks

**Syntax:**
```cmd
list_tracks.bat VIDEO
```

**Purpose:**  
Shows all audio tracks in a video file with codec, sample rate, channels, and language information.

**Example:**

```cmd
list_tracks.bat series.mkv
```

**Output:**
```
============================================
  Audio Tracks in: series.mkv
============================================

Analyzing...

1|ac3|48000|2|rus|Russian DVO
2|ac3|48000|2|rus|Russian Dub
3|ac3|48000|2|eng|English Original

============================================
```

**Track Numbering:**
- Track 0 = First audio (1|ac3...)
- Track 1 = Second audio (2|ac3...)
- Track 2 = Third audio (3|ac3...)

---

### 3. `transcribe_track.bat` - Specific Audio Track

**Syntax:**
```cmd
transcribe_track.bat VIDEO TRACK [--language LANG] [--model MODEL] [OPTIONS]
```

**Parameters:**
- `VIDEO` - Path to video file (required)
- `TRACK` - Track number from `list_tracks.bat` (required, starts from 0)
- `--language` - Language code (recommended)
- `--model` - Model name
- Other options same as `transcribe.bat`

**Workflow:**

```cmd
# Step 1: Identify tracks
list_tracks.bat movie.mkv

# Step 2: Transcribe Russian track (Track 0)
transcribe_track.bat movie.mkv 0 --language ru --model base

# Step 3: Transcribe English track (Track 2)
transcribe_track.bat movie.mkv 2 --language en --model base
```

**Output Files:**
- `video_track0.txt`
- `video_track0.srt`
- `video_track2.txt`
- `video_track2.srt`
- etc.

---

## Model Selection

| Model | Quality | GPU Time* | CPU Time* | Use Case |
|-------|---------|-----------|-----------|----------|
| `tiny` | Basic | 10-20 sec | 2-5 min | Quick tests, drafts |
| `base` | Good | 30-60 sec | 10-15 min | **⭐ Recommended** |
| `small` | Better | 1-2 min | 20-40 min | Better accuracy |
| `medium` | High | 3-5 min | 1-2 hours | Professional work |
| `large-v3` | Best | 5-10 min | 3-5 hours | Maximum quality |

*For 10-minute video

**Recommendation:**
- Start with `base` - best balance
- Use `tiny` for testing or speed-critical work
- Use `medium` or `large-v3` for important content

---

## Language Codes

Common languages:

| Code | Language | Code | Language |
|------|----------|------|----------|
| `en` | English | `ru` | Русский |
| `es` | Español | `de` | Deutsch |
| `fr` | Français | `it` | Italiano |
| `ja` | 日本語 | `zh` | 中文 |
| `ko` | 한국어 | `pt` | Português |
| `ar` | العربية | `hi` | हिन्दी |
| `tr` | Türkçe | `pl` | Polski |
| `uk` | Українська | `nl` | Nederlands |

**Auto-detection:**  
Omit `--language` parameter for automatic language detection (slower and less accurate).

**Recommendation:**  
Always specify language when known for faster processing and better accuracy.

---

## Utility Scripts

### `check_gpu.bat`

Verify GPU and CUDA are working:

```cmd
check_gpu.bat
```

**Expected output with GPU:**
```
CUDA available: True
CUDA version: 12.1
GPU: NVIDIA GeForce RTX 3060
```

### `upgrade_to_gpu.bat`

Upgrade from CPU to GPU version:

```cmd
upgrade_to_gpu.bat
```

**Requirements:**
- NVIDIA GPU (GTX 900+ or RTX series)
- Latest NVIDIA drivers
- ~3 GB free disk space
- Internet connection

---

## Common Scenarios

### Single-Language Movie

```cmd
transcribe.bat movie.mp4 --language en --model base
```

### TV Series with Multiple Audio Tracks

```cmd
# Check available tracks
list_tracks.bat s01e01.mkv

# Transcribe Russian track
transcribe_track.bat s01e01.mkv 0 --language ru --model base

# Transcribe English track
transcribe_track.bat s01e01.mkv 2 --language en --model base
```

### Batch Processing

Process all MP4 files:
```cmd
for %f in (*.mp4) do transcribe.bat "%f" --language en --model base
```

Process all MKV files, specific track:
```cmd
for %f in (*.mkv) do transcribe_track.bat "%f" 2 --language en --model base
```

### Quick Test with Tiny Model

```cmd
transcribe.bat test.mp4 --language en --model tiny
```

### Professional Quality

```cmd
transcribe.bat interview.mp4 --language en --model medium
```

---

## Output Formats

### SRT (SubRip)
Most compatible subtitle format. Works with most video players.

```cmd
transcribe.bat video.mp4 --language en --output_format srt
```

### VTT (WebVTT)
Web-optimized subtitle format.

```cmd
transcribe.bat video.mp4 --language en --output_format vtt
```

### TXT (Plain Text)
No timestamps, just transcribed text.

```cmd
transcribe.bat video.mp4 --language en --output_format txt
```

### JSON (Full Data)
Complete data with word-level timestamps for custom processing.

```cmd
transcribe.bat video.mp4 --language en --output_format json
```

### Multiple Formats

```cmd
transcribe.bat video.mp4 --language en --output_format txt --output_format srt
```

---

## Tips & Best Practices

1. **Always Specify Language**  
   Faster processing and better accuracy

2. **Use `base` Model**  
   Best balance of speed and quality

3. **Check GPU First**  
   Run `check_gpu.bat` to verify GPU acceleration

4. **Multi-Track Videos**  
   Always run `list_tracks.bat` first to identify correct track

5. **Close GPU Applications**  
   Close games, browsers with GPU acceleration for maximum speed

6. **Disk Space**  
   Ensure sufficient free space for temporary audio files

7. **Long Videos**  
   Use `base` or `small` models for videos longer than 1 hour

---

## Troubleshooting

### Slow Processing

**Check GPU:**
```cmd
check_gpu.bat
```

Should show `CUDA available: True`

**Solution:** Run `upgrade_to_gpu.bat` if using CPU-only version

### Wrong Audio Track Transcribed

**Solution:**
```cmd
list_tracks.bat video.mkv
transcribe_track.bat video.mkv CORRECT_TRACK_NUMBER --language en
```

### "No audio in this track" Error

**Cause:** Incorrect track number

**Solution:**
```cmd
# Re-check track numbers
list_tracks.bat video.mkv

# Use correct track number (starts from 0)
transcribe_track.bat video.mkv 0 --language en
```

### Out of Memory

**Solution:**
- Use smaller model (`tiny` or `base`)
- Close other GPU applications
- Process shorter video segments

### DLL Not Found

**Cause:** Running from wrong directory

**Solution:** Always run scripts from the portable installation folder

---

## Documentation Files

- **README.txt** - Quick start guide
- **USAGE.txt** - Complete command reference (this file in TXT format)
- **CHEATSHEET.txt** - Quick command examples

---

## GPU vs CPU Performance

**10-minute video processing time:**

| Model | GPU (CUDA) | CPU |
|-------|------------|-----|
| tiny | 10-20 sec | 2-5 min |
| base | 30-60 sec | 10-15 min |
| small | 1-2 min | 20-40 min |
| medium | 3-5 min | 1-2 hours |
| large-v3 | 5-10 min | 3-5 hours |

**GPU provides 10-50x speedup!**

---

## Support

For detailed command syntax and more examples, see:
- `USAGE.txt` - Full documentation
- `CHEATSHEET.txt` - Quick reference

For GPU setup, see:
- `GPU_SETUP.md` - GPU acceleration guide
