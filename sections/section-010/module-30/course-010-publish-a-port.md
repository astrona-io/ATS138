# Publish A Port

You start nginx in a container, open `http://localhost` on the host, and nothing answers. The server runs, and it listens on port 80. It just listens inside the container, on a network that Docker made for containers. This part explains that network and shows how `-p` connects a host port to a container port.

## A container has its own network

Start nginx without any port option:

```sh
docker run -d --name plain-138-0399 nginx:1.30.8-alpine
docker ps --filter name=plain-138-0399 --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES            PORTS
plain-138-0399   80/tcp
```

`80/tcp` without an arrow means that the image declares port 80, but no host port leads to it. Ask the host for port 80:

```sh
curl -sS http://localhost:80
```

```text
curl: (7) Failed to connect to localhost:80 after 0 ms: Could not connect to server
```

Nothing on the host listens on port 80. The container has its own network namespace, a kernel feature that gives a process its own network interfaces, IP addresses and ports. Docker connects it to the default `bridge` network, a private network inside the host, and gives it an address such as `172.17.0.3`. On a Linux host, the host itself can reach that address, but no other machine can, and the address changes when the container is re-created.

## Publish with -p

The option `-p` (publish) takes `HOST_PORT:CONTAINER_PORT`. Remove the plain container and start one with port 8080 of the host forwarded to port 80 of the container:

```sh
docker rm -f plain-138-0399
docker run -d --name web-138-0301 -p 8080:80 nginx:1.30.8-alpine
docker ps --filter name=web-138-0301 --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES          PORTS
web-138-0301   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

The arrow reads "host address and port, to container port". `0.0.0.0` means every IPv4 address of the host, and `[::]` every IPv6 address. Now the host answers on port 8080:

```sh
curl -s http://localhost:8080 | grep title
```

```text
<title>Welcome to nginx!</title>
```

The order inside `-p` matters: the host port comes first, the container port second. `-p 80:8080` would forward host port 80 to container port 8080, where nginx does not listen.

## Who forwards the traffic

When the container starts, `dockerd` adds firewall rules in the kernel that rewrite traffic for host port 8080 to the container's address and port 80. For some cases, such as traffic from the host itself, it also starts a small helper process, `docker-proxy`, that listens on the host port. Either way, the program in the container sees a normal connection on port 80 and does not know about the host port.

![Diagram: curl on the host connects to port 8080, Docker forwards it to port 80 of the container on the bridge network](images/port-publishing.svg)

The drawing shows the path of one request: `curl` reaches host port 8080, the forwarding that `dockerd` set up sends it to `172.17.0.2:80`, and nginx answers on the same path back.

A port is published only when the container is made. You cannot add `-p` to a running container; remove it and run it again with the option. Keep `web-138-0301`; the next part adds more containers next to it.

You now know why a container port needs publishing and how `-p` does it. The open question is who may reach the port: every address of the host is often more than you want.

## Common pitfalls

> [!WARNING]
> - `-p 80:8080` is not `-p 8080:80`. The host port is always first.
> - A server inside the container that listens only on `127.0.0.1` cannot be reached through a published port. It must listen on all addresses of the container, as nginx does.
> - `80/tcp` without an arrow in `docker ps` means "not published".
> - You cannot publish a port on a running container. Re-create it with `-p`.
