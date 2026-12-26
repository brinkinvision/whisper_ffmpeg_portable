"""
Whisper Portable - Web Interface (Gradio)
Web interface for transcribing audio and video files
"""

import os
import sys
import subprocess
import gradio as gr
from pathlib import Path
import json
import tempfile
import shutil

# Настройка путей
SCRIPT_DIR = Path(__file__).parent.absolute()
PYTHON_PATH = SCRIPT_DIR / "python" / "python.exe"
FFMPEG_PATH = SCRIPT_DIR / "ffmpeg"
MODELS_DIR = SCRIPT_DIR / "models"

# Доступные модели
AVAILABLE_MODELS = ["tiny", "base", "small", "medium", "large-v3"]

# Languages
LANGUAGES = {
    "auto": "Auto-detect",
    "en": "English",
    "ru": "Russian",
    "es": "Spanish",
    "fr": "French",
    "de": "German",
    "it": "Italian",
    "pt": "Portuguese",
    "pl": "Polish",
    "uk": "Ukrainian",
    "ja": "Japanese",
    "zh": "Chinese",
    "ko": "Korean",
    "ar": "Arabic",
    "hi": "Hindi",
}

def setup_environment():
    """Настройка переменных окружения"""
    env = os.environ.copy()
    env["PATH"] = f"{SCRIPT_DIR / 'python'};{SCRIPT_DIR / 'python' / 'Scripts'};{FFMPEG_PATH};{env.get('PATH', '')}"
    env["HOME"] = str(SCRIPT_DIR)
    env["USERPROFILE"] = str(SCRIPT_DIR)
    return env

def get_audio_tracks(video_path):
    """Получить список аудиодорожек из видеофайла"""
    try:
        env = setup_environment()
        ffprobe_cmd = [
            str(FFMPEG_PATH / "ffprobe.exe"),
            "-v", "quiet",
            "-print_format", "json",
            "-show_streams",
            "-select_streams", "a",
            str(video_path)
        ]
        
        result = subprocess.run(
            ffprobe_cmd,
            capture_output=True,
            text=True,
            env=env
        )
        
        if result.returncode == 0:
            data = json.loads(result.stdout)
            tracks = []
            for idx, stream in enumerate(data.get("streams", [])):
                lang = stream.get("tags", {}).get("language", "unknown")
                title = stream.get("tags", {}).get("title", f"Track {idx}")
                tracks.append(f"{idx}: {title} ({lang})")
            return tracks if tracks else ["0: Default"]
        else:
            return ["0: Default"]
    except Exception as e:
        print(f"Error getting audio tracks: {e}")
        return ["0: Default"]

