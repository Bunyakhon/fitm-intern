// USER-RUN maintenance only; never imported by application startup.
// Capture writes a private manifest; verify-reset writes readiness; database access is SELECT/locks only.
// Only explicit delete mode unlinks files from a reviewed manifest with a verified DB receipt.
// No schema changes, DML, backups, recursive deletion, migrations or application models.
const fs = require('node:fs/promises');
const constants = require('node:fs').constants;
const path = require('node:path');
const crypto = require('node:crypto');
require('dotenv').config({ quiet: true });
const { Client } = require('pg');
const { STORAGE_ROOT } = require('../../../src/config/storage');
const policy = require('./policy.json');
const tables = [...policy.preserve, ...Object.keys(policy.targeted), ...policy.deleteAll].sort();
const sha = bytes => crypto.createHash('sha256').update(bytes).digest('hex');
const fail = code => { throw Object.assign(new Error(code), { safeCode: code }); };
const check = (condition, code) => { if (!condition) fail(code); };
const quote = value => '"' + value.replace(/"/g, '""') + '"';
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const mode = process.argv[2];
function argument(name) { const at = process.argv.indexOf('--' + name); return at < 0 ? null : process.argv[at + 1]; }
const expectedRoot = argument('expected-root');
const reviewed = argument('reviewed-manifest-sha256');
const root = path.resolve(STORAGE_ROOT);
const privateFolder = path.join(root, '.selective-reset-20261205');
const manifestFile = path.join(privateFolder, 'manifest.json');
const evidenceDirectory = path.resolve(__dirname, '../../../.selective-reset-private');
const bundleNames = ['00_snapshot.sql', '01_preflight.sql', '02_selective_reset.sql', '03_postflight.sql',
  'Invoke-SelectiveReset.ps1', 'policy.json', 'storage.cjs'];
// JSON objects may be reordered by PowerShell serialization; arrays remain ordered.
const canonical = value => Array.isArray(value) ? value.map(canonical)
  : value && typeof value === 'object' ? Object.fromEntries(Object.keys(value).sort().map(k => [k, canonical(value[k])])) : value;
const same = (a, b) => JSON.stringify(canonical(a)) === JSON.stringify(canonical(b));
let client, unlinked = 0;
async function bundleHashes() {
  const hashes = {};
  for (const name of bundleNames) hashes[name] = sha(await fs.readFile(path.join(__dirname, name)));
  return hashes;
}
// Evidence lives on the host backend bind, NOT in the image or anonymous node_modules volume.
async function evidencePath(name) {
  check(/^[a-z-]+\.json$/.test(name), 'INVALID_EVIDENCE_NAME');
  let current = path.parse(evidenceDirectory).root;
  for (const part of evidenceDirectory.slice(current.length).split(path.sep)) {
    current = path.join(current, part);
    const stat = await fs.lstat(current);
    check(stat.isDirectory() && !stat.isSymbolicLink() && await fs.realpath(current) === current, 'EVIDENCE_DIRECTORY_UNSAFE');
  }
  return path.join(evidenceDirectory, name);
}
async function readEvidence(name) {
  const file = await evidencePath(name), stat = await fs.lstat(file);
  check(stat.isFile() && !stat.isSymbolicLink() && stat.nlink === 1 && stat.size < 5e6, 'EVIDENCE_FILE_UNSAFE');
  const handle = await fs.open(file, constants.O_RDONLY | constants.O_NOFOLLOW);
  try {
    const opened = await handle.stat();
    check(opened.isFile() && opened.nlink === 1 && opened.ino === stat.ino && opened.dev === stat.dev, 'EVIDENCE_FILE_CHANGED');
    const bytes = await handle.readFile();
    return { value: JSON.parse(bytes), hash: sha(bytes) };
  } finally { await handle.close(); }
}
async function writeEvidence(name, value) {
  const handle = await fs.open(await evidencePath(name), 'wx', 0o600);
  try { await handle.writeFile(JSON.stringify(value) + '\n'); await handle.sync(); } finally { await handle.close(); }
}
async function intentFor(manifest, manifestHash) {
  const intent = await readEvidence('reset-intent.json');
  const v = intent.value;
  check(intent.hash === argument('intent-sha256') || ['dry-run', 'delete', 'postflight'].includes(mode), 'INTENT_HASH_MISMATCH');
  check(v.version === 1 && /^[0-9a-f]{32}$/.test(v.nonce) && v.database === policy.database && v.root === root
    && v.manifest_sha256 === manifestHash && v.catalog_md5 === manifest.catalog_md5
    && v.baseline_md5 === manifest.baseline_md5 && v.policy_sha256 === manifest.policy_sha256
    && same(v.bundle_hashes, manifest.bundle_hashes), 'INTENT_MANIFEST_MISMATCH');
  return intent;
}
function expectedAfter(manifest) {
  return Object.fromEntries(Object.entries(manifest.data).map(([table, before]) => [table, {
    ...before, ...(policy.deleteAll.includes(table) ? { count: 0, digest: 'd41d8cd98f00b204e9800998ecf8427e' }
      : policy.targeted[table] ? manifest.protected[table] : {})
  }]));
}
async function readinessFor(intent, manifest) {
  const ready = await readEvidence('maintenance-ready.json');
  check(ready.value.status === 'READY_FOR_SQL' && ready.value.intent_sha256 === intent.hash
    && ready.value.nonce === intent.value.nonce && ready.value.cluster === manifest.cluster
    && ready.value.manifest_sha256 === intent.value.manifest_sha256, 'NO_MATCHING_MAINTENANCE_READINESS');
  return ready;
}
async function safePath(relative, directory = false) {
  check(typeof relative === 'string' && relative.length > 0 && !relative.includes('\\') && !relative.includes('\0')
    && !path.isAbsolute(relative) && relative.split('/').every(p => p && p !== '.' && p !== '..'), 'UNSAFE_RELATIVE_PATH');
  const parts = relative.split('/'); let current = root;
  for (let i = 0; i < parts.length; i++) {
    current = path.join(current, parts[i]);
    const stat = await fs.lstat(current);
    check(!stat.isSymbolicLink(), 'SYMLINK_STOP');
    check(i === parts.length - 1 && !directory ? stat.isFile() : stat.isDirectory(), 'UNEXPECTED_FILE_TYPE');
    check(await fs.realpath(current) === current && path.relative(root, current) !== ''
      && !path.relative(root, current).startsWith('..' + path.sep), 'CANONICAL_PATH_STOP');
  }
  return current;
}
async function descriptor(relative) {
  check(relative !== 'keys' && !relative.startsWith('keys/'), 'PROTECTED_KEY_STORAGE');
  const absolute = await safePath(relative);
  const handle = await fs.open(absolute, constants.O_RDONLY | constants.O_NOFOLLOW);
  try {
    const stat = await handle.stat(); check(stat.isFile() && stat.nlink === 1, 'HARDLINK_OR_NONFILE_STOP');
    const hash = crypto.createHash('sha256');
    for await (const chunk of handle.createReadStream({ autoClose: false })) hash.update(chunk);
    return { path: relative, size: stat.size, sha256: hash.digest('hex'), device: String(stat.dev), inode: String(stat.ino) };
  } finally { await handle.close(); }
}
async function snapshot() {
  const text = (await fs.readFile(path.join(__dirname, '00_snapshot.sql'), 'utf8')).replace(/^\\gset\s*$/gm, ';');
  const results = await client.query(text);
  const catalog = results[0].rows[0].reset_catalog;
  const data = results[1].rows[0];
  const { rows: [digests] } = await client.query('SELECT md5($1::jsonb::text) catalog_md5,md5($2::jsonb::text) baseline_md5', [JSON.stringify(catalog), JSON.stringify(data.reset_data)]);
  return { ...digests, cluster: catalog.cluster, data: data.reset_data, protected: data.reset_protected };
}
function normalizedReference(value) {
  if (typeof value !== 'string') return null;
  if (value.startsWith(root + '/')) return value.slice(root.length + 1);
  if (/^(students|student-documents|co09|teachers|department-staff)\//.test(value)) return value;
  return null;
}
async function retainedReferences() {
  const references = new Set();
  for (const table of [...policy.preserve, ...Object.keys(policy.targeted)]) {
    const predicate = policy.targeted[table] ? 'WHERE (' + policy.targeted[table] + ') IS NOT TRUE' : '';
    // Only path-like strings leave PostgreSQL; never export account hashes/contact values.
    const { rows } = await client.query(`SELECT DISTINCT s.value #>> '{}' value FROM public.${quote(table)} t
      CROSS JOIN LATERAL jsonb_path_query(to_jsonb(t),'$.** ? (@.type() == "string")') s(value)
      ${predicate ? predicate + ' AND' : 'WHERE'} ((s.value #>> '{}') LIKE 'students/%' OR (s.value #>> '{}') LIKE 'student-documents/%' OR (s.value #>> '{}') LIKE 'co09/%'
      OR (s.value #>> '{}') LIKE 'teachers/%' OR (s.value #>> '{}') LIKE 'department-staff/%' OR starts_with(s.value #>> '{}',$1))`, [root + '/']);
    for (const row of rows) { const relative = normalizedReference(row.value); if (relative) references.add(relative); }
  }
  return references;
}
async function walk(relative, output) {
  await safePath(relative, true);
  for (const entry of await fs.readdir(path.join(root, relative), { withFileTypes: true })) {
    const child = relative + '/' + entry.name;
    check(!entry.isSymbolicLink(), 'SYMLINK_STOP');
    if (entry.isDirectory()) await walk(child, output);
    else { check(entry.isFile(), 'SPECIAL_FILE_STOP'); output.add(child); }
    check(output.size <= 100000, 'FILE_INVENTORY_LIMIT');
  }
}
async function inventory() {
  // No company uploader/namespace is currently defined by source. Do not guess ownership
  // of any unexpected root entry, including unreferenced/orphan company directories.
  // Protected keys/ is allowed at root only; never traverse, read or modify its contents.
  const allowedRoots = ['students', 'student-documents', 'co09', 'teachers', 'department-staff', 'keys', path.basename(privateFolder)];
  const rootEntries = await fs.readdir(root, { withFileTypes: true });
  check(rootEntries.every(e => allowedRoots.includes(e.name) && e.isDirectory() && !e.isSymbolicLink()), 'UNCLASSIFIED_STORAGE_ROOT_ENTRY');
  const targetIds = new Set((await client.query('SELECT id::text FROM public.students')).rows.map(r => r.id));
  const protectedIds = new Set((await client.query('SELECT id::text FROM public.teachers UNION SELECT id::text FROM public.department_staffs UNION SELECT id::text FROM public.super_admins')).rows.map(r => r.id));
  const references = await retainedReferences(), candidates = new Set(), retained = [], namespaces = [];
  for (const namespace of ['students', 'student-documents', 'co09']) {
    let entries;
    try { await safePath(namespace, true); entries = await fs.readdir(path.join(root, namespace), { withFileTypes: true }); }
    catch (error) { if (error.code === 'ENOENT') continue; throw error; }
    for (const entry of entries) {
      check(entry.isDirectory() && !entry.isSymbolicLink() && uuid.test(entry.name), 'UNCLASSIFIED_STUDENT_NAMESPACE_ENTRY');
      check(!protectedIds.has(entry.name), 'PERSONNEL_UUID_IN_STUDENT_NAMESPACE');
      const folder = namespace + '/' + entry.name;
      namespaces.push({ path: folder, ownership: targetIds.has(entry.name) ? 'current_student' : 'orphan_exclusive_student_namespace' });
      await walk(folder, candidates);
    }
  }
  // Current storage columns: any reference outside approved ownership namespaces blocks capture.
  const declared = await client.query(`SELECT storage_path path FROM public.student_files UNION ALL
    SELECT profile_image FROM public.students WHERE profile_image IS NOT NULL UNION ALL
    SELECT storage_path FROM public.student_consent_documents UNION ALL SELECT storage_path FROM public.coop_topic_documents
    UNION ALL SELECT storage_path FROM public.supervision_images`);
  const missing = [];
  for (const row of declared.rows) {
    if (!row.path) continue;
    const relative = normalizedReference(row.path);
    check(relative && /^(students|student-documents|co09)\/[0-9a-f-]{36}\//i.test(relative), 'UNCLASSIFIED_DATABASE_FILE_REFERENCE');
    if (!candidates.has(relative)) missing.push(relative);
  }
  // No current company-specific file column/uploader is defined. New ones require review.
  const { rows: unknownColumns } = await client.query(`SELECT table_name,column_name FROM information_schema.columns
    WHERE table_schema='public' AND table_name=ANY($1::text[]) AND column_name ~ '(storage_path|file_path|profile_image)$'
    AND (table_name,column_name) NOT IN (('students','profile_image'),('student_files','storage_path'),
      ('student_consent_documents','storage_path'),('coop_topic_documents','storage_path'),('supervision_images','storage_path'))`, [policy.deleteAll]);
  check(!unknownColumns.length, 'NEW_FILE_COLUMN_REQUIRES_REVIEW');
  // Detect storage references hidden in operational JSON/metadata as well as scalar columns.
  for (const table of policy.deleteAll) {
    const { rows } = await client.query(`SELECT DISTINCT s.value #>> '{}' value FROM public.${quote(table)} t
      CROSS JOIN LATERAL jsonb_path_query(to_jsonb(t),'$.** ? (@.type() == "string")') s(value)
      WHERE starts_with(s.value #>> '{}',$1) OR (s.value #>> '{}') ~ '^(students|student-documents|co09|companies)/'`, [root + '/']);
    for (const row of rows) {
      const relative = normalizedReference(row.value);
      check(relative && /^(students|student-documents|co09)\/[0-9a-f-]{36}\//i.test(relative), 'UNCLASSIFIED_METADATA_FILE_REFERENCE');
      if (!candidates.has(relative) && !missing.includes(relative)) missing.push(relative);
    }
  }
  const files = [];
  for (const relative of [...candidates].sort()) {
    if (references.has(relative)) { retained.push(relative); continue; }
    files.push(await descriptor(relative));
  }
  const protectedCandidates = new Set(references);
  for (const namespace of ['teachers', 'department-staff']) {
    try { await walk(namespace, protectedCandidates); } catch (e) { if (e.code !== 'ENOENT') throw e; }
  }
  const protectedFiles = [];
  for (const relative of [...protectedCandidates].sort()) {
    try { protectedFiles.push(await descriptor(relative)); } catch (e) { if (e.code !== 'ENOENT') throw e; }
  }
  return { student_ids: [...targetIds].sort(), namespaces: namespaces.sort((a, b) => a.path.localeCompare(b.path)),
    files, retained, missing: [...new Set(missing)].sort(), protected_files: protectedFiles };
}
async function main() {
  check(['inspect', 'capture', 'summary', 'verify-reset', 'reconcile', 'dry-run', 'delete', 'postflight'].includes(mode), 'MODE_REQUIRED');
  check(mode === 'summary' || process.argv.includes('--writers-stopped'), 'STOP_ALL_WRITERS_FIRST');
  check(process.platform === 'linux' && expectedRoot && path.resolve(expectedRoot) === root, 'EXPLICIT_RUNTIME_ROOT_REQUIRED');
  check((await fs.lstat(root)).isDirectory() && !(await fs.lstat(root)).isSymbolicLink() && await fs.realpath(root) === root, 'ROOT_SYMLINK_OR_CANONICAL_MISMATCH');
  check(process.env.DB_NAME === policy.database, 'DATABASE_NAME_MISMATCH');
  check(typeof process.env.DB_USER === 'string' && !!process.env.DB_USER && typeof process.env.DB_HOST === 'string'
    && !!process.env.DB_HOST, 'EXPLICIT_DATABASE_CONNECTION_REQUIRED');
  client = new Client({ host: process.env.DB_HOST, port: Number(process.env.DB_PORT || 5432), database: policy.database,
    user: process.env.DB_USER, password: process.env.DB_PASSWORD, connectionTimeoutMillis: 5000, application_name: 'fitm_selective_reset_storage' });
  await client.connect();
  // SHARE locks prevent table writers while references are inspected/unlinks occur.
  // This connection performs NO DML/DDL; READ ONLY cannot acquire these SHARE locks.
  await client.query('BEGIN');
  await client.query("SET LOCAL search_path=pg_catalog,public; SET LOCAL TIME ZONE 'UTC'; SET LOCAL datestyle='ISO,YMD'; SET LOCAL bytea_output='hex'; SET LOCAL extra_float_digits=3");
  await client.query("SET LOCAL lock_timeout='10s'; SET LOCAL statement_timeout='120s'; SET LOCAL idle_in_transaction_session_timeout='10min'");
  const { rows: [target] } = await client.query("SELECT current_database() db,current_setting('server_version_num')::int/10000 major");
  check(target.db === policy.database && target.major === 16, 'DATABASE_TARGET_MISMATCH');
  const { rows: actual } = await client.query("SELECT relname FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind IN('r','p','f') ORDER BY relname");
  check(JSON.stringify(actual.map(r => r.relname)) === JSON.stringify(tables), 'TABLE_INVENTORY_MISMATCH');
  await client.query('SELECT pg_advisory_xact_lock(63828020)');
  await client.query('LOCK TABLE ' + tables.map(t => 'public.' + quote(t)).join(',') + ' IN SHARE MODE');
  await client.query("SELECT set_config('fitm.reset_policy',$1,true)", [JSON.stringify(policy)]);
  const state = await snapshot();
  if (mode === 'inspect') {
    const inspected = await inventory();
    await client.query('COMMIT');
    console.log(JSON.stringify({ status: 'READ_ONLY_INSPECTION', script_directory: __dirname, storage_root: root,
      receipt_directory: evidenceDirectory, database: target.db, cluster: state.cluster, dependencies: 'pg/dotenv loaded',
      company_namespace: 'ABSENT_NO_COMPANY_UPLOADER_IN_REVIEWED_SOURCE', target_file_count: inspected.files.length,
      protected_file_count: inspected.protected_files.length, retained_shared: inspected.retained.length,
      missing_references: inspected.missing.length })); return;
  }
  if (mode === 'capture') {
    const captured = await inventory();
    await fs.mkdir(privateFolder, { mode: 0o700 }).catch(e => { if (e.code !== 'EEXIST') throw e; });
    await safePath(path.basename(privateFolder), true);
    const manifest = { version: 2, created_at: new Date().toISOString(), database: policy.database, root,
      policy_sha256: sha(await fs.readFile(path.join(__dirname, 'policy.json'))), bundle_hashes: await bundleHashes(), ...state, ...captured };
    const bytes = Buffer.from(JSON.stringify(manifest, null, 2) + '\n');
    const handle = await fs.open(manifestFile, 'wx', 0o600);
    try { await handle.writeFile(bytes); await handle.sync(); } finally { await handle.close(); }
    console.log(JSON.stringify({ status: 'MANIFEST_CAPTURED_REVIEW_REQUIRED', catalog_md5: state.catalog_md5,
      baseline_md5: state.baseline_md5, manifest_sha256: sha(bytes), file_count: captured.files.length,
      total_bytes: captured.files.reduce((sum, f) => sum + f.size, 0), retained_shared: captured.retained.length, missing_references: captured.missing.length }));
  } else {
    const bytes = await fs.readFile(await safePath(path.basename(privateFolder) + '/manifest.json'));
    const manifest = JSON.parse(bytes);
    check(manifest.version === 2 && manifest.root === root && manifest.database === policy.database
      && manifest.cluster === state.cluster && manifest.policy_sha256 === sha(await fs.readFile(path.join(__dirname, 'policy.json')))
      && same(manifest.bundle_hashes, await bundleHashes()), 'MANIFEST_CONTRACT_MISMATCH');
    if (mode === 'summary') {
      console.log(JSON.stringify({ catalog_md5: manifest.catalog_md5, baseline_md5: manifest.baseline_md5, manifest_sha256: sha(bytes),
        file_count: manifest.files.length, total_bytes: manifest.files.reduce((n, f) => n + f.size, 0), retained_shared: manifest.retained.length, missing_references: manifest.missing.length }));
    } else {
      check(reviewed && /^[0-9a-f]{64}$/.test(reviewed) && reviewed === sha(bytes), 'REVIEWED_MANIFEST_HASH_REQUIRED');
      const intent = await intentFor(manifest, sha(bytes));
      if (mode === 'verify-reset') {
        const entries = await fs.readdir(evidenceDirectory);
        check(entries.every(n => ['preflight.json', 'reset-intent.json'].includes(n)), 'EXISTING_RESET_EVIDENCE_RECONCILE_FIRST');
        check(argument('catalog-md5') === manifest.catalog_md5 && argument('baseline-md5') === manifest.baseline_md5
          && state.catalog_md5 === manifest.catalog_md5 && state.baseline_md5 === manifest.baseline_md5
          && same(state.data, manifest.data) && same(state.protected, manifest.protected), 'DATABASE_BASELINE_DRIFT');
        const current = await inventory();
        for (const key of ['student_ids', 'namespaces', 'files', 'retained', 'missing', 'protected_files']) {
          check(same(current[key], manifest[key]), 'STORAGE_CHANGED_SINCE_CAPTURE');
        }
        // Exclusive creation + actual write/fsync here proves maintenance-container write access.
        // The wrapper must read this exact nonce/hash back from the Windows bind before SQL.
        await writeEvidence('maintenance-ready.json', { version: 1, status: 'READY_FOR_SQL', nonce: intent.value.nonce,
          intent_sha256: intent.hash, manifest_sha256: sha(bytes), cluster: state.cluster,
          catalog_md5: state.catalog_md5, baseline_md5: state.baseline_md5, root, database: policy.database });
        console.log('FITM_MAINTENANCE_READY');
        await client.query('COMMIT'); return;
      }
      const readiness = await readinessFor(intent, manifest);
      if (mode === 'reconcile') {
        check(state.catalog_md5 === manifest.catalog_md5 && same(state.protected, manifest.protected), 'RECONCILIATION_PROTECTED_OR_CATALOG_DRIFT');
        check(same(state.data, expectedAfter(manifest)), state.baseline_md5 === manifest.baseline_md5
          ? 'BASELINE_UNCHANGED_NO_RECOVERY_RECEIPT' : 'RECONCILIATION_POSTSTATE_MISMATCH');
        const entries = await fs.readdir(evidenceDirectory);
        check(!entries.includes('reset-receipt.json'), 'COMPLETED_RECEIPT_EXISTS_PRESERVE_IT');
        // SELECT/locks only. Certifies exact present state; does not infer who committed SQL.
        const recovered = { version: 1, status: 'COMMITTED_AND_POSTFLIGHT_VERIFIED', evidence: 'RECONCILED_DATABASE_POSTSTATE',
          database: policy.database, root, cluster: state.cluster, catalog_md5: state.catalog_md5,
          baseline_md5: manifest.baseline_md5, manifest_sha256: reviewed, intent_sha256: intent.hash,
          readiness_sha256: readiness.hash, protected: state.protected, after: state.data };
        await client.query('COMMIT');
        console.log('FITM_RECOVERY_RECEIPT:' + JSON.stringify(recovered)); return;
      }
      const { value: receipt } = await readEvidence('reset-receipt.json');
      check(receipt.version === 1 && receipt.status === 'COMMITTED_AND_POSTFLIGHT_VERIFIED' && receipt.database === policy.database
        && receipt.intent_sha256 === intent.hash && receipt.readiness_sha256 === readiness.hash
        && receipt.cluster === state.cluster && receipt.root === root
        && receipt.manifest_sha256 === reviewed && receipt.baseline_md5 === manifest.baseline_md5
        && receipt.catalog_md5 === manifest.catalog_md5 && state.catalog_md5 === manifest.catalog_md5
        && same(state.protected, receipt.protected)
        && same(state.protected, manifest.protected)
        && same(state.data, receipt.after)
        && same(state.data, expectedAfter(manifest)), 'NO_MATCHING_COMMIT_RECEIPT_OR_DATABASE_DRIFT');
      check(policy.deleteAll.every(t => Number(state.data[t].count) === 0), 'TARGET_ROWS_REMAIN');
      const references = await retainedReferences();
      const currentInventory = await inventory();
      const listed = new Set(manifest.files.map(file => file.path));
      check(currentInventory.files.every(file => listed.has(file.path)), 'NEW_FILES_NOT_IN_REVIEWED_MANIFEST');
      for (const file of manifest.protected_files) {
        check(JSON.stringify(await descriptor(file.path)) === JSON.stringify(file), 'PROTECTED_FILE_CHANGED');
      }
      let found = 0, alreadyMissing = 0, deleted = 0, totalBytes = 0;
      // Validate the complete plan before the first unlink; revalidate each file immediately before unlink too.
      const checked = [];
      for (const file of manifest.files) {
        check(/^(students|student-documents|co09)\/[0-9a-f-]{36}\//i.test(file.path) && !references.has(file.path), 'OWNERSHIP_OR_RETAINED_REFERENCE_STOP');
        let current;
        try { current = await descriptor(file.path); } catch (e) { if (e.code === 'ENOENT') { alreadyMissing++; continue; } throw e; }
        check(JSON.stringify(current) === JSON.stringify(file), 'FILE_CHANGED_SINCE_CAPTURE');
        checked.push(file); found++; totalBytes += file.size;
      }
      if (mode === 'postflight') check(found === 0, 'MANIFEST_FILES_REMAIN');
      if (mode === 'delete') {
        for (const file of checked) {
          check(JSON.stringify(await descriptor(file.path)) === JSON.stringify(file), 'FILE_CHANGED_BEFORE_UNLINK');
          await fs.unlink(await safePath(file.path)); deleted++; unlinked++;
        }
      }
      console.log(JSON.stringify({ status: mode.toUpperCase(), file_count: found, total_bytes: totalBytes, deleted,
        already_missing: alreadyMissing, retained_shared: manifest.retained.length, missing_at_capture: manifest.missing.length }));
    }
  }
  await client.query('COMMIT');
}
main().catch(error => { console.error(JSON.stringify({ status: 'STOP', code: error.safeCode || 'INSPECTION_OR_CLEANUP_FAILED', deleted: unlinked,
  note: 'Filesystem unlinks cannot roll back. Keep writers stopped; never rerun database Reset blindly. Resume storage cleanup only with the same reviewed manifest and verified receipt.' })); process.exitCode = 1; })
  .finally(async () => { if (client) { await client.query('ROLLBACK').catch(() => {}); await client.end().catch(() => {}); } });
