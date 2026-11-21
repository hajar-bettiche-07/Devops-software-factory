#!/usr/bin/env bash
# Genere le seed cloud-init (ISO) d'une VM du site A
# Usage : ./make-seed.sh <nom> <ip>     ex : ./make-seed.sh gitea-01 192.168.60.11
set -euo pipefail

NAME="${1:?nom de la VM manquant}"
IP="${2:?adresse IP manquante}"
PUBKEY="$(cat "${HOME}/.ssh/ansible_site_a.pub")"
OUT_DIR="${HOME}/seeds"
WORK="$(mktemp -d)"
mkdir -p "${OUT_DIR}"

# meta-data : identite de l'instance
cat > "${WORK}/meta-data" <<EOF
instance-id: ${NAME}
local-hostname: ${NAME}
EOF

# user-data : utilisateur, cle SSH d'Ansible, securite SSH
cat > "${WORK}/user-data" <<EOF
#cloud-config
hostname: ${NAME}
manage_etc_hosts: true
users:
  - name: amina
    groups: [sudo]
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    lock_passwd: true
    ssh_authorized_keys:
      - ${PUBKEY}
ssh_pwauth: false
EOF

# network-config : NAT en DHCP + IP fixe sur le reseau du site A
cat > "${WORK}/network-config" <<EOF
version: 2
ethernets:
  enp0s3:
    dhcp4: true
  enp0s8:
    addresses:
      - ${IP}/24
EOF

cloud-localds -N "${WORK}/network-config" \
  "${OUT_DIR}/seed-${NAME}.iso" "${WORK}/user-data" "${WORK}/meta-data"
rm -rf "${WORK}"
echo "Seed cree : ${OUT_DIR}/seed-${NAME}.iso"
