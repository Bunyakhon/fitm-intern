// Explicit local-only deployment helper. Never imported by application startup.
const fs = require('node:fs');
const path = require('node:path');
require('dotenv').config({ path: path.join(__dirname, '../.env'), quiet: true });
const { Client } = require('pg');
const { databaseEnvironment } = require('../src/config/env');
const ROOT = path.resolve(__dirname, '../..');
async function connectLocal() {
  const c = databaseEnvironment();
  if (c.database !== 'intern_system' || c.port !== 5432 || !['postgres', '127.0.0.1', 'localhost', '::1'].includes(c.host)) throw Error('LOCAL_TARGET_REFUSED');
  // docker-compose.yml publishes this same local service at 127.0.0.1:5432.
  const client = new Client({ database: c.database, user: c.username, password: c.password,
    host: c.host === 'postgres' ? '127.0.0.1' : c.host, port: c.port, connectionTimeoutMillis: 4000 });
  await client.connect();
  const { rows: [target] } = await client.query("SELECT current_database() database,current_schema() schema,current_setting('server_version_num')::int version");
  if (target.database !== 'intern_system' || target.schema !== 'public' || target.version < 160000 || target.version >= 170000) { await client.end(); throw Error('LOCAL_TARGET_REFUSED'); }
  return client;
}
async function runFile(client, relative) {
  const allowed = /^(F05_REVIEW_ACTOR_(?:PREFLIGHT|FORWARD_PROPOSAL|POSTFLIGHT)|S20_WORK_LOCATION_(?:VERIFICATION|MIGRATION|POST_VERIFICATION)|S19_COMPANY_RECOMMENDATION_(?:VERIFICATION|MIGRATION|POST_VERIFICATION))_2026-11-29\.sql$/;
  if (!allowed.test(relative) && relative !== 'S19_REASON_UNICODE_FORWARD_FIX_2026-11-29.sql') throw Error('SQL_FILE_REFUSED');
  try {
    const results = await client.query(fs.readFileSync(path.join(ROOT, 'docs/database', relative), 'utf8'));
    return (Array.isArray(results) ? results : [results]).map(r => ({ command: r.command, rows: r.rows }));
  } catch (error) { await client.query('ROLLBACK'); throw error; }
}
async function main() {
  const client = await connectLocal();
  try {
    if (process.argv[2] === 'preflight') {
      await client.query('BEGIN TRANSACTION READ ONLY');
      for (const sql of [
        "SELECT current_database() database,current_schema() schema,current_setting('server_version_num') version",
        "SELECT table_name,column_name,data_type,is_nullable,column_default FROM information_schema.columns WHERE table_schema='public' AND table_name IN ('job_posting_reviews','coop_requests','coop_work_locations','company_recommendations') ORDER BY table_name,ordinal_position",
        "SELECT conrelid::regclass::text table_name,conname,convalidated,pg_get_constraintdef(oid,true) definition FROM pg_constraint WHERE conrelid IN (to_regclass('public.coop_requests'),to_regclass('public.job_posting_reviews')) ORDER BY conrelid,conname",
        "SELECT indexname,indexdef FROM pg_indexes WHERE schemaname='public' AND tablename='job_posting_reviews' ORDER BY indexname",
        "SELECT (SELECT count(*) FROM public.coop_requests) requests,(SELECT count(*) FROM public.job_posting_reviews) reviews,(SELECT count(*) FROM public.students) students,(SELECT count(*) FROM public.companies) companies,(SELECT count(*) FROM public.job_postings) jobs",
      ]) console.log(JSON.stringify((await client.query(sql)).rows));
      await client.query('COMMIT');
    } else console.log(JSON.stringify(await runFile(client, process.argv[2])));
  } finally { await client.end(); }
}
if (require.main === module) main().catch(error => { console.error(JSON.stringify({ error: error.code || error.name, table:error.table, constraint:error.constraint, message: error.code && error.code !== 'P0001' ? 'Database operation failed; transaction rolled back where open' : error.message })); process.exitCode = 1; });
module.exports = { connectLocal, runFile };
