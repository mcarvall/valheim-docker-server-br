#!/bin/bash
set -e
source /home/valheim/scripts/lib_debug.sh

mkdir -p $SERVER_PATH

run_with_log "STEAMCMD" steamcmd.sh +force_install_dir "$SERVER_PATH" +login anonymous +app_update 896660 validate +quit
debug "Valheim server installed/updated successfully in $SERVER_PATH"

debug "Starting Valheim vanilla server..."

