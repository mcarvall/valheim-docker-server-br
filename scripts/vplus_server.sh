#!/bin/bash
set -e

SERVER_PATH=/opt/valheim/vplus
CONFIG_PATH=/opt/valheim/config
PLUGINS_PATH=$CONFIG_PATH/BepInEx/plugins
BEPINEX_CONFIG_PATH=$CONFIG_PATH/BepInEx/config

mkdir -p $SERVER_PATH $PLUGINS_PATH $BEPINEX_CONFIG_PATH 


# 1️⃣ Atualizar/Instalar BepInEx
/home/valheim/scripts/bepinex_server.sh $SERVER_PATH

# 2️⃣ Atualizar Valheim Plus via Thunderstore
VPLUS_API="https://thunderstore.io/api/experimental/package/valheim_plus/ValheimPlus/"
VPLUS_URL=$(curl -s "$VPLUS_API" | grep -oP '"download_url":\s*"\K[^"]+' | head -n1)
if [ -z "$VPLUS_URL" ]; then
    echo "[ERROR] Could not fetch Valheim Plus download URL!"
    exit 1
fi

LATEST_VER=$(basename $VPLUS_URL)
INSTALLED_VER=""

if [ -f "$SERVER_PATH/version.txt" ]; then
    INSTALLED_VER=$(cat $SERVER_PATH/version.txt)
fi

if [ "$INSTALLED_VER" != "$LATEST_VER" ]; then
    echo "[DEBUG] Updating Valheim Plus: $INSTALLED_VER -> $LATEST_VER"
    wget -O /tmp/vplus.zip "$VPLUS_URL"
    unzip -o /tmp/vplus.zip -d $SERVER_PATH
    echo "$LATEST_VER" > $SERVER_PATH/version.txt
    rm /tmp/vplus.zip
fi

# Copiar mods e configs do usuário
cp -r $PLUGINS_PATH/* $SERVER_PATH/BepInEx/plugins/ 2>/dev/null || true
cp -r $BEPINEX_CONFIG_PATH/* $SERVER_PATH/BepInEx/config/ 2>/dev/null || true

# Criar arquivos TXT se não existirem
touch $CONFIG_PATH/adminlist.txt $CONFIG_PATH/bannedlist.txt $CONFIG_PATH/permittedlist.txt

echo "[DEBUG] Starting Valheim with BepInEx + Valheim Plus..."

cd $SERVER_PATH
# $SERVER_PATH/valheim_server.x86_64 -n "${SERVER_NAME}" -p "${SERVER_PASS}" -w "$WORLD_PATH/$WORLD_NAME" \
#   -port ${SERVER_PORT} -public ${SERVER_PUBLIC} \
#   -adminlist $CONFIG_PATH/adminlist.txt \
#   -bannedlist $CONFIG_PATH/bannedlist.txt \
#   -permittedlist $CONFIG_PATH/permittedlist.txt
