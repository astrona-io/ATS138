#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-138-lab-010-03-01" ]] || { echo 'Refusing to run outside the lab VM ats-138-lab-010-03-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student docker run -d --name web-138-0301 -p 8080:80 nginx:1.30.8-alpine
as_student docker run -d --name admin-138-0301 -p 127.0.0.1:9090:80 nginx:1.30.8-alpine
as_student sh -c "docker port app-138-0301 80/tcp | head -1 | sed 's/.*://' > app-port-138-0301.txt"
