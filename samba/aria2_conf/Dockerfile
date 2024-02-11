FROM archlinux

WORKDIR /workdir

RUN pacman -Syy \
    && pacman -S --noconfirm aria2 wget \
    && wget -O /usr/bin/gosu https://github.com/tianon/gosu/releases/download/1.17/gosu-amd64 \
    && chmod +x /usr/bin/gosu

COPY ./entrypoint.sh /
ENTRYPOINT [ "/entrypoint.sh" ]

