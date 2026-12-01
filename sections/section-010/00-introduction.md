# Running Containers

An image on its own does nothing. It is a read-only set of file system layers plus settings, stored on disk. The work starts when Docker runs the image as a container: a normal Linux process that the kernel isolates from the rest of the machine. Most of your daily time with Docker goes into this step.

Running a container is more than one `docker run`. You start containers in the background and give them names. You stop them, start them again and remove them when they are done. When something goes wrong, you read their logs and run commands inside them. You reach the program inside through a port on the host, and you give it settings and limits when it starts.

This section teaches all of these tasks with the Docker CLI on an Ubuntu machine. Every command on the pages was run on Docker Engine 29.10.1, and the output you see is the real output.

## What you will learn

The section follows a container from its first start to its configuration:

- **The Life Of A Container.** Start containers in the foreground and in the background, read their states with `docker ps -a`, and stop, start, restart and remove them.
- **Look Inside A Running Container.** Read logs with `docker logs`, run commands in a container with `docker exec`, read single fields with `docker inspect`, and measure CPU and memory with `docker stats`.
- **Publish Container Ports.** Make a program inside a container reachable from the host with `-p`, on all addresses or on `127.0.0.1` only, and find the host port with `docker port`.
- **Configure A Container At Start.** Pass environment variables and env files, replace the command and the entrypoint of an image, and limit the memory and CPU of a container.

## How this section works

Every module has a private playground: an Ubuntu 24.04 virtual machine with Docker Engine installed and the images of the module already pulled. Use it to run each command while you read. Nothing in the playground is graded.

Each module also has a graded lab right after the part it practises. The lab gives you a short task on a fresh machine, and the platform checks the containers you leave behind. A short quiz closes each module, and a final quiz closes the section.

## By the end of this section

You will be able to:

- start a named container in the background and tell running, created, paused and exited containers apart;
- stop, start, restart and remove containers, and explain why some containers take ten seconds to stop;
- read the logs of a container, run a command inside it, and read one field of its configuration;
- find the container that uses the most CPU with `docker stats`;
- publish a container port on a fixed or a random host port, and on `127.0.0.1` only;
- set environment variables, override the command and the entrypoint, and set memory and CPU limits.
