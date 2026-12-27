# MargyCode dual-shell patch (this phone)

The shell wrapper installed for MargyCode supports both Alpine and real Android root:

- Commands run in Alpine (proot) by default when Alpine/Linux is enabled.
- A command that starts with `su`, or has `su` after `;`, `&&`, or `||`, runs on the
  Android host shell instead, where KernelSU's real `su` works (`su -c '...'`).
- Prefix a non-`su` command with `android ` or `host ` to force the Android host shell.
- Prefix a command with `alpine ` to force Alpine (useful if auto-detection is unwanted).
- Avoid mixing Alpine-only programs (like `apk`) and `su` in the same command; run them
  as separate commands.
- The built-in mention that Alpine has "no real root" is stale on this patched copy:
  real `su` is available through the Android-host dispatch above.
