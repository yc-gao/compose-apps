#!/usr/bin/env bash
set -o errexit
set -o pipefail
set -o nounset

info() {
    echo "[info]" "$@"
}

err() {
    echo "[error]" "$@" 2>&1
}

die() {
    local code="$1"
    shift

    err "$@"
    exit "${code}"
}

__func_defered=()
do_defer() {
    local i
    for ((i=${#__func_defered[@]}-1;i>=0;i--)); do
        if ! eval "${__func_defered[i]}"; then
            die 1 "eval cmd failed, cmd: \"${__func_defered[i]}\""
        fi
    done
}
trap do_defer EXIT
defer() {
    __func_defered+=("$*")
}

opt_users=()
opt_shares=()
opt_reowner=

setup_common() {
    addgroup -g "${PGID}" smb
    adduser -D -H -u "${PUID}" -G smb smb
}

setup_users() {
    for user in "${opt_users[@]}"; do
        IFS=":" read -r username password <<<"${user}"
        adduser -D -H "${username}"
        echo -e "${username}:${password}" | chpasswd
        echo -e "${password}\n${password}" | smbpasswd -s -a "${username}"
    done
}

setup_shares() {
    local smb="$(mktemp)"

    echo "[global]" >>"${smb}"
    echo "disable netbios = yes" >>"${smb}"
    echo "multicast dns register = yes" >>"${smb}"
    echo "smb ports = 445" >>"${smb}"

    echo "security = user" >>"${smb}"
    echo "map to guest = Never" >>"${smb}"

    echo "force user = smb" >>"${smb}"
    echo "force group = smb" >>"${smb}"

    for share in "${opt_shares[@]}"; do
        IFS=";" read -r -a toks <<<"${share}"

        if [[ "${opt_reowner}" == "y" ]]; then
            chown -Rh smb:smb "${toks[1]}"
        fi

        echo "" >>"${smb}"
        echo "" >>"${smb}"
        echo "[${toks[0]}]" >>"${smb}"
        echo "path = ${toks[1]}" >>"${smb}"
        echo "writable = yes" >>"${smb}"
        echo "valid users = ${toks[2]}" >>"${smb}"
    done

    mv /etc/samba/smb.conf /etc/samba/smb.conf.bak
    mv "${smb}" /etc/samba/smb.conf
}

main() {
    while (($#)); do
        case "$1" in
            -p)
                opt_reowner=y
                shift
                ;;
            -u)
                opt_users+=("$2")
                shift 2
                ;;
            -s)
                opt_shares+=("$2")
                shift 2
                ;;
            *)
                break
                ;;
        esac
    done

    if [[ ! -e /init.flock ]]; then
        touch /init.flock
        setup_common
        setup_users
        setup_shares
    fi

    smbd -F --no-process-group "$@"
}

main "$@"
