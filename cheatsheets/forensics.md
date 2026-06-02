# Forensics & Steganography Cheatsheet
> Systematic approach from CTF writeups

---

## First Steps (Any File)

```bash
file <file>                    # Identify file type
strings <file> | grep -i flag  # Quick string search
xxd <file> | head -20          # Check magic bytes
binwalk <file>                 # Embedded files
exiftool <file>                # Metadata
```

---

## Steganography Checklist

### Images (PNG/JPG/BMP/GIF)

```bash
# Step 1: Metadata
exiftool image.png

# Step 2: Strings
strings image.png | grep -i "flag\|ctf\|key"

# Step 3: Binwalk (embedded files)
binwalk -e image.png

# Step 4: LSB analysis (PNG/BMP)
zsteg image.png              # Try all LSB methods
zsteg -a image.png           # All combinations

# Step 5: Steghide (JPEG only, needs passphrase)
steghide extract -sf image.jpg -p ""          # Empty passphrase
steghide extract -sf image.jpg -p "password"  # Known passphrase

# Step 6: Visual analysis
java -jar stegsolve.jar      # Bit plane analysis

# Step 7: Pixel manipulation (Python)
from PIL import Image
img = Image.open('image.png')
pixels = img.load()
# Extract LSB of each pixel...
```

### Audio Files

```bash
# Spectrogram (hidden images in frequency)
sox audio.wav -n spectrogram -o spec.png
# Or use Sonic Visualiser / Audacity

# LSB in WAV
# Check with Python wave module

# DTMF tones → phone numbers
# Morse code in audio
```

---

## Memory Forensics (Volatility 3)

```bash
# Basic info
python3 vol.py -f dump.raw windows.info

# Process list
python3 vol.py -f dump.raw windows.pslist
python3 vol.py -f dump.raw windows.pstree

# Network connections
python3 vol.py -f dump.raw windows.netscan

# Command history
python3 vol.py -f dump.raw windows.cmdline
python3 vol.py -f dump.raw windows.consoles

# File extraction
python3 vol.py -f dump.raw windows.filescan | grep -i "flag\|secret\|password"
python3 vol.py -f dump.raw windows.dumpfiles --virtaddr <addr>

# Registry (passwords, keys)
python3 vol.py -f dump.raw windows.hashdump

# Clipboard
python3 vol.py -f dump.raw windows.clipboard

# MFT parse (recover deleted files)
python3 vol.py -f dump.raw windows.mftscan
```

---

## Network Forensics (PCAP)

```bash
# Overview
tshark -r capture.pcap -q -z io,stat,1

# Extract HTTP objects
tshark -r capture.pcap --export-objects http,./extracted/

# Follow TCP stream
tshark -r capture.pcap -z "follow,tcp,ascii,0"

# Filter specifics
tshark -r capture.pcap -Y "http.request.method==POST"
tshark -r capture.pcap -Y "dns"
tshark -r capture.pcap -Y "ftp"

# Extract credentials
tshark -r capture.pcap -Y "http.authbasic"
tshark -r capture.pcap -Y "ftp.request.command==PASS"

# DNS exfiltration detection
tshark -r capture.pcap -Y "dns" -T fields -e dns.qry.name | sort -u
```

---

## Disk Forensics

```bash
# Mount image
sudo mount -o loop,ro image.dd /mnt/forensics

# File system analysis
fls -r image.dd              # List all files (including deleted)
icat image.dd <inode>        # Extract file by inode

# Recover deleted files
foremost -i image.dd -o recovered/
photorec image.dd

# Timeline
fls -r -m "/" image.dd > timeline.body
mactime -b timeline.body > timeline.csv
```

---

## PDF/Office Analysis

```bash
# PDF
pdftotext document.pdf output.txt
strings document.pdf | grep -i "flag"
pdf-parser document.pdf
# Check for JavaScript: pdf-parser -s javascript document.pdf

# Office (macro analysis)
olevba document.docm         # Extract VBA macros
oleid document.docx          # Identify OLE features
```

---

## Common Flag Hiding Spots

- File metadata (exiftool comments, author field)
- Appended after file EOF marker
- LSB of image pixels
- Hidden layers in PSD/GIMP files
- Alternate Data Streams (NTFS)
- Slack space in disk images
- Deleted files recoverable with foremost
- Base64/hex encoded in file headers
- Spectrogram of audio files
- EXIF GPS coordinates → location name
