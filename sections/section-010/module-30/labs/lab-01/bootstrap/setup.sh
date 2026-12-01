#!/usr/bin/env bash
# Starting state of ats-138-lab-010-03-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine
sudo install -d -m 0700 /var/lib/astrona-lab
# Docker picks a free host port for container port 80.
sudo docker run -d --name app-138-0301 -p 80 nginx:1.30.8-alpine >/dev/null
sudo docker inspect -f '{{.Id}}' app-138-0301 | sudo tee /var/lib/astrona-lab/app.id >/dev/null
