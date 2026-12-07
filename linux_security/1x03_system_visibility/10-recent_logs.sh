#!/bin/bash
cutoff=$(date -d '30 minutes ago' '+%Y-%m-%dT%H:%M:%S')
awk -v c="$cutoff" '$1 >= c && /sshd/' "$1"