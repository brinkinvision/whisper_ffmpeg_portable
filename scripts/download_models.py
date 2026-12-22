#!/usr/bin/env python3
"""
Download Whisper models
Downloads all or specified Whisper models to local directory
"""

import argparse
import os
import sys
from pathlib import Path

try:
    import whisper
except ImportError:
    print("ERROR: whisper not installed. Install with: pip install openai-whisper")
    sys.exit(1)

# Available models
AVAILABLE_MODELS = ['tiny', 'base', 'small', 'medium', 'large', 'large-v1', 'large-v2', 'large-v3']

def download_model(model_name: str, output_dir: Path, cache_dir: Path):
    """Download a single model"""
    print(f"\nDownloading model: {model_name}")
    print("-" * 50)
    
    try:
        # Set cache directory
        os.environ['XDG_CACHE_HOME'] = str(cache_dir.parent)
        os.environ['HOME'] = str(cache_dir.parent.parent)
        
        # Download model (this will cache it)
        model = whisper.load_model(model_name, download_root=str(cache_dir))
        
        # Copy to output directory
        cache_file = cache_dir / f"{model_name}.pt"
        output_file = output_dir / f"{model_name}.pt"
        
        if cache_file.exists():
            import shutil
            shutil.copy2(cache_file, output_file)
            print(f"✓ Model {model_name} downloaded and saved to: {output_file}")
            print(f"  Size: {output_file.stat().st_size / 1024 / 1024:.1f} MB")
        else:
            print(f"✓ Model {model_name} downloaded to cache")
        
        return True
    except Exception as e:
        print(f"✗ Error downloading model {model_name}: {e}")
        return False

def main():
    parser = argparse.ArgumentParser(
        description='Download Whisper models for portable distribution',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Download all models
  python download_models.py --output ./models --cache ./.cache/whisper
  
  # Download specific models
  python download_models.py --output ./models --models tiny base small
  
  # Download only base model
  python download_models.py --output ./models --models base
        """
    )
    
    parser.add_argument(
        '--output', '-o',
        type=Path,
        default=Path('./models'),
        help='Output directory for models (default: ./models)'
    )
    
    parser.add_argument(
        '--cache', '-c',
        type=Path,
        default=Path('./.cache/whisper'),
        help='Cache directory for models (default: ./.cache/whisper)'
    )
    
    parser.add_argument(
        '--models', '-m',
        nargs='+',
        default=['tiny', 'base', 'small', 'medium', 'large-v3'],
        choices=AVAILABLE_MODELS,
        help='Models to download (default: tiny base small medium large-v3)'
    )
    
    parser.add_argument(
        '--list', '-l',
        action='store_true',
        help='List available models and exit'
    )
    
    args = parser.parse_args()
    
    # List models
    if args.list:
        print("Available models:")
        for model in AVAILABLE_MODELS:
            print(f"  - {model}")
        return 0
    
    # Create directories
    args.output.mkdir(parents=True, exist_ok=True)
    args.cache.mkdir(parents=True, exist_ok=True)
    
    print("=" * 50)
    print("  Whisper Model Downloader")
    print("=" * 50)
    print(f"\nOutput directory: {args.output}")
    print(f"Cache directory: {args.cache}")
    print(f"\nModels to download: {', '.join(args.models)}")
    print()
    
    # Download models
    success_count = 0
    for model in args.models:
        if download_model(model, args.output, args.cache):
            success_count += 1
    
    # Summary
    print("\n" + "=" * 50)
    print("  Download Summary")
    print("=" * 50)
    print(f"\nSuccessfully downloaded: {success_count}/{len(args.models)} models")
    print(f"\nModels in {args.output}:")
    for model_file in sorted(args.output.glob("*.pt")):
        size_mb = model_file.stat().st_size / 1024 / 1024
        print(f"  {model_file.name:15} {size_mb:>8.1f} MB")
    
    total_size = sum(f.stat().st_size for f in args.output.glob("*.pt")) / 1024 / 1024 / 1024
    print(f"\nTotal size: {total_size:.2f} GB")
    
    return 0 if success_count == len(args.models) else 1

if __name__ == '__main__':
    sys.exit(main())
