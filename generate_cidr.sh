#!/bin/bash
mkdir -p cidr unifi
printf '' > cidr/scanners_v4.tmp
printf '' > cidr/scanners_v6.tmp
printf '' > unifi/scanners_v4.tmp
printf '' > unifi/scanners_v6.tmp
for f in *.nft; do
  b="${f%.nft}"
	ipv4=$(sed 's/#.*//' "$f" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]+)?' | while read -r ip; do
	  [[ "$ip" == */* ]] && echo "$ip" || echo "$ip/32"
	done | awk '!seen[$0]++')

	ipv6=$(sed 's/#.*//' "$f" | grep -oE '([0-9a-fA-F]{0,4}:){2,7}[0-9a-fA-F]{0,4}(/[0-9]+)?' | while read -r ip; do
	  [[ "$ip" == */* ]] && echo "$ip" || echo "$ip/128"
	done | awk '!seen[$0]++')
  unifi_ipv4=$(echo "$ipv4" | sed 's#/32$##' | awk '!seen[$0]++')
  unifi_ipv6=$(echo "$ipv6" | sed 's#/128$##' | awk '!seen[$0]++')
  [[ -n "$ipv4" ]] && echo "$ipv4" > "cidr/${b}_v4.txt"
  [[ -n "$ipv6" ]] && echo "$ipv6" > "cidr/${b}_v6.txt"
  [[ -n "$unifi_ipv4" ]] && echo "$unifi_ipv4" > "unifi/${b}_v4.txt"
  [[ -n "$unifi_ipv6" ]] && echo "$unifi_ipv6" > "unifi/${b}_v6.txt"
  [[ -n "$ipv4" ]] && echo "$ipv4" >> cidr/scanners_v4.tmp
  [[ -n "$ipv6" ]] && echo "$ipv6" >> cidr/scanners_v6.tmp
  [[ -n "$unifi_ipv4" ]] && echo "$unifi_ipv4" >> unifi/scanners_v4.tmp
  [[ -n "$unifi_ipv6" ]] && echo "$unifi_ipv6" >> unifi/scanners_v6.tmp
done
awk '!seen[$0]++' cidr/scanners_v4.tmp > cidr/scanners_v4.txt
awk '!seen[$0]++' cidr/scanners_v6.tmp > cidr/scanners_v6.txt
awk '!seen[$0]++' unifi/scanners_v4.tmp > unifi/scanners_v4.txt
awk '!seen[$0]++' unifi/scanners_v6.tmp > unifi/scanners_v6.txt
{
  echo "define scanners_v4 = {"
  sed 's/^/\t/; s/$/,/' unifi/scanners_v4.txt
  echo "}"
  echo
  echo "define scanners_v6 = {"
  sed 's/^/\t/; s/$/,/' unifi/scanners_v6.txt
  echo "}"
} > scanners.nft
rm cidr/scanners_v4.tmp cidr/scanners_v6.tmp
rm unifi/scanners_v4.tmp unifi/scanners_v6.tmp
