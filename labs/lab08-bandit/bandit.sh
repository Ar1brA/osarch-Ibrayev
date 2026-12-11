#!/usr/bin/env bash
set -euo pipefail
# Usage: ./bandit.sh <level>

if [ "$#" -ne 1 ]; then
    echo "Error: Exactly one level argument is required." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: Level must be a non-negative integer." >&2
    exit 1
fi

if [ "$level" -lt 0 ] || [ "$level" -gt 12 ]; then
    echo "Error: Level must be between 0 and 12." >&2
    exit 1
fi

user="bandit${level}"
ssh -p 2220 "${user}@bandit.labs.overthewire.org"
