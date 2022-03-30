#!/bin/bash


usage="$0 name vpn_name"

if [ $# -lt 2 ]; then
  >&2 echo "$usage"
  exit 1
fi

cn=$1
vpn=$2
ovpn_path=/etc/openvpn

rm ${ovpn_path}/users-enabled/${vpn}/${cn}

cd ${ovpn_path}/ca/${vpn}
./easyrsa revoke ${cn}
./easyrsa gen-crl

