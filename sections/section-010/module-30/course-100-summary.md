# Summary

A container has its own network namespace and an address on Docker's private `bridge` network. A server in it listens on the container's ports, and no other machine can reach them. Publishing a port with `-p HOST_PORT:CONTAINER_PORT` makes `dockerd` forward a host port to the container port, with kernel firewall rules and, for some traffic, the `docker-proxy` helper. Ports are published when the container is made, never later.

`-p 8080:80` listens on every IPv4 and IPv6 address of the host. `-p 127.0.0.1:9090:80` listens only on the loopback address, so only programs on the host can connect. `-p 80` lets Docker choose a free host port, and `-P` publishes every port the image declares with `EXPOSE` on random host ports. `EXPOSE` alone publishes nothing.

`docker port <container>` lists the bindings, and `docker port <container> 80/tcp` prints the host side of one port. `docker ps` shows them in the `PORTS` column, and `docker inspect` keeps the request in `HostConfig.PortBindings` and the real setup in `NetworkSettings.Ports`. A host port can lead to one container only; a second one fails with `port is already allocated` and stays in the `Created` state.

Key facts to remember:

- The host port comes first in `-p`, the container port second.
- Add `127.0.0.1:` for ports that only the host should reach.
- Read random ports with `docker port`; they change with every new container.

<!-- astrona:playground:destroy -->
