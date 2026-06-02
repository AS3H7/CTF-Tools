#!/bin/bash
# CTF-Tools: Miscellaneous & AD/Network Tools Module
# Install Active Directory, networking, pivoting, and other tools
# Usage: ./installers/misc.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    WORDLIST_DIR="$INSTALL_DIR/wordlists"
    mkdir -p "$INSTALL_DIR" "$WORDLIST_DIR"
}

echo -e "\n${GREEN}[MISC] Installing Miscellaneous & AD Tools${NC}\n"

# --- APT Packages ---
MISC_APT=(
    netcat-openbsd socat rlwrap
    proxychains4 sshuttle
    hydra medusa
    cewl crunch
    smbclient rpcclient
    ldap-utils
    ftp tftp
    openvpn
)
for pkg in "${MISC_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Pip Tools ---
pip3 install impacket 2>/dev/null && log "impacket"
pip3 install crackmapexec 2>/dev/null && log "crackmapexec" || warn "crackmapexec"
pip3 install bloodhound 2>/dev/null && log "bloodhound (python)"

# --- Go Tools ---
go install github.com/jpillora/chisel@latest 2>/dev/null && log "chisel"
go install github.com/ropnop/kerbrute@latest 2>/dev/null && log "kerbrute"

# --- Ruby gems ---
sudo gem install evil-winrm 2>/dev/null && log "evil-winrm" || warn "evil-winrm"

# --- Git Repos ---
git clone --depth 1 https://github.com/peass-ng/PEASS-ng.git "$INSTALL_DIR/PEASS-ng" 2>/dev/null && log "PEASS-ng (LinPEAS/WinPEAS)"
git clone --depth 1 https://github.com/lgandx/Responder.git "$INSTALL_DIR/Responder" 2>/dev/null && log "Responder"
git clone --depth 1 https://github.com/BloodHoundAD/BloodHound.git "$INSTALL_DIR/BloodHound" 2>/dev/null && log "BloodHound"
git clone --depth 1 https://github.com/Pennyw0rth/NetExec.git "$INSTALL_DIR/NetExec" 2>/dev/null && log "NetExec"

# --- Wordlists ---
echo -e "\n${GREEN}[+] Downloading wordlists...${NC}"
git clone --depth 1 https://github.com/danielmiessler/SecLists.git "$WORDLIST_DIR/SecLists" 2>/dev/null && log "SecLists"

echo -e "\n${GREEN}[MISC] Installation complete!${NC}"
echo -e "  Tip: Impacket scripts at: ~/.local/bin/ (secretsdump.py, GetNPUsers.py, etc)"
echo -e "  Tip: LinPEAS: $INSTALL_DIR/PEASS-ng/linPEAS/linpeas.sh"
