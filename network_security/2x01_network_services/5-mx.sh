#!/bin/bash
# prints the mail servers of a domain and their priority number
dig "$1" MX +short