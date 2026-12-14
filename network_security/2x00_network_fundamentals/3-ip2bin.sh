#!/bin/bash
ip2bin() {
    local IFS=.
    local ipbin=()
    for oct in $1; do ipbin+=("$(printf "%08d" "$(echo "obase=2; $oct" | bc)")"); done
    echo "${ipbin[*]}"
}
