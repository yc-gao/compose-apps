FROM ubuntu:20.04

ARG DEBIAN_FRONTEND=noninteractive
WORKDIR /workdir

ARG FRP_VERSION=0.53.2
RUN apt update \
    && apt install -y ca-certificates wget \
    && wget -O- https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/frp_${FRP_VERSION}_linux_amd64.tar.gz | tar -xz \
    && cp frp_${FRP_VERSION}_linux_amd64/frpc frp_${FRP_VERSION}_linux_amd64/frps /usr/bin \
    && rm -rf * \
    && rm -rf /var/lib/apt/lists/*
