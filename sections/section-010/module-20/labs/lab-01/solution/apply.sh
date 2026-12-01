#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-138-lab-010-02-01" ]] || { echo 'Refusing to run outside the lab VM ats-138-lab-010-02-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student sh -c "docker logs api-138-0201 | sed -n 's/^startup token: //p' > token-138-0201.txt"
as_student docker exec api-138-0201 sh -c 'mkdir -p /data && echo ok > /data/ready'
as_student sh -c "docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' db-138-0201 > db-ip-138-0201.txt"
sleep 3
busy=$(as_student docker stats --no-stream --format '{{.CPUPerc}} {{.Name}}' worker-a-138-0201 worker-b-138-0201 worker-c-138-0201 | sort -rn | head -1 | cut -d' ' -f2)
as_student docker stop "$busy"
