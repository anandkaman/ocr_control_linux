# PDF24 OCR Processor - Quick Start Guide

## ✅ Setup Complete!

Your system is now ready to process PDFs with OCR on Linux.

## 🚀 Start Using It Right Now

### Option 1: Web UI (Recommended for Testing)

```bash
./start.sh
```

Then open your browser to: **http://localhost:8501**

The web interface lets you:
- Configure OCR settings (language, DPI, workers)
- See real-time processing progress
- Process files on demand

### Option 2: Background Service (Automatic Processing)

```bash
./install_service.sh
# Choose [1] to install service
```

The service will:
- Start automatically on boot
- Monitor `~/PDF_Work/Input` every 60 seconds
- Process new PDFs automatically
- Move completed files to `~/PDF_Work/Output`

## 📁 Working Directories

```
~/PDF_Work/
├── Input/      ← Drop PDFs here
├── Output/     ← OCR'd PDFs appear here
├── Error/      ← Failed files moved here
└── Duplicate/  ← Already-processed files moved here
```

## 🧪 Quick Test

1. **Drop a test PDF** in `~/PDF_Work/Input`

2. **Option A - Web UI:**
   ```bash
   ./start.sh
   ```
   Click "Process" in the browser

3. **Option B - Command line test:**
   ```bash
   python3 -c "
   import ocr_processor
   result = ocr_processor.process_single_pdf(
       '~/PDF_Work/Input/yourfile.pdf',
       '~/PDF_Work/Output'
   )
   print(result)
   "
   ```

## ⚙️ Configuration

Edit [config_linux.py](config_linux.py) to customize:

```python
# OCR languages
OCR_LANGUAGES = "eng+kan"  # English + Kannada

# Quality (higher = better, slower)
OCR_DPI = 300

# Parallel processing
DEFAULT_WORKERS = 3  # Number of PDFs to process simultaneously
```

## 📊 Service Management

```bash
# Check if service is running
sudo systemctl status pdf24-ocr-worker

# View live logs
sudo journalctl -u pdf24-ocr-worker -f

# Start/Stop/Restart
sudo systemctl start pdf24-ocr-worker
sudo systemctl stop pdf24-ocr-worker
sudo systemctl restart pdf24-ocr-worker
```

## 🐛 Wine Warnings (Safe to Ignore)

You may see these Wine warnings - they're **normal and safe to ignore**:
```
ntlm_auth was not found or is outdated
Could not find Wine Gecko. HTML rendering will be disabled
```

PDF24 OCR doesn't need these components. The OCR engine (Tesseract) works fine!

## 🔧 Troubleshooting

### "Streamlit not found"
```bash
# Already fixed! But if it happens:
export PATH="$HOME/.local/bin:$PATH"
# Or close and reopen your terminal
```

### "Permission denied"
```bash
chmod +x start.sh install_service.sh setup_linux.sh
```

### Service won't start
```bash
# Check logs
sudo journalctl -u pdf24-ocr-worker -n 50

# Common fix: restart after config changes
sudo systemctl restart pdf24-ocr-worker
```

### PDF24 fails to process
```bash
# Test Wine + PDF24 directly
wine ~/PDF24/pdf24-Ocr.exe --help

# If that fails, reinitialize Wine
winecfg
```

## 📝 Next Steps

1. **Test with a sample PDF** - Drop one in `~/PDF_Work/Input`
2. **Choose your mode** - Web UI or background service
3. **Adjust settings** - Edit `config_linux.py` if needed
4. **Monitor logs** - Check `worker.log` for background processing

## 🎯 Performance Tips

For faster processing:
- Reduce `OCR_DPI` to 150 (trade-off: lower quality)
- Increase `DEFAULT_WORKERS` if you have more CPU cores
- Use SSD storage for input/output folders

For better quality:
- Increase `OCR_DPI` to 600
- Enable `OCR_DESKEW = True` (already default)
- Add more languages: `OCR_LANGUAGES = "eng+kan+hin"`

## 📚 More Information

- Full guide: [README_LINUX.md](README_LINUX.md)
- Original README: [README.md](README.md)

---

**You're all set! Start processing PDFs with OCR on Linux!** 🎉
