# Inspect A Running Application — Solution

You solve this lab with `docker logs`, `docker exec`, `docker inspect` and `docker stats`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
```

```text
NAMES               IMAGE                 STATUS
worker-c-138-0201   busybox:1.37.0        Up 12 seconds
worker-b-138-0201   busybox:1.37.0        Up 12 seconds
worker-a-138-0201   busybox:1.37.0        Up 12 seconds
db-138-0201         redis:8.8.4-alpine    Up 12 seconds
api-138-0201        python:3.14.10-slim   Up 12 seconds
```

All five containers run. Your times differ.

## Step 2: save the startup token (check `token-saved`)

Read the first lines of the application's log:

```sh
docker logs api-138-0201 | head -3
```

```text
startup token: 3fa91c0e
request 1 served
request 2 served
```

Your token differs: the lab makes a new one at every start. `sed -n 's/^startup token: //p'` prints only the rest of the matching line, so the file holds just the token:

```sh
docker logs api-138-0201 | sed -n 's/^startup token: //p' > /home/student/token-138-0201.txt
cat /home/student/token-138-0201.txt
```

```text
3fa91c0e
```

Typing the token by hand with `echo 3fa91c0e > /home/student/token-138-0201.txt` works as well.

## Step 3: create the file inside the container (check `ready-file`)

The file does not exist yet:

```sh
docker exec api-138-0201 cat /data/ready
```

```text
cat: /data/ready: No such file or directory
```

The `>` must run inside the container, so pass the whole line to the container's shell with `sh -c`:

```sh
docker exec api-138-0201 sh -c 'mkdir -p /data && echo ok > /data/ready'
docker exec api-138-0201 cat /data/ready
```

```text
ok
```

## Step 4: save the IP address of the database (check `db-ip`)

```sh
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' db-138-0201 > /home/student/db-ip-138-0201.txt
cat /home/student/db-ip-138-0201.txt
```

```text
172.17.0.3
```

Your address may differ.

## Step 5: stop the busiest worker (check `busy-stopped`)

Take one sample of the CPU use of the three workers:

```sh
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}' worker-a-138-0201 worker-b-138-0201 worker-c-138-0201
```

```text
NAME                CPU %
worker-a-138-0201   0.00%
worker-b-138-0201   0.00%
worker-c-138-0201   50.80%
```

In this run `worker-c-138-0201` is busy; in your lab it can be another worker. Stop that one:

```sh
docker stop worker-c-138-0201
```

```text
worker-c-138-0201
```

The stop takes about ten seconds, because the shell loop runs as process ID 1 and ignores `SIGTERM`. Check the result:

```sh
docker ps -a --format 'table {{.Names}}\t{{.Status}}'
```

```text
NAMES               STATUS
worker-c-138-0201   Exited (137) Less than a second ago
worker-b-138-0201   Up 24 seconds
worker-a-138-0201   Up 24 seconds
db-138-0201         Up 24 seconds
api-138-0201        Up 24 seconds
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
