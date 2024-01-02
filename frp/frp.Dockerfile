FROM ubuntu:20.04

ARG DEBIAN_FRONTEND=noninteractive
WORKDIR /workdir

RUN apt update \
    && apt install -y ca-certificates wget \
    && wget -O- https://github.com/fatedier/frp/releases/download/v0.53.2/frp_0.53.2_linux_amd64.tar.gz | tar -xz \
    && cp frp_0.53.2_linux_amd64/{frpc,frps} /usr/bin \
    && rm -rf * \
    && rm -rf /var/lib/apt/lists/*
