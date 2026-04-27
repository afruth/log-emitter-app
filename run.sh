#!/usr/bin/env bash
set -euo pipefail

IMAGE=todo-log-emitter
NAME=todo-log-emitter

cd "$(dirname "$0")"

cmd="${1:-help}"

case "$cmd" in
  build)
    docker build -t "$IMAGE" .
    ;;

  start)
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    docker build -t "$IMAGE" .
    docker run -d --name "$NAME" "$IMAGE"
    echo
    echo "Container '$NAME' is running."
    echo "Follow logs with:   ./run.sh logs"
    echo "Stop with:          ./run.sh stop"
    ;;

  stop)
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    echo "Stopped."
    ;;

  status)
    docker ps --filter "name=$NAME" --format "table {{.Names}}\t{{.Status}}\t{{.Image}}"
    ;;

  logs)
    docker logs -f "$NAME"
    ;;

  tail)
    docker logs --tail 50 "$NAME"
    ;;

  dump)
    out="${2:-logs.txt}"
    docker logs "$NAME" > "$out" 2>&1
    echo "Wrote $(wc -l < "$out") lines to $out"
    ;;

  errors)
    docker logs "$NAME" 2>&1 | grep -E "ERROR| 500 " || echo "(no errors yet)"
    ;;

  slow)
    docker logs "$NAME" 2>&1 \
      | awk '{
          for (i = 1; i <= NF; i++) {
            if ($i ~ /[0-9]+ms$/) {
              n = $i; sub(/ms$/, "", n);
              if (n + 0 > 1000) { print; next }
            }
          }
        }' \
      || true
    ;;

  by-status)
    docker logs "$NAME" 2>&1 | grep -oE ' [0-9]{3} ' | sort | uniq -c | sort -rn
    ;;

  shell)
    docker exec -it "$NAME" sh
    ;;

  help|*)
    cat <<EOF
Usage: ./run.sh <command>

Lifecycle
  build              build the docker image
  start              build + run the container in detached mode
  stop               kill and remove the container
  status             show whether the container is running

Reading logs (the cloud-CLI exercise)
  logs               follow logs live (Ctrl-C to detach)
  tail               last 50 lines, then exit
  dump [file]        write all logs to a file (default: logs.txt)

Quick assertions / queries (examples to show participants)
  errors             show every ERROR / 500 line
  slow               show every request slower than 1000ms
  by-status          histogram of HTTP status codes

Misc
  shell              shell into the running container
  help               this help

Typical exercise flow:
  1. ./run.sh start
  2. wait ~3 minutes for enough log volume to build up
  3. ./run.sh dump logs.txt
  4. give logs.txt to your agent and ask: "what's wrong with this service?"
  5. compare your hand-rolled assertions (./run.sh errors / slow / by-status)
     with what the agent reported.
EOF
    ;;
esac
