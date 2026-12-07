#!/bin/bash
ps -eo pid,pcpu,comm --sort=-pcpu | head -n 1 | awk '{$1=$1; print}'
