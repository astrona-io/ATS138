# Run Commands With docker exec

The logs show what a program says. Sometimes you need to check what is really there: a configuration file, a folder the program should have made, the version of a tool, or whether a database answers. `docker exec` runs an extra command inside a container that is already running, without stopping or changing its main process. This part uses the `api-138-0201` container that runs a Python program.

## Run one command

`docker exec` takes the container and then the command with its arguments. List the root folder of the container:

```sh
docker exec api-138-0201 ls /
```

```text
bin
boot
dev
etc
home
lib
media
mnt
opt
proc
root
run
sbin
srv
sys
tmp
usr
var
```

This is the file system of the container, made from the image `python:3.14.10-slim`, not the file system of your host. Under the hood, `dockerd` asks the container runtime to start a new process in the same isolated environment as the main process: the same file system, the same network and the same process list. When `ls` ends, `docker exec` returns. The main process never noticed.

The command must exist inside the container. The image decides which tools are there:

```sh
docker exec api-138-0201 python --version
docker exec api-138-0201 ps
```

```text
Python 3.14.10
OCI runtime exec failed: exec failed: unable to start container process: exec: "ps": executable file not found in $PATH
```

Python is in the image, but `ps` is not: slim images leave out many tools to stay small. The error comes from the container runtime, which could not find the program in the container's `PATH`. Small images such as Alpine have `sh` but no `bash`, for the same reason.

## Commands with pipes and redirection

A shell feature such as `>`, `|` or `&&` is read by the shell that runs the command. In `docker exec api-138-0201 echo ok > /data/ready`, your host shell reads the `>` and writes a file on the host. To run the whole line inside the container, hand it to the container's own shell with `sh -c`:

```sh
docker exec api-138-0201 sh -c 'mkdir -p /data && echo ok > /data/ready'
docker exec api-138-0201 cat /data/ready
```

```text
ok
```

The file `/data/ready` now exists in the writable layer of this container. It stays there while the container exists, also through a stop and a start, and goes away with `docker rm`.

Two options change where and how the command runs. `-w` sets the working folder, and `-e` sets an environment variable for this command only:

```sh
docker exec -w /tmp api-138-0201 pwd
docker exec -e GREETING=hi api-138-0201 sh -c 'echo $GREETING'
```

```text
/tmp
hi
```

## An interactive shell

To look around for a while, open a shell inside the container. `-i` keeps standard input open, so the shell reads what you type. `-t` gives it a terminal, so you see a prompt and can use the arrow keys:

```sh
docker exec -it api-138-0201 sh
```

You now type commands inside the container. `hostname` prints the short container ID, `cefc0266f0ae` here, because Docker sets it as the host name. `whoami` prints `root`, the default user of this image. Type `exit` to leave. Only the shell ends; the container keeps running.

## Services that have their own client

Many images ship a client for the service they run, and `docker exec` is the easy way to use it. The Redis image has `redis-cli`:

```sh
docker run -d --name db-138-0201 redis:8.8.4-alpine
docker exec db-138-0201 redis-cli ping
docker exec db-138-0201 redis-cli set probe 42
docker exec db-138-0201 redis-cli get probe
```

```text
PONG
OK
42
```

`PONG` proves that the server inside the container answers. The client talked to the server over the container's own network, so you did not need to publish a port.

`docker exec` works only on a running container. On a stopped one, `dockerd` answers `Error response from daemon: container <ID> is not running`. Start the container first, or read its logs to find out why it stopped.

You can now run any command the image has inside a running container. Keep both containers; the next part reads their configuration and their resource use from the outside.

## Common pitfalls

> [!WARNING]
> - `>` and `|` outside `sh -c '...'` run on the host, not in the container.
> - `bash` and `ps` are missing from many small images. Use `sh` instead of `bash`, and `docker top` on the host instead of `ps`.
> - A change made with `docker exec` lives only in that container. A new container from the same image does not have it.
> - `docker exec` needs a running container. A container that keeps exiting needs `docker logs`, not `docker exec`.
