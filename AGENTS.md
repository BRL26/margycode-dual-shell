# MargyCode dual-shell patch (this phone)

The patched shell wrapper supports both Alpine and the real Android host shell.
`alpine`, `android`, and `host` are **prefix words parsed by the wrapper, not commands**
(do not search for binaries or try to install them).

- **If Linux (Alpine) is OFF in MargyCode settings:** commands run directly in the
  Android host `/system/bin/sh`; no prefix is needed or available. Run `su -c '...'`
  directly for KernelSU root.
- **If Linux (Alpine) is ON:** commands run in Alpine (proot) by default.
  - A command starting with `su`, or with `su` after `;`, `&&`, or `||`, is sent to the
    Android host shell, where KernelSU's real `su` works (`su -c '...'`).
  - Prefix `android <command>` or `host <command>` to force the Android host shell.
  - Prefix `alpine <command>` to force Alpine.
- Do not mix Alpine-only programs (like `apk`) and `su` in one command; run them as
  separate commands.
- The built-in note that Alpine has "no real root" is stale: real `su` works through
  the Android-host dispatch when Linux is on (and directly when Linux is off).
