# Publish Container Ports — Solution

You solve this lab with two `docker run -p` commands and one `docker port`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
```

```text
NAMES          IMAGE                 PORTS
app-138-0301   nginx:1.30.8-alpine   0.0.0.0:32772->80/tcp, [::]:32772->80/tcp
```

Docker chose host port 32772 in this run; your port differs.

## Step 2: publish nginx on port 8080 (check `web-published`)

The host port comes first, the container port second:

```sh
docker run -d --name web-138-0301 -p 8080:80 nginx:1.30.8-alpine
curl -s http://127.0.0.1:8080 | grep title
```

```text
766adc247d6e09393c7442659226b01b8112373bad5008486711d565e7f3ef53
<title>Welcome to nginx!</title>
```

## Step 3: publish nginx on 127.0.0.1 only (check `admin-local`)

Put the host address in front of the host port:

```sh
docker run -d --name admin-138-0301 -p 127.0.0.1:9090:80 nginx:1.30.8-alpine
curl -s http://127.0.0.1:9090 | grep title
```

```text
63ea00080a406122bed2254bf8cd5ce52a4c17a2f04ae4033284ceae36015ac5
<title>Welcome to nginx!</title>
```

## Step 4: save the random port (check `app-port`)

`docker port` with the container port prints the host side of each binding:

```sh
docker port app-138-0301 80/tcp
```

```text
0.0.0.0:32772
[::]:32772
```

Keep the first line and cut the text up to the last colon:

```sh
docker port app-138-0301 80/tcp | head -1 | sed 's/.*://' > /home/student/app-port-138-0301.txt
cat /home/student/app-port-138-0301.txt
curl -s http://127.0.0.1:$(cat /home/student/app-port-138-0301.txt) | grep title
```

```text
32772
<title>Welcome to nginx!</title>
```

Check all three containers:

```sh
docker ps --format 'table {{.Names}}\t{{.Ports}}'
```

```text
NAMES            PORTS
admin-138-0301   127.0.0.1:9090->80/tcp
web-138-0301     0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
app-138-0301     0.0.0.0:32772->80/tcp, [::]:32772->80/tcp
```

## Step 5: submit

Run `astrona submit --watch` until every check is green:

```sh
astrona submit --watch
```

Then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
