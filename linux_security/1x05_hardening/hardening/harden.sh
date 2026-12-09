#!/bin/bash
if [[ $EUID != 0 ]]; then
    echo "Error: harden.sh must be run as root (use sudo)." >&2
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$BASE_DIR/config/harden.cfg"

if [[ ! -f $CONFIG ]]; then
    echo "$CONFIG file not found" >&2
    exit 1
fi

source "$CONFIG"


log() {

    printf "{\"timestamp\": \"%s\", \"target\": \"%s\", \"status\": \"[%s]\", \"message\": \"%s\"}\n" \
    "$(date -u +%FT%TZ)" "$1" "$2" "$3"  >> "$LOG_FILE"
}

log "SYS" "INFO" "Hardening framework initialized"


source "$BASE_DIR/lib/identity.sh"
source "$BASE_DIR/lib/network.sh"
source "$BASE_DIR/lib/ssh.sh"
source "$BASE_DIR/lib/system.sh"

main() {
    system_update
    system_remove_bloat
    system_install
    network_firewall
}

main "$@"