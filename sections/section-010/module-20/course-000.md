# Look Inside A Running Container

A container in the background shows you nothing. Its output does not reach your terminal, and its files live in its own file system. When a container misbehaves, you need ways to look inside it without stopping it. This module teaches the four Docker commands for that: `docker logs`, `docker exec`, `docker inspect` and `docker stats`.

## What you will learn

After this module, you can:

- read the output of a container with `docker logs`, and limit it with `--tail`, `--since` and `-t`;
- follow new log lines as they appear with `docker logs -f`;
- run a command inside a running container with `docker exec`, also an interactive shell;
- read the full record of a container with `docker inspect`, and one field with `-f`;
- measure the CPU and memory use of containers with `docker stats`.

## How the module is laid out

**Read Container Logs** shows where the output of a container goes and how to read it. **Run Commands With docker exec** runs extra processes inside a running container. **Inspect And Measure Containers** reads the configuration and state of a container with `docker inspect`, and its resource use with `docker stats`. A graded lab follows that part.

## Before you start

You need a shell with Docker Engine and a user in the `docker` group. You should know how to start a named container in the background with `docker run -d --name`, list containers with `docker ps -a`, and remove them with `docker rm -f`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who can run `docker` without `sudo`. The images `nginx:1.30.8-alpine`, `busybox:1.37.0`, `alpine:3.24.4`, `python:3.14.10-slim` and `redis:8.8.4-alpine` are already pulled. Nothing in the playground is graded.

<!-- astrona:playground -->
