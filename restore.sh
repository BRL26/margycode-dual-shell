#!/system/bin/sh
# Restore the original liblinux.so saved by patch.sh.
set -eu

PKG="cat.narezany.margycode"
BACKUP_POINTER="/data/local/tmp/margycode-dual-shell.backup"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[ "$(id -u)" = "0" ] || fail "run as root, for example: su -c 'sh restore.sh'"
[ -f "$BACKUP_POINTER" ] || fail "no backup pointer at $BACKUP_POINTER"
BACKUP="$(cat "$BACKUP_POINTER")"
[ -f "$BACKUP" ] || fail "backup file not found: $BACKUP"

BASE="$(pm path "$PKG" 2>/dev/null | head -n 1 | sed 's/^package://')"
[ -n "$BASE" ] || fail "$PKG is not installed"

LIBDIR="$(dirname "$BASE")/lib/arm64"
TARGET="$LIBDIR/liblinux.so"
if [ ! -f "$TARGET" ]; then
    LIBDIR="$(dirname "$BASE")/lib/arm"
    TARGET="$LIBDIR/liblinux.so"
fi
[ -f "$TARGET" ] || fail "cannot find liblinux.so in the app's native library folder"

if ! grep -q 'MargyCode dual shell patch' "$TARGET" 2>/dev/null; then
    echo "Warning: $TARGET does not look currently patched; restoring anyway."
fi

cp "$BACKUP" "$TARGET" || fail "could not restore $TARGET"
chown system:system "$TARGET" 2>/dev/null || true
chmod 755 "$TARGET"

echo "Restored original liblinux.so from: $BACKUP"
echo "Disable/re-enable Linux in MargyCode settings if needed so it picks up the original shell."
