# 小米路由器官方固件 Wake-on-LAN

在**小米路由器官方固件**（无需刷第三方固件如 OpenWrt/Padavan）下实现 Wake-on-LAN。

## 特点

- 利用小米官方固件自带的 Lua 及网络 socket 环境，无需安装依赖包。
- 支持自定义设备别名（如 `wol pc`）。
- 安装于 `/data` 分区，重启不丢失。

## 安装步骤

1. 解锁路由器 SSH 权限，可使用 [xmir-patcher](https://github.com/openwrt-xiaomi/xmir-patcher)。
1. 通过 SSH 连接至小米路由器。
2. 执行安装脚本：

```bash
sh -c "$(wget -qO- https://raw.githubusercontent.com/lazyfreeman/Xiaomi-Router-Stock-WOL/main/install.sh)"
# 如果路由器没有 wget，可改用 curl：
# sh -c "$(curl -fsSL https://raw.githubusercontent.com/lazyfreeman/Xiaomi-Router-Stock-WOL/main/install.sh)"
```

`install.sh` 会自动从 GitHub raw 下载所需文件并完成以下操作：
- 创建目标目录 `/data/wol`
- 将 `wol.sh` 及 `wol.conf` 复制到 `/data/wol/`
- 为 `wol.sh` 添加可执行权限
- 在 `/etc/profile` 中配置全局 `wol` 命令行别名

3. 刷新环境变量：

```bash
source /etc/profile
```

## 配置文件 `wol.conf`

安装后配置文件位于 `/data/wol/wol.conf`。您可以根据需求修改设备别名及广播 IP：

```conf
# 全局配置 (可选，默认为 192.168.31.255)
# BROADCAST_IP 192.168.31.255

# 格式: 别名  MAC地址
pc      AA:BB:CC:DD:EE:FF
nas     11:22:33:44:55:66
```

---

## 使用说明

### 1. 使用别名唤醒
如果在 `wol.conf` 中配置了别名 `pc`：
```bash
wol pc
```

### 2. 使用 MAC 地址直接唤醒
支持 `:` 或 `-` 分隔的 MAC 地址：
```bash
wol AA:BB:CC:DD:EE:FF
# 或
wol AA-BB-CC-DD-EE-FF
```
