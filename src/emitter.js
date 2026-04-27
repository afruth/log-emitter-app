const intervalMs = Number(process.env.EMIT_INTERVAL_MS || 5000);

const normal = [
  () => `GET /todos 200 ${rand(8, 40)}ms`,
  () => `GET /todos 200 ${rand(8, 40)}ms`,
  () => `GET /todos 200 ${rand(8, 40)}ms`,
  () => `POST /todos 201 ${rand(20, 60)}ms`,
  () => `PATCH /todos/${randId()} 200 ${rand(15, 50)}ms`,
  () => `DELETE /todos/${randId()} 204 ${rand(10, 30)}ms`,
  () => `GET /healthz 200 1ms`,
  () => `INFO worker heartbeat ok`,
  () => `GET /todos 401 unauthorized`,
  () => `POST /todos 400 validation_failed: title required`,
  () => `INFO db pool size=8 idle=6 waiting=0`,
];

let tick = 0;

function ts() {
  return new Date().toISOString();
}
function rand(a, b) {
  return Math.floor(Math.random() * (b - a + 1)) + a;
}
function randId() {
  return rand(1, 200);
}
function log(line) {
  console.log(`${ts()} ${line}`);
}

function emit() {
  tick++;

  if (tick % 25 === 0) {
    const evenId = rand(1, 100) * 2;
    log(`GET /todos/${evenId} 200 ${rand(2200, 3500)}ms`);
    return;
  }

  if (tick % 12 === 0) {
    log(`ERROR GET /todos/${rand(1, 200)} 500 unhandled_exception`);
    console.log(`  TypeError: Cannot read properties of undefined (reading 'title')`);
    console.log(`    at getTodo (/app/src/routes/todos.js:42:18)`);
    console.log(`    at Layer.handle [as handle_request] (/app/node_modules/express/lib/router/layer.js:95:5)`);
    console.log(`    at next (/app/node_modules/express/lib/router/route.js:144:13)`);
    return;
  }

  log(normal[rand(0, normal.length - 1)]());
}

log(`INFO log-emitter starting interval=${intervalMs}ms`);
emit();
setInterval(emit, intervalMs);
