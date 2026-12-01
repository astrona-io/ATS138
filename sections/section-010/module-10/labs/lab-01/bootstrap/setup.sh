#!/usr/bin/env bash
# Starting state of ats-138-lab-010-01-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine busybox:1.37.0 redis:8.8.4-alpine
# Three containers in three states: running, exited, created.
sudo docker run -d --name cache-138-0101 redis:8.8.4-alpine >/dev/null
sudo docker run --name old-138-0101 busybox:1.37.0 echo done >/dev/null
sudo docker create --name job-138-0101 busybox:1.37.0 sleep 3600 >/dev/null
# The graders check that the learner kept these containers.
sudo install -d -m 0700 /var/lib/astrona-lab
sudo docker inspect -f '{{.Id}}' cache-138-0101 | sudo tee /var/lib/astrona-lab/cache.id >/dev/null
sudo docker inspect -f '{{.Id}}' job-138-0101 | sudo tee /var/lib/astrona-lab/job.id >/dev/null
