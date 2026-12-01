# Run A Container

Every container starts with `docker run`. The command looks simple, but it does several things: the Docker CLI asks the Docker daemon (`dockerd`) to create a container from an image, and then to start it. Where the output goes, and whether your terminal waits for the container, depends on how you call it. This part shows the two ways to run a container and how to find containers again afterwards.

## A container in the foreground

The shortest case is a container that runs one command and ends. The image `alpine:3.24.4` holds a small Linux file system. The words after the image name are the command that the container runs instead of the image's default command:

```sh
docker run --name hi-138-0199 alpine:3.24.4 echo "hello from a container"
```

```text
hello from a container
```

Your terminal waited until `echo` finished, and the text appeared in your terminal. This is the foreground mode: the Docker CLI attaches to the output of the container and returns when the main process of the container ends. The main process is the first process in the container, with process ID 1 inside it. When it ends, the container ends.

The container did not disappear when it ended. Docker keeps it, with its name, its settings and its output, until you remove it. This is why a second `docker run` with the same name fails:

```sh
docker run --name hi-138-0199 alpine:3.24.4 true
```

```text
docker: Error response from daemon: Conflict. The container name "/hi-138-0199" is already in use by container "f1602d2f51f9aff93fd7c103dec9a73ffa98dc93b84d429d9219f2222354473a". You have to remove (or rename) that container to be able to reuse that name.

Run 'docker run --help' for more information
```

The error comes from `dockerd`, not from the CLI: the daemon owns the list of containers and refuses a second container with the same name. Remove the old one first, and the name is free again:

```sh
docker rm hi-138-0199
```

```text
hi-138-0199
```

## A container in the background

A web server or a database does not end. In the foreground, it would hold your terminal until you stop it. The option `-d` (detached) tells the Docker CLI to start the container and return at once:

```sh
docker run -d --name web-138-0101 nginx:1.30.8-alpine
```

```text
cfd9453d5108a0c8...
```

The output is the full container ID, a 64-character hexadecimal number that Docker gives every container (shortened here). The container keeps running after the command returns. Its output does not reach your terminal; `dockerd` stores it, and you read it later with `docker logs`.

The option `--name` gives the container a name of your choice. Without it, Docker makes up a name from two random words:

```sh
docker run -d nginx:1.30.8-alpine
docker ps --format '{{.Names}}'
```

```text
tender_pasteur
```

A random name works, but you have to look it up before every later command. With `--name`, you know the name in advance and can use it in scripts. Every container in this course gets a name.

## List the containers

`docker ps` lists the containers that run now. Start a second container, a Redis database server, and list both:

```sh
docker run -d --name cache-138-0101 redis:8.8.4-alpine
docker ps
```

```text
CONTAINER ID   IMAGE                 COMMAND                  CREATED                  STATUS                  PORTS      NAMES
30da3626f990   redis:8.8.4-alpine    "docker-entrypoint.s…"   Less than a second ago   Up Less than a second   6379/tcp   cache-138-0101
cfd9453d5108   nginx:1.30.8-alpine   "/docker-entrypoint.…"   1 second ago             Up Less than a second   80/tcp     web-138-0101
```

Each row is one container. `CONTAINER ID` is the first 12 characters of the full ID. `IMAGE` is the image the container came from, and `COMMAND` is the main process, cut short. `STATUS` says `Up` and for how long it has run. `PORTS` lists the ports the image declares, and `NAMES` the name. Any command that takes a container accepts either the name or the ID, and a unique start of the ID is enough.

`docker ps` shows only running containers. The `hi-138-0199` container from before would not appear here even if you had not removed it, because it had ended. To see every container, also the ones that ended, add `-a` (all). The next part reads that list in detail.

## Clean up

Remove the containers of this part. `-f` (force) stops a running container and then removes it, in one step:

```sh
docker rm -f web-138-0101 cache-138-0101 tender_pasteur
```

```text
web-138-0101
cache-138-0101
tender_pasteur
```

You can now start a container that ends at once and one that keeps running, and you can find both by name. What happens to a container between its start and its removal is the open question; the states that `docker ps -a` reports answer it.

## Common pitfalls

> [!WARNING]
> - Options go before the image name. In `docker run alpine:3.24.4 --name x`, Docker treats `--name x` as the command to run inside the container, not as an option.
> - A container that ended still holds its name. Remove it with `docker rm` before you reuse the name.
> - `docker ps` hides containers that ended. A container that "disappeared" right after `docker run -d` usually ended at once; `docker ps -a` shows it.
