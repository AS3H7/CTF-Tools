#!/bin/bash
# CTF-Tools: Binary Exploitation (PWN) Module
# Install only binary exploitation tools
# Usage: ./installers/pwn.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[PWN] Installing Binary Exploitation Tools${NC}\n"

# --- APT Packages ---
PWN_APT=(gdb gdbserver gcc g++ nasm gcc-multilib g++-multilib libc6-dbg)
for pkg in "${PWN_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Pip Tools ---
PIP_TOOLS=(pwntools ROPGadget ropper angr z3-solver capstone keystone-engine unicorn)
for tool in "${PIP_TOOLS[@]}"; do
    pip3 install "$tool" 2>/dev/null && log "pip: $tool" || warn "pip: $tool"
done

# --- GEF (GDB Enhanced Features) ---
if [ ! -f "$HOME/.gdbinit-gef.py" ]; then
    wget -q https://raw.githubusercontent.com/hugsy/gef/main/gef.py -O "$HOME/.gdbinit-gef.py"
    echo "source $HOME/.gdbinit-gef.py" > "$HOME/.gdbinit"
    log "GEF installed"
fi

# --- Pwndbg (alternative - comment out if using GEF) ---
# git clone --depth 1 https://github.com/pwndbg/pwndbg.git "$INSTALL_DIR/pwndbg" 2>/dev/null

# --- Ruby gems ---
sudo gem install one_gadget 2>/dev/null && log "one_gadget" || warn "one_gadget"
sudo gem install seccomp-tools 2>/dev/null && log "seccomp-tools" || warn "seccomp-tools"

# --- Git Repos ---
git clone --depth 1 https://github.com/niklasb/libc-database.git "$INSTALL_DIR/libc-database" 2>/dev/null && log "libc-database"
git clone --depth 1 https://github.com/slimm609/checksec.sh.git "$INSTALL_DIR/checksec" 2>/dev/null && log "checksec"

echo -e "\n${GREEN}[PWN] Installation complete!${NC}"
echo -e "  Tip: Use 'checksec --file=binary' to check protections"
echo -e "  Tip: Use 'ROPgadget --binary=binary' to find gadgets"
