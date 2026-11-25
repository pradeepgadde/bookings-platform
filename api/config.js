// config.js — every tunable the API reads, in one place.
// LAB 8 STARTER (the Lab 2-7 version): the database password comes ONLY from the
// DB_PASSWORD environment variable, so anyone who can run `docker inspect` can read it.
//
// YOUR TASK (Lab 8, Part 2): read the password from a mounted secret file first
// (/run/secrets/db_password in Swarm, or whatever path DB_PASSWORD_FILE names),
// and fall back to DB_PASSWORD only when no such file exists.
const fs = require('fs');   // needed for the secret-file read

// TODO (Lab 8): write readSecret(fileVar, envVar, defaultPath) that
//   1. takes the path from process.env[fileVar], or defaultPath when that is unset
//   2. if the file exists, returns
//        { value: <file contents with .trim() applied>, source: `file:${path}` }
//      (.trim() removes the trailing newline that `echo` adds to the secret)
//   3. otherwise, if process.env[envVar] is set, returns
//        { value: process.env[envVar], source: `env:${envVar}` }
//   4. otherwise returns { value: '', source: 'none' }
// Wrap the file read in try/catch so an unreadable file falls through to the env.
//
// TODO (Lab 8): then replace the three lines below with
//   const dbPassword = readSecret('DB_PASSWORD_FILE', 'DB_PASSWORD', '/run/secrets/db_password');
function readSecret(fileVar, envVar, defaultPath) {
  const path = process.env[fileVar] || defaultPath;
  try {
    if (path && fs.existsSync(path)) {
      return { value: fs.readFileSync(path, 'utf8').trim(), source: `file:${path}` };
    }
  } catch (err) { /* unreadable file: fall through to the environment */ }
  if (process.env[envVar]) return { value: process.env[envVar], source: `env:${envVar}` };
  return { value: '', source: 'none' };
}
const dbPassword = readSecret('DB_PASSWORD_FILE', 'DB_PASSWORD', '/run/secrets/db_password');
module.exports = {
  port: parseInt(process.env.PORT || '3000', 10),
  version: process.env.APP_VERSION || '1.0.0',
  logLevel: (process.env.LOG_LEVEL || 'info').toLowerCase(),
  cacheTtl: parseInt(process.env.CACHE_TTL || '30', 10),
  db: {
    host: process.env.DB_HOST || '',
    port: parseInt(process.env.DB_PORT || '5432', 10),
    user: process.env.DB_USER || 'bookings',
    database: process.env.DB_NAME || 'bookings',
    password: dbPassword.value,
    passwordSource: dbPassword.source,
  },
  redis: {
    host: process.env.REDIS_HOST || '',
    port: parseInt(process.env.REDIS_PORT || '6379', 10),
  },
};
