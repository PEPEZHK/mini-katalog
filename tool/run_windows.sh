#!/usr/bin/env bash
set -euo pipefail

# Windows desktop run from a native C:\ mirror (avoids Z:\home\ path issues).
"$(dirname "$0")/run_windows_mirror.sh"
