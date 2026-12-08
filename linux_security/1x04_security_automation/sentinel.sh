#!/bin/bash

if [[ ! -f "sentinel.conf" ]]; then
echo "config file not found" >&2
exit 1
fi

source sentinel.conf
if (( ${#SERVICES[@]} == 0 )); then
echo "SERVICES is not defined in sentinel.conf" >&2
exit 1
fi

if (( ${#FILES_TO_WATCH[@]} == 0 )); then
echo "FILES_TO_WATCH is not defined in sentinel.conf" >&2
exit 1
fi
