#!/bin/bash
# lib_debug.sh

# Cores
GREEN="\e[32m"
BLUE="\e[34m"
RED="\e[31m"
YELLOW="\e[33m"
RESET="\e[0m"

# Funções de log global
debug()   { 
    echo -e "${GREEN}[DEBUG] $*${RESET}"; 
}
info()    { 
    echo -e "${BLUE}[INFO] $*${RESET}"; 
}
warning() { 
    echo -e "${YELLOW}[WARNING] $*${RESET}"; 
}
error()   { 
    echo -e "${RED}[ERROR] $*${RESET}"; 
}

# Função para executar comandos com prefixo de log
# $1 = TAG (STEAMCMD, BEPINEX, VPLUS, etc)
# $2...$n = comando
run_with_log() {
    local TAG="$1"
    shift
    "$@" 2>&1 | while IFS= read -r line; do
        echo "[$TAG] $line"
    done
}