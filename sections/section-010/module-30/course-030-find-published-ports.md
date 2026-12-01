# Find Published Ports

A container with a random host port is useful only if you can find the port. Scripts, health checks and colleagues need the number, and `docker ps` output is hard to parse. This part shows the three places where Docker reports published ports and the error you get when two containers want the same host port. It uses the containers `web-138-0301`, `admin-138-0301`, `app-138-0301` and `all-138-0399` from before.

## docker port

`docker port` lists the published ports of one container, one line per binding:

```sh
docker port web-138-0301
docker port admin-138-0301
```

```text
80/tcp -> 0.0.0.0:8080
80/tcp -> [::]:8080
80/tcp -> 127.0.0.1:9090
```

With a container port after the name, it prints only the host side, which is what a script needs:

```sh
docker port app-138-0301 80/tcp
```

```text
0.0.0.0:32770
[::]:32770
```

The first line holds the IPv4 binding. To keep only the number, cut the text after the last colon:

```sh
docker port app-138-0301 80/tcp | head -1 | sed 's/.*://'
```

```text
32770
```

`curl -s http://localhost:32770 | grep title` then reaches the container. A container without published ports makes `docker port` print nothing, and it still ends with exit code 0, so check that the output is not empty.

## docker inspect

`docker inspect` keeps two records. `HostConfig.PortBindings` is what you asked for with `-p`, and `NetworkSettings.Ports` is what Docker really set up:

```sh
docker inspect -f '{{json .HostConfig.PortBindings}}' app-138-0301
docker inspect -f '{{json .NetworkSettings.Ports}}' app-138-0301
```

```text
{"80/tcp":[{"HostIp":"","HostPort":""}]}
{"80/tcp":[{"HostIp":"0.0.0.0","HostPort":"32770"},{"HostIp":"::","HostPort":"32770"}]}
```

The request has an empty `HostPort`, because `-p 80` left the choice to Docker. The real setup shows the chosen port. For a fixed port such as `-p 127.0.0.1:9090:80`, both records hold the same values: `{"80/tcp":[{"HostIp":"127.0.0.1","HostPort":"9090"}]}`.

## When the host port is taken

One host port on one address can lead to one container only. Try to start a second container on host port 8080 while `web-138-0301` holds it:

```sh
docker run -d --name dup-138-0399 -p 8080:80 nginx:1.30.8-alpine
```

```text
c9219d3095a32c81d25f039a960dfba4b984ee13a7fde4255a106e45c333c8be
docker: Error response from daemon: failed to set up container networking: driver failed programming external connectivity on endpoint dup-138-0399 (6986fdd8f79813fe10fb1128bc2c5eae409aacc3365f37d0266ca95b3d9a5a0b): Bind for :::8080 failed: port is already allocated

Run 'docker run --help' for more information
```

`dockerd` made the container, printed its ID, and then failed to start it because the network driver could not bind the port. The container stays behind in the `Created` state, and it holds its name:

```sh
docker ps -a --filter name=dup-138-0399 --format '{{.Names}} {{.Status}}'
```

```text
dup-138-0399 Created
```

Remove it with `docker rm dup-138-0399`, then pick another host port or stop the container that holds 8080. The same error appears when a program on the host, not in a container, listens on the port.

## Clean up

```sh
docker rm -f web-138-0301 admin-138-0301 app-138-0301 all-138-0399 dup-138-0399
```

You can now publish a port, limit it to one address, let Docker choose it, and read it back for a script.

## Common pitfalls

> [!WARNING]
> - `docker port` prints one line for IPv4 and one for IPv6. Take one line before you cut out the number.
> - `HostConfig.PortBindings` shows an empty `HostPort` for a random port. Read `NetworkSettings.Ports` or `docker port` for the real number.
> - A failed `docker run` with `port is already allocated` still leaves a `Created` container. Remove it before you try the same name again.
