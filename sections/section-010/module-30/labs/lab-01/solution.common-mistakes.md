---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`-p 80:8080`.** This forwards host port 80 to container port 8080, where nginx does not listen. The check `web-published` finds no binding for container port 80 on host port 8080. Remove the container and run it with `-p 8080:80`.

**`-p 9090:80` for `admin-138-0301`.** The page answers, but on every host address. The check `admin-local` wants `127.0.0.1` only. Re-create the container with `-p 127.0.0.1:9090:80`.

**`0.0.0.0:32772` in the port file.** The file must hold only the number. Use `sed 's/.*://'` or write the number by hand.

**Re-creating `app-138-0301` with a fixed port.** The new container has a new ID and a new port, and the check `app-port` rejects it. The lab cannot bring the original back; start the lab again.

**Adding a port to a running container.** `docker run` is the only place for `-p`. If a container has the wrong ports, remove it with `docker rm -f` and run it again.
