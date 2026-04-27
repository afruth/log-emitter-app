# Instructor notes — log emitter exercise

**Spoilers below.** Don't share this file with participants before the debrief.

## Seeded bugs

Two issues are baked into the log stream. They fire on a fixed cadence so you can predict them during a live demo.

### Bug 1 — loud, obvious: unhandled 500 with stack trace

Fires every **12th tick** (every 60s at the default 5s interval).

```
ERROR GET /todos/<id> 500 unhandled_exception
  TypeError: Cannot read properties of undefined (reading 'title')
    at getTodo (/app/src/routes/todos.js:42:18)
    ...
```

This is the bug almost every agent will find first. It's loud, has a stack trace, and the file/line look like a real fix target. A good agent will name the line and propose adding a null check. A great agent will ask "is this every request, or only some?" — because the cadence (one in twelve) is a hint that there's a *condition* triggering it, not a uniformly broken endpoint.

### Bug 2 — quieter, the real prize: slow query on even IDs

Fires every **25th tick** (every 125s at the default 5s interval — i.e. roughly every 2 minutes). The 25-not-24 is deliberate: 24 collides with the every-12-ticks ERROR cadence, so we'd silently lose the slow-query event on every 24th tick.

```
GET /todos/<even-id> 200 2400ms
```

Two things make this hard:

- the request is **200, not 5xx** — most agents filter for errors and miss it entirely
- the slow ones are **always even IDs** — the pattern is only visible if you look across multiple slow lines, not just one

The "right" agent answer is: *there's a latency cliff for even-numbered todo IDs, suggesting something like a misrouted index, a sharded lookup, or a cache that only warms for odd keys.* The point isn't the fix — the point is that the agent had to compare data points to see it.

## Suggested debrief questions

After 20 min of hands-on, gather everyone and ask:

1. **What did your agent flag first?** (Almost everyone will say the 500.)
2. **Did anyone's agent find the slow-query pattern?** If yes, what prompt got it there?
3. **Did the agent ask for more data, or did it jump to a fix?** This is the discipline beat — the same discipline as Day 1 Topic 6 (silent failures, wrong context).
4. **What would you put in `CLAUDE.md` to help an agent investigate logs *next time*?** (Bridges into the next session — Topic 12, Writing technical documentation for agents.)

## Failure modes to watch for during the live session

- **Docker not installed / daemon not running on a participant's laptop** — pair them with someone who has it. Don't burn 15 min troubleshooting Docker Desktop.
- **Conference wifi flaky** — the build needs to pull `node:20-alpine` once. Pre-build the image on every laptop the night before, or share a tarball: `docker save todo-log-emitter | gzip > emitter.tar.gz`, then `gunzip -c emitter.tar.gz | docker load`.
- **Three minutes feels like nothing** — start the container during the previous break so logs are already accumulating when the session begins.
- **Agent latches onto the framing** ("you said this is a todo API, so the 500 must be the bug") — that's a real lesson on how prompt context biases the agent. Worth surfacing in debrief.

## Tuning

- Crank `EMIT_INTERVAL_MS=1000` if you want bugs to surface every 12s / 24s instead of every 1m / 2m. Useful for a demo, less realistic for the exercise.
- To add a third bug, edit `src/emitter.js` — the pattern is a `tick % N === 0` branch at the top of `emit()`.
