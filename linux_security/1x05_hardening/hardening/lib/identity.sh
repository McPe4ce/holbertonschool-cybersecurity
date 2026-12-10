#!/bin/bash

identity_passwd_policy() {
    if set_config "PASS_MAX_DAYS" "90" "$LOGIN_DEFS" " "; then
        log "ID" "INFO" "Max days set"
    else
        log "ID" "ERROR" "Couldnt set Max days password"
    fi

    if set_config "PASS_MIN_LEN" "12" "$LOGIN_DEFS" " "; then
        log "ID" "INFO" "Password min length set"
    else
        log "ID" "ERROR" "Couldnt set password min length"
    fi
}