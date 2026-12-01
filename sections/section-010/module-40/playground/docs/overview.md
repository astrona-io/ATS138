---
title: "Guided Practice: Configure A Container At Start"
---
# Guided Practice: Configure A Container At Start

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who can run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Docker Engine runs, no container exists, and five images are pulled. Check it:

```sh
docker ps -a
docker image ls
```

## Suggested exercises

1. Run `alpine:3.24.4 env` with one `-e`, with `-e NAME` taken from your shell, and with an env file of your own. Add a comment line and a value in quotes to the file and compare the output.
2. Set the same variable in the file and with `-e`, and find out which value wins.
3. Print the entrypoint and the command of every pulled image with `docker image inspect -f`.
4. Run `redis:8.8.4-alpine --version`, `redis:8.8.4-alpine redis-server --version` and `--entrypoint redis-server redis:8.8.4-alpine --version`, and compare the output and the stored `Entrypoint` and `Cmd`.
5. Open a shell in the Redis image with `--entrypoint sh` and `-it`, and look at `/usr/local/bin/docker-entrypoint.sh`.
6. Start nginx with `--memory 64m --cpus 0.25` and read the limits with `docker inspect` and `docker stats --no-stream`. Raise them with `docker update`.
7. Run a Python program that allocates more memory than its `--memory` limit, and read `{{.State.OOMKilled}}`.
