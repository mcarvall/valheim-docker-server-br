#!/bin/bash
set -e

# Apenas dispara se a variável estiver true
if [ "$DISCORD_COMUNICATE_ONLINE" != "true" ]; then
    echo "[DEBUG] DISCORD_COMUNICATE_ONLINE not enabled, skipping notification"
    exit 0
fi

# Variáveis
WEBHOOK_URL="$DISCORD_WEBHOOK"
TITLE="Servidor Online!"
MESSAGE="O servidor está no ar e pronto para receber você! Entre e comece a jogar!"
IMAGE_URL="https://github.com/mcarvall/images/blob/main/server_is_online.png?raw=true?refresh=123"
SERVER_LINK="steam://connect/127.0.0.1:${SERVER_PORT}"  # ajustar se IP público
SHARECODE="Link do Thunderstore para baixar mods"

# Montar JSON
PAYLOAD=$(cat <<EOF
{
  "username": "Valheim Server",
  "embeds": [
    {
      "title": "$TITLE",
      "description": "$MESSAGE\n\nServer Link: $SERVER_LINK\nThunderstore Mods Manager\nShare Code: $SHARECODE",
      "image": {"url": "$IMAGE_URL"},
      "color": 65280
    }
  ]
}
EOF
)

# Enviar POST para Discord
curl -H "Content-Type: application/json" -X POST -d "$PAYLOAD" "$WEBHOOK_URL"
echo "[DEBUG] Discord notification sent"
