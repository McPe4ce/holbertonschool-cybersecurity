#!/bin/bash
ps -eo pid,pcpu,comm --sort=-pcpu | awk 'NR==2 {$1=$1; print}'
