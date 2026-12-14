#!/bin/bash
cdr2mask() {
    local ipbin=""
    local parts=()
    local IFS=.
    local mask=()
    local count=0

    while (( count < 32 )); do
        if (( count < $1 )); then
            ipbin+="1"
        else
            ipbin+="0"
        fi
        (( count++ ))
    done

    for (( i = 0; i < ${#ipbin}; i += 8 )); do
        parts+=("${ipbin:i:8}")
    done

    for oct in "${parts[@]}"; do
        mask+=("$(echo "ibase=2; $oct" | bc)")
    done

    echo "${mask[*]}"
}

cdr2mask "$1"