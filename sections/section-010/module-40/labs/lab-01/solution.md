# Configure Containers At Start — Solution

You solve this lab with four `docker run` commands, each with different options. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the env file and check that no container exists:

```sh
cat /home/student/app-138-0401.env
docker ps -a
```

```text
# Settings of the app
APP_MODE=production
APP_COLOR=blue
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```

## Step 2: load the env file (check `env-loaded`)

`--env-file` reads the file, and `-e` adds one more variable. Every option goes before the image name, and the command after it:

```sh
cd /home/student
docker run -d --name envcheck-138-0401 --env-file app-138-0401.env -e APP_REGION=eu-north alpine:3.24.4 sleep infinity
docker exec envcheck-138-0401 env
```

```text
4e63d2f11bab564512d6279d47bc75d92dc883277409c18044389142e2d45336
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=4e63d2f11bab
APP_MODE=production
APP_COLOR=blue
APP_REGION=eu-north
HOME=/root
```

## Step 3: replace the command (check `command-override`)

Words after the image name replace the image's command, `sh`:

```sh
docker run --name greeter-138-0401 busybox:1.37.0 echo hello-138-0401
```

```text
hello-138-0401
```

## Step 4: replace the entrypoint (check `entrypoint-override`)

`--entrypoint` takes only the program. Its argument goes after the image name:

```sh
docker run --name redis-version-138-0401 --entrypoint redis-server redis:8.8.4-alpine --version
```

```text
Redis server v=8.8.4 sha=00000000:1 malloc=jemalloc-5.3.0 bits=64 build=8414c25697fb625b
```

## Step 5: set the limits (check `limits-set`)

```sh
docker run -d --name limited-138-0401 --memory 128m --cpus 0.5 nginx:1.30.8-alpine
docker inspect -f '{{.HostConfig.Memory}} {{.HostConfig.NanoCpus}}' limited-138-0401
```

```text
b803425d9f6e84d931548f7d8b214beb33b31ecd8951c2a6e47c88665f98683e
134217728 500000000
```

Check all four containers:

```sh
docker ps -a --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
```

```text
NAMES                    IMAGE                 STATUS
limited-138-0401         nginx:1.30.8-alpine   Up Less than a second
redis-version-138-0401   redis:8.8.4-alpine    Exited (0) Less than a second ago
greeter-138-0401         busybox:1.37.0        Exited (0) Less than a second ago
envcheck-138-0401        alpine:3.24.4         Up Less than a second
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
