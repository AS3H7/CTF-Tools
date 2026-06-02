# Cryptography Cheatsheet
> Common CTF crypto attacks and tools

---

## RSA Attacks

| Condition | Attack | Tool |
|-----------|--------|------|
| Small n | Factor directly | factordb.com, yafu |
| Small e (e=3), small m | Cube root attack | `gmpy2.iroot(c, e)` |
| Large e / small d | Wiener's attack | RsaCtfTool |
| Same m, multiple (n,e) | Hastad's attack | RsaCtfTool |
| Multiple n share factor | Common factor (GCD) | `gcd(n1, n2)` |
| Partial knowledge of p | Coppersmith | SageMath |
| e=1 | c = m (plaintext!) | Direct |
| n is prime | phi = n-1 | Direct |

```python
# Basic RSA decrypt (when you have p, q)
from Crypto.Util.number import *
import gmpy2

p, q = factor(n)  # or given
phi = (p-1) * (q-1)
d = gmpy2.invert(e, phi)
m = pow(c, d, n)
print(long_to_bytes(m))
```

```bash
# RsaCtfTool (automated)
python3 RsaCtfTool.py -n <n> -e <e> --uncipher <c>
python3 RsaCtfTool.py --publickey pub.pem --private  # Extract private key
```

---

## AES Attacks

### ECB Mode
- Identical plaintext blocks → identical ciphertext blocks
- **Byte-at-a-time:** Decrypt one byte by aligning block boundary
- **Block shuffling:** Rearrange ciphertext blocks

### CBC Mode
- **Bit-flipping:** Flip bit in ciphertext block N to flip corresponding bit in plaintext block N+1
- **Padding Oracle:** Decrypt by observing valid/invalid padding responses

```python
# CBC bit-flip: change plaintext[i] by XORing ciphertext[i-16]
# To change byte at position pos in block N+1:
# ciphertext[pos - 16] ^= original_byte ^ desired_byte
```

### CTR Mode
- **Nonce reuse:** c1 XOR c2 = p1 XOR p2 (crib dragging)

---

## XOR Cipher

```bash
# Xortool - find key length and key
xortool -l <key_length> -c <most_common_byte> ciphertext.bin
# Most common byte: 0x20 (space) for English text, 0x00 for binary

# Python XOR
from pwn import xor
plaintext = xor(ciphertext, key)
```

**Multi-time pad (reused key):**
```
c1 XOR c2 = p1 XOR p2
# Use crib dragging: guess common words, XOR with c1^c2 to check
```

---

## Hash Attacks

```bash
# Identify hash type
hashid '<hash>'
hash-identifier

# Crack with hashcat
hashcat -m 0 hash.txt rockyou.txt     # MD5
hashcat -m 100 hash.txt rockyou.txt   # SHA1
hashcat -m 1400 hash.txt rockyou.txt  # SHA256
hashcat -m 1800 hash.txt rockyou.txt  # sha512crypt

# Crack with john
john --wordlist=rockyou.txt hash.txt
john --format=raw-md5 --wordlist=rockyou.txt hash.txt
```

**Length Extension Attack (MD5/SHA1):**
- When: `MAC = H(secret || message)` and you know H and len(secret)
- Tool: `hash_extender`

---

## Classical Ciphers

| Cipher | Identification | Tool |
|--------|---------------|------|
| Caesar | Shift pattern, short key | CyberChef ROT13/ROTn |
| Vigenere | Repeating key, IC analysis | dcode.fr, Kasiski |
| Substitution | Frequency analysis | quipqiup.com |
| Transposition | Anagram-like | Manual / CyberChef |
| Base64 | Ends with = or == | `base64 -d` |
| Base32 | Uppercase + 2-7 | `base32 -d` |
| Hex | 0-9 a-f characters | `xxd -r -p` |
| Binary | Only 0s and 1s | CyberChef |

---

## Useful Python Snippets

```python
from Crypto.Util.number import *
import gmpy2

# Number conversions
long_to_bytes(m)        # int → bytes
bytes_to_long(b)        # bytes → int

# Modular inverse
d = gmpy2.invert(e, phi)

# Integer nth root
root, exact = gmpy2.iroot(c, n)

# GCD
gmpy2.gcd(a, b)

# Chinese Remainder Theorem
from sympy.ntheory.modular import crt
result = crt([n1, n2, n3], [c1, c2, c3])
```
