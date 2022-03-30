#!/bin/bash

set -e

usage="$0 name email vpn_name ssh ssh_port(optional)"

if [ $# -lt 3 ]; then
  >&2 echo "$usage"
  exit 1
fi

cn=$1
email=$2
vpn=$3
if [ $# -eq 5 ]; then
    ssh_port=$5
else
    ssh_port=22
fi

ovpn_path=/etc/openvpn
password=`< /dev/urandom tr -dc _A-Z-a-z-0-9$+=[] | head -c16`

if [ ! -f ${ovpn_path}/ca/${vpn}/pki/private/${cn}.key ]; then
  echo "+ Generate certificate"
  cd ${ovpn_path}/ca/${vpn}
  export EASYRSA_REQ_CN=${cn}
  export EASYRSA_REQ_EMAIL=${email}
  ./easyrsa --batch gen-req ${cn} nopass
  ./easyrsa --batch sign-req client ${cn} nopass
  touch ${ovpn_path}/users-enabled/${vpn}/${cn}
fi

echo "+ Create configuration"

file=$cn${vpn}.conf

key=`cat ${ovpn_path}/ca/${vpn}/pki/private/${cn}.key`
cert=`cat ${ovpn_path}/ca/${vpn}/pki/issued/${cn}.crt`

template="$(cat ${ovpn_path}/templates/client-${vpn}.template)"

eval "echo \"${template}\"" > /tmp/$file

if [ $email != "X" ]; then

    echo "+ Send an email"
    cd /tmp

    # link it for avoiding to have full path name in mail (ie /etc/openvpn/templates/vpn_installation_guide.pdf)
    # and we need to remove it to avoid error when rexecute this script
    cat ${ovpn_path}/templates/email | sed -s "s/\${cn}/$cn/" | mail -s "VPN access" -aFrom:${from_email} ${email}  -A $file

elif [ $4 != "X" ]; then
   scp -P $ssh_port -o StrictHostKeyChecking=no /tmp/$file root@$4:/${ovpn_path}/client/
fi


