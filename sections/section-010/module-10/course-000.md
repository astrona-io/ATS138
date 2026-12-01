# The Life Of A Container

A container is a process that Docker starts from an image. Like any process, it starts, runs and ends, but Docker keeps a record of it after it ends. This module follows one container through its whole life: from `docker run` to `docker rm`.

## What you will learn

After this module, you can:

- run a container in the foreground and in the background with `docker run -d`;
- give a container a name with `--name` and use the name in later commands;
- list running containers with `docker ps` and all containers with `docker ps -a`;
- name the states of a container: created, running, paused, exited;
- stop, start, restart and remove containers, and remove a container that still runs.

## How the module is laid out

**Run A Container** starts containers in the foreground and in the background, and lists them. **The States Of A Container** explains what `docker ps -a` shows in its `STATUS` column and how a container moves from one state to the next. **Stop, Start, Restart And Remove** moves containers between those states and removes them. A graded lab follows that part.

## Before you start

You need a shell on a Linux machine with Docker Engine installed, and a user who can run `docker` without `sudo`. You should know that an image is a read-only set of file system layers plus settings, and that a container is a process started from an image.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who can run `docker` without `sudo`. The images `nginx:1.30.8-alpine`, `busybox:1.37.0`, `alpine:3.24.4` and `redis:8.8.4-alpine` are already pulled, so every command of this module runs without a download. Nothing in the playground is graded.

<!-- astrona:playground -->
