---
title: "Guided Practice: Look Inside A Running Container"
---
# Guided Practice: Look Inside A Running Container

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who can run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Docker Engine runs, no container exists, and five images are pulled. Check it:

```sh
docker ps -a
docker image ls
```

## Suggested exercises

1. Start `nginx:1.30.8-alpine` in the background as `beacon` and read its logs. Compare `docker logs beacon` with `docker logs beacon 2>/dev/null` to see which lines nginx writes to standard error.
2. Start a Python container that prints a line every two seconds, as on the logs page, and try `--tail`, `--since 10s`, `-t` and `-f`. Then run it once without `-u` and compare.
3. Open a shell in `beacon` with `docker exec -it beacon sh`, look at `/etc/nginx/conf.d/default.conf`, and leave with `exit`. Check that the container still runs.
4. Run `docker exec beacon bash` and `docker exec beacon ps`, and read the errors.
5. Start a Redis container and use `redis-cli` through `docker exec` to `set` and `get` a key.
6. Print the state, the image, the IP address and the environment variables of each container with `docker inspect -f`.
7. Start one busy and one idle busybox container with `--cpus 0.5` and find the busy one with `docker stats --no-stream`, then look inside it with `docker top`.
