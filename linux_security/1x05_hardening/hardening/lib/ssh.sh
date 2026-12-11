#!/bin/bash

#checks the SSH config lines from /ssh/sshd_config
ssh_harden() {
    [[ -f "$SSHD_CONFIG.bak" ]] || cp "$SSHD_CONFIG" "$SSHD_CONFIG.bak"

    if set_config "Port" "$SSH_PORT" "$SSHD_CONFIG" " "; then
        log "SSH" "INFO" "Port was set to $SSH_PORT"
    else
        log "SSH" "ERROR" "Port failed to be set to $SSH_PORT"
    fi
    
    if set_config "PasswordAuthentication" "no" "$SSHD_CONFIG" " "; then
        log "SSH" "INFO" "PasswordAuthentication was set to no"
    else
        log "SSH" "ERROR" "PasswordAuthentication failed to set"
    fi

    if set_config "PubkeyAuthentication" "yes" "$SSHD_CONFIG" " "; then
        log "SSH" "INFO" "PubkeyAuthentication allowed"
    else
        log "SSH" "ERROR" "PubkeyAuthentication failed to set"
    fi

    if set_config "PermitRootLogin" "no" "$SSHD_CONFIG" " "; then
        log "SSH" "INFO" "PermitRootLogin set to no"
    else
        log "SSH" "ERROR" "PermitRootLogin failed to apply"
    fi

    if [[ -n $ALLOWED_SSH_USERS ]]; then 
        if set_config "AllowUsers" "$ALLOWED_SSH_USERS" "$SSHD_CONFIG" " "; then
            log "SSH" "INFO" "Users allowed set"
        else
            log "SSH" "ERROR" "Users allowance failed"
        fi
    fi

    if ! sshd -t -f "$SSHD_CONFIG"; then
        if cp "$SSHD_CONFIG.bak" "$SSHD_CONFIG"; then
            log "SSH" "ERROR" "File modifications were rolled back to original config"
            return 1
        else 
            log "SSH" "ERROR" "Config invalid AND restore failed, manual fix needed"
        fi
    else
        if systemctl reload ssh >/dev/null 2>&1 || service ssh reload >/dev/null 2>&1; then
            log "SSH" "INFO" "SSH has been reloaded"
        else
            log "SSH" "WARN" "SSH failed to reload, config is valid and applies at next sshd start"
        fi
    fi
}
