# Log emitter app

A tiny service that pretends to be a running todo API. It emits a log line every 5 seconds (mostly mundane request logs, with the occasional error and slow query mixed in). Used in the **cloud CLIs / log reading** session of Day 2 of the Metycle workshop.

The point isn't the app — it's the logs. Participants attach to the container with `docker logs`, treat that like a real cloud log CLI (`fly logs`, `kubectl logs`, `gcloud logging read`), and use their agent to investigate what's going wrong inside the noise.

## Prerequisites

- Docker Desktop (or any Docker daemon) running locally.
- That's it. No node, no npm install — Docker handles it.

## Quickstart

```bash
./run.sh start          # build the image and start the container
./run.sh logs           # follow the live log stream (Ctrl-C to detach)
./run.sh stop           # clean up
```

`./run.sh help` lists every command.

## What's in the logs

Roughly one line every 5 seconds. The mix is:

- normal request lines: `GET /todos 200 14ms`, `POST /todos 201 35ms`, etc.
- worker heartbeats and DB pool stats
- the occasional 401 / 400
- a small number of "interesting" lines that you (or your agent) are supposed to find

The emit interval is configurable via the `EMIT_INTERVAL_MS` env var if you want a faster stream during a demo:

```bash
docker run -d --name todo-log-emitter -e EMIT_INTERVAL_MS=1000 todo-log-emitter
```

## Workshop exercise (30 min)

1. **Start the service** — `./run.sh start`.
2. **Let it run for ~3 minutes** so there's enough log volume.
3. **Dump the logs** — `./run.sh dump logs.txt`.
4. **Hand the file to your agent** and ask, with no other context:
   *"This is the recent log output of our todo API. What's wrong with this service?"*
5. **Form your own hypothesis** in parallel using the helper commands:
   - `./run.sh errors`
   - `./run.sh slow`
   - `./run.sh by-status`
6. **Compare.** Did the agent latch onto the loudest signal? Did it find the quieter pattern? Did it ask for more data, or did it leap straight to a fix?

The debrief is the whole point of the exercise — bring what you found back to the group.

## Files

```
log emitter app/
├── Dockerfile
├── package.json
├── README.md
├── INSTRUCTOR_NOTES.md     # spoilers — do not read before the exercise
├── run.sh
└── src/
    └── emitter.js
```
