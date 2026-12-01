# Memory And CPU Limits

By default, a container may use all the memory and all the CPUs of the host. One container with a memory leak or a busy loop can then slow down or break every other container on the same machine. Docker lets you set a limit per container, and the Linux kernel enforces it. This part sets memory and CPU limits, reads them back, and shows what happens when a container goes over its memory limit.

## Set limits at start

`--memory` (or `-m`) sets the most memory the container may use, with a unit such as `m` for mebibytes or `g` for gibibytes. `--cpus` sets how much CPU time it may use, counted in CPUs: `0.5` is half of one CPU, `2` is two whole CPUs. Start nginx with both:

```sh
docker run -d --name limited-138-0401 --memory 128m --cpus 0.5 nginx:1.30.8-alpine
```

`dockerd` passes the limits to the container runtime, which writes them into the control group (cgroup) of the container. A cgroup is the kernel feature that groups the processes of one container and counts and limits their resources. `docker inspect` shows the limits in bytes and in billionths of a CPU:

```sh
docker inspect -f '{{.HostConfig.Memory}} {{.HostConfig.NanoCpus}} {{.HostConfig.MemorySwap}}' limited-138-0401
```

```text
134217728 500000000 268435456
```

128 MiB is 134217728 bytes, and half a CPU is 500000000 nano CPUs. `MemorySwap` is the limit for memory and swap together. When you set only `--memory`, Docker sets it to twice the memory, so the container may also use 128 MiB of swap if the host has swap.

`docker stats` now shows the memory limit instead of all the host's memory:

```sh
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}' limited-138-0401
```

```text
NAME               CPU %     MEM USAGE / LIMIT   MEM %
limited-138-0401   0.00%     5.832MiB / 128MiB   4.56%
```

## How the CPU limit works

A CPU limit does not stop a container; it slows it down. The kernel gives the cgroup a share of CPU time in each short period and pauses its processes when the share is used up. A busybox container that runs two busy loops with `--cpus 1.5` stays near 150%:

```sh
docker run -d --name burn-138-0499 --cpus 1.5 busybox:1.37.0 sh -c 'while :; do :; done & while :; do :; done'
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}' burn-138-0499
```

```text
NAME            CPU %
burn-138-0499   151.90%
```

Without the limit, the two loops would use two whole CPUs, 200%. You cannot ask for more CPUs than the host has. On a host with 6 CPUs, `--cpus 64` fails with `range of CPUs is from 0.01 to 6.00, as there are only 6 CPUs available`. Remove the busy container with `docker rm -f burn-138-0499`.

## When a container runs out of memory

A memory limit is hard. When the processes in the cgroup need more memory than the limit, the kernel's out-of-memory (OOM) killer ends one of them with `SIGKILL`. Run a Python program that asks for 200 MiB in a container limited to 32 MiB:

```sh
docker run --name hog-138-0401 --memory 32m python:3.14.10-slim python -c "x = bytearray(200 * 1024 * 1024)"
echo $?
docker inspect -f '{{.State.Status}} {{.State.ExitCode}} {{.State.OOMKilled}}' hog-138-0401
```

```text
137
exited 137 true
```

Python printed nothing: the kernel ended it before it could report an error. Exit code 137 means `SIGKILL`, and `OOMKilled` set to `true` says the kernel did it because of the memory limit. When a container ends with 137 and you did not stop it, check this field first. Remove it with `docker rm hog-138-0401`.

## Change limits of a running container

Unlike ports and environment variables, limits can change while the container runs. `docker update` writes new values into the cgroup. When you raise `--memory` above the old swap total, also set `--memory-swap`:

```sh
docker update --memory 256m --memory-swap 256m limited-138-0401
docker inspect -f '{{.HostConfig.Memory}}' limited-138-0401
```

```text
limited-138-0401
268435456
```

Remove the container with `docker rm -f limited-138-0401`. You can now keep one container from taking the resources of all the others, and you can tell when the kernel ended a container for using too much memory.

## Common pitfalls

> [!WARNING]
> - `--memory 128` without a unit means 128 bytes, and `dockerd` refuses it with `Minimum memory limit allowed is 6MB`. Always add `m` or `g`.
> - A container ended by the OOM killer prints no error of its own. Check `{{.State.OOMKilled}}` when you see exit code 137.
> - `--cpus` slows a container down; it never stops it. A slow container near its CPU limit in `docker stats` needs a higher limit, not a restart.
> - Raising `--memory` above the current `--memory-swap` with `docker update` fails with `Memory limit should be smaller than already set memoryswap limit`. Set both.
