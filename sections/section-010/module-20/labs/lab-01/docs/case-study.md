---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine with Docker Engine 29.10.1. You are logged in as `student`, who is in the `docker` group. Five containers run on the default bridge network: a Python application that writes a log line every few seconds, a Redis server, and three busybox workers limited to half a CPU each. The token in the application's log is new for every lab start.
