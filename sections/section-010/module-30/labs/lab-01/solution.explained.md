---
title: Why Each Step Works
order: 1
summary: How each form of -p sets up the forwarding, and where the random port is recorded.
---

# Why Each Step Works

**`-p 8080:80`.** With no host address, `dockerd` forwards host port 8080 on every IPv4 and IPv6 address to port 80 of the container. The check reads `HostConfig.PortBindings`, which holds an empty `HostIp` for "all addresses", and then requests the page.

**`-p 127.0.0.1:9090:80`.** The host address limits the forwarding to the loopback address. Only programs on the VM can connect. The check wants every binding of the container to use `127.0.0.1` and port 9090.

**`docker port ... | head -1 | sed`.** Docker chose the host port of `app-138-0301` when the lab started and recorded it in `NetworkSettings.Ports`. `docker port` prints it once per address family; `head -1` keeps one line, and `sed 's/.*://'` removes everything up to the last colon. The check compares the file with the recorded port and also checks that the container is still the original one, because a new container would get a new port.
