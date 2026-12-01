# Environment Variables

Most programs made for containers read their settings from environment variables: a database password, a log level, the name of a region. An environment variable is a name and a value, such as `APP_MODE=production`, that a process gets from the process that started it. Docker sets the environment of the main process, so you can change the settings of a container without changing the image. This part shows the two ways to pass variables and how to check them.

## One variable with -e

`-e` (or `--env`) sets one variable as `NAME=value`. The `env` command prints the whole environment of the process that runs it, so it shows exactly what the container got:

```sh
docker run --rm -e APP_REGION=eu-north alpine:3.24.4 env
```

```text
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=765556eaab90
APP_REGION=eu-north
HOME=/root
```

`APP_REGION` is the variable you set. `PATH` comes from the image, `HOSTNAME` is the short container ID that Docker sets, and `HOME` comes from the user the container runs as. Repeat `-e` for more variables.

If you give only a name, without `=`, Docker copies the value from your own shell. This keeps a secret out of your command history:

```sh
export APP_USER=ada
docker run --rm -e APP_USER alpine:3.24.4 printenv APP_USER
```

```text
ada
```

## Many variables with --env-file

A real service needs ten or twenty variables, and a long line of `-e` options is hard to read and easy to break. `--env-file` reads them from a file, one `NAME=value` per line. Save this as `app-138-0401.env`:

```text
# Settings of the app
APP_MODE=production
APP_COLOR=blue
```

Run a container with the file and one extra `-e`:

```sh
docker run --rm --env-file app-138-0401.env -e APP_REGION=eu-north alpine:3.24.4 env
```

```text
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=5f2f5741c492
APP_MODE=production
APP_COLOR=blue
APP_REGION=eu-north
HOME=/root
```

The Docker CLI read the file on your machine, skipped the line that starts with `#`, and sent the variables to `dockerd` together with the `-e` one. When the same name appears in the file and in `-e`, the `-e` value wins:

```sh
docker run --rm --env-file app-138-0401.env -e APP_COLOR=green alpine:3.24.4 printenv APP_COLOR
```

```text
green
```

The file format is simple, and that has one trap: Docker does not remove quotes. A line `GREETING="hello world"` gives the value `"hello world"`, with the quote characters in it.

## Check the environment of a running container

Start a container that keeps running, so you can look at it:

```sh
docker run -d --name envcheck-138-0401 --env-file app-138-0401.env -e APP_REGION=eu-north alpine:3.24.4 sleep infinity
```

`docker inspect` shows the variables that Docker stored for the container, also when the container does not run:

```sh
docker inspect -f '{{json .Config.Env}}' envcheck-138-0401
```

```text
["APP_MODE=production","APP_COLOR=blue","APP_REGION=eu-north","PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"]
```

`docker exec envcheck-138-0401 printenv APP_MODE` prints `production`, the value as the process inside sees it.

The variables are part of the container's configuration. To change one, remove the container and run it again; `docker start` reuses the old values. Anyone who can run `docker inspect` can read them, so a password in a variable is readable by every user of the `docker` group.

Remove the container with `docker rm -f envcheck-138-0401`. You can now give a container its settings. The open question is how to change the program it runs.

## Common pitfalls

> [!WARNING]
> - Options go before the image name. `docker run alpine:3.24.4 -e A=1 env` passes `-e A=1` to the container as its command.
> - Quotes in an env file stay in the value. Write `GREETING=hello world`, not `GREETING="hello world"`.
> - A changed env file does nothing to a container that already exists. Re-create the container.
> - Environment variables are visible in `docker inspect`. Do not treat them as a safe place for secrets.
