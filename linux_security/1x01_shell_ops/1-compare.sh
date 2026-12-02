#!/bin/bash
diff <(awk -F':' '{print $1}' "$1") <(awk -F ':' '{print $1}' "$1"| sort)
