#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

vagrant up --no-parallel

# Also support VMs that were created before the key provisioner was added.
vagrant provision control --provision-with controller-ssh-key
lab_pubkey=$(mktemp)
trap 'rm -f -- "$lab_pubkey"' EXIT
vagrant ssh control -c 'cat "$HOME/.ssh/id_ed25519.pub"' > "$lab_pubkey"
ssh-keygen -lf "$lab_pubkey" >/dev/null

for node in node{1..5}; do
    RHCE_AUTOMATOR_PUBLIC_KEY="$lab_pubkey" vagrant provision "$node" \
        --provision-with automator-public-key,automator-access
done

RHCE_AUTOMATOR_PUBLIC_KEY="$lab_pubkey" vagrant provision repo \
    --provision-with automator-public-key,repo-git-access,git-repository
