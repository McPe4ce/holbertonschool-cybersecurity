#!/bin/bash
ip route show default "$1" | grep -o 'src [0-9.]*' | grep -o '[0-9.]*'