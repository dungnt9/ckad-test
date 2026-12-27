#!/bin/bash
# Inner Docker daemon + web terminal + proxy to the exam server (which only binds loopback).
dockerd-entrypoint.sh dockerd >/var/log/dockerd.log 2>&1 &
socat TCP-LISTEN:9091,fork,reuseaddr TCP:localhost:9090 &
# -O rejects WebSocket connections coming from other websites
ttyd --port 7682 --writable -O --cwd /opt/ckad-dojo bash &
trap 'kill $(jobs -p) 2>/dev/null; wait; exit 0' TERM INT
wait
