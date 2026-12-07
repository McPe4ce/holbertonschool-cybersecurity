#!/bin/bash
lsof -i :"$1" -sTCP:LISTEN | awk 'NR>1 {print $1}' | sort -u