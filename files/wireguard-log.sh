#!/bin/bash

# WireGuard does not write handshake logs unless kernel debug is enabled.
# This script collects two streams:
# 1. Output of the wireguard container
# 2. Kernel messages from the WireGuard module

until docker inspect wireguard >/dev/null 2>&1; do
  sleep 1
done

docker logs --follow --tail 0 --timestamps wireguard &
container_log_pid=$!

journalctl -k -f -n 0 --no-pager -o short-iso | grep --line-buffered wireguard &
kernel_log_pid=$!

# If either stream stops, for example after a container restart,
# exit so systemd can start the collector again.
while kill -0 "$container_log_pid" 2>/dev/null && kill -0 "$kernel_log_pid" 2>/dev/null; do
  sleep 1
done

kill "$container_log_pid" "$kernel_log_pid" 2>/dev/null
exit 1
