#!/bin/bash
ip addr show tun0 | grep -o 'inet [0-9.]*' | grep -o '[0-9.]*'
