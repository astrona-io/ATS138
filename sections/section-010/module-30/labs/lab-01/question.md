# Publish Container Ports

Docker Engine runs on this machine, and `student` can use `docker` without `sudo`. The container `app-138-0301` runs nginx with container port 80 published on a host port that Docker chose.

1. Run `nginx:1.30.8-alpine` in the background in a container named `web-138-0301`, with container port 80 published on host port 8080 on all host addresses.
2. Run `nginx:1.30.8-alpine` in the background in a container named `admin-138-0301`, with container port 80 published on host port 9090 on `127.0.0.1` only.
3. Write the host port of `app-138-0301`, only the number, to `/home/student/app-port-138-0301.txt`.

You are done when `curl http://127.0.0.1:8080` and `curl http://127.0.0.1:9090` return the nginx welcome page, and the file holds the port that `docker port app-138-0301` shows.

Do not stop, restart or re-create `app-138-0301`.