def transcribe_file(
    file,
    model_name,
    language,
    output_format,
    task_type,
    audio_track=None
):
    """Transcribe file using Whisper"""
    
    if file is None:
        yield "❌ Please upload a file", "", "", None
        return
    
    # Check if model exists
    model_file = MODELS_DIR / f"{model_name}.pt"
    if not model_file.exists():
        yield f"❌ Model {model_name} not found in models/ folder", "", "", None
        return
    
    try:
        log_lines = []
        
        def add_log(msg):
            """Add message to log"""
            log_lines.append(msg)
            return "\n".join(log_lines)
        
        log_text = add_log("=" * 60)
        log_text = add_log("WHISPER TRANSCRIPTION LOG")
        log_text = add_log("=" * 60)
        log_text = add_log("")
        yield "⏳ Preparing...", log_text, "", None
        
        # Create temporary directory
        temp_dir = Path(tempfile.mkdtemp(dir=SCRIPT_DIR))
        log_text = add_log(f"[INFO] Temporary directory: {temp_dir}")
        
        # Copy file to temporary directory
        input_file = temp_dir / Path(file.name).name
        shutil.copy2(file.name, input_file)
        log_text = add_log(f"[INFO] Input file: {Path(file.name).name}")
        log_text = add_log(f"[INFO] Size: {input_file.stat().st_size / (1024*1024):.2f} MB")
        log_text = add_log("")
        yield "⏳ Copying file...", log_text, "", None
        
        # Determine which file to transcribe
        actual_input = input_file
        
        # If specific audio track selected, extract it with FFmpeg
        if audio_track and audio_track != "0: Default":
            track_num = audio_track.split(":")[0]
            log_text = add_log(f"[FFMPEG] Extracting audio track {track_num}...")
            yield f"⏳ Extracting audio track {track_num}...", log_text, "", None
            
            # Create temporary audio file
            temp_audio = temp_dir / f"audio_track_{track_num}.wav"
            
            # Extract audio track with FFmpeg
            env = setup_environment()
            ffmpeg_cmd = [
                str(FFMPEG_PATH / "ffmpeg.exe"),
                "-i", str(input_file),
                "-map", f"0:a:{track_num}",
                "-acodec", "pcm_s16le",
                "-ar", "16000",
                "-ac", "1",
                "-y",
                str(temp_audio)
            ]
            
            log_text = add_log(f"[FFMPEG] Command: {' '.join([str(x) for x in ffmpeg_cmd])}")
            log_text = add_log("")
            yield f"⏳ Running FFmpeg...", log_text, "", None
            
            ffmpeg_result = subprocess.run(
                ffmpeg_cmd,
                capture_output=True,
                text=True,
                env=env
            )
            
            if ffmpeg_result.returncode != 0:
                log_text = add_log(f"[ERROR] FFmpeg failed:")
                log_text = add_log(ffmpeg_result.stderr)
                yield f"❌ Error extracting audio track", log_text, "", None
                return
            
            actual_input = temp_audio
            log_text = add_log(f"[FFMPEG] Audio track extracted successfully: {temp_audio.name}")
            log_text = add_log(f"[FFMPEG] Size: {temp_audio.stat().st_size / (1024*1024):.2f} MB")
            log_text = add_log("")
            yield f"✅ Audio track extracted", log_text, "", None
        
        # Prepare Whisper command
        log_text = add_log("[WHISPER] Preparing transcription...")
        log_text = add_log(f"[WHISPER] Model: {model_name}")
        log_text = add_log(f"[WHISPER] Language: {language}")
        log_text = add_log(f"[WHISPER] Output format: {output_format}")
        log_text = add_log(f"[WHISPER] Task: {task_type}")
        log_text = add_log("")
        yield f"⏳ Preparing Whisper...", log_text, "", None
        
        # Формируем команду
        cmd = [
            str(PYTHON_PATH),
            "-m", "whisper",
            str(actual_input),
            "--model_dir", str(MODELS_DIR),
            "--model", model_name,
            "--output_dir", str(temp_dir),
            "--output_format", output_format,
            "--verbose", "True"
        ]
        
        # Добавляем язык, если не auto
        if language != "auto":
            cmd.extend(["--language", language])
        
        # Добавляем тип задачи
        if task_type == "translate":
            cmd.append("--task")
            cmd.append("translate")
        
        log_text = add_log("[WHISPER] Starting...")
        log_text = add_log("-" * 60)
        yield f"🚀 Starting Whisper...", log_text, "", None
        
        # Run process
        env = setup_environment()
        # Add variable to disable Python buffering
        env["PYTHONUNBUFFERED"] = "1"
        # Force UTF-8 encoding for Windows console
        env["PYTHONIOENCODING"] = "utf-8"
        
        process = subprocess.Popen(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            env=env,
            cwd=temp_dir,
            bufsize=0,  # Disable buffering
            universal_newlines=True
        )
        
        # Read output in real-time
        output_lines = []
        import time
        
        while True:
            line = process.stdout.readline()
            if not line and process.poll() is not None:
                break
            if line:
                line = line.rstrip()
                output_lines.append(line)
                log_text = add_log(line)
                
                # Determine status for display
                status = "⏳ Transcribing..."
                if "Detecting language" in line:
                    status = "🔍 Detecting language..."
                elif "%" in line:
                    status = f"⏳ Processing: {line}"
                elif "Writing" in line or "output" in line.lower():
                    status = "💾 Saving..."
                
                yield status, log_text, "", None
                time.sleep(0.01)  # Small delay for UI update
        
        process.wait()
        
        log_text = add_log("-" * 60)
        
        if process.returncode != 0:
            log_text = add_log(f"[ERROR] Whisper exited with error code: {process.returncode}")
            error_msg = "\n".join(output_lines)
            yield f"❌ Transcription error", log_text, "", None
            return
        
        log_text = add_log("[WHISPER] Transcription completed successfully!")
        log_text = add_log("")
        yield "⏳ Getting results...", log_text, "", None
        
        # Find output file
        base_name = actual_input.stem
        output_file = temp_dir / f"{base_name}.{output_format}"
        
        if not output_file.exists():
            # Try to find any file with the right extension
            output_files = list(temp_dir.glob(f"*.{output_format}"))
            if output_files:
                output_file = output_files[0]
            else:
                log_text = add_log(f"[ERROR] Could not find result file: {base_name}.{output_format}")
                yield f"❌ Could not find result file", log_text, "", None
                return
        
        log_text = add_log(f"[INFO] Result file: {output_file.name}")
        log_text = add_log(f"[INFO] Size: {output_file.stat().st_size / 1024:.2f} KB")
        
        # Read result
        with open(output_file, "r", encoding="utf-8") as f:
            result_text = f.read()
        
        # Copy result file to permanent location before deleting temp folder
        final_output = SCRIPT_DIR / output_file.name
        shutil.copy2(output_file, final_output)
        
        log_text = add_log("")
        log_text = add_log("=" * 60)
        log_text = add_log("COMPLETED SUCCESSFULLY!")
        log_text = add_log("=" * 60)
        
        # Clean up temporary files
        try:
            shutil.rmtree(temp_dir)
        except:
            pass
        
        status_msg = f"✅ Transcription completed successfully!\n\nModel: {model_name}\nLanguage: {LANGUAGES.get(language, language)}\nFormat: {output_format}"
        
        yield status_msg, log_text, result_text, str(final_output)
        
    except Exception as e:
        error_log = add_log(f"[EXCEPTION] {str(e)}")
        import traceback
        error_log = add_log(traceback.format_exc())
        yield f"❌ Error: {str(e)}", error_log, "", None

