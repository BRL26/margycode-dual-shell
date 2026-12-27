# MargyCode dual-shell patch (Alpine + real Android su)

Lets MargyCode keep its Alpine Linux environment enabled while still running real Android root commands through KernelSU's `su`.

## Problem

When **Linux (Alpine)** is enabled, MargyCode sets `SHELL` to its native `liblinux.so` shell script, which starts `proot` with `-0` and the Alpine rootfs. Every agent shell command then runs inside Alpine as the app UID (fake root, really `u0_a393`).

KernelSU's real `/system/bin/su` does not work inside that proot session: proot intercepts execution/access checks and cannot traverse `/data/adb/ksud`, so `su` fails while Alpine itself works. Normal Android commands such as `pm`, `dumpsys`, and `logcat` are not directly usable from Alpine either.

## What the patch does

It replaces the installed app's extracted `lib/arm64/liblinux.so` wrapper with `dual-shell.sh`:

- Normal commands still run in Alpine/proot exactly as before.
- Commands that start with `su`, or invoke `su` at the top level after `;`, `&&`, or `||`, are sent to Android's host `/system/bin/sh`, where KernelSU grants real root.
- Prefix `android ` or `host ` forces the Android host shell for non-`su` host commands.
- Prefix `alpine ` forces Alpine when auto-detection would pick the wrong side.

No app data is wiped. The signed APK is not modified or re-signed; only the app's extracted shell wrapper in its native library folder is replaced.

## Requirements

- MargyCode installed (`cat.narezany.margycode`, tested 0.2)
- Working root on the Android host (`su` from MargyCode's normal shell works)
- Alpine rootfs already installed (enable Alpine once so `files/linux/rootfs` exists)
- root shell to run `patch.sh`

Tested on Nothing A059, Android 17 (SDK 37), KernelSU 35000, Alpine 3.22.8, MargyCode 0.2.

## Install

Copy this repo folder to the phone (for example `/data/local/tmp/margycode-dual-shell`), then run:

```sh
su -c 'sh /data/local/tmp/margycode-dual-shell/patch.sh'
```

Or from inside the repo folder:

```sh
su -c 'sh patch.sh'
```

Then enable **Linux (Alpine)** in MargyCode settings. If the app restarts or reconnects the chat, reopen this chat. The wrapper is used on the next shell command.

`patch.sh` finds the current app's native library directory via `pm path cat.narezany.margycode`, backs up the original `liblinux.so` to `/data/local/tmp/margycode-liblinux.so.orig-<timestamp>`, installs `dual-shell.sh`, and saves the backup path in `/data/local/tmp/margycode-dual-shell.backup`.

## Verify

Inside an Alpine-enabled chat:

- `cat /etc/alpine-release` -> `3.22.8` (Alpine)
- `apk --version` -> `apk-tools ...` (Alpine)
- `su -c 'id -u'` -> `0` (Android host root)
- `su -c 'cat /proc/self/attr/current'` -> `u:r:ksu:s0`
- `android id -u` / `host id -u` -> `10393` (normal app UID on Android host)
- `alpine cat /etc/alpine-release` -> forces Alpine

## How dispatch works

- `su -c 'id -u'` or `/system/bin/su -c 'id -u'` -> Android host root
- `echo before; su -c 'id -u'` -> whole command runs on Android host
- `android id -u` or `host getprop ro.build.version.sdk` -> Android host as app UID
- `alpine cat /etc/alpine-release` -> Alpine (the `alpine ` prefix is stripped)

Dispatch is per shell invocation. Do not mix Alpine-only programs (such as `apk` or Alpine `git`) with `su` in the same command; run them as separate shell commands. If `su` appears in text and triggers host mode accidentally, prefix the command with `alpine `.

## Agent instructions

Copy `AGENTS.md` into MargyCode's global rules (on this phone it lives at `~/.config/opencode/AGENTS.md`) so future chats know about the dual-shell behavior. MargyCode's generated prompt still includes its original `linux.md`, which says Alpine has no real root; that text is stale on this patched copy.

## Persistence and rollback

- The patch lives in the extracted native library directory under `/data/app/.../cat.narezany.margycode.../lib/arm64/liblinux.so`.
- It survives normal restarts and force-stops.
- A MargyCode update or reinstall extracts a fresh original `liblinux.so`; run `patch.sh` again after updating.
- Restore the original:

```sh
su -c 'sh restore.sh'
```

Then disable/re-enable Linux in MargyCode settings if needed.

## License

MIT (see `LICENSE`). `dual-shell.sh` is a patched replacement for MargyCode's original shell wrapper by Narezany.
