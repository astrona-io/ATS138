# Command And Entrypoint

Every image says which program a container runs when you give no command. Most of the time that default is what you want: the Redis image runs the Redis server, the nginx image runs nginx. Sometimes you need something else from the same image, such as a version check, a one-off task, or a shell to look around. Docker builds the main process from two settings, the entrypoint and the command, and you can replace each one. This part shows how they combine.

## Two settings make the main process

An image stores two lists of words. `Entrypoint` is the program that always runs. `Cmd` is the command: the default arguments for the entrypoint, or the whole program when there is no entrypoint. Docker joins them, entrypoint first, into the main process. `docker image inspect` shows both for a few images:

```sh
docker image inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' busybox:1.37.0 redis:8.8.4-alpine nginx:1.30.8-alpine python:3.14.10-slim
```

```text
null ["sh"]
["docker-entrypoint.sh"] ["redis-server"]
["/docker-entrypoint.sh"] ["nginx","-g","daemon off;"]
null ["python3"]
```

busybox and python have no entrypoint, so their command is the whole program. Redis and nginx have an entrypoint script, which prepares the container and then starts the program named in the command.

![Diagram: the entrypoint and the command join into the main process, and docker run arguments replace the command while --entrypoint replaces the entrypoint](images/entrypoint-and-command.svg)

The drawing shows the two rules of this part: words after the image name replace `Cmd`, and `--entrypoint` replaces `Entrypoint`.

## Replace the command

Words after the image name in `docker run` replace the whole `Cmd`. With busybox, which has no entrypoint, they become the main process:

```sh
docker run --name greeter-138-0401 busybox:1.37.0 echo hello-138-0401
docker inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}} {{.State.ExitCode}}' greeter-138-0401
```

```text
hello-138-0401
null ["echo","hello-138-0401"] 0
```

The container ran `echo` instead of `sh`, printed its line and exited with code 0. Docker stored the new command in the container's configuration.

With an entrypoint, the words after the image become arguments to it. The Redis entrypoint script is written for this: if the first word starts with `-`, it puts `redis-server` in front. So `docker run --rm redis:8.8.4-alpine --version` and `docker run --rm redis:8.8.4-alpine redis-server --version` print the same:

```text
Starting Redis Server
Redis server v=8.8.4 sha=00000000:1 malloc=jemalloc-5.3.0 bits=64 build=8414c25697fb625b
```

The first line comes from the entrypoint script, not from Redis. The script still ran, because only the command changed.

## Replace the entrypoint

To skip the entrypoint script, replace it with `--entrypoint`. The option takes one program name, without arguments. The arguments go after the image name, as the new command:

```sh
docker run --name redis-version-138-0401 --entrypoint redis-server redis:8.8.4-alpine --version
docker inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}} {{.State.ExitCode}}' redis-version-138-0401
```

```text
Redis server v=8.8.4 sha=00000000:1 malloc=jemalloc-5.3.0 bits=64 build=8414c25697fb625b
["redis-server"] ["--version"] 0
```

The `Starting Redis Server` line is gone: `redis-server` ran directly as process ID 1. When you set `--entrypoint`, Docker also drops the image's `Cmd`, so the main process is only the entrypoint plus the words you gave.

A common use is a shell in an image whose entrypoint starts a server. Replace the entrypoint with `sh` and pass the script as the command:

```sh
docker run --rm --entrypoint sh redis:8.8.4-alpine -c 'echo inside $REDIS_VERSION'
```

```text
inside 8.8.4
```

Putting the arguments inside `--entrypoint` does not work. `--entrypoint "redis-server --version"` makes Docker look for one program with that whole name, space included:

```text
docker: Error response from daemon: failed to create task for container: failed to create shim task: OCI runtime create failed: runc create failed: unable to start container process: error during container init: exec: "redis-server --version": executable file not found in $PATH
```

## Clean up

```sh
docker rm greeter-138-0401 redis-version-138-0401
```

You can now run any program an image contains, with or without its entrypoint. The open question is how much of the host such a program may use.

## Common pitfalls

> [!WARNING]
> - `--entrypoint` takes one program, no arguments. Put the arguments after the image name.
> - Words after the image replace the whole command, not only the first word. `docker run nginx:1.30.8-alpine -g 'daemon off;'` loses `nginx`.
> - Setting `--entrypoint` also clears the image's command. Give the arguments again if the program needs them.
> - A changed command is stored in the container. `docker start` runs the same command again; re-create the container to change it.
