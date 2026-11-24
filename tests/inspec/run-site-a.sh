#!/usr/bin/env bash
# Lance les tests de conformite InSpec (Cinc Auditor) sur les serveurs du site A
# Usage : ./run-site-a.sh                     -> les 3 profils
#         ./run-site-a.sh nexus elasticsearch -> seulement certains profils
set -uo pipefail

cd "$(dirname "$0")"
KEY="${HOME}/.ssh/ansible_site_a"

declare -A CIBLES=(
  [gitea]=192.168.60.11
  [nexus]=192.168.60.12
  [elasticsearch]=192.168.60.13
)

if [ $# -eq 0 ]; then
  set -- gitea nexus elasticsearch
fi

ECHECS=0
for profil in "$@"; do
  ip="${CIBLES[$profil]:-}"
  if [ -z "$ip" ]; then
    echo "Profil inconnu : $profil"
    ECHECS=$((ECHECS + 1))
    continue
  fi
  echo "===== ${profil} (${ip}) ====="
  cinc-auditor exec "$profil" -t "ssh://amina@${ip}" -i "$KEY" --sudo || ECHECS=$((ECHECS + 1))
done

echo
if [ "$ECHECS" -eq 0 ]; then
  echo "OK : tous les profils sont conformes"
else
  echo "ECHEC : ${ECHECS} profil(s) non conforme(s)"
  exit 1
fi
