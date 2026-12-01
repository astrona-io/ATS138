#!/usr/bin/env bash
# Starting state of ats-138-lab-010-04-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload alpine:3.24.4 busybox:1.37.0 redis:8.8.4-alpine nginx:1.30.8-alpine
student_file app-138-0401.env <<'EOF'
# Settings of the app
APP_MODE=production
APP_COLOR=blue
EOF
