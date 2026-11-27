# portable share-IPC patch (WeChat 4.1.13 X11 freeze)

Patched Arch `portable` package that shares the IPC namespace so Qt's MIT-SHM works.
Upstream discussion: https://github.com/Kraftland/arch-wechat-packaging/discussions/2

Install: `makepkg -si`
Sync with AUR: diff against https://aur.archlinux.org/portable.git, keep patch, bump pkgrel to `<aur>.1`.
