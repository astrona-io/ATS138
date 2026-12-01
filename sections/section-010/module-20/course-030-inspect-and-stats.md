# Inspect And Measure Containers

`docker ps` shows a short line per container. To answer exact questions, such as "which IP address does the database have?" or "which container eats the CPU?", you need more. `docker inspect` prints everything Docker knows about a container, and `docker stats` measures what each container uses right now. This part uses the `api-138-0201` and `db-138-0201` containers from before.

## The full record with docker inspect

`docker inspect` asks `dockerd` for the record of a container and prints it as JSON (JavaScript Object Notation), a text format of nested names and values. The record is long; here are its first lines for the Redis container:

```sh
docker inspect db-138-0201
```

```text
[
    {
        "Id": "258dd3e07fa86fdd617cbde06038ecf745c7656cf1146fac061fdb8d90f9cdd3",
        "Created": "2026-12-01T11:52:07.742867378Z",
        "Path": "docker-entrypoint.sh",
        "Args": [
            "redis-server"
        ],
        "State": {
            "Status": "running",
            "Running": true,
            "Paused": false,
            "Restarting": false,
            "OOMKilled": false,
            "Dead": false,
            "Pid": 26812,
            "ExitCode": 0,
            "Error": "",
            "StartedAt": "2026-12-01T11:52:07.78100028Z",
            "FinishedAt": "0001-01-01T00:00:00Z"
        },
        "Image": "sha256:1273af45b299d2b8b60d0e400d90aa6c2c5b1794f01d6a7ca60ff3ba6e65efb5",
```

The output is shortened after the `Image` line. `Path` and `Args` are the main process. `State` holds the state, the process ID on the host, and the exit code. Further down come `Config` (the image, environment variables, command), `HostConfig` (the options you gave `docker run`, such as limits and ports) and `NetworkSettings` (the networks and addresses).

## One field with --format

Reading the whole record by eye is slow. `-f` (or `--format`) takes a Go template and prints only what it names. A field is written as a path from the top, with dots:

```sh
docker inspect -f '{{.State.Status}} {{.State.StartedAt}}' db-138-0201
docker inspect -f '{{.Config.Image}}' db-138-0201
```

```text
running 2026-12-01T11:52:07.78100028Z
redis:8.8.4-alpine
```

The IP address needs one more step, because a container can be on several networks. `NetworkSettings.Networks` holds one entry per network, and `range` loops over them:

```sh
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' db-138-0201
```

```text
172.17.0.5
```

The container is on the default `bridge` network and has the address `172.17.0.5`. Older guides use `{{.NetworkSettings.IPAddress}}`. Docker Engine 29 removed that field, and the template fails with `map has no entry for key "IPAddress"`.

To print a list or an object as it is, wrap it in `json`:

```sh
docker inspect -f '{{json .Config.Env}}' db-138-0201
```

```text
["PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","REDIS_VERSION=8.8.4"]
```

## Live numbers with docker stats

`docker inspect` shows settings. `docker stats` shows use: CPU, memory, network and disk input and output, and the number of processes per container. The kernel counts these per control group (cgroup), the kernel feature that groups the processes of one container, and `dockerd` reads the counts. Start three busybox containers, each limited to half a CPU. Two sleep, and one runs an endless loop:

```sh
docker run -d --name worker-a-138-0201 --cpus 0.5 busybox:1.37.0 sleep infinity
docker run -d --name worker-b-138-0201 --cpus 0.5 busybox:1.37.0 sh -c 'while :; do :; done'
docker run -d --name worker-c-138-0201 --cpus 0.5 busybox:1.37.0 sleep infinity
```

Without options, `docker stats` refreshes the numbers every second until you press Ctrl+C. `--no-stream` prints one sample and returns:

```sh
docker stats --no-stream
```

```text
CONTAINER ID   NAME                CPU %     MEM USAGE / LIMIT     MEM %     NET I/O         BLOCK I/O        PIDS
f57e99536123   worker-c-138-0201   0.00%     420KiB / 21.78GiB     0.00%     838B / 126B     0B / 0B          1
91a8d5d67774   worker-b-138-0201   50.72%    436KiB / 21.78GiB     0.00%     880B / 126B     0B / 0B          1
dcced1b4ed19   worker-a-138-0201   0.00%     424KiB / 21.78GiB     0.00%     922B / 126B     0B / 0B          1
258dd3e07fa8   db-138-0201         0.11%     11.87MiB / 21.78GiB   0.05%     1.37kB / 126B   5.81MB / 0B      11
cefc0266f0ae   api-138-0201        0.00%     4.715MiB / 21.78GiB   0.02%     1.37kB / 126B   250kB / 45.1kB   1
```

The output is shortened to the containers of this part. `worker-b-138-0201` uses about 50% of one CPU: the loop would take a whole CPU, but `--cpus 0.5` caps it. `MEM USAGE / LIMIT` shows the memory the container uses and the most it may use; without a memory limit, the limit is all the memory of the machine. `PIDS` counts processes; Redis runs 11 threads.

`--format` picks columns, and names after the options limit the list to those containers:

```sh
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' worker-a-138-0201 worker-b-138-0201 worker-c-138-0201
```

```text
NAME                CPU %     MEM USAGE / LIMIT
worker-a-138-0201   0.00%     424KiB / 21.78GiB
worker-b-138-0201   50.77%    436KiB / 21.78GiB
worker-c-138-0201   0.00%     420KiB / 21.78GiB
```

To see what runs inside the busy container, `docker top` lists its processes as the host sees them. It works even when the image has no `ps`:

```sh
docker top worker-b-138-0201
```

```text
PID                 USER                TIME                COMMAND
28308               root                0:04                sh -c while :; do :; done
```

## Clean up

```sh
docker rm -f api-138-0201 db-138-0201 worker-a-138-0201 worker-b-138-0201 worker-c-138-0201
```

You can now read any field of a container and find the one that uses the most CPU or memory. Together with logs and `docker exec`, that is enough to find most problems in a running container.

## Common pitfalls

> [!WARNING]
> - `{{.NetworkSettings.IPAddress}}` fails on Docker Engine 29. Use `{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}`.
> - Field names in templates are case sensitive: `{{.state.status}}` fails.
> - `CPU %` is a share of one CPU. A container limited with `--cpus 0.5` stays near 50% even when its program wants more.
> - `docker stats` without `--no-stream` never returns on its own. Use `--no-stream` in scripts.
