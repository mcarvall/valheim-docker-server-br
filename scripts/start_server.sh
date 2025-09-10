#!/bin/bash
set -e
source /home/valheim/scripts/lib_debug.sh
export VALHEIM_SAVE_DIR="/opt/valheim/config/"
export VPLUS="false"
debug "Dispatcher start_server.sh starting..."

mkdir -p $VALHEIM_SAVE_DIR
# Criar pasta final se não existir
# mkdir -p /home/valheim/scripts

# Copiar scripts da pasta temporária
# cp -r /home/valheim/tmp/scripts/* /home/valheim/scripts/

# Dar permissão de execução
# chmod +x /home/valheim/scripts/*.sh

# echo "Scripts copiadas com sucesso. Saindo..."


# Configurar cron de backup
# BACKUP_CRON="${BACKUP_CRON:-0 7 * * *}"  
# echo "$BACKUP_CRON /home/valheim/scripts/backup.sh >> /var/log/backup.log 2>&1" > /etc/cron.d/valheim_backup
# chmod 0644 /etc/cron.d/valheim_backup
# crontab /etc/cron.d/valheim_backup
# cron

declare -A scripts_map

scripts_map=(
    [VALHEIM_INSTALL]="vanilla_server.sh"
    [BEPINEX_INSTALL]="bepinex_server.sh"
    [VPLUS_INSTALL]="vplus_server.sh"
)

# Determinar quais scripts rodar dependendo da flag
scripts_to_run=()

# Determinar qual servidor iniciar
if [ "$VPLUS" = "true" ]; then
    export SERVER_PATH="/opt/valheim/vplus"
    scripts_to_run+=(VALHEIM_INSTALL BEPINEX_INSTALL VPLUS_INSTALL)
elif [ "$BEPINEX" = "true" ]; then
    export SERVER_PATH="/opt/valheim/bepinex"
    scripts_to_run+=(VALHEIM_INSTALL BEPINEX_INSTALL)
else
    export SERVER_PATH="/opt/valheim/vanilla"
    scripts_to_run+=(VALHEIM_INSTALL)
fi

mkdir -p "$SERVER_PATH"

# Executar scripts
for key in "${scripts_to_run[@]}"; do
    run_with_log "$key" "/home/valheim/scripts/${scripts_map[$key]}"
done


debug "Starting Valheim server process... with parameters:"
debug "  Name: ${SERVER_NAME}"
debug "  World: ${WORLD_NAME}"
debug "  Port: ${SERVER_PORT}"
debug "  Public: ${SERVER_PUBLIC}"
debug "  Path: ${SERVER_PATH}"  

# Criar arquivos TXT se não existirem
touch $VALHEIM_SAVE_DIR/adminlist.txt $VALHEIM_SAVE_DIR/bannedlist.txt $VALHEIM_SAVE_DIR/permittedlist.txt
echo "$ADMINLIST_IDS" > "$VALHEIM_SAVE_DIR/adminlist.txt"
echo "$BANNEDLIST_IDS" > "$VALHEIM_SAVE_DIR/bannedlist.txt"
echo "$PERMITTEDLIST_IDS" > "$VALHEIM_SAVE_DIR/permittedlist.txt"

cd $SERVER_PATH
run_with_log "VALHEIM_SERVER" \
   $SERVER_PATH/valheim_server.x86_64 -name "${SERVER_NAME}" \
  -password "${SERVER_PASS}" \
  -world "$WORLD_NAME" \
  -port ${SERVER_PORT} \
  -public ${SERVER_PUBLIC} \
  -savedir $VALHEIM_SAVE_DIR \
  -crossplay

debug "Server script has finished execution."
# SERVER_PID=$!

# # Espera inicial (ou implementar check real de porta)
# echo "Waiting for server to initialize..."
# sleep 30

# # Notificar Discord se habilitado
# /home/valheim/scripts/notify_discord.sh

# # Esperar servidor terminar
# wait $SERVER_PID
# echo "Server process has ended."

tail -f /dev/null