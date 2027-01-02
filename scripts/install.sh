#!/usr/bin/env sh
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
REPO_URL="${HLINFER_REPO:-https://github.com/hlangdev/hlinfer.git}"
HLC_FLAGS="${HLC_FLAGS:-}"

for arg in "$@"; do
  case "$arg" in
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
    --offline) HLC_FLAGS="$HLC_FLAGS --offline" ;;
    -h|--help)
      echo "Usage: install.sh [--prefix=<dir>] [--offline]"
      echo "Installs hlinfer binary and man page into PREFIX (default: \$HOME/.local)."
      exit 0
      ;;
  esac
done

if ! command -v hlc >/dev/null 2>&1; then
  echo "hlinfer: 'hlc' was not found in PATH." >&2
  echo "Install the H toolchain first: https://github.com/hlangdev/H" >&2
  exit 1
fi

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_CAND="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
TMP_CLONE=""

cleanup() {
  if [ -n "$TMP_CLONE" ] && [ -d "$TMP_CLONE" ]; then
    rm -rf "$TMP_CLONE"
  fi
}
trap cleanup EXIT INT TERM

if [ -f "$ROOT_CAND/h.toml" ] && [ -f "$ROOT_CAND/src/hlinfer.hln" ]; then
  SRC_DIR="$ROOT_CAND"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "hlinfer: 'git' is required to fetch $REPO_URL" >&2
    exit 1
  fi
  TMP_CLONE="$(mktemp -d)"
  echo "Cloning hlinfer from $REPO_URL..."
  git clone --depth 1 "$REPO_URL" "$TMP_CLONE/hlinfer"
  SRC_DIR="$TMP_CLONE/hlinfer"
fi

CPU_FLAGS=""
if [ "$(uname -m)" = "x86_64" ]; then
  CPU_FLAGS="--cpu x86-64-v3"
fi

mkdir -p "$SRC_DIR/build" "$PREFIX/bin" "$PREFIX/share/man/man1"
(
  cd "$SRC_DIR"
  case " $HLC_FLAGS " in
    *" --offline "*) ;;
    *)
      if command -v hlpkg >/dev/null 2>&1 && [ -f h.lock ]; then
        hlpkg sync --locked >/dev/null 2>&1 || true
      fi
      ;;
  esac
  # shellcheck disable=SC2086
  hlc build -O3 $CPU_FLAGS $HLC_FLAGS -o build/hlinfer
)

cp "$SRC_DIR/build/hlinfer" "$PREFIX/bin/hlinfer"
chmod +x "$PREFIX/bin/hlinfer"
cp "$SRC_DIR/man/man1/hlinfer.1" "$PREFIX/share/man/man1/hlinfer.1"

echo "Installed hlinfer to $PREFIX/bin/hlinfer"
echo "Installed man page to $PREFIX/share/man/man1/hlinfer.1"
echo "Run 'hlinfer --help' to get started."
