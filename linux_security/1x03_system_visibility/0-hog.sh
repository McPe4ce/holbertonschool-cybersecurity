#!/bin/bash
ps -eo pid=,comm= --sort=-pcpu | head -n 1 | awk '{$1=$1; print}'
