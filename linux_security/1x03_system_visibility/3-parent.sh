#!/bin/bash
ps -o ppid= --pid $1 | awk 'NR==2 {print $1}'