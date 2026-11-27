**标题：** 微信 4.1.13 在 X11 下界面冻结：IPC 命名空间隔离导致 Qt 关闭 MIT-SHM

### 环境

- Arch Linux，X11 会话（i3），Xorg 21.1.25
- portable 1:20.2-1，wechat 1:18-1，wechat-bin 4.1.13.26-1

### 现象

登录窗口只画出第一帧，之后再也不重绘：加载图标停在原地不转，二维码一直出不来，鼠标悬停和点击都看不到任何反应。实际上输入是送到了的：悬停能弹出提示文字，点"仅传输文件"会弹出 OpenURI 的"打开方式"对话框。只有关闭按钮看起来能用，因为窗口直接消失了，不需要重绘。

### 根因

1. 在沙盒外直接运行 `/opt/wechat/wechat` 一切正常。
2. `bwrap --dev-bind / / --unshare-user -- /opt/wechat/wechat` 正常；
   `bwrap --dev-bind / / --unshare-ipc -- /opt/wechat/wechat` 能复现冻结。
3. 不用任何沙盒，只设置 `QT_XCB_NO_MITSHM=1` 运行 `/opt/wechat/wechat`，能复现完全相同的冻结。说明微信 4.1.13 在没有 MIT-SHM 时不会重绘。
4. 微信静态链接的 Qt 在启动时会用一块 System V 共享内存段探测 MIT-SHM。如果 X server 无法 attach 这块内存，Qt 会把 MIT-SHM 整个关掉，连基于 fd 传递的方式也一起关闭（二进制里有 `failed to create System V shared memory segment (remote X11 connection?), disabling SHM` 这条消息）。跨 IPC 命名空间时，这个探测必然失败。
   证据：正常运行时进程映射了 `/memfd:xorg`（X server 分配的 SHM 段）；加上 `--unshare-ipc` 后这块映射消失。

portable 18 同样隔离了 IPC，而 wechat-bin 4.1.1.8 在它下面能正常使用，所以问题很可能是微信升级（4.1.1.8 → 4.1.13.26）带来的（我没有回头重测 4.1.1.8）。即便如此，在 portable 这边加选项仍然是最实际的解决办法。

### 本地修复（已测试）

- `src/spawn/systemd/cmdline.rs`：把 `--unshare-all` 换成 `--unshare-user-try --unshare-pid --unshare-uts --unshare-cgroup-try`（禁用网络时另加 `--unshare-net`）
- `src/spawn/systemd/start_transient.rs`：`PrivateIPC` 改为 `false`
- `src/bind/subsystems/system.rs`：去掉 `/dev/mqueue` 挂载（没有独立的 IPC 命名空间时，bwrap 无法挂载 mqueue）

改完后微信在沙盒里工作正常；PID 和挂载命名空间仍然隔离，宿主的家目录依旧不可见。

### 建议

增加一个按应用配置的"共享 IPC 命名空间"选项，类似 Flatpak 的 `--share=ipc`（Flatpak 正是出于同样的 MIT-SHM 原因，建议 X11 程序开启它）。也可以考虑在允许 X11 访问时默认开启。

补丁见附件。
