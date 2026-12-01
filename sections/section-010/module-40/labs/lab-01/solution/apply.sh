#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-138-lab-010-04-01" ]] || { echo 'Refusing to run outside the lab VM ats-138-lab-010-04-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student docker run -d --name envcheck-138-0401 --env-file app-138-0401.env -e APP_REGION=eu-north alpine:3.24.4 sleep infinity
as_student docker run --name greeter-138-0401 busybox:1.37.0 echo hello-138-0401
as_student docker run --name redis-version-138-0401 --entrypoint redis-server redis:8.8.4-alpine --version
as_student docker run -d --name limited-138-0401 --memory 128m --cpus 0.5 nginx:1.30.8-alpine
