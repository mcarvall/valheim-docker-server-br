FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/home/valheim/steamcmd:${PATH}"

# Instalar dependências
RUN apt-get update && \
    apt-get install -y locales && \
    apt-get install -y supervisor && \
    apt-get install -y moreutils && \
    locale-gen en_US.UTF-8 && \
    apt-get install -y wget curl unzip ca-certificates lib32gcc-s1 lib32stdc++6 software-properties-common cron && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/supervisor/conf.d
RUN mkdir -p /home/valheim/logs
RUN mkdir -p /opt/valheim

COPY supervisor/conf.d/* /etc/supervisor/conf.d/

# Criar usuário
RUN useradd -m valheim
WORKDIR /home/valheim

# Instalar SteamCMD
RUN mkdir -p /home/valheim/steamcmd && \
    cd /home/valheim/steamcmd && \
    wget https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz && \
    tar -xvzf steamcmd_linux.tar.gz && rm steamcmd_linux.tar.gz

# Copiar scripts
COPY scripts/ /home/valheim/scripts/
RUN chmod +x /home/valheim/scripts/*.sh

# Expor portas
EXPOSE 2456-2458/udp

# Volumes para poder acessar no Windows
VOLUME ["/opt/valheim", "/home/valheim/scripts"]

# Comando inicial
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]

# # no final do Dockerfile
# CMD ["tail", "-f", "/dev/null"]
