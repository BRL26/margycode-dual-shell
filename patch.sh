#!/system/bin/sh
# Install the dual-shell wrapper as MargyCode's extracted liblinux.so.
set -eu

PKG="cat.narezany.margycode"
SELF_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="${DUAL_SHELL_SRC:-$SELF_DIR/dual-shell.sh}"
BACKUP_POINTER="/data/local/tmp/margycode-dual-shell.backup"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[ "$(id -u)" = "0" ] || fail "run as root, for example: su -c 'sh patch.sh'"
[ -f "$SRC" ] || fail "missing $SRC (run patch.sh from the repo folder)"

BASE="$(pm path "$PKG" 2>/dev/null | head -n 1 | sed 's/^package://')"
[ -n "$BASE" ] || fail "$PKG is not installed"

LIBDIR="$(dirname "$BASE")/lib/arm64"
TARGET="$LIBDIR/liblinux.so"
if [ ! -f "$TARGET" ]; then
    LIBDIR="$(dirname "$BASE")/lib/arm"
    TARGET="$LIBDIR/liblinux.so"
fi
[ -f "$TARGET" ] || fail "cannot find liblinux.so in the app's native library folder"

if grep -q 'MargyCode dual shell patch' "$TARGET" 2>/dev/null; then
    echo "Existing dual-shell patch found; updating it in place."
    if [ ! -f "$BACKUP_POINTER" ]; then
        LATEST_BACKUP="$(ls -t /data/local/tmp/margycode-liblinux.so.orig-* 2>/dev/null | head -n 1 || true)"
        if [ -n "$LATEST_BACKUP" ]; then
            echo "$LATEST_BACKUP" > "$BACKUP_POINTER"
            echo "Recovered backup pointer: $LATEST_BACKUP"
        else
            echo "Warning: no original backup found; restore.sh will not be available."
        fi
    fi
else
    BACKUP="/data/local/tmp/margycode-liblinux.so.orig-$(date +%s)"
    cp -p "$TARGET" "$BACKUP" || fail "could not back up $TARGET"
    echo "$BACKUP" > "$BACKUP_POINTER"
    echo "Original backed up to: $BACKUP"
fi

cp "$SRC" "$TARGET" || fail "could not write $TARGET"
chown system:system "$TARGET" 2>/dev/null || true
chmod 755 "$TARGET"

echo "Patched: $TARGET"
echo
echo "Next: enable Linux (Alpine) in MargyCode settings."
echo "If the app restarts or reconnects the chat, reopen this chat."
echo
echo "Test inside an Alpine-enabled chat:"
echo "  su -c 'id -u'        -> 0"
echo "  host id -u           -> 10393"
echo "  cat /etc/alpine-release -> 3.22.x"
