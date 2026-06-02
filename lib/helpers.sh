#!/bin/bash
# CTF-Tools: Shared helper functions
# Sourced by all installer scripts

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

INSTALL_DIR="${CTF_INSTALL_DIR:-$HOME/ctf-tools}"
WORDLIST_DIR="$INSTALL_DIR/wordlists"
LOG_FILE="/tmp/ctf-tools-install.log"

mkdir -p "$INSTALL_DIR" "$WORDLIST_DIR"

log() { echo -e "${GREEN}[+]${NC} $1"; echo "[+] $1" >> "$LOG_FILE"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; echo "[!] $1" >> "$LOG_FILE"; }
error() { echo -e "${RED}[-]${NC} $1"; echo "[-] $1" >> "$LOG_FILE"; }
