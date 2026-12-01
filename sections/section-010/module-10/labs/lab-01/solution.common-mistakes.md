---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`docker run nginx:1.30.8-alpine -d --name web-138-0101`.** Docker treats `-d --name web-138-0101` as the command for nginx, and the container gets a random name. The check `web-running` finds no `web-138-0101`. Remove the extra container and put the options before the image name.

**A different nginx tag.** `docker run -d --name web-138-0101 nginx` pulls or uses `nginx:latest`. The check wants the image `nginx:1.30.8-alpine`. Remove the container with `docker rm -f web-138-0101` and run it again with the tag.

**`docker rm -f cache-138-0101`.** The task says stop, not remove. A removed container cannot be started again, and the check `cache-stopped` fails. The lab cannot bring the original back; start the lab again.

**`docker run --name job-138-0101 busybox:1.37.0 sleep 3600`.** The name is taken, so the command fails. If you removed `job-138-0101` first and then ran a new one, the check `job-running` sees a different container ID and fails.
