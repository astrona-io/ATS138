# Summary

`dockerd` captures the standard output and standard error of the main process of every container and stores each line with a time stamp. `docker logs` reads them back, also from a container that has exited. `--tail` limits the output to the last lines, `--since` to recent ones, `-t` adds the time stamps and `-f` follows new lines until Ctrl+C. Output that a program writes to a file inside the container does not appear, and removing the container deletes its logs.

`docker exec` starts an extra process inside a running container, with its file system, network and process list. The command must exist in the image, so small images often lack `bash` and `ps`. Shell features such as `>` and `|` need `sh -c '...'` to run inside the container. `-it` opens an interactive shell, `-w` sets the working folder and `-e` sets a variable for one command. Services often ship their own client, such as `redis-cli`.

`docker inspect` prints the full JSON record of a container: its state, configuration, host options and networks. `-f` with a Go template prints one field, such as `{{.State.Status}}`; the IP address on Docker Engine 29 needs `{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}`. `docker stats --no-stream` prints one sample of CPU, memory, input and output, and process counts per container, and `docker top` lists the processes of one container.

Key facts to remember:

- Logs come only from stdout and stderr of the main process.
- `docker exec` needs a running container; `docker logs` does not.
- `--no-stream` makes `docker stats` return, which scripts need.

<!-- astrona:playground:destroy -->
