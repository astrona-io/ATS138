# Stop, Start, Restart And Remove

A server in a container runs until something ends it. You stop it to free resources, start it again after a change on the host, restart it when it hangs, and remove it when you no longer need it. Each of these is one command, and each acts on a container you name. This part runs them on the containers `web-138-0101`, `cache-138-0101`, `job-138-0101` and `old-138-0101` that the state examples created.

## Stop a container

`docker stop` ends the main process of a running container. Stop the Redis container and time the command with the shell keyword `time`:

```sh
time docker stop cache-138-0101
```

```text
cache-138-0101

real	0m0.51s
```

The output is shortened to the `real` line of `time`, the time that passed. The Docker CLI prints the name when the container has stopped. Under the hood, `dockerd` sends the signal `SIGTERM` to the main process. A signal is a short message from the kernel to a process, and `SIGTERM` asks it to end. Redis catches the signal, saves its state and exits, so the stop took half a second.

Not every program listens. Start the created busybox container, whose main process is `sleep 3600`, and stop it:

```sh
docker start job-138-0101
time docker stop job-138-0101
```

```text
job-138-0101
job-138-0101

real	0m10.16s
```

This time the stop took ten seconds. Inside a container, `sleep` runs as process ID 1, and the kernel does not apply the default action of `SIGTERM` to process ID 1. A program that runs as process ID 1 must handle the signal itself, and `sleep` does not. So `dockerd` waits for the grace period, 10 seconds by default, and then sends `SIGKILL`, a signal that no process can catch. The kernel ends the process at once.

![Diagram: docker stop sends SIGTERM, waits up to ten seconds, then sends SIGKILL](images/docker-stop.svg)

You can change the grace period with `-t` (`docker stop -t 2 cache-138-0101`). `docker kill` skips the grace period and sends `SIGKILL` at once. A container ended that way shows exit code 137, which is 128 plus 9, the number of `SIGKILL`:

```sh
docker run -d --name k-138-0199 nginx:1.30.8-alpine
docker kill k-138-0199
docker ps -a --filter name=k-138-0199 --format '{{.Names}} {{.Status}}'
```

```text
k-138-0199
k-138-0199 Exited (137) Less than a second ago
```

Use `docker kill` only when a container does not stop. A program that gets no chance to clean up may leave half-written files.

## Start and restart

A stopped container keeps its file system, its settings and its name, so you can start it again. `docker start` starts the same container, with the same ID; it does not make a new one:

```sh
docker start cache-138-0101
docker ps --filter name=cache-138-0101 --format '{{.Names}} {{.Status}}'
```

```text
cache-138-0101
cache-138-0101 Up Less than a second
```

`docker restart` is a stop followed by a start, with the same grace period. Use it on a running container when you want the program to start fresh. Docker records the new start time:

```sh
docker inspect -f '{{.State.StartedAt}}' cache-138-0101
docker restart cache-138-0101
docker inspect -f '{{.State.StartedAt}}' cache-138-0101
```

```text
2026-12-01T11:48:56.380856415Z
cache-138-0101
2026-12-01T11:48:57.616510063Z
```

The start time changed, but the container ID and the name stayed the same. Anything the program wrote into the container's file system is still there.

## Remove a container

`docker rm` deletes a container that does not run, together with its writable layer, the thin layer on top of the image where the container wrote its changes. Remove the busybox container that ran `echo done`:

```sh
docker rm old-138-0101
```

```text
old-138-0101
```

`dockerd` refuses to remove a running container, so you do not delete a working server by mistake:

```sh
docker rm web-138-0101
```

```text
Error response from daemon: cannot remove container "web-138-0101": container is running: stop the container before removing or force remove
```

Stop it first, or use `docker rm -f`, which kills the container with `SIGKILL` and removes it in one step. The image stays on disk in every case; `docker rm` deletes containers, never images.

For a one-off command, you can let Docker remove the container for you. With `--rm`, `dockerd` removes the container as soon as its main process ends:

```sh
docker run --rm --name r-138-0199 alpine:3.24.4 echo gone
docker ps -a --filter name=r-138-0199 --format '{{.Names}}'
```

```text
gone
```

The second command prints nothing: the container no longer exists.

## Clean up

Remove every container of this module in one command:

```sh
docker rm -f web-138-0101 cache-138-0101 job-138-0101 k-138-0199
```

You now know the whole life of a container: run or create, stop, start, restart and remove, and how `dockerd` ends a process. What a running container does inside, and how you look at it, is still open.

## Common pitfalls

> [!WARNING]
> - A ten-second `docker stop` is not a hang. The main process ignored `SIGTERM`, and Docker waited for the grace period before `SIGKILL`.
> - `docker run` on a stopped container's image makes a new container; it does not start the old one. Use `docker start <name>` for that.
> - `docker rm -f` gives the program no time to clean up. Stop the container first when its data matters.
> - `docker rm` removes the container, not the image. `docker image rm` is a different command.
