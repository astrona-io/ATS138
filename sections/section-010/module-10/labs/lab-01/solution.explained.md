---
title: Why Each Step Works
order: 1
summary: Which state each command moves a container to, and why the order of options matters.
---

# Why Each Step Works

**`docker run -d --name`.** `docker run` makes a new container and starts it. `-d` makes the Docker CLI return at once, so nginx keeps running in the background. The options must come before the image name, because every word after the image is the command for the container.

**`docker stop` instead of `docker rm -f`.** `docker stop` sends `SIGTERM`, and Redis saves its data and exits. The container moves to the exited state and keeps its ID, file system and logs. The check compares the ID with the one the lab started, so the container must be the original one.

**`docker rm`.** An exited container can be removed without `-f`. Removing deletes the container and its writable layer; the image `busybox:1.37.0` stays.

**`docker start` instead of `docker run`.** A created container already has its command, `sleep 3600`. `docker start` runs that process in the same container. A `docker run` with the name `job-138-0101` fails because the name is taken, and one with another name makes a different container.
