## SSH 远程调试

### 开启 SSH

手动运行 GitHub Actions 时选择：

`SSH = true`

等待 Workflow 运行到 **等待 SSH 调试完成**，从 Actions 日志获取当前 GitHub Runner 的 **Tailscale IP**。

Windows 上的 Tailscale 需要保持 **Connected**。

连接 Runner：

`ssh runner@<Tailscale-IP>`

> 每次 GitHub Actions 创建的 Runner 都可能获得不同的 Tailscale IP，请始终使用本次 Workflow 日志中显示的地址。

### 暂时退出 SSH

如果只是暂时离开 SSH，但仍希望 Workflow 保持等待：

`exit`

这只会断开当前 SSH 连接，**不会让 Workflow 继续编译**。

之后可以再次连接：

`ssh runner@<Tailscale-IP>`

### 调试完成，继续编译

修改完成后，在 Runner 中执行：

`cd ~/work/openwrt_Build/openwrt_Build`

`touch end-session`

然后退出：

`exit`

Workflow 检测到 `end-session` 后，会自动结束 SSH 等待阶段并继续执行后续编译。

### 不需要 SSH

正常自动编译时选择：

`SSH = false`

Tailscale、SSH Server 和 SSH 等待步骤都会跳过，Workflow 直接继续编译。

此模式下，本地 Windows 无需保持 Tailscale 连接。
