# The States Of A Container

A container is not just "on" or "off". Docker tracks each container in one of a few states, and every lifecycle command moves a container from one state to another. When a command fails with "container is not running" or "container is running", the state is the reason. This part names the states and shows where you read them.

## Four containers in four states

The quickest way to meet the states is to make one container in each. `docker create` makes a container from an image but does not start it. The other commands you know already:

```sh
docker run -d --name web-138-0101 nginx:1.30.8-alpine
docker run -d --name cache-138-0101 redis:8.8.4-alpine
docker create --name job-138-0101 busybox:1.37.0 sleep 3600
docker run --name old-138-0101 busybox:1.37.0 echo done
```

The last command prints `done` and ends. Now list all containers, also the ones that do not run, with `docker ps -a`:

```sh
docker ps -a
```

```text
CONTAINER ID   IMAGE                 COMMAND                  CREATED                  STATUS                              PORTS      NAMES
71ef675b6fe5   busybox:1.37.0        "echo done"              Less than a second ago   Exited (0) Less than a second ago              old-138-0101
c7367b443abb   busybox:1.37.0        "sleep 3600"             Less than a second ago   Created                                        job-138-0101
30da3626f990   redis:8.8.4-alpine    "docker-entrypoint.s…"   Less than a second ago   Up Less than a second               6379/tcp   cache-138-0101
cfd9453d5108   nginx:1.30.8-alpine   "/docker-entrypoint.…"   1 second ago             Up Less than a second               80/tcp     web-138-0101
```

The `STATUS` column holds three different states here. `Up` means running. `Created` means the container exists but its process never started. `Exited (0)` means the process ran and ended, and the number in brackets is its exit code: `0` for success, any other number for an error.

## The states and the commands between them

Docker knows these states for a container:

- **created**: the container exists, with its file system and settings, but no process runs. `docker create` leaves a container here.
- **running**: the main process runs. `docker run` and `docker start` lead here.
- **paused**: the process still exists, but the kernel freezes it, so it gets no CPU time. `docker pause` leads here and `docker unpause` back.
- **exited**: the main process ended, by itself or because of `docker stop`. The container keeps its file system, settings and logs.
- **restarting**: Docker is starting the container again because of a restart policy, a setting that tells Docker to start a container again when it ends.

Two more states are rare: **removing** while `docker rm` works, and **dead** when Docker failed to remove a container.

![Diagram: the states of a container and the commands that move a container between them](images/container-states.svg)

The drawing shows that every path ends with `docker rm`. Removing deletes the container and its writable layer, and it is the only way to get rid of a container. The image stays on disk.

## Read the state of one container

`docker ps -a` shows every container. When you care about one container, `docker inspect` gives its full record as JSON, and `-f` (format) picks one field with a Go template, a small expression in double braces:

```sh
docker inspect -f '{{.State.Status}}' old-138-0101
docker inspect -f '{{.State.Status}}' web-138-0101
```

```text
exited
running
```

These are the exact state names, in lower case, that scripts use. `docker ps` also has a filter by state, which is handy when many containers exist:

```sh
docker ps -a --filter status=exited --format 'table {{.Names}}\t{{.Status}}'
```

```text
NAMES          STATUS
old-138-0101   Exited (0) 4 seconds ago
```

The `--format` option with `table` prints only the columns you ask for, with a header.

## A paused container

The paused state is easy to mix up with exited, because both mean "not working". The difference is the process: a paused container still has it, frozen in memory. Pause the nginx container and look at it:

```sh
docker pause web-138-0101
docker ps --filter name=web-138-0101 --format '{{.Status}}'
docker inspect -f '{{.State.Status}}' web-138-0101
```

```text
web-138-0101
Up 2 seconds (Paused)
paused
```

`docker ps` still lists it, with `(Paused)` after `Up`, because the process exists. Bring it back with `docker unpause web-138-0101`. A paused container keeps all its memory, so pause is for short holds, not for saving resources.

You can now read the state of any container and know which command leads to it. The open question is how the stop and start commands behave, and why some containers take ten seconds to stop. Keep the four containers; the next part uses them.

## Common pitfalls

> [!WARNING]
> - `Exited (0)` is not an error. Many containers run one job and end with code `0`. An exit code other than `0` points at an error; read the logs to find it.
> - A `Created` container has never run, so it has no logs yet. Start it with `docker start`, not `docker run`, which would make a second container.
> - A paused container still holds its memory and still appears in `docker ps`. Use `docker stop` to really end the process.
