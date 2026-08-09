#!/bin/sh

CONFIG_FILE="/data/wol/wol.conf"
BROADCAST_IP="192.168.31.255"
PORT="9"

# Load custom BROADCAST_IP from config file if specified
if [ -f "$CONFIG_FILE" ]; then
    CONF_IP=$(awk '$0 !~ /^\s*#/ {
        if ($1 == "BROADCAST_IP") {
            print $2
        } else if ($0 ~ /^\s*BROADCAST_IP\s*=/) {
            sub(/^\s*BROADCAST_IP\s*=\s*/, "")
            gsub(/["']/, "")
            gsub(/\s*$/, "")
            print $0
        }
    }' "$CONFIG_FILE" | head -n 1)
    [ -n "$CONF_IP" ] && BROADCAST_IP="$CONF_IP"
fi

show_usage() {
    echo "Usage: $0 <device_alias | MAC_address>"
    echo "Examples:"
    echo "  $0 pc"
    echo "  $0 AA:BB:CC:DD:EE:FF"
    exit 1
}

[ -z "$1" ] && show_usage

TARGET="$1"
MAC=""

# Normalize input MAC format
NORMALIZED_TARGET=$(echo "$TARGET" | tr '-' ':')
if echo "$NORMALIZED_TARGET" | grep -Eq '^[0-9a-fA-F]{2}(:[0-9a-fA-F]{2}){5}$'; then
    MAC="$NORMALIZED_TARGET"
else
    # Search alias in config file
    if [ -f "$CONFIG_FILE" ]; then
        MATCH_LINE=$(awk -v name="$TARGET" '$1 == name && $1 != "BROADCAST_IP" && $0 !~ /^\s*#/ {print $0}' "$CONFIG_FILE" | head -n 1)
        if [ -n "$MATCH_LINE" ]; then
            MAC=$(echo "$MATCH_LINE" | awk '{print $2}')
        fi
    fi
fi

if [ -z "$MAC" ]; then
    echo "[ERROR] Device '$TARGET' not found in config and is not a valid MAC address!"
    exit 1
fi

echo "Sending Wake-on-LAN magic packet..."
echo "Target: $TARGET | MAC: $MAC | Broadcast: $BROADCAST_IP"

CLEAN_MAC=$(echo "$MAC" | tr -d ':-')

send_packet() {
    # Send UDP Magic Packet via Lua
    if command -v lua >/dev/null 2>&1; then
        lua -e '
        local socket = require("socket")
        local mac = "'$CLEAN_MAC'"
        local broadcast_ip = "'$BROADCAST_IP'"
        local port = tonumber("'$PORT'")
        local mac_bytes = ""
        for i = 1, #mac, 2 do
            mac_bytes = mac_bytes .. string.char(tonumber(mac:sub(i, i+1), 16))
        end
        local packet = string.char(0xff):rep(6) .. mac_bytes:rep(16)
        local udp = socket.udp()
        udp:setoption("broadcast", true)
        udp:sendto(packet, broadcast_ip, port)
        ' 2>/dev/null && return 0
    fi

    return 1
}

if send_packet; then
    echo "Magic packet sent successfully!"
else
    echo "[ERROR] Failed to send packet. Lua environment not available."
    exit 1
fi