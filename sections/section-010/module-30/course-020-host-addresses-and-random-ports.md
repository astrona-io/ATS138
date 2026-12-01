# Host Addresses And Random Ports

`-p 8080:80` opens port 8080 on every address of the host. On a laptop that can be fine; on a server with a public address, it puts the container on the internet. Other times you do not care which host port a container gets, as long as it is free. This part shows the two other forms of `-p`: one that picks the host address, and one that lets Docker pick the host port.

## Publish on one address only

An administration page or a database should often be reachable only from the host itself. `-p` takes an optional host address in front: `HOST_IP:HOST_PORT:CONTAINER_PORT`. The address `127.0.0.1` is the loopback address, which only programs on the same machine can reach:

```sh
docker run -d --name admin-138-0301 -p 127.0.0.1:9090:80 nginx:1.30.8-alpine
docker ps --filter name=admin-138-0301 --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES            PORTS
admin-138-0301   127.0.0.1:9090->80/tcp
```

Only one binding appears this time, for `127.0.0.1`, and none for IPv6. From the host, the page answers:

```sh
curl -s http://127.0.0.1:9090 | grep title
```

```text
<title>Welcome to nginx!</title>
```

The same request to the host's own network address, here `10.88.0.34`, fails, and so does every request from another machine:

```sh
curl -sS http://10.88.0.34:9090
```

```text
curl: (7) Failed to connect to 10.88.0.34:9090 after 0 ms: Could not connect to server
```

Your host has its own address; `hostname -I` prints it. The forwarding exists only for `127.0.0.1`, so the kernel finds no listener for the other address.

## Let Docker choose the host port

When you run many copies of a service, picking a free port for each by hand is slow. Give `-p` only the container port, and `dockerd` picks a free host port from the range the kernel uses for short-lived ports, 32768 to 60999 on most Linux machines:

```sh
docker run -d --name app-138-0301 -p 80 nginx:1.30.8-alpine
docker ps --filter name=app-138-0301 --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES          PORTS
app-138-0301   0.0.0.0:32770->80/tcp, [::]:32770->80/tcp
```

Docker chose port 32770 here; your port differs. The next part shows how to read it back in a script.

`-P` (upper case, `--publish-all`) goes one step further: it publishes every port that the image declares with `EXPOSE`, each on a random host port. The nginx image declares port 80:

```sh
docker run -d --name all-138-0399 -P nginx:1.30.8-alpine
docker ps --filter name=all-138-0399 --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES          PORTS
all-138-0399   0.0.0.0:32771->80/tcp, [::]:32771->80/tcp
```

`EXPOSE` in an image is only a note about which ports the program uses. It publishes nothing by itself; it only tells `-P` what to publish and fills the `PORTS` column with `80/tcp` when nothing is published. The `-p` option works on any port, declared or not.

You can now choose who may reach a published port and let Docker choose the port when the number does not matter. The open question is how to read a random port back.

## Common pitfalls

> [!WARNING]
> - `-p 9090:80` listens on every address of the host, also a public one. Add `127.0.0.1:` for anything that only the host should reach.
> - A random host port changes every time the container is re-created. Do not write it into configuration files; read it with `docker port`.
> - `EXPOSE` does not publish a port. Without `-p` or `-P`, the port stays private.
