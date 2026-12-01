---
title: "Guided Practice: Publish Container Ports"
---
# Guided Practice: Publish Container Ports

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who can run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Docker Engine runs, no container exists, and nothing listens on ports 8080 or 9090. Check it:

```sh
docker ps -a
curl -sS http://localhost:8080
```

## Suggested exercises

1. Start nginx without `-p` as `beacon`, find its address with `docker inspect`, and request the page from the VM with `curl http://<address>`. Then try `curl http://localhost`.
2. Start nginx with `-p 8080:80` and with `-p 80:8080`, and compare which one answers on port 8080.
3. Publish nginx on `127.0.0.1:9090` and request it on `127.0.0.1` and on the address that `hostname -I` prints.
4. Start three nginx containers with `-p 80` and read their ports with `docker port`. Remove them, start them again, and compare the ports.
5. Start a Python web server with `docker run -d --name relay -p 8000:8000 python:3.14.10-slim python -m http.server 8000` and request it. Then run it with `--bind 127.0.0.1` after `8000` and see why the published port stops working.
6. Start two containers on host port 8080 and read the error. Find the `Created` container it leaves behind and remove it.
