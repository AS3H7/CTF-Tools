# CTF-Tools

> All-in-One Capture The Flag Toolkit — Download every essential CTF tool with a single command.

Built from methodologies extracted from **0xdf writeups**, **CTFtime**, **HackTheBox**, **Ignitetechnologies**, and hundreds of community CTF writeups.

```
  ██████╗████████╗███████╗    ████████╗ ██████╗  ██████╗ ██╗     ███████╗
 ██╔════╝╚══██╔══╝██╔════╝    ╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██╔════╝
 ██║        ██║   █████╗         ██║   ██║   ██║██║   ██║██║     ███████╗
 ██║        ██║   ██╔══╝         ██║   ██║   ██║██║   ██║██║     ╚════██║
 ╚██████╗   ██║   ██║            ██║   ╚██████╔╝╚██████╔╝███████╗███████║
  ╚═════╝   ╚═╝   ╚═╝            ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚══════╝
```

---

## Quick Start

```bash
# Clone the repository
git clone https://github.com/AS3H7/CTF-Tools.git
cd CTF-Tools

# Install ALL tools (full package)
chmod +x install.sh
sudo ./install.sh

# Or install only specific categories
sudo ./install.sh web        # Web exploitation only
sudo ./install.sh pwn        # Binary exploitation only
sudo ./install.sh crypto     # Cryptography only
sudo ./install.sh forensics  # Forensics & stego only
sudo ./install.sh reverse    # Reverse engineering only
sudo ./install.sh recon      # Reconnaissance only
sudo ./install.sh misc       # AD/networking/misc only
```

---

## Repository Structure

```
CTF-Tools/
├── install.sh              # Master installer (all-in-one)
├── installers/             # Category-specific installers
│   ├── recon.sh            # Reconnaissance & enumeration
│   ├── web.sh             # Web exploitation
│   ├── pwn.sh            # Binary exploitation
│   ├── crypto.sh          # Cryptography
│   ├── forensics.sh       # Forensics & steganography
│   ├── reverse.sh         # Reverse engineering
│   └── misc.sh           # AD, networking, pivoting, wordlists
├── cheatsheets/            # Quick-reference methodology guides
│   ├── methodology.md     # Universal CTF methodology
│   ├── web.md            # Web exploitation cheatsheet
│   ├── pwn.md            # PWN cheatsheet
│   ├── crypto.md          # Crypto cheatsheet
│   ├── forensics.md       # Forensics cheatsheet
│   ├── privesc.md        # Privilege escalation cheatsheet
│   └── ad.md             # Active Directory cheatsheet
├── lib/                    # Shared helper functions
│   └── helpers.sh
└── README.md
```

---


## Tools By Category

### Reconnaissance & Enumeration
| Tool | Description | Usage |
|------|-------------|-------|
| **Nmap** | Network scanner & service detection | `nmap -p- --min-rate 10000 <IP>` |
| **Masscan** | Fastest port scanner | `masscan -p1-65535 <IP> --rate=1000` |
| **Rustscan** | Fast scanner + nmap integration | `rustscan -a <IP> -- -sC -sV` |
| **Gobuster** | Directory/DNS brute-force | `gobuster dir -u <URL> -w <wordlist>` |
| **Ffuf** | Fast web fuzzer | `ffuf -u <URL>/FUZZ -w <wordlist>` |
| **Feroxbuster** | Recursive content discovery | `feroxbuster -u <URL> -w <wordlist>` |
| **Subfinder** | Subdomain discovery | `subfinder -d <domain>` |
| **Httpx** | HTTP probing | `httpx -l urls.txt -status-code` |
| **Nuclei** | Vulnerability scanner | `nuclei -u <URL> -t cves/` |
| **Amass** | Attack surface mapping | `amass enum -d <domain>` |
| **Enum4linux-ng** | SMB/RPC enumeration | `enum4linux-ng -A <IP>` |
| **Dirsearch** | Web path scanner | `python3 dirsearch.py -u <URL>` |
| **Nikto** | Web server scanner | `nikto -h <URL>` |

### Web Exploitation
| Tool | Description | Usage |
|------|-------------|-------|
| **SQLMap** | SQL injection automation | `sqlmap -u "<URL>?id=1" --dbs` |
| **XSStrike** | XSS detection & exploitation | `python3 xsstrike.py -u "<URL>"` |
| **Dalfox** | Fast XSS scanner (Go) | `dalfox url "<URL>"` |
| **SSRFmap** | SSRF exploitation framework | `python3 ssrfmap.py -r request.txt` |
| **Tplmap** | SSTI exploitation | `python3 tplmap.py -u "<URL>"` |
| **JWT_Tool** | JWT attack toolkit | `python3 jwt_tool.py <token>` |
| **Commix** | Command injection exploiter | `python3 commix.py -u "<URL>"` |
| **NoSQLMap** | NoSQL injection | `python3 nosqlmap.py` |
| **XXEinjector** | XXE exploitation | `ruby XXEinjector.rb` |
| **GitTools** | Git repo extraction | `./gitdumper.sh <URL>/.git/ dest/` |
| **PayloadsAllTheThings** | Payload reference library | Reference directory |
| **Arjun** | HTTP parameter discovery | `arjun -u "<URL>"` |
| **WPScan** | WordPress scanner | `wpscan --url <URL> -e ap,at,u` |

