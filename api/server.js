// server.js — Bookings Platform API.
// Routes are served both at / and under /api so the same image works behind
// the web tier's proxy, behind a path-based Ingress, and when called directly.
const express = require('express');
const os = require('os');
const config = require('./config');
const db = require('./db');
const cache = require('./cache');

const MESSAGE = 'Bookings API v2 - rolled out by Swarm';
const LEVELS = { debug: 10, info: 20, warn: 30, error: 40 };

function log(level, msg, extra = {}) {
  if (LEVELS[level] < (LEVELS[config.logLevel] || 20)) return;
  console.log(JSON.stringify({ level, service: 'bookings-api', host: os.hostname(), msg, ...extra }));
}

const metrics = { requests: 0, bookingsCreated: 0, errors: 0 };
const started = Date.now();

const app = express();
app.use(express.json());
app.use((req, res, next) => {
  metrics.requests += 1;
  res.on('finish', () => log('info', `${req.method} ${req.originalUrl}`, { status: res.statusCode }));
  next();
});

const r = express.Router();

r.get('/health', (req, res) => res.json({ status: 'ok' }));

r.get('/ready', async (req, res) => {
  try { await db.ping(); res.json({ ready: true }); }
  catch (err) { res.status(503).json({ ready: false, reason: err.message }); }
});

r.get('/version', (req, res) => res.json({
  service: 'bookings-api', version: config.version, message: MESSAGE,
  host: os.hostname(), uid: process.getuid ? process.getuid() : null,
}));

r.get('/config', (req, res) => res.json({
  port: config.port, logLevel: config.logLevel, cacheTtl: config.cacheTtl,
  dbHost: config.db.host || null, redisHost: config.redis.host || null,
  dbPasswordSource: config.db.passwordSource,   // shows WHERE the secret came from, never its value
}));

r.get('/bookings', async (req, res) => {
  try {
    const cached = await cache.get('bookings:all');
    if (cached) return res.set('X-Cache', 'HIT').json(JSON.parse(cached));
    const rows = await db.listBookings();
    await cache.set('bookings:all', JSON.stringify(rows), config.cacheTtl);
    res.set('X-Cache', 'MISS').json(rows);
  } catch (err) {
    metrics.errors += 1;
    log('error', 'list failed', { error: err.message });
    res.status(503).json({ error: err.message });
  }
});

r.post('/bookings', async (req, res) => {
  const { guest_name: guestName, room, nights = 1 } = req.body || {};
  if (!guestName || !room) return res.status(400).json({ error: 'guest_name and room are required' });
  try {
    const row = await db.addBooking(String(guestName), String(room), parseInt(nights, 10) || 1);
    await cache.del('bookings:all');
    metrics.bookingsCreated += 1;
    log('info', 'booking created', { id: row.id });
    res.status(201).json(row);
  } catch (err) {
    metrics.errors += 1;
    log('error', 'insert failed', { error: err.message });
    res.status(503).json({ error: err.message });
  }
});

r.get('/cache-ping', async (req, res) => {
  try { res.json({ cache: await cache.ping() }); }
  catch (err) { res.status(503).json({ error: err.message }); }
});

r.get('/metrics', (req, res) => {
  res.type('text/plain; version=0.0.4').send([
    '# HELP bookings_http_requests_total HTTP requests served by the API.',
    '# TYPE bookings_http_requests_total counter',
    `bookings_http_requests_total ${metrics.requests}`,
    '# HELP bookings_created_total Bookings successfully created.',
    '# TYPE bookings_created_total counter',
    `bookings_created_total ${metrics.bookingsCreated}`,
    '# HELP bookings_errors_total Requests that failed with a server error.',
    '# TYPE bookings_errors_total counter',
    `bookings_errors_total ${metrics.errors}`,
    '# HELP bookings_uptime_seconds Seconds since the process started.',
    '# TYPE bookings_uptime_seconds gauge',
    `bookings_uptime_seconds ${Math.round((Date.now() - started) / 1000)}`,
    '',
  ].join('\n'));
});

app.use('/api', r);
app.use('/', r);

const server = app.listen(config.port, () => log('info', `listening on ${config.port}`, { version: config.version }));
process.on('SIGTERM', () => { log('info', 'SIGTERM received, shutting down'); server.close(() => process.exit(0)); });
