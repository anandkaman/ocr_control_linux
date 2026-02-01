#!/bin/bash
# PDF24 OCR Processor - Linux systemd Service Installer
# No external tools required - uses built-in systemd

set -e

# Configuration
SERVICE_NAME="pdf24-ocr-worker"
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKER_SCRIPT="$APP_DIR/worker.pyw"
PYTHON_PATH=$(which python3)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo ""
echo "============================================"
echo "  PDF24 OCR Processor - systemd Setup"
echo "============================================"
echo ""

# Check for Python
if [ -z "$PYTHON_PATH" ]; then
    echo -e "${RED}ERROR: Python 3 not found!${NC}"
    echo ""
    echo "Please install Python 3:"
    echo "  sudo apt install python3 python3-pip"
    echo ""
    exit 1
fi

echo -e "${GREEN}OK: Python found at $PYTHON_PATH${NC}"

# Check for Wine
if ! command -v wine &> /dev/null; then
    echo -e "${YELLOW}WARNING: Wine not found!${NC}"
    echo ""
    echo "PDF24 is a Windows application. You need Wine to run it on Linux."
    echo "Install Wine with:"
    echo "  sudo dpkg --add-architecture i386"
    echo "  sudo apt update"
    echo "  sudo apt install wine wine32 wine64"
    echo ""
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}OK: Wine found at $(which wine)${NC}"
fi

echo ""
echo "Service Name: $SERVICE_NAME"
echo "Worker Script: $WORKER_SCRIPT"
echo "Python: $PYTHON_PATH"
echo ""

# Menu
while true; do
    echo "What would you like to do?"
    echo ""
    echo "[1] Install background worker (runs on boot)"
    echo "[2] Uninstall service"
    echo "[3] Start service now"
    echo "[4] Stop service"
    echo "[5] Check service status"
    echo "[6] View service logs"
    echo "[7] Exit"
    echo ""
    read -p "Enter choice (1-7): " choice

    case $choice in
        1)
            echo ""
            echo "Installing background worker service..."
            echo ""

            # Create systemd service file
            SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"

            sudo tee "$SERVICE_FILE" > /dev/null <<EOF
[Unit]
Description=PDF24 OCR Worker Service
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$APP_DIR
ExecStart=$PYTHON_PATH "$WORKER_SCRIPT"
Restart=always
RestartSec=60
StandardOutput=append:$APP_DIR/worker.log
StandardError=append:$APP_DIR/worker.log

[Install]
WantedBy=multi-user.target
EOF

            # Reload systemd
            sudo systemctl daemon-reload

            # Enable service to start on boot
            sudo systemctl enable "$SERVICE_NAME"

            # Start the service
            sudo systemctl start "$SERVICE_NAME"

            echo ""
            echo -e "${GREEN}============================================${NC}"
            echo -e "${GREEN}  Service installed successfully!${NC}"
            echo -e "${GREEN}============================================${NC}"
            echo ""
            echo "  - Starts automatically on system boot"
            echo "  - Restarts on failure (every 60 seconds)"
            echo "  - Checks for files every 60 seconds"
            echo "  - Logs at: $APP_DIR/worker.log"
            echo "  - Settings from: auto_start.json"
            echo ""
            echo "Service is now running!"
            echo ""
            read -p "Press Enter to continue..."
            ;;

        2)
            echo ""
            echo "Stopping and removing service..."
            sudo systemctl stop "$SERVICE_NAME" 2>/dev/null || true
            sudo systemctl disable "$SERVICE_NAME" 2>/dev/null || true
            sudo rm -f "/etc/systemd/system/${SERVICE_NAME}.service"
            sudo systemctl daemon-reload
            echo -e "${GREEN}Service uninstalled.${NC}"
            read -p "Press Enter to continue..."
            ;;

        3)
            echo ""
            sudo systemctl start "$SERVICE_NAME"
            echo -e "${GREEN}Service started.${NC}"
            read -p "Press Enter to continue..."
            ;;

        4)
            echo ""
            sudo systemctl stop "$SERVICE_NAME"
            echo -e "${YELLOW}Service stopped.${NC}"
            read -p "Press Enter to continue..."
            ;;

        5)
            echo ""
            echo "Service Status:"
            echo "---------------"
            sudo systemctl status "$SERVICE_NAME" --no-pager
            echo ""
            read -p "Press Enter to continue..."
            ;;

        6)
            echo ""
            echo "Service Logs (last 50 lines):"
            echo "------------------------------"
            sudo journalctl -u "$SERVICE_NAME" -n 50 --no-pager
            echo ""
            echo "Worker log file: $APP_DIR/worker.log"
            echo ""
            read -p "Press Enter to continue..."
            ;;

        7)
            echo "Exiting..."
            exit 0
            ;;

        *)
            echo -e "${RED}Invalid choice. Please try again.${NC}"
            ;;
    esac

    echo ""
done
