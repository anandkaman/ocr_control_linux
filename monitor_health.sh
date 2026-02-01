#!/bin/bash
# PDF24 OCR Health Monitor
# Checks for memory leaks, zombie processes, and disk usage

echo "=========================================="
echo "  PDF24 OCR Health Monitor"
echo "=========================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Check Wine Processes
echo "1. Wine Process Status:"
echo "----------------------"
WINE_COUNT=$(pgrep -f wine | wc -l)
PDF24_COUNT=$(pgrep -f pdf24-Ocr | wc -l)

echo "Wine processes: $WINE_COUNT"
echo "PDF24 processes: $PDF24_COUNT"

if [ $WINE_COUNT -gt 20 ]; then
    echo -e "${RED}⚠ WARNING: Excessive Wine processes detected!${NC}"
    echo "Consider restarting the service: sudo systemctl restart pdf24-ocr-worker"
else
    echo -e "${GREEN}✓ Wine process count normal${NC}"
fi
echo ""

# 2. Check for Zombie Processes
echo "2. Zombie Process Check:"
echo "------------------------"
ZOMBIE_COUNT=$(ps aux | grep -E 'wine|pdf24' | grep Z | wc -l)

if [ $ZOMBIE_COUNT -gt 0 ]; then
    echo -e "${RED}⚠ WARNING: $ZOMBIE_COUNT zombie processes found!${NC}"
    ps aux | grep -E 'wine|pdf24' | grep Z
else
    echo -e "${GREEN}✓ No zombie processes${NC}"
fi
echo ""

# 3. Check Wine Temp Folder Size
echo "3. Wine Temp Folder:"
echo "--------------------"
WINE_TEMP="$HOME/.wine/drive_c/users/$USER/Temp"

if [ -d "$WINE_TEMP" ]; then
    TEMP_SIZE=$(du -sh "$WINE_TEMP" 2>/dev/null | cut -f1)
    echo "Size: $TEMP_SIZE"

    TEMP_SIZE_MB=$(du -sm "$WINE_TEMP" 2>/dev/null | cut -f1)
    if [ $TEMP_SIZE_MB -gt 1000 ]; then
        echo -e "${RED}⚠ WARNING: Temp folder > 1GB${NC}"
        echo "Run: python3 cleanup_wine.py"
    else
        echo -e "${GREEN}✓ Temp folder size OK${NC}"
    fi
else
    echo "Wine temp folder not found"
fi
echo ""

# 4. Check State File Size
echo "4. State File Size:"
echo "-------------------"
STATE_FILE="$SCRIPT_DIR/processing_state.json"

if [ -f "$STATE_FILE" ]; then
    STATE_SIZE=$(du -sh "$STATE_FILE" 2>/dev/null | cut -f1)
    echo "Size: $STATE_SIZE"

    STATE_SIZE_KB=$(du -k "$STATE_FILE" 2>/dev/null | cut -f1)
    if [ $STATE_SIZE_KB -gt 10240 ]; then
        echo -e "${RED}⚠ WARNING: State file > 10MB${NC}"
        echo "This may indicate a memory leak in SessionState"
    else
        echo -e "${GREEN}✓ State file size OK${NC}"
    fi
else
    echo "No state file found (normal if no processing yet)"
fi
echo ""

# 5. Check Log Rotation
echo "5. Log Rotation Status:"
echo "-----------------------"
LOG_COUNT=$(ls -1 "$SCRIPT_DIR"/worker.log* 2>/dev/null | wc -l)

if [ $LOG_COUNT -eq 0 ]; then
    echo "No log files found"
elif [ $LOG_COUNT -le 4 ]; then
    echo -e "${GREEN}✓ Log rotation working ($LOG_COUNT log files)${NC}"
    ls -lh "$SCRIPT_DIR"/worker.log* 2>/dev/null | tail -4
else
    echo -e "${YELLOW}⚠ More than 4 log files found${NC}"
    echo "Log rotation may not be working correctly"
    ls -lh "$SCRIPT_DIR"/worker.log* 2>/dev/null
fi
echo ""

# 6. Check Service Status
echo "6. Background Service:"
echo "----------------------"
if systemctl is-active --quiet pdf24-ocr-worker; then
    echo -e "${GREEN}✓ Service is running${NC}"

    # Check memory usage
    SERVICE_MEM=$(systemctl status pdf24-ocr-worker 2>/dev/null | grep Memory | awk '{print $2}')
    if [ ! -z "$SERVICE_MEM" ]; then
        echo "Memory usage: $SERVICE_MEM"
    fi
else
    echo -e "${YELLOW}Service is not running${NC}"
fi
echo ""

# 7. Folder Statistics
echo "7. Folder Statistics:"
echo "---------------------"
if [ -d "$HOME/PDF_Work/Input" ]; then
    INPUT_COUNT=$(ls -1 "$HOME/PDF_Work/Input"/*.pdf 2>/dev/null | wc -l)
    echo "Input folder: $INPUT_COUNT PDFs"
else
    echo "Input folder: Not found"
fi

if [ -d "$HOME/PDF_Work/Output" ]; then
    OUTPUT_COUNT=$(ls -1 "$HOME/PDF_Work/Output"/*.pdf 2>/dev/null | wc -l)
    echo "Output folder: $OUTPUT_COUNT PDFs"
else
    echo "Output folder: Not found"
fi

if [ -d "$HOME/PDF_Work/Error" ]; then
    ERROR_COUNT=$(ls -1 "$HOME/PDF_Work/Error"/* 2>/dev/null | wc -l)
    if [ $ERROR_COUNT -gt 0 ]; then
        echo -e "${YELLOW}Error folder: $ERROR_COUNT files${NC}"
    else
        echo -e "${GREEN}Error folder: 0 files${NC}"
    fi
else
    echo "Error folder: Not found"
fi
echo ""

# 8. Recommendations
echo "=========================================="
echo "  Recommendations"
echo "=========================================="

ISSUES=0

if [ $WINE_COUNT -gt 20 ]; then
    echo "• Restart service to clear Wine processes"
    ((ISSUES++))
fi

if [ $ZOMBIE_COUNT -gt 0 ]; then
    echo "• Kill zombie processes: pkill -9 -f wine"
    ((ISSUES++))
fi

if [ -d "$WINE_TEMP" ]; then
    TEMP_SIZE_MB=$(du -sm "$WINE_TEMP" 2>/dev/null | cut -f1)
    if [ $TEMP_SIZE_MB -gt 1000 ]; then
        echo "• Clean Wine temp: python3 cleanup_wine.py"
        ((ISSUES++))
    fi
fi

if [ -f "$STATE_FILE" ]; then
    STATE_SIZE_KB=$(du -k "$STATE_FILE" 2>/dev/null | cut -f1)
    if [ $STATE_SIZE_KB -gt 10240 ]; then
        echo "• State file too large - check for memory leak"
        ((ISSUES++))
    fi
fi

if [ $ISSUES -eq 0 ]; then
    echo -e "${GREEN}✓ No issues detected - system healthy!${NC}"
else
    echo ""
    echo -e "${YELLOW}Found $ISSUES issue(s) that need attention${NC}"
fi

echo ""
