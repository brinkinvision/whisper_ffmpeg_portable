╔══════════════════════════════════════════════════════════╗
║           WHISPER PORTABLE - GPU ACCELERATED             ║
║              Ready-to-use transcription tool             ║
╚══════════════════════════════════════════════════════════╝

✅ INSTALLED & READY

This portable Whisper installation includes:
  ✓ Python 3.11.6 Embedded
  ✓ OpenAI Whisper with GPU support (CUDA 12.1)
  ✓ PyTorch with CUDA
  ✓ FFmpeg for audio extraction
  ✓ 5 Whisper models (tiny, base, small, medium, large-v3)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🚀 QUICK START

Single audio video:
  transcribe.bat video.mp4 --language en --model base

Multi-audio video:
  list_tracks.bat video.mkv
  transcribe_track.bat video.mkv 2 --language en --model base

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 DOCUMENTATION

USAGE.txt       - Complete command reference
CHEATSHEET.txt  - Quick command examples

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 MAIN COMMANDS

transcribe.bat VIDEO [--language LANG] [--model MODEL]
  → Transcribe single-audio videos
  
transcribe_track.bat VIDEO TRACK [--language LANG] [--model MODEL]
  → Transcribe specific audio track

list_tracks.bat VIDEO
  → Show all audio tracks in video

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚡ MODELS

tiny    - 10-20 sec  - Basic quality
base    - 30-60 sec  - ⭐ Recommended
small   - 1-2 min    - Better quality
medium  - 3-5 min    - High quality
large-v3 - 5-10 min  - Best quality

(Times for 10-min video with GPU)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔧 UTILITIES

check_gpu.bat        - Verify GPU is working
upgrade_to_gpu.bat   - Upgrade CPU→GPU version

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Ready to transcribe! See USAGE.txt for detailed instructions.
