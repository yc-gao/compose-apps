#!/usr/bin/env bash

TUID="${UID}"
TGID="${GID}"

if [[ -n "${PUID}" ]]; then
    TUID="${PUID}"
fi
if [[ -n "${PGID}" ]]; then
    TGID="${PGID}"
fi
if [[ "${UID}" != "${TUID}" ]]; then
    echo "switch from ${UID}:${GID} to ${TUID}:${TGID}"
    chown "${TUID}:${TGID}" -R /workdir/Downloads
    exec gosu "${TUID}:${TGID}" "$0" "$@"
else
    exec "$@"
fi


