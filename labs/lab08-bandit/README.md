cat << 'EOF' > README.md
# Lab 8 — Bandit 0-12, and my first bash script

Author: Arman Ibrayev 
Date: 12.12.2026

## Levels

| Level | Command | Reasoning |
| :--- | :--- | :--- |
| 0 → 1 | `cat readme` | The level goal says the password is in a file named `readme` in the home folder, and `cat` displays its content. |
| 1 → 2 | `cat ./-` | Because `cat` interprets a lone `-` as standard input, prepending `./` treats `-` as a file path in the current directory. |
| 2 → 3 | `cat "./--spaces in this filename--"` | Wrapping the filename in double quotes prevents the shell from splitting the spaces into separate arguments. |
| 3 → 4 | `ls -la inhere && cat inhere/...Hiding-From-You` | The goal specifies a hidden file inside `inhere`, so `ls -la` reveals dotfiles before printing the password. |
| 4 → 5 | `file inhere/*` | Since only one file in `inhere` is human-readable, `file` identifies the single ASCII text file among binary files. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | The goal specifies an exact size of 1033 bytes and non-executable permissions, which `find` matches directly. |
| 6 → 7 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null` | Filtering the filesystem by owner, group, and 33-byte size locates the file while `2>/dev/null` suppresses permission errors. |
| 7 → 8 | `grep "millionth" data.txt` | Because `data.txt` is very large and the password sits next to the word `millionth`, `grep` isolates that exact line. |
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq -u` only detects unique lines when duplicates are adjacent, so sorting `data.txt` first isolates the single non-repeating line. |
| 9 → 10 | `strings data.txt \| grep "==="` | `strings` extracts readable text sequences from a binary file, and `grep` filters for the line preceded by several `=` signs. |
| 10 → 11 | `base64 -d data.txt` | The level states the file contains Base64-encoded data, so the `-d` flag decodes it back to readable text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | All letters are shifted by 13 positions (ROT13), so `tr` maps both uppercase and lowercase alphabets back by 13 characters. |
| 12 → 13 | `xxd -r data.txt > bin_file` (with `file`, `gzip`, `bzip2`, `tar`) | Reversing the hexdump with `xxd -r` in a temporary directory and inspecting each nested layer with `file` unpacks the final password file. |

## The script

`scripts/bandit.sh` automates connecting via SSH to a given Bandit level (`ssh -p 2220 bandit<N>@bandit.labs.overthewire.org`), replacing the repetitive manual SSH login commands used between every level in the table above.

**Usage:**
```bash
./scripts/bandit.sh <level>