### Binary Exploitation (PWN)
| Tool | Description | Usage |
|------|-------------|-------|
| **Pwntools** | CTF exploitation framework | `from pwn import *` |
| **GDB + GEF** | Debugger with enhanced features | `gdb ./binary` |
| **ROPgadget** | ROP gadget finder | `ROPgadget --binary ./bin` |
| **Ropper** | Gadget finder (ROP/JOP/SOP) | `ropper --file ./bin` |
| **One_gadget** | One-shot RCE in libc | `one_gadget /lib/libc.so.6` |
| **Checksec** | Binary protection checker | `checksec --file=./binary` |
| **Angr** | Symbolic execution engine | `import angr` |
| **Z3** | SMT constraint solver | `from z3 import *` |
| **Seccomp-tools** | Seccomp sandbox analyzer | `seccomp-tools dump ./binary` |
| **Libc-database** | Libc version identification | `./find <function> <address>` |

### Cryptography
| Tool | Description | Usage |
|------|-------------|-------|
| **RsaCtfTool** | RSA attack automation | `python3 RsaCtfTool.py -n <n> -e <e> --uncipher <c>` |
| **Hashcat** | GPU password cracking | `hashcat -m <mode> hash.txt wordlist` |
| **John** | CPU password cracking | `john --wordlist=rockyou.txt hash.txt` |
| **Xortool** | XOR cipher analysis | `xortool -l <keylen> file` |
| **PadBuster** | Padding oracle attacks | `perl PadBuster.pl <URL> <cipher> <blocksize>` |
| **PyCryptodome** | Python crypto library | `from Crypto.Cipher import AES` |
| **gmpy2** | Fast math (RSA attacks) | `import gmpy2` |
| **factordb-pycli** | Factor large numbers | `factordb <n>` |
| **CyberChef** | Swiss-army knife (web) | https://gchq.github.io/CyberChef/ |


### Forensics & Steganography
| Tool | Description | Usage |
|------|-------------|-------|
| **Volatility3** | Memory dump analysis | `python3 vol.py -f dump.raw windows.info` |
| **Binwalk** | Embedded file extraction | `binwalk -e firmware.bin` |
| **Foremost** | File carving | `foremost -i image.dd` |
| **Steghide** | JPEG steganography | `steghide extract -sf image.jpg` |
| **Zsteg** | PNG/BMP LSB analysis | `zsteg image.png` |
| **Stegsolve** | Visual stego analysis | `java -jar stegsolve.jar` |
| **Exiftool** | Metadata extraction | `exiftool image.jpg` |
| **Wireshark/tshark** | PCAP analysis | `tshark -r capture.pcap` |
| **Oletools** | Malicious Office docs | `olevba document.docm` |
| **Sleuthkit** | Disk forensics | `fls -r image.dd` |
| **Stego-toolkit** | All-in-one stego tools | Docker-based toolkit |

### Reverse Engineering
| Tool | Description | Usage |
|------|-------------|-------|
| **Ghidra** | NSA decompiler (free) | GUI application |
| **Radare2** | RE framework (CLI) | `r2 ./binary` |
| **Ltrace** | Library call tracing | `ltrace ./binary` |
| **Strace** | System call tracing | `strace ./binary` |
| **Jadx** | Java/Android decompiler | `jadx app.apk` |
| **Frida** | Dynamic instrumentation | `frida -U -f com.app` |
| **Uncompyle6** | Python .pyc decompiler | `uncompyle6 file.pyc` |

### Miscellaneous / AD / Networking
| Tool | Description | Usage |
|------|-------------|-------|
| **Impacket** | Windows/AD exploitation | `secretsdump.py <domain>/<user>@<IP>` |
| **CrackMapExec** | AD/SMB swiss army knife | `crackmapexec smb <IP> -u '' -p ''` |
| **Evil-WinRM** | Windows remote shell | `evil-winrm -i <IP> -u <user> -p <pass>` |
| **BloodHound** | AD attack path mapping | GUI + SharpHound collector |
| **Kerbrute** | Kerberos brute-force | `kerbrute userenum -d <domain> users.txt` |
| **Chisel** | TCP/UDP tunneling | `chisel server -p 8000 --reverse` |
| **LinPEAS/WinPEAS** | Privilege escalation enum | `./linpeas.sh` |
| **Responder** | LLMNR/NBT-NS poisoning | `python3 Responder.py -I eth0` |
| **Hydra** | Brute-force login | `hydra -l admin -P rockyou.txt <IP> ssh` |
| **SecLists** | Wordlist collection | `/wordlists/SecLists/` |

---

## Methodology (Quick Reference)

```
Phase 1: RECON        → nmap -p- --min-rate 10000 <IP>
Phase 2: ENUMERATE    → Service-specific enum (web dirs, SMB shares, DNS)
Phase 3: EXPLOIT      → Identify & exploit vulnerabilities for foothold
Phase 4: PIVOT        → Move laterally, find more creds
Phase 5: PRIV ESC     → LinPEAS/WinPEAS → escalate to root/SYSTEM
Phase 6: FLAGS        → user.txt (/home/user/) + root.txt (/root/)
```

---

## Requirements

- **OS:** Ubuntu/Debian/Kali Linux (recommended)
- **RAM:** 4GB minimum, 8GB recommended
- **Disk:** ~10GB for full installation (includes wordlists)
- **Internet:** Required during installation
- **Privileges:** sudo access needed

---

## Credits & Sources

This toolkit's methodology is built from studying:
- [0xdf hacks stuff](https://0xdf.gitlab.io/) — HTB writeups & cheatsheets
- [CTFtime Writeups](https://ctftime.org/writeups) — Community CTF solutions
- [Ignitetechnologies HTB Writeups](https://github.com/Ignitetechnologies/HackTheBox-CTF-Writeups)
- [PayloadsAllTheThings](https://github.com/swisskyrepo/PayloadsAllTheThings)
- [HackerOne Disclosed Reports](https://github.com/reddelexc/hackerone-reports)
- [HackTheBox Official CTF Writeups](https://github.com/hackthebox)

---

## License

MIT License — Use responsibly. Only use these tools on systems you have explicit permission to test.
