#!/bin/bash
# PDF24 OCR Processor - Linux Launcher Script

echo "Starting PDF24 Batch OCR Processor..."
echo ""

# Add ~/.local/bin to PATH if it's not already there
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# Check if streamlit is installed
STREAMLIT_CMD=""
if command -v streamlit &> /dev/null; then
    STREAMLIT_CMD="streamlit"
elif [ -f "$HOME/.local/bin/streamlit" ]; then
    STREAMLIT_CMD="$HOME/.local/bin/streamlit"
else
    echo "ERROR: Streamlit not found!"
    echo ""
    echo "Install required packages:"
    echo "  pip install -r requirements.txt"
    echo ""
    exit 1
fi

# Check if Wine is installed
if ! command -v wine &> /dev/null; then
    echo "WARNING: Wine not found!"
    echo "PDF24 requires Wine to run on Linux."
    echo ""
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Launch Streamlit app
$STREAMLIT_CMD run app.py --server.port 8501
