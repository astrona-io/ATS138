# Manage The Lifecycle Of Containers

Docker Engine runs on this machine, and `student` can use `docker` without `sudo`. Three containers exist: `cache-138-0101` runs Redis, `job-138-0101` was created but never started, and `old-138-0101` ran once and exited.

1. Run the image `nginx:1.30.8-alpine` in the background in a container named `web-138-0101`.
2. Stop `cache-138-0101` without removing it.
3. Remove `old-138-0101`.
4. Start `job-138-0101`.

You are done when `docker ps -a` shows `web-138-0101` and `job-138-0101` as `Up`, `cache-138-0101` as `Exited`, and no `old-138-0101`.

Do not remove or re-create `cache-138-0101` or `job-138-0101`.
