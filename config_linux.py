"""
Configuration settings for PDF24 OCR Batch Processor - Linux Edition
Uses Wine to run Windows PDF24 executables
"""
import os
from pathlib import Path

# Wine prefix (optional - leave as None to use default ~/.wine)
WINE_PREFIX = None  # or set to a custom path like "/home/user/.wine_pdf24"

# PDF24 OCR Tool Path (Windows path that Wine will execute)
# Since PDF24 is installed at ~/PDF24, we need to tell Wine where to find it
PDF24_INSTALL_DIR = os.path.expanduser("~/PDF24")
OCR_TOOL_PATH = os.path.join(PDF24_INSTALL_DIR, "pdf24-Ocr.exe")

# Default folders (Linux paths)
DEFAULT_INPUT_FOLDER = os.path.expanduser("~/PDF_Work/Input")
DEFAULT_OUTPUT_FOLDER = os.path.expanduser("~/PDF_Work/Output")
DEFAULT_ERROR_FOLDER = os.path.expanduser("~/PDF_Work/Error")
DEFAULT_DUPLICATE_FOLDER = os.path.expanduser("~/PDF_Work/Duplicate")

# OCR Settings
OCR_LANGUAGES = "eng+kan"  # English + Kannada
OCR_DPI = 300              # DPI for processing
OCR_DESKEW = True          # Correct skewed pages
OCR_REMOVE_BACKGROUND = False  # Remove page background

# Worker settings
MIN_WORKERS = 1
MAX_WORKERS = 22
DEFAULT_WORKERS = 3

# File settings
SUPPORTED_EXTENSIONS = [".pdf"]

# State file to track progress (for crash recovery)
STATE_FILE = "processing_state.json"

# Platform detection
import platform
IS_LINUX = platform.system() == "Linux"
IS_WINDOWS = platform.system() == "Windows"
