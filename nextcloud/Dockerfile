FROM nextcloud:26

ARG DEBIAN_FRONTEND=noninteractive

RUN apt update \
    && apt install -y smbclient \
    && rm -rf /var/lib/apt/lists/*

