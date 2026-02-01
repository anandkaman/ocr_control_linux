# PDF24 Batch OCR Processor

A crash-resistant, parallel OCR processing application for **Windows and Linux** using PDF24's OCR engine.

> **Cross-Platform**: Runs natively on Windows, and on Linux via Wine with automatic path conversion.

## Features

- **Cross-Platform**: Works on Windows natively and Linux via Wine
- **Parallel Processing**: Utilize multiple CPU cores (configurable workers)
- **Crash Recovery**: Auto-restarts on failure, resumes where it left off
- **Background Service**: Runs 24/7 (Windows Task Scheduler / Linux systemd)
- **Error Handling**: Failed files moved to Error folder (no infinite retries)
- **Retry Logic**: Retries failed files up to 2 times before giving up
- **Persistent Settings**: All settings saved to JSON
- **Log Rotation**: Keeps only 3 days of logs
- **Optimized Performance**: Immediate file checking with zero delay between batches
- **Memory Leak Prevention**: State file capped at 1000 entries

## Requirements

### Windows
- Windows 10/11
- Python 3.10+ (with "Add to PATH" enabled)
- [PDF24 Creator](https://www.pdf24.org/en/creator/) (includes pdf24-Ocr.exe)

### Linux
- Ubuntu 20.04+ (or compatible distro)
- Python 3.10+
- Wine (installed automatically via setup script)
- PDF24 for Windows (installed via Wine)

## Quick Setup

Choose your platform:
- [Windows Setup](#windows-setup)
- [Linux Setup](#linux-setup)

---

## Windows Setup

### Step 1: Install Python Dependencies

```bash
pip install streamlit streamlit-autorefresh
```

### Step 2: Configure Settings

1. Double-click `run.bat` to open the web UI
2. Configure your settings in the sidebar:
   - **Parallel Workers**: Number of simultaneous OCR processes (recommended: CPU cores - 4)
   - **OCR Languages**: e.g., `eng` or `eng+kan` for English+Kannada
   - **Enable Deskew**: Straighten tilted pages
   - **Delete input after success**: Remove original after successful OCR
3. Close the browser when done (settings are auto-saved)

### Step 3: Install Background Service

1. Right-click `install_task.bat` → **Run as administrator**
2. Select option `[1] Install background worker`
3. Done! Worker will:
   - Start automatically on Windows boot
   - Restart automatically if it crashes
   - Check for new files every 60 seconds

---

## Linux Setup

### One-Command Installation

```bash
./setup_linux.sh
```

This script automatically:
1. ✅ Installs Wine and Python dependencies
2. ✅ Downloads and installs PDF24 for Windows (via Wine)
3. ✅ Creates default folder structure (`~/PDF_Work/`)
4. ✅ Configures Python environment

### Install Background Service

```bash
./install_service.sh
```

Creates a systemd service that:
- ✅ Starts automatically on boot
- ✅ Restarts on crash
- ✅ Checks for files every 15 seconds
- ✅ Runs with Wine process management

### Start Web UI

```bash
./start.sh
```

Opens Streamlit interface at http://localhost:8501

### Service Management

```bash
# Check status
sudo systemctl status pdf24-ocr-worker

# Start/stop service
sudo systemctl start pdf24-ocr-worker
sudo systemctl stop pdf24-ocr-worker

# View logs
tail -f worker.log

# Health check
./monitor_health.sh
```

### Weekly Maintenance (Optional)

```bash
# Set up automatic Wine temp cleanup
./setup_cron.sh

# Manual cleanup
python3 cleanup_wine.py
```

---

## Folder Structure

### Windows
```
C:\PDF_Work\
├── Input\    ← Place PDFs here to process
├── Output\   ← Successfully processed files appear here
├── Error\    ← Failed files (after 2 retries) are moved here
└── Duplicate\ ← Already processed files
```

### Linux
```
~/PDF_Work/
├── Input/    ← Place PDFs here to process
├── Output/   ← Successfully processed files appear here
├── Error/    ← Failed files (after 2 retries) are moved here
└── Duplicate/ ← Already processed files
```

Folders are created automatically on first run.

## Usage

### Background Worker (Recommended)

**Windows:**
After installing with `install_task.bat`, the worker runs silently in the background:
- No browser needed
- No terminal window
- Checks for files every 60 seconds
- Logs to `worker.log`

**Linux:**
After installing with `./install_service.sh`, the systemd service runs in the background:
- Starts on boot automatically
- No terminal needed
- Checks for files every 15 seconds
- Immediate processing when files are found (no delay)
- Logs to `worker.log`

### Web UI (For Settings/Monitoring)

**Windows:** Double-click `run.bat`
**Linux:** Run `./start.sh`

Features:
- View processing progress
- Change settings (workers, language, etc.)
- Monitor remaining/completed files

Both can run simultaneously - the UI is for monitoring, the worker does the actual processing.

### Service Management Commands

**Windows** - Use `install_task.bat` menu:

| Option | Action |
|--------|--------|
| 1 | Install background worker |
| 2 | Uninstall task |
| 3 | Start task now |
| 4 | Stop task |
| 5 | Check status |

**Linux** - systemd commands:

```bash
sudo systemctl start pdf24-ocr-worker    # Start service
sudo systemctl stop pdf24-ocr-worker     # Stop service
sudo systemctl restart pdf24-ocr-worker  # Restart service
sudo systemctl status pdf24-ocr-worker   # Check status
./monitor_health.sh                      # Comprehensive health check
```

## Configuration

### config.py

The configuration automatically detects your OS and sets appropriate paths:

```python
import platform
IS_LINUX = platform.system() == "Linux"
IS_WINDOWS = platform.system() == "Windows"

if IS_LINUX:
    # Linux paths
    PDF24_INSTALL_DIR = os.path.expanduser("~/PDF24")
    OCR_TOOL_PATH = os.path.join(PDF24_INSTALL_DIR, "pdf24-Ocr.exe")
    DEFAULT_INPUT_FOLDER = os.path.expanduser("~/PDF_Work/Input")
    DEFAULT_OUTPUT_FOLDER = os.path.expanduser("~/PDF_Work/Output")
    # ... other Linux paths
else:
    # Windows paths
    OCR_TOOL_PATH = r"C:\Program Files\PDF24\pdf24-Ocr.exe"
    DEFAULT_INPUT_FOLDER = r"C:\PDF_Work\Input"
    DEFAULT_OUTPUT_FOLDER = r"C:\PDF_Work\Output"
    # ... other Windows paths

# Auto-detect CPU cores and set reasonable limits
_cpu_count = os.cpu_count() or 4
DEFAULT_WORKERS = min(4, _cpu_count)
MAX_WORKERS = min(22, _cpu_count * 2)
```

**No manual configuration needed!** The system auto-detects your platform.

### auto_start.json

Runtime settings (managed via Web UI):

```json
{
  "workers": 4,
  "language": "eng+kan",
  "deskew": true,
  "delete_input": true
}
```

## File Structure

```
ocr_control_linux/
├── app.py                  # Streamlit web UI
├── config.py               # Cross-platform configuration
├── ocr_processor.py        # Core OCR logic (Wine support)
├── utils.py                # Utility functions
├── worker.pyw              # Background worker
│
├── start.bat / run.bat     # Windows: Launch web UI
├── install_task.bat        # Windows: Task Scheduler installer
│
├── setup_linux.sh          # Linux: One-time installation
├── install_service.sh      # Linux: systemd service installer
├── start.sh                # Linux: Launch web UI
├── monitor_health.sh       # Linux: Health monitoring
├── cleanup_wine.py         # Linux: Wine temp cleanup
├── setup_cron.sh           # Linux: Setup automated cleanup
│
├── requirements.txt        # Python dependencies
├── auto_start.json         # User settings (auto-generated)
├── worker.log              # Processing logs (3-day rotation)
│
├── README.md               # This file
├── README_LINUX.md         # Linux-specific guide
├── STABILITY_AUDIT.md      # Stability analysis
├── FIXES_APPLIED.md        # Summary of fixes
├── PERFORMANCE.md          # Performance tuning
└── QUICKSTART.md           # Quick start guide
```

## How It Works

1. **Input Monitoring**: Worker checks input folder (15s on Linux, 60s on Windows)
2. **Immediate Processing**: When files found, processes immediately with zero delay
3. **Skip Processed**: Files already in output folder are skipped
4. **Path Conversion** (Linux): Converts Linux paths to Wine Z: drive format
5. **Parallel OCR**: Processes multiple files simultaneously using PDF24
6. **Retry on Failure**: Failed files retry up to 2 times (10-minute timeout per attempt)
7. **Error Handling**: After 2 failures, file moves to Error folder
8. **Instant Save**: Each file saved immediately after OCR
9. **Delete Original**: Optionally removes input file after success
10. **Continuous Loop**: Immediately checks for more files after batch completes

## Crash Recovery

The system is designed to survive crashes:

**Windows:**
- **Windows crash**: Task Scheduler restarts worker on boot
- **Worker crash**: Auto-restarts within 1 minute
- **PDF24 crash**: Process killed, file retried automatically
- **Partial files**: Cleaned up automatically on retry

**Linux:**
- **System crash**: systemd restarts service on boot
- **Worker crash**: Auto-restarts within 60 seconds
- **PDF24/Wine crash**: Process tree killed, file retried automatically
- **Wine helpers**: Orphaned Wine processes cleaned up
- **Partial files**: Cleaned up automatically on retry
- **Memory leaks**: State file capped at 1000 entries

Already processed files are always safe in the Output folder.

## Troubleshooting

### Windows Issues

**"Python not found" during install:**
- Download Python from https://www.python.org/downloads/
- During installation, check **"Add Python to PATH"**
- Restart computer and try again

**"PDF24 OCR tool not found":**
- Install PDF24 Creator from https://www.pdf24.org/en/creator/
- Verify path in `config.py` matches your installation

**Worker not starting on boot:**
- Run `install_task.bat` as **Administrator**
- Select Option 2 (Uninstall), then Option 1 (Install) again

### Linux Issues

**Service failing to start:**
```bash
# Check service logs
sudo journalctl -u pdf24-ocr-worker -n 50

# Reinstall service
./install_service.sh
```

**Wine not finding PDF24:**
```bash
# Verify PDF24 installation
ls -l ~/PDF24/pdf24-Ocr.exe

# Re-run setup if missing
./setup_linux.sh
```

**Files not processing:**
```bash
# Check worker log
tail -f worker.log

# Check service status
sudo systemctl status pdf24-ocr-worker

# Run health check
./monitor_health.sh
```

**Wine processes accumulating:**
```bash
# Clean up Wine processes
pkill -9 -f wine

# Clean Wine temp files
python3 cleanup_wine.py
```

### Common to Both Platforms

**Files not processing:**
1. Check `worker.log` for errors
2. Verify worker/service is running
3. Check if files are in Error folder (failed permanently)

**High CPU/Memory usage:**
- Reduce number of workers in Web UI settings
- Large PDFs require more memory per worker
- Linux: Check Wine process count with `./monitor_health.sh`

## Logs

- `worker.log` - Processing log (rotates daily, keeps 3 days)

**Windows:**
```cmd
type worker.log
```

**Linux:**
```bash
tail -f worker.log           # Live tail
tail -100 worker.log         # Last 100 lines
grep -i error worker.log     # Search for errors
```

## Transferring to Another Computer

### Windows
1. Copy the entire project folder
2. Install Python (with "Add to PATH" checked)
3. Install PDF24 Creator
4. Run `pip install streamlit streamlit-autorefresh`
5. Run `install_task.bat` as administrator → Option 1

### Linux
1. Clone from GitHub:
   ```bash
   git clone https://github.com/anandkaman/ocr_control_linux.git
   cd ocr_control_linux
   ```
2. Run setup:
   ```bash
   ./setup_linux.sh
   ./install_service.sh
   ```

The configuration automatically detects OS and paths on each system.

## Performance Tuning

See [PERFORMANCE.md](PERFORMANCE.md) for detailed performance optimization guide.

**Quick tips:**
- **Optimal workers**: CPU cores - 4 (leaves headroom for system)
- **DPI setting**: 300 (balanced), 150 (fast), 600 (quality)
- **Deskew**: Enable only for tilted scans (adds 10-20% processing time)
- **Linux**: Use `nice`/`ionice` for priority (already configured)

## Monitoring & Maintenance

### Linux Health Monitoring
```bash
./monitor_health.sh
```

Checks:
- ✅ Wine process count
- ✅ Zombie processes
- ✅ Wine temp folder size
- ✅ State file size
- ✅ Log rotation
- ✅ Service status

### Weekly Maintenance (Linux)
```bash
python3 cleanup_wine.py     # Clean Wine temp files
./monitor_health.sh         # Health check
```

## Documentation

- [README.md](README.md) - This file (general usage)
- [README_LINUX.md](README_LINUX.md) - Linux-specific guide
- [STABILITY_AUDIT.md](STABILITY_AUDIT.md) - Stability analysis and fixes
- [FIXES_APPLIED.md](FIXES_APPLIED.md) - Summary of applied fixes
- [PERFORMANCE.md](PERFORMANCE.md) - Performance tuning guide
- [QUICKSTART.md](QUICKSTART.md) - Quick start guide

## License

Free for personal and commercial use.
