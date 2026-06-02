#!/bin/bash
# CTF-Tools: Reverse Engineering Module
# Install only reverse engineering tools
# Usage: ./installers/reverse.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[REVERSE] Installing Reverse Engineering Tools${NC}\n"

# --- APT Packages ---
REV_APT=(ltrace strace binutils default-jdk upx-ucl)
for pkg in "${REV_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Pip Tools ---
PIP_TOOLS=(uncompyle6 decompyle3 frida-tools capstone keystone-engine)
for tool in "${PIP_TOOLS[@]}"; do
    pip3 install "$tool" 2>/dev/null && log "pip: $tool" || warn "pip: $tool"
done

# --- Radare2 ---
if ! command -v r2 &>/dev/null; then
    git clone --depth 1 https://github.com/radareorg/radare2.git "$INSTALL_DIR/radare2" 2>/dev/null
    cd "$INSTALL_DIR/radare2" && sys/install.sh 2>/dev/null && log "radare2" || warn "radare2"
    cd -
fi

# --- Jadx (Java/Android decompiler) ---
if [ ! -d "$INSTALL_DIR/jadx" ]; then
    JADX_VER="1.5.0"
    wget -q "https://github.com/skylot/jadx/releases/download/v${JADX_VER}/jadx-${JADX_VER}.zip" -O /tmp/jadx.zip
    mkdir -p "$INSTALL_DIR/jadx"
    unzip -q /tmp/jadx.zip -d "$INSTALL_DIR/jadx" 2>/dev/null && log "jadx" || warn "jadx"
    rm -f /tmp/jadx.zip
fi

echo -e "\n${GREEN}[REVERSE] Installation complete!${NC}"
echo -e "  Manual installs needed:"
echo -e "    Ghidra: https://ghidra-sre.org/"
echo -e "    IDA Free: https://hex-rays.com/ida-free/"
echo -e "    Binary Ninja: https://binary.ninja/"
echo -e "  Tip: Start with 'file binary && strings binary && checksec binary'"
