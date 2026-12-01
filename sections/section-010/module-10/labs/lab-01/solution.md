# Manage The Lifecycle Of Containers — Solution

You solve this lab with four Docker commands, one per task. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List every container whose name ends with `138-0101`, also the ones that do not run:

```sh
docker ps -a --filter name=138-0101
```

```text
CONTAINER ID   IMAGE                COMMAND                  CREATED         STATUS                     PORTS      NAMES
a4062e0fc38f   busybox:1.37.0       "sleep 3600"             2 seconds ago   Created                               job-138-0101
2c0507d6eb10   busybox:1.37.0       "echo done"              2 seconds ago   Exited (0) 2 seconds ago              old-138-0101
9f902b0ca14d   redis:8.8.4-alpine   "docker-entrypoint.s…"   2 seconds ago   Up 2 seconds               6379/tcp   cache-138-0101
```

The three containers are in three states: `Created`, `Exited (0)` and `Up`. Your IDs and times differ.

## Step 2: run nginx in the background (check `web-running`)

`-d` starts the container in the background, and `--name` sets its name. Options go before the image name:

```sh
docker run -d --name web-138-0101 nginx:1.30.8-alpine
```

```text
6e5b414f50cac98b21dfa0dc9ad4dbe0b6089995075dfa9461e0fec65c84b997
```

The output is the ID of the new container.

## Step 3: stop the Redis container (check `cache-stopped`)

```sh
docker stop cache-138-0101
```

```text
cache-138-0101
```

The container is now exited, but it still exists with its data.

## Step 4: remove the exited container (check `old-removed`)

```sh
docker rm old-138-0101
```

```text
old-138-0101
```

## Step 5: start the created container (check `job-running`)

`docker start` starts the existing container. `docker run` would make a second one:

```sh
docker start job-138-0101
```

```text
job-138-0101
```

Check the result:

```sh
docker ps -a --filter name=138-0101 --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
```

```text
NAMES            IMAGE                 STATUS
web-138-0101     nginx:1.30.8-alpine   Up 1 second
job-138-0101     busybox:1.37.0        Up 1 second
cache-138-0101   redis:8.8.4-alpine    Exited (0) 1 second ago
```

## Step 6: submit

Run `astrona submit --watch` until every check is green:

```sh
astrona submit --watch
```

Then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
