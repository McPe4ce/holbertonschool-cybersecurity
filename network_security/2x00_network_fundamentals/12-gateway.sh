#!/bin/bash
ip route show default | grep -qo 'via [0-9.]*' | grep -qo '[0-9.]*'