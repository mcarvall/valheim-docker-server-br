#!/bin/bash
set -e
CONFIG_PATH=/opt/valheim/config
BACKUP_PATH=$CONFIG_PATH/backup
mkdir -p $BACKUP_PATH

DATE=$(date +%Y%m%d%H%M%S)
ZIP_FILE="$BACKUP_PATH/backup_$DATE.zip"

echo "[DEBUG] Creating backup: $ZIP_FILE"

zip -r $ZIP_FILE $CONFIG_PATH/world_local $CONFIG_PATH/BepInEx/plugins $CONFIG_PATH/BepInEx/config \
    $CONFIG_PATH/adminlist.txt $CONFIG_PATH/bannedlist.txt $CONFIG_PATH/permittedlist.txt

# Limitar backups antigos
if [ -n "$BACKUPS_MAX_AGE" ]; then
    find $BACKUP_PATH -type f -name "*.zip" -mtime +$BACKUPS_MAX_AGE -exec rm {} \;
fi
