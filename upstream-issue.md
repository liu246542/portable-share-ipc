**Title:** WeChat 4.1.13 UI freezes on X11: IPC namespace isolation makes Qt disable MIT-SHM

### Environment

- Arch Linux, X11 session (i3), Xorg 21.1.25
- portable 1:20.2-1, wechat 1:18-1, wechat-bin 4.1.13.26-1

### Symptom

The login window draws its first frame and never repaints: the spinner stays frozen, the QR code never appears, and hover/click have no visible effect. Input does arrive (tooltips show, "仅传输文件" opens the OpenURI dialog). Only the close button appears to work, because the window simply disappears.

### Root cause

1. `/opt/wechat/wechat` outside the sandbox works.
2. `bwrap --dev-bind / / --unshare-user -- /opt/wechat/wechat` works.
   `bwrap --dev-bind / / --unshare-ipc -- /opt/wechat/wechat` reproduces the freeze.
3. Without any sandbox, `QT_XCB_NO_MITSHM=1 /opt/wechat/wechat` reproduces the same freeze, so WeChat 4.1.13 does not repaint when MIT-SHM is unavailable.
4. The statically linked Qt in WeChat probes MIT-SHM with a System V segment at startup and, if the X server cannot attach it, disables MIT-SHM entirely, including the fd-based path (`failed to create System V shared memory segment (remote X11 connection?), disabling SHM` is in the binary). Across IPC namespaces the probe always fails.
   Evidence: a normal run maps `/memfd:xorg` (the server-allocated SHM segment); with `--unshare-ipc` that mapping is absent.

portable 18 also unshared IPC, and wechat-bin 4.1.1.8 worked under it, so the regression most likely comes from the WeChat update (4.1.1.8 → 4.1.13.26; I did not retest 4.1.1.8). A portable-side option is still the practical fix.

### Local fix (tested)

- `src/spawn/systemd/cmdline.rs`: replace `--unshare-all` with `--unshare-user-try --unshare-pid --unshare-uts --unshare-cgroup-try` (plus `--unshare-net` when network is disabled)
- `src/spawn/systemd/start_transient.rs`: `PrivateIPC` → `false`
- `src/bind/subsystems/system.rs`: drop the `/dev/mqueue` mount (bwrap cannot mount mqueue without a private IPC namespace)

With this, WeChat works in the sandbox; PID and mount namespaces stay isolated and the host home stays hidden.

### Suggestion

A per-app option to share the IPC namespace, similar to Flatpak's `--share=ipc` (which Flatpak recommends for X11 apps for this exact MIT-SHM reason), possibly enabled by default when X11 access is granted.

Patch attached.
