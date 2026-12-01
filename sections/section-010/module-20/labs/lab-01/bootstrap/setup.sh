#!/usr/bin/env bash
# Starting state of ats-138-lab-010-02-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload python:3.14.10-slim redis:8.8.4-alpine busybox:1.37.0
sudo install -d -m 0700 /var/lib/astrona-lab
token=$(head -c 4 /dev/urandom | od -An -tx1 | tr -d ' \n')
echo "$token" | sudo tee /var/lib/astrona-lab/token >/dev/null
sudo docker run -d --name api-138-0201 python:3.14.10-slim python -u -c "
import time
print('startup token: $token', flush=True)
n = 0
while True:
    n += 1
    print(f'request {n} served', flush=True)
    time.sleep(5)
" >/dev/null
sudo docker inspect -f '{{.Id}}' api-138-0201 | sudo tee /var/lib/astrona-lab/api.id >/dev/null
sudo docker run -d --name db-138-0201 redis:8.8.4-alpine >/dev/null
# One of three workers burns CPU; the learner finds it with docker stats.
busy=$(echo a b c | tr ' ' '\n' | shuf -n 1)
echo "$busy" | sudo tee /var/lib/astrona-lab/busy >/dev/null
for worker in a b c; do
  if [[ "$worker" == "$busy" ]]; then
    sudo docker run -d --name "worker-$worker-138-0201" --cpus 0.5 busybox:1.37.0 sh -c 'while :; do :; done' >/dev/null
  else
    sudo docker run -d --name "worker-$worker-138-0201" --cpus 0.5 busybox:1.37.0 sleep infinity >/dev/null
  fi
done
