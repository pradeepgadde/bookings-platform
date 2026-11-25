// db.js — lazy PostgreSQL access. Nothing connects until the first query,
// so the API starts (and answers /health) even when no database exists yet.
const { Pool } = require('pg');
const config = require('./config');

let pool = null;
let schemaReady = false;

function getPool() {
  if (!config.db.host) {
    throw new Error('DB_HOST is not set — no database configured');
  }
  if (!pool) {
    pool = new Pool({
      host: config.db.host,
      port: config.db.port,
      user: config.db.user,
      database: config.db.database,
      password: config.db.password,
      max: 5,
      connectionTimeoutMillis: 3000,
    });
    pool.on('error', () => { /* idle client error: next query reconnects */ });
  }
  return pool;
}

async function ensureSchema() {
  if (schemaReady) return;
  await getPool().query(`CREATE TABLE IF NOT EXISTS bookings (
    id SERIAL PRIMARY KEY,
    guest_name TEXT NOT NULL,
    room TEXT NOT NULL,
    nights INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
  )`);
  schemaReady = true;
}

async function ping() {
  await getPool().query('SELECT 1');
}

async function listBookings() {
  await ensureSchema();
  const { rows } = await getPool().query(
    'SELECT id, guest_name, room, nights FROM bookings ORDER BY id');
  return rows;
}

async function addBooking(guestName, room, nights) {
  await ensureSchema();
  const { rows } = await getPool().query(
    'INSERT INTO bookings (guest_name, room, nights) VALUES ($1, $2, $3) RETURNING id, guest_name, room, nights',
    [guestName, room, nights]);
  return rows[0];
}

module.exports = { ping, listBookings, addBooking };
