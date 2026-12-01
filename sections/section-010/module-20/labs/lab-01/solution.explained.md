---
title: Why Each Step Works
order: 1
summary: Which Docker component answers each command, and why the file and the stop must happen the way they do.
---

# Why Each Step Works

**`docker logs` and `sed`.** `dockerd` stored every line the Python program wrote to standard output. `docker logs` prints them from the start, so the token line is always there, even after hours. `sed -n 's/^startup token: //p'` removes the words before the token and prints only lines that matched, so the file holds one value.

**`docker exec ... sh -c`.** `docker exec` starts a new process in the running container, which shares its file system. Without `sh -c`, the shell on the VM reads `>` and writes the file on the VM, not in the container. The check runs `cat /data/ready` inside the container, and it also checks that the container ID is still the original one.

**`docker inspect` with `range`.** The address lives in `NetworkSettings.Networks.<network>.IPAddress`. `range` loops over the networks, and the container has only one, so one address is printed.

**`docker stats --no-stream`.** The kernel counts CPU time per container, and `dockerd` turns the count into a percentage. The busy loop reaches about 50% because of `--cpus 0.5`; the sleeping workers stay at 0%. `docker stop` ends the loop; the check wants that worker exited and the other two running.
