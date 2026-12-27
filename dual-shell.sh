#!/system/bin/sh
# MargyCode dual shell patch:
# - Alpine/proot commands run as before.
# - Commands that invoke real Android su, or start with "android " / "host ",
#   run on the Android host shell instead (so KernelSU su works).
#   Use "alpine " as a prefix to force the Alpine branch.

is_host=0
is_alpine=0
cmd="$2"

if [ "$1" = "-c" ]; then
    case "$cmd" in
        android\ *)
            is_host=1
            cmd="${cmd#android }"
            ;;
        host\ *)
            is_host=1
            cmd="${cmd#host }"
            ;;
        alpine\ *)
            is_alpine=1
            cmd="${cmd#alpine }"
            ;;
        su|su\ *|su\;*|su\&*|su\|*|su$'\n'*|*/su\ *|*/su|*/system/bin/su*)
            is_host=1
            ;;
        *"; su "*|*";su "*|*"&& su "*|*"&&su "*|*"|| su "*|*"||su "*|*$'\n'su\ *|*$'\n'su)
            is_host=1
            ;;
    esac
fi

if [ "$is_host" = "1" ] && [ "$is_alpine" = "0" ]; then
    unset PROOT_LOADER PROOT_TMP_DIR
    unset MARGY_PROOT MARGY_PROOT_LOADER MARGY_PROOT_TMP
    unset MARGY_ROOTFS MARGY_FILES MARGY_CACHE
    unset LD_LIBRARY_PATH LD_PRELOAD
    SHELL=/system/bin/sh
    export SHELL
    if [ "$1" = "-c" ]; then
        exec /system/bin/sh -c "$cmd"
    fi
    exec /system/bin/sh "$@"
fi

export PROOT_LOADER="$MARGY_PROOT_LOADER" PROOT_TMP_DIR="$MARGY_PROOT_TMP"
if [ "$1" = "-c" ] && { [ "$is_alpine" = "1" ] || [ "$is_host" = "1" ]; }; then
    exec "$MARGY_PROOT" --kill-on-exit -0 --link2symlink -r "$MARGY_ROOTFS" \
        -b /dev -b /proc -b /sys -b /system -b /apex -b /storage -b /sdcard \
        -b "$MARGY_FILES" -b "$MARGY_CACHE" -w "$PWD" \
        /usr/bin/env -u LD_LIBRARY_PATH -u LD_PRELOAD \
        PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/system/bin \
        HOME=/root TMPDIR=/tmp LANG=C.UTF-8 TERM=xterm-256color SHELL=/bin/sh \
        /bin/sh -c "$cmd"
fi
exec "$MARGY_PROOT" --kill-on-exit -0 --link2symlink -r "$MARGY_ROOTFS" \
    -b /dev -b /proc -b /sys -b /system -b /apex -b /storage -b /sdcard \
    -b "$MARGY_FILES" -b "$MARGY_CACHE" -w "$PWD" \
    /usr/bin/env -u LD_LIBRARY_PATH -u LD_PRELOAD \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/system/bin \
    HOME=/root TMPDIR=/tmp LANG=C.UTF-8 TERM=xterm-256color SHELL=/bin/sh \
    /bin/sh "$@"
