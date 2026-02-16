#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

ensure_wsl_interop() {
  if [ -e /proc/sys/fs/binfmt_misc/WSLInterop ]; then
    return
  fi

  if [ -w /proc/sys/fs/binfmt_misc/register ] && [ -x /init ]; then
    # Register WSL PE/EXE interop if it is missing in this session.
    echo ':WSLInterop:M::MZ::/init:PF' > /proc/sys/fs/binfmt_misc/register 2>/dev/null || true
  fi
}

ensure_wsl_interop

if ! cmd.exe /c "exit 0" >/dev/null 2>&1; then
  echo "Windows interop is not available in this WSL session." >&2
  echo "Run from Windows terminal: wsl --shutdown" >&2
  echo "Then reopen Ubuntu and retry: ./tool/run_windows_mirror.sh" >&2
  exit 1
fi

WIN_USER="$( (cd /mnt/c && cmd.exe /c "echo %USERNAME%") | tr -d '\r' )"

if [ -z "$WIN_USER" ]; then
  echo "Could not resolve Windows username." >&2
  exit 1
fi

WIN_MIRROR_DIR="/mnt/c/Users/$WIN_USER/novastore_mobile_run"
WIN_MIRROR_CMD="C:\\Users\\$WIN_USER\\novastore_mobile_run"

mkdir -p "$WIN_MIRROR_DIR"

rsync -a --delete \
  --exclude '.git' \
  --exclude '.dart_tool' \
  --exclude 'build' \
  --exclude '.idea' \
  "$ROOT_DIR/" "$WIN_MIRROR_DIR/"

(cd /mnt/c && cmd.exe /c "cd /d $WIN_MIRROR_CMD && flutter clean && flutter pub get && flutter run -d emulator-5556")
