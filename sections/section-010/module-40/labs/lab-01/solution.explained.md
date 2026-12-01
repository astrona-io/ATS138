---
title: Why Each Step Works
order: 1
summary: How each option changes the stored configuration that the checks read.
---

# Why Each Step Works

**`--env-file` plus `-e`.** The Docker CLI reads the env file on the VM, skips the comment line, and sends the two variables to `dockerd` together with `APP_REGION`. They are stored in `Config.Env`, which the check reads. `sleep infinity` keeps the container running, which the check also wants.

**The command after the image.** busybox has no entrypoint and the command `sh`. `echo hello-138-0401` replaces that command, so the main process is `echo`. The check reads `Config.Cmd`, the exit code and the logs.

**`--entrypoint redis-server` with `--version`.** The Redis image starts `docker-entrypoint.sh`. `--entrypoint` replaces it with `redis-server` and clears the image's command, and `--version` after the image becomes the new command. The check wants `Entrypoint` to be `["redis-server"]` and `Cmd` to be `["--version"]`.

**`--memory 128m --cpus 0.5`.** `dockerd` stores the limits as 134217728 bytes and 500000000 nano CPUs in `HostConfig` and writes them into the cgroup. The check compares the stored values.
