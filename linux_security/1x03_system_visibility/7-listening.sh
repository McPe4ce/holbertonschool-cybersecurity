#!/bin/bash
ss -lnt4 | awk '{print $4}' | awk -F: 'NR>1 {print $NF}' | sort -n
