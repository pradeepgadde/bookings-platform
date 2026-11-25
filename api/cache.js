// cache.js — optional Redis cache. If REDIS_HOST is empty or Redis is down,
// every call degrades to a cache miss instead of failing the request.
const { createClient } = require('redis');
const config = require('./config');

let client = null;
let connecting = null;

async function getClient() {
  if (!config.redis.host) return null;
  if (client && client.isReady) return client;
  if (!connecting) {
    const c = createClient({
      socket: { host: config.redis.host, port: config.redis.port, connectTimeout: 2500,
                reconnectStrategy: false },
    });
    c.on('error', () => {});
    connecting = c.connect().then(() => { client = c; return c; })
      .catch(() => null)
      .finally(() => { connecting = null; });
  }
  return connecting;
}

async function get(key) {
  try { const c = await getClient(); return c ? await c.get(key) : null; } catch { return null; }
}

async function set(key, value, ttlSeconds) {
  try { const c = await getClient(); if (c) await c.set(key, value, { EX: ttlSeconds }); } catch { /* ignore */ }
}

async function del(key) {
  try { const c = await getClient(); if (c) await c.del(key); } catch { /* ignore */ }
}

async function ping() {
  const c = await getClient();
  if (!c) throw new Error('cache not configured or unreachable');
  return c.ping();
}

module.exports = { get, set, del, ping };