def check_models():
    """Check available models"""
    available = []
    missing = []
    
    for model in AVAILABLE_MODELS:
        model_file = MODELS_DIR / f"{model}.pt"
        if model_file.exists():
            size_mb = model_file.stat().st_size / (1024 * 1024)
            available.append(f"✅ {model} ({size_mb:.1f} MB)")
        else:
            missing.append(f"❌ {model}")
    
    status = "**Available models:**\n" + "\n".join(available)
    if missing:
        status += "\n\n**Missing models:**\n" + "\n".join(missing)
    
    return status

def update_track_list(file):
    """Update audio track list when file is uploaded"""
    if file is None:
        return gr.update(choices=["0: Default"], value="0: Default", visible=False)
    
    tracks = get_audio_tracks(file.name)
    
    if len(tracks) > 1:
        return gr.update(choices=tracks, value=tracks[0], visible=True)
    else:
        return gr.update(choices=tracks, value=tracks[0], visible=False)

# Create Gradio interface
with gr.Blocks(title="Whisper Portable") as demo:
    
    gr.Markdown("""
    # 🎙️ Whisper Portable - Web Interface
    
    Transcribe audio and video files using OpenAI Whisper
    """)
    
    with gr.Row():
        with gr.Column(scale=1):
            gr.Markdown("### ⚙️ Settings")
            
            model_status = gr.Markdown(check_models())
            
            model_dropdown = gr.Dropdown(
                choices=AVAILABLE_MODELS,
                value="base",
                label="Whisper Model",
                info="Larger models are more accurate but slower"
            )
            
            language_dropdown = gr.Dropdown(
                choices=list(LANGUAGES.keys()),
                value="auto",
                label="Language",
                info="Select language or leave auto-detect"
            )
            
            task_radio = gr.Radio(
                choices=[("Transcribe", "transcribe"), ("Translate to English", "translate")],
                value="transcribe",
                label="Task"
            )
            
            format_dropdown = gr.Dropdown(
                choices=["txt", "srt", "vtt", "json", "tsv"],
                value="txt",
                label="Output Format"
            )
        
        with gr.Column(scale=2):
            gr.Markdown("### 📁 Upload File")
            
            file_input = gr.File(
                label="Upload audio or video file",
                file_types=["audio", "video", ".mp3", ".mp4", ".wav", ".mkv", ".avi", ".mov", ".flac", ".m4a"]
            )
            
            audio_track_dropdown = gr.Dropdown(
                choices=["0: Default"],
                value="0: Default",
                label="Audio Track",
                info="Select track for videos with multiple audio streams",
                visible=False
            )
            
            transcribe_btn = gr.Button("🚀 Start Transcription", variant="primary", size="lg")
    
    gr.Markdown("### 📊 Результаты")
    
    with gr.Row():
        status_output = gr.Textbox(
            label="Статус",
            lines=3,
            interactive=False
        )
    
    with gr.Row():
        log_output = gr.Textbox(
            label="Лог выполнения (в реальном времени)",
            lines=10,
            interactive=False,
            max_lines=15
        )
    
    with gr.Row():
        result_output = gr.Textbox(
            label="Транскрипция",
            lines=15,
            interactive=False
        )
    
    download_output = gr.File(
        label="Скачать результат",
        visible=True
    )
    
    gr.Markdown("""
    ---
    ### 💡 Подсказки:
    - **tiny**: Самая быстрая модель, подходит для простых задач
    - **base**: Хороший баланс скорости и качества (рекомендуется)
    - **small**: Улучшенная точность
    - **medium**: Высокая точность для сложного аудио
    - **large-v3**: Максимальная точность (требует много времени)
    
    Поддерживаемые форматы: MP3, MP4, WAV, MKV, AVI, MOV, FLAC, M4A и другие
    """)
    
    # Обработчики событий
    file_input.change(
        fn=update_track_list,
        inputs=[file_input],
        outputs=[audio_track_dropdown]
    )
    
    transcribe_btn.click(
        fn=transcribe_file,
        inputs=[
            file_input,
            model_dropdown,
            language_dropdown,
            format_dropdown,
            task_radio,
            audio_track_dropdown
        ],
        outputs=[status_output, log_output, result_output, download_output]
    )

if __name__ == "__main__":
    print("=" * 50)
    print("  Whisper Portable - Web Interface")
    print("=" * 50)
    print()
    print("Запуск веб-сервера...")
    print()
    
    # Проверяем наличие Gradio
    try:
        import gradio
        print(f"✅ Gradio {gradio.__version__} обнаружен")
    except ImportError:
        print("❌ Gradio не установлен!")
        print("Установите его командой:")
        print(f"  {PYTHON_PATH} -m pip install gradio")
        sys.exit(1)
    
    # Запускаем интерфейс
    demo.launch(
        server_name="127.0.0.1",
        server_port=7860,
        share=False,
        inbrowser=True,
        theme=gr.themes.Soft()
    )
