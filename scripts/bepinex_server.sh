#!/bin/bash
set -e
source /home/valheim/scripts/lib_debug.sh

BEPINEX_PLUGINS_PATH=$VALHEIM_SAVE_DIR/BepInEx/plugins
BEPINEX_CONFIG_PATH=$VALHEIM_SAVE_DIR/BepInEx/config
BEPINEX_DOWNLOAD=/home/valheim/download/BepInEx

mkdir -p $BEPINEX_DOWNLOAD $BEPINEX_PLUGINS_PATH $BEPINEX_CONFIG_PATH 


# Atualizar/Instalar BepInEx via Thunderstore
API_URL="https://thunderstore.io/api/experimental/package/denikson/BepInExPack_Valheim/"
DOWNLOAD_URL=$(curl -s "$API_URL" | grep -oP '"download_url":\s*"\K[^"]+' | head -n1)

debug "Downloading/updating BepInEx from Thunderstore: $DOWNLOAD_URL"

wget -O /tmp/bepinex.zip "$DOWNLOAD_URL"
unzip -o /tmp/bepinex.zip -d "$BEPINEX_DOWNLOAD"
rm /tmp/bepinex.zip

# Permissões
chown -R valheim:valheim "$SERVER_PATH"

# Copiar BepInEx para o servidor
cp -rf $BEPINEX_DOWNLOAD/BepInExPack_Valheim/* $SERVER_PATH/

# Copiar mods do usuário e configs
cp -r $PLUGINS_PATH/* $BEPINEX_PLUGINS_PATH/ 2>/dev/null || true
cp -r $BEPINEX_CONFIG_PATH/* $BEPINEX_CONFIG_PATH/ 2>/dev/null || true


debug "Starting Valheim with BepInEx..."


