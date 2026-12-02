#!/bin/bash
if ! [ -d "$1" ]; then
exit 1; fi
mkdir -p "$1"/backups
find "$1" -maxdepth 1 -type f -name "*.log" -size +1k | xargs -r gzip;
mv "$1/"*.log.gz "$1/backups" 2>/dev/null
find "$1" -maxdepth 1 -type f -name "*.log" ! -size +1k | sort | sed 's|.*/|Skipping small file: |'