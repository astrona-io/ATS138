# Read Container Logs

A program in a container writes messages, as any program does: startup lines, requests, warnings and errors. When the container runs in the background, those messages do not appear anywhere you can see. The logs are the first place to look when a container does not do what you expect. This part shows where the messages go and how to read them.

## Where the output goes

A program writes text to two output streams: standard output (stdout) for normal output, and standard error (stderr) for errors and warnings. In a container, `dockerd` captures both streams of the main process. With the default logging driver, `json-file`, it stores every line in a file on the host, with a time stamp. `docker logs` asks `dockerd` for those lines.

![Diagram: the main process writes stdout and stderr, dockerd stores them, and docker logs reads them back](images/container-logs.svg)

To see it, start a small Python program in the background. It prints a token, a warning on stderr, and then one line every two seconds. `-u` makes Python write each line at once instead of holding it in a buffer:

```sh
docker run -d --name api-138-0201 python:3.14.10-slim python -u -c "
import time, sys
print('startup token: k7f2q9', flush=True)
print('warning: cache is cold', file=sys.stderr, flush=True)
n = 0
while True:
    n += 1
    print(f'request {n} served', flush=True)
    time.sleep(2)
"
```

Wait a few seconds, then read everything the container wrote:

```sh
docker logs api-138-0201
```

```text
startup token: k7f2q9
request 1 served
warning: cache is cold
request 2 served
request 3 served
request 4 served
```

Both streams appear, mixed. The warning shows up after the first request line even though the program wrote it first: `dockerd` reads the two streams separately, so their order is not exact. `docker logs` also sends each line back to the stream it came from, so `docker logs api-138-0201 2>/dev/null` shows only the stdout lines.

## Read only the lines you need

A server that runs for days writes thousands of lines. `--tail` prints only the last lines:

```sh
docker logs --tail 2 api-138-0201
```

```text
request 3 served
request 4 served
```

`-t` adds the time stamp that `dockerd` stored with each line, in Coordinated Universal Time (UTC):

```sh
docker logs -t --tail 2 api-138-0201
```

```text
2026-12-01T11:52:11.732369486Z request 3 served
2026-12-01T11:52:13.732566665Z request 4 served
```

`--since` takes a time or a duration and prints only newer lines. `docker logs --since 3s api-138-0201` printed the two lines of the last three seconds, and `--since 10m` gives the last ten minutes.

## Follow the logs

While you test a change, you want to see new lines as they arrive. `-f` (follow) keeps the command running and prints each new line. Stop it with Ctrl+C; that stops only `docker logs`, never the container:

```sh
docker logs -f --tail 1 api-138-0201
```

```text
request 4 served
request 5 served
request 6 served
request 7 served
```

The command printed the last line and then one more line every two seconds until it was stopped.

## Logs of a container that ended

`dockerd` keeps the log file as long as the container exists. That is why `docker logs` works on an exited container, and why it is the first command to run when a container ends right after it starts. The error that ended it is usually in the last lines. When you remove the container with `docker rm`, its log file goes with it.

Keep `api-138-0201` running; the next part runs commands inside it. You can now read what a container writes. What the logs cannot show is the state inside the container: its files and its processes.

## Common pitfalls

> [!WARNING]
> - `docker logs` shows only what the main process writes to stdout and stderr. A program that writes its log to a file inside the container shows nothing here.
> - Python and other languages buffer stdout when it is not a terminal. Without `-u` or `flush=True`, lines may appear late or only when the program ends.
> - Ctrl+C in `docker logs -f` stops the log reader. In `docker run` without `-d`, the same key stops the container.
> - Removing a container deletes its logs. Read them before `docker rm`.
