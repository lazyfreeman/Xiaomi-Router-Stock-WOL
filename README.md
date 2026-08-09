# Xiaomi Router Stock WOL (小米路由器官方固件 Wake-on-LAN)

在**小米路由器官方/原生固件**（无需刷第三方固件如 OpenWrt/Padavan）下实现 Wake-on-LAN (局域网唤醒) 的轻量级 Shell / Lua 脚本工具。

## 🌟 特点

- **免刷机**：充分利用小米官方固件自带的 Lua 及网络 socket 环境，无需安装复杂依赖包。
- **别名映射**：支持自定义设备别名（如 `wol pc`），无需记忆繁琐的 MAC 地址。
- **配置自由**：支持自定义广播 IP（缺省为 `192.168.31.255`）。
- **永久保存**：文件安装于 `/data` 分区（小米路由器重启不丢失的分区）。
- **一键安装**：包含快捷安装脚本 `install.sh`，自动配置环境变量别名 `alias wol='/data/wol/wol.sh'`。

---

## 🚀 安装步骤

1. 通过 SSH 连接至小米路由器。
2. 将本项目代码下载或上传至路由器临时目录（如 `/tmp`）。
3. 执行安装脚本：

```bash
sh install.sh
# 或者 source install.sh 以在当前终端会话直接生效 wol 别名
```

`install.sh` 会自动完成以下操作：
- 创建目标目录 `/data/wol`
- 将 `wol.sh` 及 `wol.conf` 复制到 `/data/wol/`
- 为 `wol.sh` 添加可执行权限
- 在 `/etc/profile` 中配置全局 `wol` 命令行别名

4. 刷新环境变量（若未执行 `source install.sh`）：

```bash
source /etc/profile
```

---

## ⚙️ 配置文件 `wol.conf`

安装后配置文件位于 `/data/wol/wol.conf`。您可以根据需求修改设备别名及广播 IP：

```conf
# 全局配置 (可选，默认为 192.168.31.255)
# BROADCAST_IP 192.168.31.255

# 格式: 别名  MAC地址
pc      AA:BB:CC:DD:EE:FF
nas     11:22:33:44:55:66
```

---

## 📖 使用说明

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

---

## 🛠️ 项目结构

```
.
├── install.sh   # 一键安装与配置脚本
├── wol.sh       # WOL 唤醒核心逻辑脚本
└── wol.conf     # 设备别名与广播 IP 配置文件
```

---

## 📝 许可证

MIT License
