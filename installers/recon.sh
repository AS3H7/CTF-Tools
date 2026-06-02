#!/bin/bash
# CTF-Tools: Reconnaissance & Enumeration Module
# Install only recon/enumeration tools
# Usage: ./installers/recon.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[RECON] Installing Reconnaissance & Enumeration Tools${NC}\n"

# --- APT Packages ---
RECON_APT=(nmap masscan whatweb nikto dnsrecon dnsenum whois netdiscover)
for pkg in "${RECON_APT[@]}"; do
    sudo apt-get install -y "$pkg" 2>/dev/null && log "$pkg" || warn "$pkg"
done

# --- Go Tools ---
GO_TOOLS=(
    "github.com/OJ/gobuster/v3@latest"
    "github.com/ffuf/ffuf/v2@latest"
    "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
    "github.com/projectdiscovery/httpx/cmd/httpx@latest"
    "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
    "github.com/owasp-amass/amass/v4/...@master"
    "github.com/hakluke/hakrawler@latest"
    "github.com/tomnomnom/waybackurls@latest"
    "github.com/lc/gau/v2/cmd/gau@latest"
)
for tool in "${GO_TOOLS[@]}"; do
    go install "$tool" 2>/dev/null && log "go: $tool" || warn "go: $tool"
done

# --- Pip Tools ---
pip3 install wfuzz 2>/dev/null && log "wfuzz"

# --- Git Repos ---
git clone --depth 1 https://github.com/maurosoria/dirsearch.git "$INSTALL_DIR/dirsearch" 2>/dev/null
git clone --depth 1 https://github.com/cddmp/enum4linux-ng.git "$INSTALL_DIR/enum4linux-ng" 2>/dev/null

# --- Feroxbuster ---
if ! command -v feroxbuster &>/dev/null; then
    curl -sL https://raw.githubusercontent.com/epi052/feroxbuster/main/install-nix.sh | bash 2>/dev/null
fi

# --- Rustscan ---
if ! command -v rustscan &>/dev/null; then
    cargo install rustscan 2>/dev/null && log "rustscan" || warn "rustscan (needs cargo)"
fi

echo -e "\n${GREEN}[RECON] Installation complete!${NC}"
