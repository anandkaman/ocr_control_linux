#!/bin/bash
# Setup weekly Wine cleanup cron job

echo "=========================================="
echo "  Setup Weekly Wine Cleanup"
echo "=========================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLEANUP_SCRIPT="$SCRIPT_DIR/cleanup_wine.py"
PYTHON_PATH=$(which python3)

# Check if cleanup script exists
if [ ! -f "$CLEANUP_SCRIPT" ]; then
    echo "ERROR: cleanup_wine.py not found at $CLEANUP_SCRIPT"
    exit 1
fi

echo "This will add a weekly cron job to clean Wine temp files."
echo ""
echo "Cron job will run:"
echo "  - Every Sunday at 2:00 AM"
echo "  - Command: $PYTHON_PATH $CLEANUP_SCRIPT"
echo ""
read -p "Continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Create cron job entry
CRON_JOB="0 2 * * 0 $PYTHON_PATH \"$CLEANUP_SCRIPT\" >> \"$SCRIPT_DIR/cleanup.log\" 2>&1"

# Check if cron job already exists
if crontab -l 2>/dev/null | grep -F "$CLEANUP_SCRIPT" >/dev/null; then
    echo "Cron job already exists. Updating..."
    # Remove old entry
    crontab -l 2>/dev/null | grep -v -F "$CLEANUP_SCRIPT" | crontab -
fi

# Add new cron job
(crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -

echo ""
echo "✓ Cron job installed successfully!"
echo ""
echo "Verify with: crontab -l"
echo "View cleanup logs: tail -f $SCRIPT_DIR/cleanup.log"
echo ""
echo "To run cleanup manually:"
echo "  python3 cleanup_wine.py           # Clean Wine temp"
echo "  python3 cleanup_wine.py --dry-run # Preview what would be cleaned"
echo ""
