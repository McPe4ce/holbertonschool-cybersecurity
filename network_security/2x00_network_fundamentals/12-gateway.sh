#!/bin/bash
ip route show default "$1" | grep -qo 'src [0-9.]*' | grep -qo '[0-9.]*'