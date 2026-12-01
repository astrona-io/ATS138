# Configure A Container At Start

An image comes with defaults: which program to run, with which arguments, and with which environment. The same image often has to run with different settings: a test database and a production database, a short check instead of the server, a small memory budget on a busy host. This module shows the `docker run` options that change those defaults without building a new image.

## What you will learn

After this module, you can:

- set environment variables with `-e` and load many of them from a file with `--env-file`;
- read the environment of a container with `docker inspect` and `docker exec`;
- explain how the entrypoint and the command of an image combine into the main process;
- replace the command, and replace the entrypoint with `--entrypoint`;
- limit the memory of a container with `--memory` and its CPU with `--cpus`;
- recognise a container that the kernel ended because it ran out of memory.

## How the module is laid out

**Environment Variables** passes settings into a container. **Command And Entrypoint** changes the program that the container runs. **Memory And CPU Limits** caps the resources a container may use. A graded lab follows that part.

## Before you start

You need a shell with Docker Engine and a user in the `docker` group. You should know how to run a named container in the foreground and in the background, read its logs, read one field with `docker inspect -f`, and measure it with `docker stats --no-stream`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who can run `docker` without `sudo`. The images `nginx:1.30.8-alpine`, `busybox:1.37.0`, `alpine:3.24.4`, `python:3.14.10-slim` and `redis:8.8.4-alpine` are already pulled. Nothing in the playground is graded.

<!-- astrona:playground -->
