"""
Configuration settings for PDF24 OCR Batch Processor
Auto-detects OS and uses appropriate paths (Windows/Linux)
"""
import platform
import os
from pathlib import Path

# Detect operating system
IS_LINUX = platform.system() == "Linux"
IS_WINDOWS = platform.system() == "Windows"

# PDF24 OCR Tool Path - OS-specific
if IS_LINUX:
    # Linux: PDF24 installed via Wine
    PDF24_INSTALL_DIR = os.path.expanduser("~/PDF24")
    OCR_TOOL_PATH = os.path.join(PDF24_INSTALL_DIR, "pdf24-Ocr.exe")

    # Wine prefix (optional - leave as None to use default ~/.wine)
    WINE_PREFIX = None  # or set to a custom path like "/home/user/.wine_pdf24"
else:
    # Windows: Native PDF24 installation
    OCR_TOOL_PATH = r"C:\Program Files\PDF24\pdf24-Ocr.exe"
    WINE_PREFIX = None  # Not used on Windows

# Default folders - OS-specific
if IS_LINUX:
    # Linux paths
    DEFAULT_INPUT_FOLDER = os.path.expanduser("~/PDF_Work/Input")
    DEFAULT_OUTPUT_FOLDER = os.path.expanduser("~/PDF_Work/Output")
    DEFAULT_ERROR_FOLDER = os.path.expanduser("~/PDF_Work/Error")
    DEFAULT_DUPLICATE_FOLDER = os.path.expanduser("~/PDF_Work/Duplicate")
else:
    # Windows paths
    DEFAULT_INPUT_FOLDER = r"C:\PDF_Work\Input"
    DEFAULT_OUTPUT_FOLDER = r"C:\PDF_Work\Output"
    DEFAULT_ERROR_FOLDER = r"C:\PDF_Work\Error"
    DEFAULT_DUPLICATE_FOLDER = r"C:\PDF_Work\Duplicate"

# OCR Settings (same for all platforms)
OCR_LANGUAGES = "eng+kan"  # English + Kannada
OCR_DPI = 300              # DPI for processing
OCR_DESKEW = True          # Correct skewed pages
OCR_REMOVE_BACKGROUND = False  # Remove page background

# Worker settings (same for all platforms)
# Auto-detect CPU cores and set reasonable limits
import os as _os
_cpu_count = _os.cpu_count() or 4
MIN_WORKERS = 1
MAX_WORKERS = min(22, _cpu_count * 2)  # Cap at 2x CPU cores or 22
DEFAULT_WORKERS = min(4, _cpu_count)   # Default to CPU count or 4

# File settings (same for all platforms)
SUPPORTED_EXTENSIONS = [".pdf"]

# State file to track progress (for crash recovery)
STATE_FILE = "processing_state.json"

# Debug info
if __name__ == "__main__":
    print(f"Operating System: {platform.system()}")
    print(f"Platform: {'Linux' if IS_LINUX else 'Windows' if IS_WINDOWS else 'Other'}")
    print(f"OCR Tool Path: {OCR_TOOL_PATH}")
    print(f"Input Folder: {DEFAULT_INPUT_FOLDER}")
    print(f"Output Folder: {DEFAULT_OUTPUT_FOLDER}")
