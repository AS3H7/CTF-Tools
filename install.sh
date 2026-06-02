#!/bin/bash
#
# CTF-Tools Master Installer
# One-click installation of all essential CTF tools
# Based on methodologies from 0xdf, CTFtime writeups, HackTheBox, and community resources
#
# Usage: 
#   ./install.sh          - Install ALL tools
#   ./install.sh web      - Install only web tools
#   ./install.sh pwn      - Install only binary exploitation tools
#   ./install.sh crypto   - Install only cryptography tools
#   ./install.sh forensics - Install only forensics tools
#   ./install.sh reverse  - Install only reverse engineering tools
#   ./install.sh recon    - Install only reconnaissance tools
#   ./install.sh misc     - Install only miscellaneous tools
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

INSTALL_DIR="$HOME/ctf-tools"
WORDLIST_DIR="$INSTALL_DIR/wordlists"
LOG_FILE="/tmp/ctf-tools-install.log"

banner() {
    echo -e "${RED}"
    echo "  ██████╗████████╗███████╗    ████████╗ ██████╗  ██████╗ ██╗     ███████╗"
    echo " ██╔════╝╚══██╔══╝██╔════╝    ╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██╔════╝"
    echo " ██║        ██║   █████╗         ██║   ██║   ██║██║   ██║██║     ███████╗"
    echo " ██║        ██║   ██╔══╝         ██║   ██║   ██║██║   ██║██║     ╚════██║"
    echo " ╚██████╗   ██║   ██║            ██║   ╚██████╔╝╚██████╔╝███████╗███████║"
    echo "  ╚═════╝   ╚═╝   ╚═╝            ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚══════╝"
    echo -e "${NC}"
    echo -e "${CYAN}  All-in-One CTF Toolkit Installer | github.com/AS3H7/CTF-Tools${NC}"
    echo -e "${YELLOW}  Based on 0xdf, CTFtime, HackTheBox, and community methodologies${NC}"
    echo ""
}


