# Inspect A Running Application

Docker Engine runs on this machine, and `student` can use `docker` without `sudo`. Five containers run: the Python application `api-138-0201`, the Redis server `db-138-0201`, and three workers `worker-a-138-0201`, `worker-b-138-0201` and `worker-c-138-0201`. One of the workers uses far more CPU than the others.

1. The application printed a startup token in its first log line, `startup token: <token>`. Write only the token to `/home/student/token-138-0201.txt`.
2. Inside the running `api-138-0201` container, create the file `/data/ready` that holds `ok`.
3. Write the IP address of `db-138-0201` to `/home/student/db-ip-138-0201.txt`.
4. Stop the worker that uses the most CPU. The other two workers keep running.

You are done when both files hold one value each, `docker exec api-138-0201 cat /data/ready` prints `ok`, and only the busy worker has exited.

Do not stop, restart or re-create `api-138-0201` or `db-138-0201`.
