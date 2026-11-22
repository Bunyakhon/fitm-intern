// Explicit one-shot maintenance, never imported by app startup. No backup/export.
// Docker context/project/mounts and --expect-server must be inspected by the operator first.
const fs = require('node:fs/promises');
const fsSync = require('node:fs');
const path = require('node:path');
const { Client } = require('pg');
require('dotenv').config({ quiet: true });
const { databaseEnvironment } = require('../src/config/env');
const storage = require('../src/config/storage');
const quote = value => '"' + value.replace(/"/g, '""') + '"';
const tableSql = value => 'public.' + quote(value);
const log = value => console.log(JSON.stringify(value));
const stop = code => { throw Object.assign(new Error(code), { safeCode: code }); };
// Reviewed Student-owned models, including the aggregate registrar's profile tables.
// Everything outside this allowlist is retained, including jobs and reference catalogs.
const deletable = new Set(('students student_profiles student_addresses student_close_friends student_education_records student_training_records student_skills student_files coop_projects coop_project_links coop_project_advisor_requests coop_requests coop_request_reviews coop_request_delivery_methods coop_request_prerequisite_courses coop_request_academic_states coop_request_academic_history coop_documents coop_document_revisions company_responses company_response_history coop_topic_documents coop_topic_exams coop_topic_exam_committee_members coop_topic_exam_history mentors mentor_tokens company_evaluations internship_daily_logs internship_weeks internship_week_events internship_review_tokens supervision_appointments supervision_events supervision_images supervision_results supervision_result_revisions supervision_tokens google_identities admin_account_controls google_auth_requests companies company_access_tokens').split(' '));
const key = (table, row, columns) => JSON.stringify([table, columns.map(column => row[column])]);
async function protectedCounts(db) {
  return (await db.query('SELECT (SELECT count(*) FROM teachers) teachers,(SELECT count(*) FROM teachers WHERE is_department_head) heads,(SELECT count(*) FROM department_staffs) staff,(SELECT count(*) FROM super_admins) admins')).rows[0];
}
async function academicRetentionEvidence(db, plan) {
  // Read-only evidence, never a retention exception or an instruction to detach rows.
  const actions = { a:'NO ACTION',r:'RESTRICT',c:'CASCADE',n:'SET NULL',d:'SET DEFAULT' };
  const links = (await db.query("SELECT c.conname name,child.relname child,parent.relname parent,c.confdeltype delete_action,c.confupdtype update_action,c.convalidated validated,pg_get_constraintdef(c.oid) definition FROM pg_constraint c JOIN pg_class child ON child.oid=c.conrelid JOIN pg_class parent ON parent.oid=c.confrelid WHERE c.contype='f' AND c.conrelid IN ('public.coop_request_prerequisite_courses'::regclass,'public.coop_requests'::regclass,'public.coop_request_academic_history'::regclass) ORDER BY child.relname,c.conname")).rows;
  const columns = (await db.query("SELECT table_name,column_name,is_nullable FROM information_schema.columns WHERE table_schema='public' AND ((table_name='coop_request_prerequisite_courses' AND column_name='coop_request_id') OR (table_name='coop_requests' AND column_name='student_id')) ORDER BY table_name,column_name")).rows;
  const guard = (await db.query("SELECT t.tgname name,t.tgenabled enabled,(t.tgtype & 1)<>0 row_level,(t.tgtype & 2)<>0 before_row,(t.tgtype & 8)<>0 on_delete,(t.tgtype & 16)<>0 on_update,p.proname function_name,p.prosrc function_body,pg_get_triggerdef(t.oid) definition FROM pg_trigger t JOIN pg_proc p ON p.oid=t.tgfoid WHERE t.tgrelid='public.coop_request_prerequisite_courses'::regclass AND t.tgname='coop_academic_snapshot_immutable' AND NOT t.tgisinternal")).rows[0];
  const unconditionalReject = !!guard && guard.function_body.replace(/\s+/g,' ').trim() === "BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END";
  const ownershipCounts = (await db.query('SELECT count(DISTINCT r.id)::int requests,count(c.id)::int snapshots FROM public.students s LEFT JOIN public.coop_requests r ON r.student_id=s.id LEFT JOIN public.coop_request_prerequisite_courses c ON c.coop_request_id=r.id GROUP BY s.id ORDER BY count(c.id),count(DISTINCT r.id)')).rows;
  const courseLink = links.find(k => k.child === 'coop_request_prerequisite_courses' && k.parent === 'coop_requests' && k.definition.includes('FOREIGN KEY (coop_request_id)'));
  const studentLink = links.find(k => k.child === 'coop_requests' && k.parent === 'students' && k.definition.includes('FOREIGN KEY (student_id)'));
  const mustRetainStudents = unconditionalReject && ['O','A'].includes(guard.enabled) && guard.row_level && guard.before_row && guard.on_delete && guard.on_update
    && !!courseLink?.validated && !!studentLink?.validated && courseLink.delete_action === 'c' && studentLink.delete_action === 'c'
    && columns.length === 2 && columns.every(c => c.is_nullable === 'NO') && ownershipCounts.some(c => c.snapshots > 0);
  const referenceCatalogs = ['coop_academic_periods','coop_prerequisite_catalog_programs','coop_prerequisite_catalog_courses','coop_prerequisite_catalog_grants'];
  return {
    trigger: guard ? {name:guard.name,enabled:guard.enabled,rowLevel:guard.row_level,before:guard.before_row,update:guard.on_update,delete:guard.on_delete,function:guard.function_name,definition:guard.definition,unconditionalReject,sqlstate:unconditionalReject?'23514':null} : null,
    links: links.map(k => ({name:k.name,child:k.child,parent:k.parent,onDelete:actions[k.delete_action],onUpdate:actions[k.update_action],validated:k.validated,definition:k.definition})),
    ownershipColumns:columns.map(c => ({table:c.table_name,column:c.column_name,nullable:c.is_nullable === 'YES'})),
    // Output counts only; never Student IDs, names, codes, email or Snapshot content.
    studentGroups:ownershipCounts.map((c,i) => ({group:i+1,requests:c.requests,snapshots:c.snapshots})),
    sharedAcademicReferences:referenceCatalogs.map(table => ({table,rows:plan.counts[table],plannedDeletes:plan.planned[table]||0})),
    mustRetainStudents,
    decision:mustRetainStudents?'PENDING DECISION — IMMUTABLE HISTORY RETENTION':'NO RETENTION EXCEPTION INFERRED',
    explanation:mustRetainStudents?'Snapshot DELETE/UPDATE are rejected; Student DELETE cascades through Request ownership. Both ownership columns are NOT NULL. Reassigning Snapshot ownership hits its UPDATE guard; reassigning Request.student_id would misattribute history and is not an authorized retention lifecycle.':null,
  };
}
async function schema(db) {
  const tables = (await db.query("SELECT c.relname name,c.relrowsecurity rls,c.relkind kind FROM pg_class c WHERE c.relnamespace='public'::regnamespace AND c.relkind IN ('r','p') ORDER BY c.relname")).rows;
  const keys = (await db.query("SELECT c.conrelid::regclass::text child,c.confrelid::regclass::text parent,c.contype type,c.convalidated valid,c.confmatchtype match,ARRAY(SELECT a.attname::text FROM unnest(c.conkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.num ORDER BY k.ord) columns,ARRAY(SELECT a.attname::text FROM unnest(c.confkey) WITH ORDINALITY k(num,ord) JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=k.num ORDER BY k.ord) refs FROM pg_constraint c WHERE c.contype IN ('p','f') AND (c.connamespace='public'::regnamespace OR c.confrelid IN (SELECT oid FROM pg_class WHERE relnamespace='public'::regnamespace)) ORDER BY child,c.conname")).rows;
  const triggers = (await db.query("SELECT c.relname table_name,t.tgname name,pg_get_triggerdef(t.oid) definition,pg_get_functiondef(t.tgfoid) function_definition FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid WHERE c.relnamespace='public'::regnamespace AND NOT t.tgisinternal AND t.tgenabled<>'D' AND (t.tgtype & 8)=8 ORDER BY c.relname,t.tgname")).rows;
  if (tables.some(t => t.rls || t.kind !== 'r')) stop('UNREVIEWED_TABLE_SECURITY_OR_PARTITION');
  const pks = new Map(keys.filter(k => k.type === 'p').map(k => [k.child, k.columns]));
  const fks = keys.filter(k => k.type === 'f');
  if (fks.some(k => !k.valid || !pks.has(k.child) || !pks.has(k.parent) || k.match !== 's')) stop('UNREVIEWED_FOREIGN_KEY');
  if (tables.some(t => !pks.has(t.name))) stop('PRIMARY_KEY_REQUIRED');
  return { tables: tables.map(t => t.name), pks, fks, triggers };
}
async function inspect(db, catalog) {
  const { tables, pks, fks } = catalog;
  const rows = new Map(), counts = {}, nodes = new Map();
  for (const table of tables) {
    const columns = new Set(pks.get(table));
    for (const fk of fks) {
      if (fk.child === table) fk.columns.forEach(c => columns.add(c));
      if (fk.parent === table) fk.refs.forEach(c => columns.add(c));
    }
    if (table === 'google_identities') ['subject','actor_type','student_id','teacher_id','staff_id'].forEach(c => columns.add(c));
    if (table === 'admin_account_controls') ['actor_id','actor_type'].forEach(c => columns.add(c));
    if (table === 'google_auth_requests') columns.add('role');
    counts[table] = Number((await db.query('SELECT count(*) n FROM ' + tableSql(table))).rows[0].n);
    if (counts[table] > 100000) stop('MAINTENANCE_ROW_LIMIT');
    const data = (await db.query('SELECT ' + [...columns].map(quote).join(',') + ' FROM ' + tableSql(table))).rows;
    rows.set(table, data.map(row => {
      const node = { table, row, key: key(table, row, pks.get(table)), children: new Set() };
      nodes.set(node.key, node); return node;
    }));
  }
  for (const fk of fks) {
    const parents = new Map(rows.get(fk.parent).map(n => [JSON.stringify(fk.refs.map(c => n.row[c])), n]));
    for (const child of rows.get(fk.child)) {
      const values = fk.columns.map(c => child.row[c]);
      if (values.some(v => v == null)) continue;
      const parent = parents.get(JSON.stringify(values));
      if (!parent) stop('EXISTING_DANGLING_FOREIGN_KEY');
      parent.children.add(child.key);
    }
  }
  const students = rows.get('students'), studentIds = new Set(students.map(n => n.row.id));
  const protectedIds = new Set(['teachers','department_staffs','super_admins'].flatMap(t => rows.get(t).map(n => n.row.id)));
  const identities = rows.get('google_identities');
  const protectedSubjects = new Set(identities.filter(n => n.row.actor_type !== 'student').map(n => n.row.subject));
  if (students.some(n => protectedIds.has(n.row.id)) || identities.some(n => studentIds.has(n.row.student_id) && protectedSubjects.has(n.row.subject))) stop('SHARED_PROTECTED_ACTOR');
  const closure = roots => {
    const selected = new Set(), pending = roots.map(n => n.key);
    while (pending.length) { const k = pending.pop(); if (selected.has(k)) continue; selected.add(k); pending.push(...nodes.get(k).children); }
    return selected;
  };
  const studentPlan = closure(students);
  const roots = [...students]; let retainedCompanies = 0;
  for (const company of rows.get('companies')) {
    // A company with live job/catalog/unknown shared dependents is retained whole.
    const descendants = closure([company]);
    const linkedToStudent = [...company.children].some(k => studentPlan.has(k));
    if (linkedToStudent && [...descendants].every(k => deletable.has(nodes.get(k).table) && (nodes.get(k).table !== 'students' || studentPlan.has(k)))) roots.push(company);
    else retainedCompanies++;
  }
  for (const control of rows.get('admin_account_controls')) if (control.row.actor_type === 'student') {
    if (protectedIds.has(control.row.actor_id)) stop('SHARED_PROTECTED_ACTOR'); roots.push(control);
  }
  // Student challenges have an explicit role. Automatic-role receipts are retained.
  roots.push(...rows.get('google_auth_requests').filter(n => n.row.role === 'student'));
  const selected = closure(roots), planned = {};
  for (const k of selected) {
    const node = nodes.get(k); if (!deletable.has(node.table)) stop('PROTECTED_OR_UNKNOWN_DEPENDENCY');
    if (node.table === 'google_identities' && (node.row.actor_type !== 'student' || node.row.teacher_id || node.row.staff_id)) stop('PROTECTED_GOOGLE_MAPPING');
    planned[node.table] = (planned[node.table] || 0) + 1;
  }
  const blockers = catalog.triggers.filter(t => planned[t.table_name]).map(t => ({ table: t.table_name, trigger: t.name, rows: planned[t.table_name] }));
  const blockedStudents = students.filter(student => [...closure([student])].some(k => blockers.some(b => b.table === nodes.get(k).table))).length;
  const order = [], visiting = new Set(), visited = new Set();
  const visit = k => {
    if (visited.has(k)) return; if (visiting.has(k)) stop('DEPENDENCY_CYCLE'); visiting.add(k);
    for (const child of nodes.get(k).children) if (selected.has(child)) visit(child);
    visiting.delete(k); visited.add(k); order.push(nodes.get(k));
  };
  for (const k of selected) visit(k);
  return { rows, nodes, selected, order, counts, planned, blockers, studentIds, retainedCompanies, blockedStudents };
}
async function fingerprints(db, catalog, selected) {
  // Digests exist only in memory. Nothing identifying accounts is exported/logged.
  const result = new Map();
  for (const table of catalog.tables) {
    const data = (await db.query('SELECT ' + catalog.pks.get(table).map(quote).join(',') + ',md5(to_jsonb(t)::text) AS cleanup_digest FROM ' + tableSql(table) + ' t')).rows;
    for (const row of data) { const k = key(table,row,catalog.pks.get(table)); if (!selected.has(k)) result.set(k,row.cleanup_digest); }
  }
  return result;
}
async function scanStudentFiles(ids) {
  const files = [], report = { ownedFiles: 0, unverifiedEntries: 0, missingOwnerDirectories: 0 };
  if (path.resolve(storage.STORAGE_ROOT) !== '/app/storage' || await fs.realpath(storage.STORAGE_ROOT) !== '/app/storage') stop('STORAGE_ROOT_MISMATCH');
  const studentRoot = path.join(storage.STORAGE_ROOT,'students');
  try { if ((await fs.lstat(studentRoot)).isSymbolicLink() || await fs.realpath(studentRoot) !== studentRoot) stop('STORAGE_SYMLINK'); }
  catch (e) { if (e.code === 'ENOENT') { report.missingOwnerDirectories = ids.size; return {files,report}; } throw e; }
  const walk = async (directory, ownerRoot) => {
    for (const entry of await fs.readdir(directory,{withFileTypes:true})) {
      const file = path.join(directory,entry.name), relative = path.relative(ownerRoot,file);
      if (!relative || relative.startsWith('..') || path.isAbsolute(relative)) stop('STORAGE_ESCAPE');
      const info = await fs.lstat(file);
      if (info.isSymbolicLink()) { report.unverifiedEntries++; continue; }
      if (await fs.realpath(file) !== file) stop('STORAGE_SYMLINK');
      if (info.isDirectory()) await walk(file,ownerRoot);
      else if (info.isFile()) { files.push({file,ownerRoot,dev:info.dev,ino:info.ino}); report.ownedFiles++; }
      else report.unverifiedEntries++;
    }
  };
  for (const id of ids) {
    const ownerRoot = storage.getStudentStoragePaths(id).root;
    try {
      const info = await fs.lstat(ownerRoot);
      if (!info.isDirectory() || info.isSymbolicLink() || await fs.realpath(ownerRoot) !== ownerRoot) { report.unverifiedEntries++; continue; }
      await walk(ownerRoot,ownerRoot);
    } catch (e) { if (e.code === 'ENOENT') report.missingOwnerDirectories++; else throw e; }
  }
  // Only current Student owners are verified; orphan UUID directories are retained.
  report.unverifiedOwnerDirectories = (await fs.readdir(studentRoot,{withFileTypes:true})).filter(e => !ids.has(e.name)).length;
  return {files,report};
}
async function main() {
  const args = process.argv.slice(2), execute = args[0] === '--execute';
  if ((!execute && args[0] !== '--dry-run') || args.length !== (execute ? 3 : 2)
    || !/^--expect-server=\d+\.\d+\.\d+\.\d+$/.test(args[1] || '')
    || execute && args[2] !== '--confirm=DELETE-STUDENT-DATA-NO-BACKUP') stop('EXPLICIT_MODE_INSPECTED_SERVER_AND_CONFIRMATION_REQUIRED');
  const cfg = databaseEnvironment(), expected = args[1].slice('--expect-server='.length);
  if (process.env.NODE_ENV !== 'development' || !fsSync.existsSync('/.dockerenv') || process.cwd() !== '/app'
    || cfg.host !== 'postgres' || cfg.database !== 'intern_system' || cfg.port !== 5432) stop('DEVELOPMENT_TARGET_REQUIRED');
  const db = new Client({host:cfg.host,port:cfg.port,database:cfg.database,user:cfg.username,password:cfg.password,connectionTimeoutMillis:5000,query_timeout:30000,application_name:'fitm_student_cleanup'});
  let transaction = false, commitRequested = false, committed = false, models, catalog, plan, before, retained;
  let attemptedDeletes = 0;
  try {
    await db.connect(); await db.query(execute ? 'BEGIN' : 'BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY'); transaction = true;
    await db.query("SET LOCAL lock_timeout='5s'"); await db.query("SET LOCAL statement_timeout='25s'");
    const target = (await db.query("SELECT current_database() db,current_schema() schema,current_setting('server_version_num') version,host(inet_server_addr()) address,inet_server_port() port,pg_is_in_recovery() recovery")).rows[0];
    log({mode:execute?'execute':'dry-run',target});
    if (target.db !== 'intern_system' || target.schema !== 'public' || Math.floor(Number(target.version)/10000) !== 16 || target.address !== expected || target.port !== 5432 || target.recovery) stop('ACTUAL_TARGET_MISMATCH');
    catalog = await schema(db);
    if (execute) {
      await db.query('LOCK TABLE ' + catalog.tables.map(tableSql).join(',') + ' IN SHARE ROW EXCLUSIVE MODE');
      const locked = await schema(db); if (JSON.stringify(catalog) !== JSON.stringify(locked)) stop('CONCURRENT_SCHEMA_CHANGE'); catalog = locked;
    }
    models = require('../src/models');
    const modelTables = new Map(Object.values(models).filter(m => m?.getTableName).map(m => [typeof m.getTableName() === 'string' ? m.getTableName() : m.getTableName().tableName,m]));
    for (const table of catalog.tables) {
      const model = modelTables.get(table); if (!model) stop('UNMODELED_TABLE');
      const sourcePk = model.primaryKeyAttributes.map(a => model.rawAttributes[a].field || a).sort();
      if (JSON.stringify(sourcePk) !== JSON.stringify([...catalog.pks.get(table)].sort())) { log({schemaDifference:{table,sourcePrimaryKey:sourcePk,databasePrimaryKey:catalog.pks.get(table)}}); stop('MODEL_PRIMARY_KEY_DRIFT'); }
    }
    plan = await inspect(db,catalog); before = await protectedCounts(db);
    const retention = await academicRetentionEvidence(db,plan);
    log({academicRetention:retention});
    const files = await scanStudentFiles(plan.studentIds);
    log({before:plan.counts,protectedBefore:before,planned:plan.planned,blockedStudents:plan.blockedStudents,retainedSharedCompanies:plan.retainedCompanies,deleteTriggerBlockers:plan.blockers,storage:files.report});
    // Exact function bodies are inspected in memory; only a non-sensitive finding is logged.
    log({immutableCourseDeleteGuard:catalog.triggers.some(t => t.name === 'coop_academic_snapshot_immutable' && t.function_definition.replace(/\s+/g,' ').includes("BEGIN RAISE EXCEPTION 'Submitted course snapshots and academic history are immutable' USING ERRCODE='23514'; END"))});
    if (!execute) { await db.query('ROLLBACK'); transaction = false; log({status:plan.blockers.length?'blocked':'dry-run-ready',mutation:false,pendingDecision:retention.mustRetainStudents?'IMMUTABLE_HISTORY_RETENTION':undefined}); return; }
    retained = await fingerprints(db,catalog,plan.selected);
    if (plan.blockers.length) stop(retention.mustRetainStudents?'IMMUTABLE_HISTORY_POLICY_DECISION_REQUIRED':'ENABLED_DELETE_TRIGGERS_REQUIRE_RESOLUTION');
    for (const node of plan.order) {
      const pk = catalog.pks.get(node.table), values = pk.map(c => node.row[c]);
      const result = await db.query('DELETE FROM ' + tableSql(node.table) + ' WHERE ' + pk.map((c,i) => quote(c)+'=$'+(i+1)).join(' AND '),values);
      if (result.rowCount !== 1) stop('DELETE_COUNT_MISMATCH');
      attemptedDeletes++;
    }
    const after = await protectedCounts(db), remaining = await fingerprints(db,catalog,new Set());
    if (JSON.stringify(before) !== JSON.stringify(after) || retained.size !== remaining.size || [...retained].some(([k,v]) => remaining.get(k) !== v)) stop('RETAINED_RECORD_CHANGED');
    const post = await inspect(db,catalog); if (post.counts.students !== 0) stop('STUDENTS_REMAIN');
    commitRequested = true; await db.query('COMMIT'); transaction = false; committed = true;
    // A fresh read verifies durable outcome before any irreversible file operation.
    await db.query('BEGIN'); transaction = true;
    await db.query("SET LOCAL lock_timeout='5s'");
    await db.query('LOCK TABLE ' + catalog.tables.map(tableSql).join(',') + ' IN SHARE ROW EXCLUSIVE MODE');
    const durable = await fingerprints(db,catalog,new Set());
    if (remaining.size !== durable.size || [...remaining].some(([k,v]) => durable.get(k) !== v)) stop('POSTCOMMIT_RECORD_CHANGED_STORAGE_SKIPPED');
    let deletedFiles = 0, skippedFiles = 0;
    for (const entry of files.files) {
      try {
        const stat = await fs.lstat(entry.file);
        if (!stat.isFile() || stat.isSymbolicLink() || stat.dev !== entry.dev || stat.ino !== entry.ino || await fs.realpath(entry.file) !== entry.file || !entry.file.startsWith(entry.ownerRoot + path.sep)) { skippedFiles++; continue; }
        let referenced = false;
        const relative = storage.toStorageRelativePath(entry.file);
        for (const table of catalog.tables) {
          if ((await db.query('SELECT 1 FROM ' + tableSql(table) + ' t WHERE strpos(to_jsonb(t)::text,$1)>0 OR (strpos(to_jsonb(t)::text,$2)>0 AND strpos(to_jsonb(t)::text,$3)>0) LIMIT 1',[relative,path.basename(entry.ownerRoot),path.basename(entry.file)])).rowCount) { referenced = true; break; }
        }
        if (referenced) { skippedFiles++; continue; }
        await fs.unlink(entry.file); deletedFiles++;
      } catch { skippedFiles++; }
    }
    await db.query('COMMIT'); transaction = false;
    log({status:skippedFiles?'database-committed-storage-partial':'committed',deleted:plan.planned,remaining:post.counts,protectedBefore:before,protectedAfter:after,retainedDataUnchanged:true,storage:{deletedFiles,skippedFiles,unverifiedOwnerDirectories:files.report.unverifiedOwnerDirectories}});
  } catch (error) {
    if (transaction) await db.query('ROLLBACK').catch(()=>{});
    let protectedAfter, retainedDataUnchanged;
    if (!commitRequested && retained) {
      try {
        protectedAfter = await protectedCounts(db);
        const actual = await fingerprints(db,catalog,plan.selected);
        retainedDataUnchanged = actual.size === retained.size && [...retained].every(([k,v]) => actual.get(k) === v);
      } catch { /* Never claim a comparison when its read failed. */ }
    }
    log({status:committed?'database-committed-postcommit-incomplete':commitRequested?'commit-outcome-unknown':'blocked-rolled-back',code:error.safeCode||error.code||'MAINTENANCE_UNAVAILABLE',attemptedDeletes,deleted:committed?plan.planned:commitRequested?undefined:0,protectedBefore:before,protectedAfter,retainedDataUnchanged,storageCleanupCompleted:false}); process.exitCode = 1;
  } finally { await models?.sequelize.close().catch(()=>{}); await db.end().catch(()=>{}); }
}
main().catch(error => { log({status:'blocked',code:error.safeCode||error.code||'MAINTENANCE_UNAVAILABLE'}); process.exitCode=1; });
