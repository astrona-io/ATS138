---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**The whole log line in the token file.** `startup token: 3fa91c0e` is not the token. The check `token-saved` compares the file with the token only. Leading and trailing spaces and a final newline are fine.

**`docker exec api-138-0201 echo ok > /data/ready`.** The VM's shell handles `>`, so it tries to write `/data/ready` on the VM and fails or writes the wrong file. Use `sh -c '...'`.

**Restarting `api-138-0201` to make it pick up the file.** Not needed, and `docker rm -f` with a new `docker run` makes a container with a new ID, which the check `ready-file` rejects. A new container also prints a different token.

**`{{.NetworkSettings.IPAddress}}`.** Docker Engine 29 has no such field, so the command fails and the file stays empty. Use the `range` template.

**Stopping all three workers.** The check `busy-stopped` wants the two idle workers still running. Start them again with `docker start`.
