#!/bin/bash
mask="$(( 0xFFFFFFFF << (32 - $2) >> 24 & 255 )).$(( 0xFFFFFFFF << (32 - $2) >> 16 & 255 )).$(( 0xFFFFFFFF << (32 - $2) >> 8 & 255 )).$(( 0xFFFFFFFF << (32 - $2) & 255 ))"
ip="$1"

IFS=. read -r ip1 ip2 ip3 ip4 <<< "$1"; IFS=. read -r mask1 mask2 mask3 mask4 <<< "$mask"; bt1=$(( ip1 | (255 - mask1) )) bt2=$(( ip2 | (255 - mask2) )) bt3=$(( ip3 | (255 - mask3) )) bt4=$(( ip4 | (255 - mask4) )) fst1=$(( ip1 & mask1 )) fst2=$(( ip2 & mask2 )) fst3=$(( ip3 & mask3 )) fst4=$(( ip4 & (1 + mask4) ))

echo -n "$fst1.$fst2.$fst3.$fst4 - $bt1.$bt2.$bt3.$bt4"
