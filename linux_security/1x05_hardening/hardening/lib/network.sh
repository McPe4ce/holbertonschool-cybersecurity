#!/bin/bash


network_firewall() {
    REPORT_FW_PORTS=()
    
    mkdir -p "$(dirname "$FIREWALL_RULES")"

    if { printf "%s\n" "DEFAULT_INPUT=deny" "DEFAULT_OUTPUT=allow" "ALLOW_TCP=${SSH_PORT}"
        REPORT_FW_PORTS+=("$SSH_PORT")

        if [[ $ALLOW_HTTP == "yes" ]]; then
            echo "ALLOW_TCP=$HTTP_PORT"
            REPORT_FW_PORTS+=("$HTTP_PORT")
        fi
        if [[ $ALLOW_HTTPS == "yes" ]]; then
            echo "ALLOW_TCP=$HTTPS_PORT"
            REPORT_FW_PORTS+=("$HTTPS_PORT")
        fi
        } > "$FIREWALL_RULES"; then
        log "NET" "INFO" "Firewall policy written to $FIREWALL_RULES (ports: ${REPORT_FW_PORTS[*]})"
    else
        log "NET" "ERROR" "Firewall rules failed to be written"
    fi
}