log() {
    echo -e "${GREEN}[+]${NC} $1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

warn() {
    echo -e "${YELLOW}[!]${NC} $1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: $1" >> "$LOG_FILE"
}

error() {
    echo -e "${RED}[-]${NC} $1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $1" >> "$LOG_FILE"
}

section() {
    echo ""
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}  $1${NC}"
    echo -e "${PURPLE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

install_apt() {
    if ! dpkg -l "$1" &>/dev/null; then
        sudo apt-get install -y "$1" >> "$LOG_FILE" 2>&1 && log "Installed: $1" || warn "Failed to install: $1"
    else
        log "Already installed: $1"
    fi
}

install_pip() {
    pip3 install "$1" >> "$LOG_FILE" 2>&1 && log "Pip installed: $1" || warn "Failed pip install: $1"
}

install_go() {
    go install "$1" >> "$LOG_FILE" 2>&1 && log "Go installed: $1" || warn "Failed go install: $1"
}

clone_repo() {
    local repo="$1"
    local dest="$2"
    if [ ! -d "$dest" ]; then
        git clone --depth 1 "$repo" "$dest" >> "$LOG_FILE" 2>&1 && log "Cloned: $repo" || warn "Failed to clone: $repo"
    else
        log "Already exists: $dest"
    fi
}


# ═══════════════════════════════════════════════════════════
# PREREQUISITES
# ═══════════════════════════════════════════════════════════
install_prerequisites() {
    section "INSTALLING PREREQUISITES"
    
    sudo apt-get update >> "$LOG_FILE" 2>&1
    
    local prereqs=(
        git curl wget python3 python3-pip python3-venv
        build-essential gcc g++ make cmake
        libssl-dev libffi-dev python3-dev
        net-tools whois dnsutils
        unzip p7zip-full
        jq
    )
    
    for pkg in "${prereqs[@]}"; do
        install_apt "$pkg"
    done
    
    # Install Go if not present
    if ! command -v go &>/dev/null; then
        log "Installing Go..."
        wget -q https://go.dev/dl/go1.22.4.linux-amd64.tar.gz -O /tmp/go.tar.gz
        sudo tar -C /usr/local -xzf /tmp/go.tar.gz
        export PATH=$PATH:/usr/local/go/bin
        echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.bashrc
        log "Go installed"
    fi
    
    # Install Rust if not present
    if ! command -v cargo &>/dev/null; then
        log "Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y >> "$LOG_FILE" 2>&1
        source "$HOME/.cargo/env"
        log "Rust installed"
    fi
    
    mkdir -p "$INSTALL_DIR"
    mkdir -p "$WORDLIST_DIR"
}


# ═══════════════════════════════════════════════════════════
# RECONNAISSANCE & ENUMERATION TOOLS
# ═══════════════════════════════════════════════════════════
install_recon() {
    section "RECONNAISSANCE & ENUMERATION"
    
    # Nmap - Network scanner (Phase 1 of every HTB box)
    install_apt "nmap"
    
    # Masscan - Fast port scanner
    install_apt "masscan"
    
    # Rustscan - Fast port scanner with nmap integration
    if ! command -v rustscan &>/dev/null; then
        cargo install rustscan >> "$LOG_FILE" 2>&1 && log "Installed: rustscan" || warn "Failed: rustscan"
    fi
    
    # Gobuster - Directory/DNS/VHost brute-forcing
    install_go "github.com/OJ/gobuster/v3@latest"
    
    # Ffuf - Fast web fuzzer (used extensively by 0xdf)
    install_go "github.com/ffuf/ffuf/v2@latest"
    
    # Feroxbuster - Recursive content discovery (0xdf favorite)
    if ! command -v feroxbuster &>/dev/null; then
        curl -sL https://raw.githubusercontent.com/epi052/feroxbuster/main/install-nix.sh | bash -s -- -b "$INSTALL_DIR/bin" >> "$LOG_FILE" 2>&1
        log "Installed: feroxbuster"
    fi
    
    # Dirsearch - Web path scanner
    clone_repo "https://github.com/maurosoria/dirsearch.git" "$INSTALL_DIR/dirsearch"
    
    # Subfinder - Subdomain discovery
    install_go "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
    
    # Httpx - HTTP probing tool
    install_go "github.com/projectdiscovery/httpx/cmd/httpx@latest"
    
    # Nuclei - Vulnerability scanner
    install_go "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
    
    # Amass - Attack surface mapping
    install_go "github.com/owasp-amass/amass/v4/...@master"
    
    # Whatweb - Web technology identifier
    install_apt "whatweb"
    
    # Wfuzz - Web fuzzer
    install_pip "wfuzz"
    
    # Enum4linux-ng - SMB enumeration (from 0xdf SMB cheatsheet)
    clone_repo "https://github.com/cddmp/enum4linux-ng.git" "$INSTALL_DIR/enum4linux-ng"
    
    # DNSrecon
    install_apt "dnsrecon"
    
    # Nikto - Web server scanner
    install_apt "nikto"
    
    log "Recon tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# WEB EXPLOITATION TOOLS
# ═══════════════════════════════════════════════════════════
install_web() {
    section "WEB EXPLOITATION TOOLS"
    
    # SQLMap - SQL injection automation
    install_apt "sqlmap"
    
    # Burp Suite Community (download link)
    if [ ! -f "$INSTALL_DIR/burpsuite_community.jar" ]; then
        log "Burp Suite: Download manually from https://portswigger.net/burp/communitydownload"
    fi
    
    # XSStrike - XSS scanner
    clone_repo "https://github.com/s0md3v/XSStrike.git" "$INSTALL_DIR/XSStrike"
    
    # Dalfox - XSS scanner (Go-based, fast)
    install_go "github.com/hahwul/dalfox/v2@latest"
    
    # SSRFmap - SSRF exploitation (key from HackerOne reports)
    clone_repo "https://github.com/swisskyrepo/SSRFmap.git" "$INSTALL_DIR/SSRFmap"
    
    # Tplmap - SSTI exploitation
    clone_repo "https://github.com/epinna/tplmap.git" "$INSTALL_DIR/tplmap"
    
    # JWT_Tool - JWT exploitation
    clone_repo "https://github.com/ticarpi/jwt_tool.git" "$INSTALL_DIR/jwt_tool"
    pip3 install -r "$INSTALL_DIR/jwt_tool/requirements.txt" >> "$LOG_FILE" 2>&1
    
    # Arjun - HTTP parameter discovery
    install_pip "arjun"
    
    # PayloadsAllTheThings - Payload reference
    clone_repo "https://github.com/swisskyrepo/PayloadsAllTheThings.git" "$INSTALL_DIR/PayloadsAllTheThings"
    
    # Commix - Command injection exploitation
    clone_repo "https://github.com/commixproject/commix.git" "$INSTALL_DIR/commix"
    
    # NoSQLMap - NoSQL injection
    clone_repo "https://github.com/codingo/NoSQLMap.git" "$INSTALL_DIR/NoSQLMap"
    
    # WPScan - WordPress scanner
    install_apt "wpscan" || {
        sudo gem install wpscan >> "$LOG_FILE" 2>&1 && log "Installed: wpscan (gem)"
    }
    
    # XXEinjector - XXE exploitation
    clone_repo "https://github.com/enjoiz/XXEinjector.git" "$INSTALL_DIR/XXEinjector"
    
    # GitTools - Git repository exploitation
    clone_repo "https://github.com/internetwache/GitTools.git" "$INSTALL_DIR/GitTools"
    
    # Hakrawler - Web crawler
    install_go "github.com/hakluke/hakrawler@latest"
    
    log "Web exploitation tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# BINARY EXPLOITATION (PWN) TOOLS
# ═══════════════════════════════════════════════════════════
install_pwn() {
    section "BINARY EXPLOITATION (PWN) TOOLS"
    
    # Pwntools - CTF pwn framework
    install_pip "pwntools"
    
    # GDB + GEF (GDB Enhanced Features)
    install_apt "gdb"
    if [ ! -f "$HOME/.gdbinit-gef.py" ]; then
        wget -q https://raw.githubusercontent.com/hugsy/gef/main/gef.py -O "$HOME/.gdbinit-gef.py"
        echo "source $HOME/.gdbinit-gef.py" >> "$HOME/.gdbinit"
        log "Installed: GEF (GDB Enhanced Features)"
    fi
    
    # Pwndbg (alternative GDB plugin)
    clone_repo "https://github.com/pwndbg/pwndbg.git" "$INSTALL_DIR/pwndbg"
    
    # ROPgadget - ROP gadget finder
    install_pip "ROPGadget"
    
    # Ropper - ROP/JOP/SOP gadget finder
    install_pip "ropper"
    
    # One_gadget - Find one-shot RCE gadgets in libc
    sudo gem install one_gadget >> "$LOG_FILE" 2>&1 && log "Installed: one_gadget" || warn "Failed: one_gadget"
    
    # Checksec - Binary protection checker
    install_apt "checksec" || {
        clone_repo "https://github.com/slimm609/checksec.sh.git" "$INSTALL_DIR/checksec"
    }
    
    # Angr - Binary analysis framework (symbolic execution)
    install_pip "angr"
    
    # Z3 Solver - Constraint solver
    install_pip "z3-solver"
    
    # Seccomp-tools - Analyze seccomp sandbox
    sudo gem install seccomp-tools >> "$LOG_FILE" 2>&1 && log "Installed: seccomp-tools" || warn "Failed: seccomp-tools"
    
    # Libc-database
    clone_repo "https://github.com/niklasb/libc-database.git" "$INSTALL_DIR/libc-database"
    
    # Heap exploitation helpers
    install_pip "pwnlib"
    
    log "PWN tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# CRYPTOGRAPHY TOOLS
# ═══════════════════════════════════════════════════════════
install_crypto() {
    section "CRYPTOGRAPHY TOOLS"
    
    # PyCryptodome - Python crypto library
    install_pip "pycryptodome"
    
    # Sage Math (optional - large install)
    # install_apt "sagemath"
    log "SageMath: Install manually with 'sudo apt install sagemath' (large package)"
    
    # RsaCtfTool - RSA attack tool
    clone_repo "https://github.com/RsaCtfTool/RsaCtfTool.git" "$INSTALL_DIR/RsaCtfTool"
    if [ -f "$INSTALL_DIR/RsaCtfTool/requirements.txt" ]; then
        pip3 install -r "$INSTALL_DIR/RsaCtfTool/requirements.txt" >> "$LOG_FILE" 2>&1
    fi
    
    # Hashcat - Password cracking (GPU)
    install_apt "hashcat"
    
    # John the Ripper - Password cracking
    install_apt "john"
    
    # CyberChef CLI (or use web version)
    log "CyberChef: Use https://gchq.github.io/CyberChef/ or install locally"
    
    # Xortool - XOR analysis
    install_pip "xortool"
    
    # FeatherDuster - Automated crypto attack tool
    clone_repo "https://github.com/nccgroup/feern.git" "$INSTALL_DIR/feern" || true
    
    # PadBuster - Padding oracle attacks
    clone_repo "https://github.com/AonCyberLabs/PadBuster.git" "$INSTALL_DIR/PadBuster"
    
    # Hash-identifier
    install_pip "hashid"
    install_apt "hash-identifier" || true
    
    # Python crypto libraries
    install_pip "gmpy2"
    install_pip "sympy"
    install_pip "primefac" || true
    
    log "Crypto tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# FORENSICS & STEGANOGRAPHY TOOLS
# ═══════════════════════════════════════════════════════════
install_forensics() {
    section "FORENSICS & STEGANOGRAPHY TOOLS"
    
    # Volatility 3 - Memory forensics
    clone_repo "https://github.com/volatilityfoundation/volatility3.git" "$INSTALL_DIR/volatility3"
    if [ -f "$INSTALL_DIR/volatility3/requirements.txt" ]; then
        pip3 install -r "$INSTALL_DIR/volatility3/requirements.txt" >> "$LOG_FILE" 2>&1
    fi
    
    # Binwalk - Firmware/file analysis
    install_apt "binwalk"
    
    # Foremost - File carving
    install_apt "foremost"
    
    # Scalpel - File carving
    install_apt "scalpel" || true
    
    # Steghide - JPEG steganography
    install_apt "steghide"
    
    # Zsteg - PNG/BMP steganography
    sudo gem install zsteg >> "$LOG_FILE" 2>&1 && log "Installed: zsteg" || warn "Failed: zsteg"
    
    # Stegsolve
    if [ ! -f "$INSTALL_DIR/stegsolve.jar" ]; then
        wget -q "http://www.caesum.com/handbook/Stegsolve.jar" -O "$INSTALL_DIR/stegsolve.jar" 2>/dev/null || warn "Stegsolve download failed"
        log "Downloaded: stegsolve.jar"
    fi
    
    # Exiftool - Metadata extraction
    install_apt "exiftool" || install_apt "libimage-exiftool-perl"
    
    # Strings (part of binutils)
    install_apt "binutils"
    
    # Wireshark/tshark - Network forensics
    install_apt "wireshark-common"
    install_apt "tshark"
    
    # Tcpdump
    install_apt "tcpdump"
    
    # PDF tools
    install_pip "pdfminer.six"
    install_apt "poppler-utils"
    
    # OLE tools (malicious Office docs)
    install_pip "oletools"
    
    # Autopsy/Sleuthkit - Disk forensics
    install_apt "sleuthkit"
    
    # Bulk extractor
    install_apt "bulk-extractor" || true
    
    # Audio steganography
    install_apt "sonic-visualiser" || true
    install_apt "audacity" || true
    
    # Stego-toolkit (DominicBreuker)
    clone_repo "https://github.com/DominicBreuker/stego-toolkit.git" "$INSTALL_DIR/stego-toolkit"
    
    log "Forensics tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# REVERSE ENGINEERING TOOLS
# ═══════════════════════════════════════════════════════════
install_reverse() {
    section "REVERSE ENGINEERING TOOLS"
    
    # Ghidra (NSA reverse engineering tool)
    if [ ! -d "$INSTALL_DIR/ghidra" ]; then
        log "Ghidra: Download from https://ghidra-sre.org/ (requires JDK 17+)"
        install_apt "default-jdk"
    fi
    
    # Radare2 - Reverse engineering framework
    if ! command -v r2 &>/dev/null; then
        clone_repo "https://github.com/radareorg/radare2.git" "$INSTALL_DIR/radare2"
        cd "$INSTALL_DIR/radare2" && sys/install.sh >> "$LOG_FILE" 2>&1 && cd - || warn "Failed: radare2"
        log "Installed: radare2"
    fi
    
    # Rizin - Radare2 fork
    install_apt "rizin" || true
    
    # Cutter - Radare2 GUI
    log "Cutter: Download AppImage from https://cutter.re/"
    
    # Ltrace/Strace - Library/system call tracing
    install_apt "ltrace"
    install_apt "strace"
    
    # Objdump/readelf (binutils)
    install_apt "binutils"
    
    # Uncompyle6 - Python decompiler
    install_pip "uncompyle6" || install_pip "decompyle3"
    
    # Jadx - Android/Java decompiler
    if [ ! -d "$INSTALL_DIR/jadx" ]; then
        JADX_VER="1.5.0"
        wget -q "https://github.com/skylot/jadx/releases/download/v${JADX_VER}/jadx-${JADX_VER}.zip" -O /tmp/jadx.zip 2>/dev/null
        unzip -q /tmp/jadx.zip -d "$INSTALL_DIR/jadx" 2>/dev/null && log "Installed: jadx" || warn "Failed: jadx"
    fi
    
    # Apktool - Android APK decompiler
    if [ ! -f "$INSTALL_DIR/bin/apktool.jar" ]; then
        mkdir -p "$INSTALL_DIR/bin"
        wget -q "https://bitbucket.org/ApertureLabs/apktool/downloads/apktool_2.9.3.jar" -O "$INSTALL_DIR/bin/apktool.jar" 2>/dev/null || warn "Failed: apktool"
        log "Downloaded: apktool"
    fi
    
    # Frida - Dynamic instrumentation
    install_pip "frida-tools"
    
    # Binary Ninja (commercial) - note only
    log "Binary Ninja: Commercial tool, download from https://binary.ninja/"
    
    # IDA Free - note only
    log "IDA Free: Download from https://hex-rays.com/ida-free/"
    
    log "Reverse engineering tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# MISCELLANEOUS / MULTI-PURPOSE TOOLS
# ═══════════════════════════════════════════════════════════
install_misc() {
    section "MISCELLANEOUS & MULTI-PURPOSE TOOLS"
    
    # Impacket - Windows/AD exploitation (0xdf essential)
    install_pip "impacket"
    
    # CrackMapExec / NetExec - AD/SMB exploitation
    install_pip "crackmapexec" || {
        clone_repo "https://github.com/Pennyw0rth/NetExec.git" "$INSTALL_DIR/NetExec"
    }
    
    # Evil-WinRM - Windows remote shell
    sudo gem install evil-winrm >> "$LOG_FILE" 2>&1 && log "Installed: evil-winrm" || warn "Failed: evil-winrm"
    
    # BloodHound - AD attack path mapping
    clone_repo "https://github.com/BloodHoundAD/BloodHound.git" "$INSTALL_DIR/BloodHound"
    
    # Responder - LLMNR/NBT-NS poisoning
    clone_repo "https://github.com/lgandx/Responder.git" "$INSTALL_DIR/Responder"
    
    # Chisel - TCP/UDP tunneling
    install_go "github.com/jpillora/chisel@latest"
    
    # Ligolo-ng - Tunneling
    install_go "github.com/nicocha30/ligolo-ng@latest" || true
    
    # LinPEAS/WinPEAS - Privilege escalation
    clone_repo "https://github.com/peass-ng/PEASS-ng.git" "$INSTALL_DIR/PEASS-ng"
    
    # SecLists - Wordlists collection
    clone_repo "https://github.com/danielmiessler/SecLists.git" "$WORDLIST_DIR/SecLists"
    
    # Rockyou wordlist
    if [ ! -f "$WORDLIST_DIR/rockyou.txt" ]; then
        if [ -f "/usr/share/wordlists/rockyou.txt.gz" ]; then
            gunzip -k /usr/share/wordlists/rockyou.txt.gz -c > "$WORDLIST_DIR/rockyou.txt"
        else
            log "Rockyou: Download from SecLists or Kali repos"
        fi
    fi
    
    # Metasploit Framework
    if ! command -v msfconsole &>/dev/null; then
        log "Metasploit: Install with 'curl https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/config/templates/metasploit-framework-wrappers/msfupdate.erb > msfinstall && chmod 755 msfinstall && ./msfinstall'"
    fi
    
    # Netcat variants
    install_apt "netcat-openbsd"
    install_apt "ncat" || true
    
    # Socat - Advanced networking
    install_apt "socat"
    
    # Rlwrap - Readline wrapper for shells
    install_apt "rlwrap"
    
    # Proxychains
    install_apt "proxychains4" || install_apt "proxychains"
    
    # Sshuttle - VPN over SSH
    install_apt "sshuttle"
    
    # Kerbrute - Kerberos brute force
    install_go "github.com/ropnop/kerbrute@latest"
    
    # Hydra - Brute force
    install_apt "hydra"
    
    # CeWL - Custom wordlist generator
    install_apt "cewl"
    
    log "Misc tools installation complete!"
}


# ═══════════════════════════════════════════════════════════
# MAIN EXECUTION
# ═══════════════════════════════════════════════════════════
main() {
    banner
    
    echo "" > "$LOG_FILE"
    log "CTF-Tools installation started"
    log "Install directory: $INSTALL_DIR"
    
    case "${1:-all}" in
        all)
            install_prerequisites
            install_recon
            install_web
            install_pwn
            install_crypto
            install_forensics
            install_reverse
            install_misc
            ;;
        recon)       install_prerequisites && install_recon ;;
        web)         install_prerequisites && install_web ;;
        pwn)         install_prerequisites && install_pwn ;;
        crypto)      install_prerequisites && install_crypto ;;
        forensics)   install_prerequisites && install_forensics ;;
        reverse|rev) install_prerequisites && install_reverse ;;
        misc)        install_prerequisites && install_misc ;;
        *)
            echo "Usage: $0 [all|recon|web|pwn|crypto|forensics|reverse|misc]"
            exit 1
            ;;
    esac
    
    section "INSTALLATION COMPLETE"
    echo -e "${GREEN}All tools installed to: $INSTALL_DIR${NC}"
    echo -e "${GREEN}Wordlists available at: $WORDLIST_DIR${NC}"
    echo -e "${GREEN}Log file: $LOG_FILE${NC}"
    echo ""
    echo -e "${CYAN}Quick tips:${NC}"
    echo -e "  • Run 'source ~/.bashrc' to update PATH"
    echo -e "  • Check cheatsheets/ directory for quick references"
    echo -e "  • Use 'ctf-checklist' command for methodology guide"
    echo ""
}

main "$@"
