# PDF24 OCR Processor - Linux Installation Guide

This guide explains how to run the PDF24 OCR Processor on Linux using Wine.

## Prerequisites

### 1. Install Wine

PDF24 is a Windows application. You need Wine to run it on Linux.

```bash
# Enable 32-bit architecture
sudo dpkg --add-architecture i386

# Update package list
sudo apt update

# Install Wine
sudo apt install -y wine wine32 wine64 winetricks

# Verify installation
wine --version
```

### 2. Install Python Dependencies

```bash
# Install Python packages
pip install -r requirements.txt
```

## Installation Steps

### 1. PDF24 Location

The OCR processor expects PDF24 to be installed at:
- `~/PDF24/pdf24-Ocr.exe`

If your PDF24 installation is at a different location, update [config_linux.py](config_linux.py):
```python
PDF24_INSTALL_DIR = "/path/to/your/PDF24"
```

### 2. Create Working Directories

The processor uses these folders (created automatically on first run):
- `~/PDF_Work/Input` - Drop PDF files here for processing
- `~/PDF_Work/Output` - OCR'd files appear here
- `~/PDF_Work/Error` - Failed files moved here
- `~/PDF_Work/Duplicate` - Already-processed files moved here

You can customize these paths in [config_linux.py](config_linux.py).

### 3. Test PDF24 with Wine

Before running the full application, test that PDF24 works with Wine:

```bash
# Test Wine with PDF24
wine ~/PDF24/pdf24-Ocr.exe --help
```

If you see PDF24 help output, Wine is configured correctly!

## Running the Application

### Option 1: Web UI (Streamlit)

Launch the web interface for manual batch processing:

```bash
./start.sh
```

Then open your browser to: http://localhost:8501

### Option 2: Background Worker (systemd)

For automatic background processing:

```bash
# Run the installation script
./install_service.sh

# Choose option [1] to install the service
# This will:
# - Create a systemd service
# - Start it automatically on boot
# - Monitor ~/PDF_Work/Input for new files
# - Process them automatically
```

**Service Management:**
```bash
# Check status
sudo systemctl status pdf24-ocr-worker

# View logs
sudo journalctl -u pdf24-ocr-worker -f

# Stop service
sudo systemctl stop pdf24-ocr-worker

# Start service
sudo systemctl start pdf24-ocr-worker

# Restart service
sudo systemctl restart pdf24-ocr-worker
```

## Configuration

### OCR Settings

Edit [config_linux.py](config_linux.py) to customize:

```python
# OCR languages (see available languages with: wine pdf24-Ocr.exe --help)
OCR_LANGUAGES = "eng+kan"  # English + Kannada

# Processing quality
OCR_DPI = 300  # Higher = better quality, slower processing

# Corrections
OCR_DESKEW = True  # Fix skewed scans
OCR_REMOVE_BACKGROUND = False  # Remove page background
```

### Worker Settings

```python
# Parallel processing (higher = faster, more CPU/memory)
MIN_WORKERS = 1
MAX_WORKERS = 22
DEFAULT_WORKERS = 3  # Recommended starting value
```

### Auto-Start Settings

The background worker reads settings from [auto_start.json](auto_start.json):

```json
{
  "enabled": true,
  "check_interval": 60
}
```

- `enabled`: Set to `false` to disable the worker
- `check_interval`: Seconds between folder checks (default: 60)

## Troubleshooting

### Wine Issues

**Problem:** Wine fails to run PDF24
```bash
# Initialize Wine prefix (first run only)
winecfg

# This will create ~/.wine and configure Wine
# Just close the configuration window when it appears
```

**Problem:** Font rendering issues
```bash
# Install Microsoft core fonts
winetricks corefonts
```

### Permission Issues

**Problem:** Cannot create folders or access files
```bash
# Make sure you have write permissions
chmod -R u+w ~/PDF_Work
```

### Service Won't Start

**Problem:** systemd service fails to start
```bash
# Check the logs
sudo journalctl -u pdf24-ocr-worker -n 50

# Common issues:
# - Python path incorrect
# - Wine not installed
# - Missing dependencies
```

### Performance Issues

**Problem:** OCR processing is slow

1. Reduce parallel workers in [config_linux.py](config_linux.py):
   ```python
   DEFAULT_WORKERS = 1  # Process one file at a time
   ```

2. Lower DPI (faster but lower quality):
   ```python
   OCR_DPI = 150  # Default is 300
   ```

3. Check Wine performance:
   ```bash
   # Wine with Windows apps is slower than native Linux apps
   # This is expected behavior
   ```

## Key Differences from Windows Version

| Feature | Windows | Linux |
|---------|---------|-------|
| Task Scheduler | Windows Task Scheduler | systemd |
| PDF24 Execution | Native | Via Wine |
| Process Killing | `taskkill` | `pkill` |
| Config File | config.py | config_linux.py |
| Startup Script | install_task.bat | install_service.sh |
| Launcher | start.bat | start.sh |

## Files Overview

- `config_linux.py` - Linux-specific configuration
- `start.sh` - Launch web UI
- `install_service.sh` - Install/manage systemd service
- `ocr_processor.py` - Core OCR logic (cross-platform)
- `worker.pyw` - Background worker script
- `app.py` - Streamlit web interface

## Getting Help

- Check logs: `~/projects/ocr control/worker.log`
- Test Wine: `wine ~/PDF24/pdf24-Ocr.exe --help`
- Verify Python: `python3 --version`
- Check service: `sudo systemctl status pdf24-ocr-worker`

## Uninstallation

To remove the service:

```bash
./install_service.sh
# Choose option [2] to uninstall
```

Or manually:
```bash
sudo systemctl stop pdf24-ocr-worker
sudo systemctl disable pdf24-ocr-worker
sudo rm /etc/systemd/system/pdf24-ocr-worker.service
sudo systemctl daemon-reload
```
