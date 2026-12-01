#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-138-lab-010-01-01" ]] || { echo 'Refusing to run outside the lab VM ats-138-lab-010-01-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student docker run -d --name web-138-0101 nginx:1.30.8-alpine
as_student docker stop cache-138-0101
as_student docker rm old-138-0101
as_student docker start job-138-0101
