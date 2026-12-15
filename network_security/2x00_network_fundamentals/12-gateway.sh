#!/bin/bash
ip route show default | grep -o 'via [0-9.]*' | grep -o '[0-9.]*'