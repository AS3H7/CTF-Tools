#!/bin/bash
# CTF-Tools: Cryptography Module
# Install only cryptography tools
# Usage: ./installers/crypto.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[CRYPTO] Installing Cryptography Tools${NC}\n"

# --- APT Packages ---
CRYPTO_APT=(hashcat john openssl libgmp-dev libmpfr-dev libmpc-dev)
for pkg in "${CRYPTO_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Pip Tools ---
PIP_TOOLS=(pycryptodome gmpy2 sympy xortool hashid factordb-pycli)
for tool in "${PIP_TOOLS[@]}"; do
    pip3 install "$tool" 2>/dev/null && log "pip: $tool" || warn "pip: $tool"
done

# --- Git Repos ---
git clone --depth 1 https://github.com/RsaCtfTool/RsaCtfTool.git "$INSTALL_DIR/RsaCtfTool" 2>/dev/null && log "RsaCtfTool"
[ -f "$INSTALL_DIR/RsaCtfTool/requirements.txt" ] && pip3 install -r "$INSTALL_DIR/RsaCtfTool/requirements.txt" 2>/dev/null

git clone --depth 1 https://github.com/AonCyberLabs/PadBuster.git "$INSTALL_DIR/PadBuster" 2>/dev/null && log "PadBuster"
git clone --depth 1 https://github.com/ValarDragon/CTF-Crypto.git "$INSTALL_DIR/CTF-Crypto" 2>/dev/null && log "CTF-Crypto tools"

# --- SageMath note ---
echo -e "\n${RED}[!]${NC} SageMath (large package): sudo apt install sagemath"
echo -e "    Or use online: https://sagecell.sagemath.org/"

echo -e "\n${GREEN}[CRYPTO] Installation complete!${NC}"
echo -e "  Tip: Use RsaCtfTool: python3 RsaCtfTool.py -n <n> -e <e> --uncipher <c>"
echo -e "  Tip: Use xortool: xortool -l <keylen> -c <most_common_char> file"
