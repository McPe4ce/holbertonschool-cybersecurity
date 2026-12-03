#!/bin/bash
awk -F: '$3 >= 1000 {print $1}' "$1" | while read -r user; do
    for group in $(id -nG "$user" 2>/dev/null) | tr ' ' '\n' | grep -xE ('disk|docker|shadow'); do echo "$user:$group"
     
    done
done