# PDF24 OCR Processor - Performance Optimization Guide

## ⚡ Linux Performance Optimizations

### Automatic CPU Scaling
The system automatically detects your CPU cores and scales worker limits:

```
Your System: 12 CPU cores
├─ MIN_WORKERS:     1  (minimum parallel jobs)
├─ DEFAULT_WORKERS: 4  (startup workers = CPU cores)
└─ MAX_WORKERS:     22 (maximum = 2× CPU cores)
```

### Process Priority Optimization

**Linux (via nice/ionice):**
```bash
nice -n -10        # High CPU priority (-20 to 19, lower = higher priority)
ionice -c 2 -n 0   # Best-effort I/O class, highest priority
wine pdf24-Ocr.exe # Run OCR with maximum performance
```

**Windows (via creation flags):**
```python
subprocess.HIGH_PRIORITY_CLASS  # Windows high priority
subprocess.CREATE_NO_WINDOW     # No GUI overhead
```

## 🔄 Dynamic Worker Scaling

The worker pool automatically scales based on queue size:

| Files in Queue | Workers Used | CPU Usage |
|----------------|--------------|-----------|
| 1-3 files      | 4 workers    | ~33% (4/12 cores) |
| 4-10 files     | 4-10 workers | ~50-83% |
| 10+ files      | Up to 22 workers | ~183% (hyperthreading) |

### Configuration Files

**1. [auto_start.json](auto_start.json)** - Runtime worker config
```json
{
  "workers": 4,      ← Current: 4 parallel workers
  "language": "eng+kan",
  "deskew": false,
  "delete_input": true
}
```

**2. [config.py](config.py)** - System limits
```python
MIN_WORKERS = 1
MAX_WORKERS = 22    # Auto-scaled to 2× CPU cores
DEFAULT_WORKERS = 4  # Auto-scaled to CPU count
```

## 📊 Performance Tuning

### For Maximum Speed (High-End System)
```json
{
  "workers": 8,       // Use more cores
  "deskew": false,    // Skip deskew (faster)
  "delete_input": true
}
```

### For Quality (Better OCR)
```json
{
  "workers": 2,       // Fewer workers, more CPU per job
  "deskew": true,     // Fix skewed pages
  "delete_input": false
}
```

### For Balanced Performance
```json
{
  "workers": 4,       // Default setting
  "deskew": false,
  "delete_input": true
}
```

## 🎯 Resource Usage

With **4 workers**:
- **CPU**: ~33% average (4/12 cores)
- **RAM**: ~2-4GB (500MB-1GB per worker)
- **I/O**: High priority (ionice ensures fast disk access)

With **12 workers**:
- **CPU**: ~100% (full utilization)
- **RAM**: ~6-12GB
- **I/O**: May bottleneck on slow disks

## 🚀 Optimization Tips

### 1. Match Workers to CPU Cores
```bash
# Check your CPU cores
nproc

# Set workers = CPU cores for balanced performance
# Edit auto_start.json: "workers": <your_core_count>
```

### 2. Monitor Performance
```bash
# Watch CPU usage
htop

# Watch worker process
ps aux | grep pdf24-Ocr

# Check system load
uptime
```

### 3. Adjust for Your Workload

**Small PDFs (1-5 pages):**
- Use 6-12 workers
- Processing is CPU-bound
- More parallelism helps

**Large PDFs (50+ pages):**
- Use 2-4 workers
- Processing is memory-bound
- Fewer workers prevents thrashing

### 4. Disk Performance Matters

**SSD Storage:**
- Can handle 12+ workers easily
- I/O is not a bottleneck

**HDD Storage:**
- Limit to 4-6 workers
- Prevents disk thrashing
- ionice helps prioritize

## 📈 Expected Throughput

With your **12-core system** and **4 workers**:

| PDF Size | Time per PDF | Throughput (4 workers) |
|----------|--------------|------------------------|
| 5 pages  | ~10 seconds  | ~24 PDFs/minute |
| 10 pages | ~20 seconds  | ~12 PDFs/minute |
| 50 pages | ~2 minutes   | ~2 PDFs/minute |

## ⚙️ Advanced: Process Priority Levels

### Linux nice values
```
-20 = Highest priority (requires sudo)
-10 = High priority (our setting)
  0 = Normal priority
 19 = Lowest priority
```

### Linux ionice classes
```
Class 1 (realtime): Reserved for critical I/O
Class 2 (best-effort): Our setting - normal with priority 0 (highest)
Class 3 (idle): Only when system is idle
```

## 🔧 Troubleshooting Performance

### OCR is Slow
1. Check workers: `cat auto_start.json` - try increasing to 6-8
2. Check system load: `htop` - make sure CPU isn't maxed by other processes
3. Check Wine overhead: Wine adds ~10-20% overhead vs native Windows

### System is Lagging
1. Reduce workers: Edit `auto_start.json`, set `"workers": 2`
2. Check memory: `free -h` - if RAM is full, reduce workers
3. Check disk I/O: `iotop` - if disk is bottleneck, reduce workers

### Inconsistent Performance
1. Check Wine processes: `ps aux | grep wine` - kill zombies if needed
2. Clear temp files: Wine may accumulate temp files
3. Restart service: `sudo systemctl restart pdf24-ocr-worker`

## 📝 Monitoring Commands

```bash
# Watch live processing
tail -f ~/projects/ocr\ control/worker.log

# Check service status
sudo systemctl status pdf24-ocr-worker

# View system resources
htop

# Check pending files
ls -l ~/PDF_Work/Input | wc -l

# Check completed files
ls -l ~/PDF_Work/Output | wc -l
```

---

**Your Current Setup:**
- 12 CPU cores
- 15GB RAM
- 4 workers (configurable)
- High CPU & I/O priority
- Auto-scales up to 22 workers

**Result: Optimized for maximum performance on Linux!** 🚀
