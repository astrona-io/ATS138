# Summary

Docker sets the environment of the main process from the image and from `docker run`. `-e NAME=value` adds one variable, `-e NAME` copies the value from your shell, and `--env-file` reads `NAME=value` lines from a file, skipping lines that start with `#` and keeping quotes as part of the value. A `-e` value wins over the same name in the file. `docker inspect -f '{{json .Config.Env}}'` shows the stored variables, and changing them means re-creating the container.

An image stores an `Entrypoint` and a `Cmd`, and Docker joins them into the main process. Words after the image name in `docker run` replace `Cmd`; with an entrypoint, they become its arguments. `--entrypoint` replaces the entrypoint with one program and clears the image's command, so its arguments go after the image name. A whole command line inside `--entrypoint` fails, because Docker looks for one program with that name.

`--memory` and `--cpus` write limits into the container's cgroup, and `docker inspect` shows them as `HostConfig.Memory` in bytes and `HostConfig.NanoCpus` in billionths of a CPU. A CPU limit slows a container down; a memory limit is hard, and the kernel's OOM killer ends a process that goes over it, with exit code 137 and `OOMKilled` set to `true`. `docker update` changes limits of a running container.

Key facts to remember:

- `--memory 128m` is 134217728 bytes; `--cpus 0.5` is 500000000 nano CPUs.
- `--entrypoint` takes one program; arguments go after the image name.
- Environment variables, commands and ports need a new container; limits can change with `docker update`.

<!-- astrona:playground:destroy -->
