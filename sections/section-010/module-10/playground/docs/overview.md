---
title: "Guided Practice: The Life Of A Container"
---
# Guided Practice: The Life Of A Container

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who can run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Docker Engine runs, no container exists, and four images are pulled. Check it:

```sh
docker ps -a
docker image ls
```

## Suggested exercises

1. Run `docker run --name hi-138-0199 alpine:3.24.4 echo hello`, then run it again with the same name and read the error. Remove the container and run it once more.
2. Start `nginx:1.30.8-alpine` in the background with and without `--name`, and compare the names in `docker ps`.
3. Make one container in each state: run one in the background, `docker create` one, run one that ends at once, and pause one. Read the `STATUS` column of `docker ps -a` and the output of `docker inspect -f '{{.State.Status}}'` for each.
4. Time `docker stop` on a Redis container and on a busybox container that runs `sleep 3600`. Try `docker stop -t 2` and `docker kill`, and compare the exit codes in `docker ps -a`.
5. Run `docker restart` on a running container and compare `{{.State.StartedAt}}` before and after.
6. Try `docker rm` on a running container and read the error. Then remove every container with `docker rm -f $(docker ps -aq)`.
