# Summary

`docker run` makes a container from an image and starts it. In the foreground, the Docker CLI waits for the main process and shows its output. With `-d`, it prints the container ID and returns while the container keeps running. `--name` gives the container a name that every later command can use instead of the ID. A name stays taken until the container is removed.

Docker keeps every container in a state. A `created` container exists but never ran. A `running` container has a live main process; a `paused` one has a frozen process. An `exited` container ended, and its exit code says how: `0` for success, `137` after `SIGKILL`. `docker ps` lists running and paused containers, `docker ps -a` lists all of them, and `docker inspect -f '{{.State.Status}}'` prints the state of one.

`docker stop` sends `SIGTERM` to process ID 1, waits up to 10 seconds, then sends `SIGKILL`. A program that does not handle `SIGTERM` as process ID 1 always takes the full grace period. `docker start` starts the same container again, and `docker restart` stops and starts it. `docker rm` deletes a stopped container and its writable layer, refuses a running one, and `docker rm -f` kills and removes in one step. `--rm` removes a container as soon as it ends.

Key facts to remember:

- Options go before the image name; words after it are the command.
- `docker run` always makes a new container; `docker start` reuses an existing one.
- Removing a container never removes its image.

<!-- astrona:playground:destroy -->
