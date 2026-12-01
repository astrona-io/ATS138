# Publish Container Ports

A web server in a container listens on a port, but only inside the container's own network. Nobody outside the Docker host can reach it until you publish the port: you tell Docker to forward a port of the host to a port of the container. This module shows how to publish ports, how to limit them to one address, and how to find out which host port a container got.

## What you will learn

After this module, you can:

- explain why a server in a container is not reachable from outside by default;
- publish a container port on a fixed host port with `-p 8080:80`;
- publish a port on `127.0.0.1` only, so only the host itself can reach it;
- let Docker choose a free host port with `-p 80` or `-P`;
- find the published ports of a container with `docker port`, `docker ps` and `docker inspect`;
- recognise the error when a host port is already in use.

## How the module is laid out

**Publish A Port** shows why a container port needs publishing and publishes one. **Host Addresses And Random Ports** chooses the address the host listens on and lets Docker pick the port. **Find Published Ports** reads the published ports back and fixes the most common error. A graded lab follows that part.

## Before you start

You need a shell with Docker Engine and a user in the `docker` group. You should know how to start a named container in the background with `docker run -d --name`, list containers with `docker ps`, and remove them with `docker rm -f`. You should also know what a TCP port is: a number from 1 to 65535 that, together with an IP address, names one listening program on a machine.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine and `curl`. You are logged in as `student`, who can run `docker` without `sudo`. The images `nginx:1.30.8-alpine` and `python:3.14.10-slim` are already pulled. Nothing in the playground is graded.

<!-- astrona:playground -->
