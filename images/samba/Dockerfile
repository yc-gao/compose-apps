FROM alpine:latest

RUN apk add --no-cache \
    bash samba

COPY entrypoint.sh /
ENTRYPOINT [ "/entrypoint.sh" ]

