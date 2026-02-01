#!/bin/bash
# PDF24 OCR Processor - Linux Setup Script
# Creates required directories and tests Wine configuration

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "============================================"
echo "  PDF24 OCR Processor - Linux Setup"
echo "============================================"
echo ""

# 1. Check Wine
echo "[1/6] Checking Wine installation..."
if ! command -v wine &> /dev/null; then
    echo -e "${YELLOW}Wine is not installed!${NC}"
    echo ""
    echo "Wine is required to run Windows PDF24 on Linux."
    echo ""
    read -p "Install Wine now? (Y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        echo "Installing Wine (this may take a few minutes)..."
        sudo dpkg --add-architecture i386
        sudo apt update
        sudo apt install -y wine wine32 wine64 winetricks
        echo -e "${GREEN}✓ Wine installed${NC}"

        # Initialize Wine
        echo "Initializing Wine..."
        WINEDEBUG=-all wineboot --init
        echo -e "${GREEN}✓ Wine initialized${NC}"
    else
        echo -e "${RED}ERROR: Wine is required!${NC}"
        exit 1
    fi
else
    WINE_VERSION=$(wine --version)
    echo -e "${GREEN}✓ Wine found: $WINE_VERSION${NC}"
fi

# 2. Check Python
echo "[2/6] Checking Python installation..."
if ! command -v python3 &> /dev/null; then
    echo -e "${YELLOW}Python 3 is not installed!${NC}"
    echo ""
    read -p "Install Python 3 now? (Y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        echo "Installing Python 3..."
        sudo apt update
        sudo apt install -y python3 python3-pip python3-venv
        echo -e "${GREEN}✓ Python 3 installed${NC}"
    else
        echo -e "${RED}ERROR: Python 3 is required!${NC}"
        exit 1
    fi
else
    PYTHON_VERSION=$(python3 --version)
    echo -e "${GREEN}✓ Python found: $PYTHON_VERSION${NC}"
fi

# Check pip
if ! command -v pip3 &> /dev/null && ! command -v pip &> /dev/null; then
    echo -e "${YELLOW}pip is not installed!${NC}"
    echo "Installing pip..."
    sudo apt install -y python3-pip
    echo -e "${GREEN}✓ pip installed${NC}"
else
    echo -e "${GREEN}✓ pip found${NC}"
fi

# 3. Check PDF24
echo "[3/6] Checking PDF24 installation..."
PDF24_DIR="$HOME/PDF24"
PDF24_OCR="$PDF24_DIR/pdf24-Ocr.exe"

if [ ! -f "$PDF24_OCR" ]; then
    echo -e "${RED}ERROR: PDF24 not found at $PDF24_OCR${NC}"
    echo ""
    echo "Expected location: $PDF24_DIR"
    echo ""
    exit 1
else
    echo -e "${GREEN}✓ PDF24 found at $PDF24_DIR${NC}"
fi

# 4. Test Wine with PDF24
echo "[4/6] Testing Wine with PDF24..."
if wine "$PDF24_OCR" --help &> /dev/null; then
    echo -e "${GREEN}✓ PDF24 runs successfully with Wine${NC}"
else
    echo -e "${YELLOW}⚠ Warning: PDF24 test failed, but continuing...${NC}"
    echo "  You may need to run 'winecfg' to initialize Wine"
fi

# 5. Create working directories
echo "[5/6] Creating working directories..."
mkdir -p "$HOME/PDF_Work/Input"
mkdir -p "$HOME/PDF_Work/Output"
mkdir -p "$HOME/PDF_Work/Error"
mkdir -p "$HOME/PDF_Work/Duplicate"
echo -e "${GREEN}✓ Created directories at ~/PDF_Work/${NC}"

# 6. Install Python dependencies
echo "[6/6] Installing Python dependencies..."
if [ -f "requirements.txt" ]; then
    # Try pip3 first, fall back to pip
    if command -v pip3 &> /dev/null; then
        pip3 install -r requirements.txt
    else
        pip install -r requirements.txt
    fi
    echo -e "${GREEN}✓ Dependencies installed${NC}"
else
    echo -e "${YELLOW}⚠ requirements.txt not found, skipping...${NC}"
fi

# Summary
echo ""
echo "============================================"
echo -e "${GREEN}  Setup Complete!${NC}"
echo "============================================"
echo ""
echo "Working directories:"
echo "  Input:     ~/PDF_Work/Input"
echo "  Output:    ~/PDF_Work/Output"
echo "  Error:     ~/PDF_Work/Error"
echo "  Duplicate: ~/PDF_Work/Duplicate"
echo ""
echo "Next steps:"
echo "  1. Test the web UI:"
echo "     ./start.sh"
echo ""
echo "  2. Or install background service:"
echo "     ./install_service.sh"
echo ""
echo "  3. Drop PDF files in ~/PDF_Work/Input"
echo ""
echo "For more information, see README_LINUX.md"
echo ""
