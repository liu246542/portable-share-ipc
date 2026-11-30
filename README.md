# portable share-IPC patch (WeChat 4.1.13 X11 freeze)

Patched Arch `portable` package that adds a per-app `advanced.share_ipc` option.
When enabled, the sandbox shares the host IPC namespace so Qt's MIT-SHM works on X11
(WeChat 4.1.13 stops repainting without it). Other apps keep the default isolated IPC namespace.

Upstream discussion: https://github.com/Kraftland/arch-wechat-packaging/discussions/2

## Install

```
makepkg -si
./enable-share-ipc.sh com.tencent.wechat
```

`enable-share-ipc.sh` copies `/usr/lib/portable/info/<appID>/config.toml` to
`~/.config/portable/info/<appID>/config.toml` and adds `share_ipc = true` under `[advanced]`.
The user config replaces the system one entirely, so rerun the script when the app package
updates its config. Remove the user config to go back to the default.

## What the option changes (only when `share_ipc = true`)

- bwrap: `--unshare-all` → `--unshare-user-try --unshare-pid --unshare-uts --unshare-cgroup-try` (+ `--unshare-net` if network is disabled)
- systemd unit: `PrivateIPC=false`
- no `/dev/mqueue` mount (bwrap cannot mount mqueue without a private IPC namespace)

Security: the app can see and use host System V IPC objects and POSIX message queues.

## Sync with AUR

Diff against https://aur.archlinux.org/portable.git, keep the patch, bump pkgrel to `<aur>.1`, `.2`, ...
