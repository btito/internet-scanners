#!/bin/bash
mkdir -p cidr
for f in *.nft; do
  b="${f%.nft}"
	ipv4=$(sed 's/#.*//' "$f" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]+)?' | while read -r ip; do
	  [[ "$ip" == */* ]] && echo "$ip" || echo "$ip/32"
	done | awk '!seen[$0]++')

	ipv6=$(sed 's/#.*//' "$f" | grep -oE '([0-9a-fA-F]{0,4}:){2,7}[0-9a-fA-F]{0,4}(/[0-9]+)?' | while read -r ip; do
	  [[ "$ip" == */* ]] && echo "$ip" || echo "$ip/128"
	done | awk '!seen[$0]++')
  [[ -n "$ipv4" ]] && echo "$ipv4" > "cidr/${b}_v4.txt"
  [[ -n "$ipv6" ]] && echo "$ipv6" > "cidr/${b}_v6.txt"
done
