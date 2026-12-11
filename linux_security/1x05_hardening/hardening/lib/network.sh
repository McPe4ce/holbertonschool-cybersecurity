#!/bin/bash

#Checks the firewall rules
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


#Checks the kernel rules
network_kernel() {
    if set_config "net.ipv4.ip_forward" "0" "$SYSCTL_CONFIG" "="; then
        log "NET" "INFO" "net.ipv4.ip_forward was set in $SYSCTL_CONFIG"
    else
        log "NET" "ERROR" "net.ipv4.ip_forward failed to be set in $SYSCTL_CONFIG"
    fi

    if set_config "net.ipv4.icmp_echo_ignore_all" "1" "$SYSCTL_CONFIG" "="; then
        log "NET" "INFO" "net.ipv4.icmp_echo_ignore_all was set in $SYSCTL_CONFIG"
    else
        log "NET" "ERROR" "net.ipv4.icmp_echo_ignore_all failed to be set in $SYSCTL_CONFIG"
    fi
    
    if sysctl -p "$SYSCTL_CONFIG" >/dev/null 2>&1; then
        log "NET" "INFO" "$SYSCTL_CONFIG up to date"
    else
        log "NET" "ERROR" "Failed to apply $SYSCTL_CONFIG "
    fi
}
