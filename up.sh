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

# Prepare the practice checkout on control once repo and SSH access are ready.
vagrant ssh control -c 'bash -se' <<'CONTROLLER'
if ! command -v git >/dev/null; then
  sudo -n dnf -y install git
fi
project="$HOME/ansible"
remote="vagrant@repo:/home/vagrant/git/rhce-labs.git"

if [[ -e "$project/.git" || -L "$project/.git" ]]; then
  echo "Keeping existing checkout at $project"
else
  mkdir -p "$project"
  GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new" \
    git -c init.defaultBranch=main clone "$remote" "$project"
fi
CONTROLLER
