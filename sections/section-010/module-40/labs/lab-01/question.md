# Configure Containers At Start

Docker Engine runs on this machine, and `student` can use `docker` without `sudo`. The file `/home/student/app-138-0401.env` holds the settings of an application.

1. Run `alpine:3.24.4` in the background in a container named `envcheck-138-0401` with the command `sleep infinity`. It must have every variable from `app-138-0401.env` and also `APP_REGION=eu-north`.
2. Run `busybox:1.37.0` in a container named `greeter-138-0401` with the command `echo hello-138-0401`.
3. Run `redis:8.8.4-alpine` in a container named `redis-version-138-0401` with its entrypoint replaced by `redis-server` and the command `--version`.
4. Run `nginx:1.30.8-alpine` in the background in a container named `limited-138-0401`, limited to 128 MiB of memory and half a CPU.

You are done when `envcheck-138-0401` and `limited-138-0401` run, and `greeter-138-0401` and `redis-version-138-0401` have exited with code 0 after printing their output.

Do not change `app-138-0401.env`, and keep all four containers.
