#!/bin/bash
lsof -iTCP:$1 -sTCP:LISTEN -P | awk 'NR==2 {print $1}' | sort -n