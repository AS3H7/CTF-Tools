#!/bin/bash
# CTF-Tools: Web Exploitation Module
# Install only web exploitation tools
# Usage: ./installers/web.sh

source "$(dirname "$0")/../lib/helpers.sh" 2>/dev/null || {
    RED='\033[0;31m'; GREEN='\033[0;32m'; NC='\033[0m'
    log() { echo -e "${GREEN}[+]${NC} $1"; }
    warn() { echo -e "${RED}[-]${NC} $1"; }
    INSTALL_DIR="$HOME/ctf-tools"
    mkdir -p "$INSTALL_DIR"
}

echo -e "\n${GREEN}[WEB] Installing Web Exploitation Tools${NC}\n"

# --- APT Packages ---
sudo apt-get install -y sqlmap 2>/dev/null && log "sqlmap"

# --- Pip Tools ---
PIP_TOOLS=(arjun requests beautifulsoup4 flask)
for tool in "${PIP_TOOLS[@]}"; do
    pip3 install "$tool" 2>/dev/null && log "pip: $tool"
done

# --- Go Tools ---
go install github.com/hahwul/dalfox/v2@latest 2>/dev/null && log "dalfox"
go install github.com/hakluke/hakrawler@latest 2>/dev/null && log "hakrawler"
go install github.com/tomnomnom/httprobe@latest 2>/dev/null && log "httprobe"

# --- Git Repos ---
REPOS=(
    "https://github.com/s0md3v/XSStrike.git"
    "https://github.com/swisskyrepo/SSRFmap.git"
    "https://github.com/epinna/tplmap.git"
    "https://github.com/ticarpi/jwt_tool.git"
    "https://github.com/swisskyrepo/PayloadsAllTheThings.git"
    "https://github.com/commixproject/commix.git"
    "https://github.com/codingo/NoSQLMap.git"
    "https://github.com/enjoiz/XXEinjector.git"
    "https://github.com/internetwache/GitTools.git"
    "https://github.com/m4ll0k/BBTz.git"
)
for repo in "${REPOS[@]}"; do
    name=$(basename "$repo" .git)
    git clone --depth 1 "$repo" "$INSTALL_DIR/$name" 2>/dev/null && log "$name" || warn "$name (may exist)"
done

# Install jwt_tool requirements
[ -f "$INSTALL_DIR/jwt_tool/requirements.txt" ] && pip3 install -r "$INSTALL_DIR/jwt_tool/requirements.txt" 2>/dev/null

# --- WPScan ---
sudo gem install wpscan 2>/dev/null && log "wpscan" || warn "wpscan"

echo -e "\n${GREEN}[WEB] Installation complete!${NC}"
