#!/bin/bash
# CTF-Tools: Forensics & Steganography Module
# Install only forensics tools
# Usage: ./installers/forensics.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[FORENSICS] Installing Forensics & Steganography Tools${NC}\n"

# --- APT Packages ---
FORENSICS_APT=(
    binwalk foremost steghide exiftool libimage-exiftool-perl
    wireshark-common tshark tcpdump
    sleuthkit testdisk
    poppler-utils pdftotext
    hexedit xxd
    binutils file
)
for pkg in "${FORENSICS_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Pip Tools ---
PIP_TOOLS=(oletools pdfminer.six Pillow python-magic)
for tool in "${PIP_TOOLS[@]}"; do
    pip3 install "$tool" 2>/dev/null && log "pip: $tool" || warn "pip: $tool"
done

# --- Ruby gems ---
sudo gem install zsteg 2>/dev/null && log "zsteg" || warn "zsteg"

# --- Volatility 3 (Memory forensics) ---
git clone --depth 1 https://github.com/volatilityfoundation/volatility3.git "$INSTALL_DIR/volatility3" 2>/dev/null && log "volatility3"
[ -f "$INSTALL_DIR/volatility3/requirements.txt" ] && pip3 install -r "$INSTALL_DIR/volatility3/requirements.txt" 2>/dev/null

# --- Stego Toolkit ---
git clone --depth 1 https://github.com/DominicBreuker/stego-toolkit.git "$INSTALL_DIR/stego-toolkit" 2>/dev/null && log "stego-toolkit"

# --- Stegsolve ---
wget -q "http://www.caesum.com/handbook/Stegsolve.jar" -O "$INSTALL_DIR/stegsolve.jar" 2>/dev/null && log "stegsolve.jar" || warn "stegsolve"

echo -e "\n${GREEN}[FORENSICS] Installation complete!${NC}"
echo -e "  Tip: Stego checklist: strings → exiftool → binwalk → steghide → zsteg"
echo -e "  Tip: Memory: python3 vol.py -f dump.raw windows.info"
