#!/bin/sh

INSTALL_DIR="/data/wol"
PROFILE="/etc/profile"
RAW_BASE_URL="${RAW_BASE_URL:-https://raw.githubusercontent.com/lazyfreeman/Xiaomi-Router-Stock-WOL/main}"
TMP_DIR="/tmp/xiaomi-router-stock-wol.$$"

download_file() {
    url="$1"
    output="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$output" && return 0
    fi

    if command -v wget >/dev/null 2>&1; then
        wget -qO "$output" "$url" && return 0
    fi

    return 1
}

echo "Installing Xiaomi Router WOL script..."

mkdir -p "$TMP_DIR" || exit 1

if ! download_file "$RAW_BASE_URL/wol.sh" "$TMP_DIR/wol.sh"; then
    echo "[ERROR] Failed to download wol.sh from $RAW_BASE_URL"
    rm -rf "$TMP_DIR"
    exit 1
fi

if ! download_file "$RAW_BASE_URL/wol.conf" "$TMP_DIR/wol.conf"; then
    echo "[ERROR] Failed to download wol.conf from $RAW_BASE_URL"
    rm -rf "$TMP_DIR"
    exit 1
fi

# 1. Create target directory if it does not exist
if [ ! -d "$INSTALL_DIR" ]; then
    mkdir -p "$INSTALL_DIR"
    echo "Created directory: $INSTALL_DIR"
fi

# 2. Copy wol.sh and wol.conf to target directory
cp "$TMP_DIR/wol.sh" "$INSTALL_DIR/wol.sh"
cp "$TMP_DIR/wol.conf" "$INSTALL_DIR/wol.conf"
echo "Copied wol.sh and wol.conf to $INSTALL_DIR/"

# 3. Add execution permission to wol.sh
chmod +x "$INSTALL_DIR/wol.sh"
echo "Granted execution permission to $INSTALL_DIR/wol.sh"

# 4. Add alias to /etc/profile if not present
ALIAS_CMD="alias wol='$INSTALL_DIR/wol.sh'"

if [ -f "$PROFILE" ]; then
    if grep -q "alias wol=" "$PROFILE"; then
        echo "Alias 'wol' already exists in $PROFILE"
    else
        echo "" >> "$PROFILE"
        echo "# Xiaomi Router WOL command alias" >> "$PROFILE"
        echo "$ALIAS_CMD" >> "$PROFILE"
        echo "Added 'wol' alias to $PROFILE"
    fi
else
    echo "[WARNING] $PROFILE not found! Alias was not added."
fi

rm -rf "$TMP_DIR"

# Execute alias in current session (effective if script is sourced)
alias wol="$INSTALL_DIR/wol.sh" 2>/dev/null

echo ""
echo "Installation completed successfully!"
echo "Tip: If you executed via './install.sh', run 'source /etc/profile' (or re-login) for this session."
echo "     Or run 'source ./install.sh' directly to install and activate 'wol' in one command!"
