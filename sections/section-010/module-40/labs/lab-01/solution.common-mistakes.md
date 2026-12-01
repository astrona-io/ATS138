---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`--env-file` from another folder.** The path is read on the VM, relative to your current folder. Run the command in `/home/student` or give the full path `/home/student/app-138-0401.env`.

**Options after the image name.** `docker run -d --name envcheck-138-0401 alpine:3.24.4 sleep infinity -e APP_REGION=eu-north` passes `-e APP_REGION=eu-north` to `sleep`, which fails, and the container has no `APP_REGION`. Put every option before the image.

**`--entrypoint "redis-server --version"`.** Docker looks for a program named `redis-server --version` and fails. Give only `redis-server` to `--entrypoint` and put `--version` after the image.

**`docker run redis:8.8.4-alpine redis-server --version`.** This prints the version too, but through `docker-entrypoint.sh`, so the entrypoint is not replaced and the check `entrypoint-override` fails.

**`--memory 128`.** Without a unit, this means 128 bytes, and Docker refuses it. Write `128m`.

**A container with the right name but the wrong settings.** Options are fixed when a container is made. Remove the container with `docker rm -f` and run it again.
