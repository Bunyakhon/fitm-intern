// Focused synthetic regressions. No real DB, filesystem writes, network or accounts.
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { createRequire } = require('node:module');
function load(relative, stubs) {
  const filename = path.join(__dirname, '../src', relative), module = { exports: {} }, realRequire = createRequire(filename);
  vm.runInNewContext(fs.readFileSync(filename, 'utf8'), { module, exports: module.exports, console, Buffer,
    require: name => Object.hasOwn(stubs, name) ? stubs[name] : realRequire(name) }, { filename });
  return module.exports;
}
const deferred = () => { let resolve; const promise = new Promise(done => { resolve = done; }); return { promise, resolve }; };
const response = () => ({ code: 200, status(code) { this.code = code; return this; }, set() { return this; }, json(body) { this.body = body; return this; } });
const readable = label => `${label} Python Docker PostgreSQL REST API development experience. `.repeat(4);

function uploads() {
  let current = null;
  const extraction = { a: deferred(), b: deferred() }, started = { a: deferred(), b: deferred() }, parentLocks = [];
  const instance = () => current && { ...current, async update(metadata) { Object.assign(current, metadata); Object.assign(this, metadata); return this; } };
  const StudentFile = {
    findOne: async () => instance(),
    create: async values => { current = { id: 'resume-row', ...values }; return instance(); },
    update: async (values, { where }) => {
      if (!current || !Object.entries(where).every(([key, value]) => current[key] === value)) return [0];
      Object.assign(current, values); return [1];
    },
  };
  const controller = load('controllers/studentProfile.controller.js', {
    '../models': { Student: { findByPk: async (_id, options) => { if (options?.lock) parentLocks.push(options.lock); return { id: 'owner' }; } }, StudentFile,
      sequelize: { transaction: callback => callback({ LOCK: { UPDATE: 'UPDATE' } }) } },
    'fs/promises': { readFile: async value => Buffer.from(value), unlink: async () => {} },
    '../config/storage': { resolveStoragePath: value => value, toStorageRelativePath: value => value },
    '../services/resumeText.service': { extractResumeText: async bytes => { const key = bytes.toString().includes('/a.pdf') ? 'a' : 'b'; started[key].resolve(); return extraction[key].promise; },
      normalizeExtractedText: value => value.trim(), isUsableResumeText: value => value.length >= 80 },
    '../services/resumeOcr.client': { extractResumeWithOcr: async () => '' },
    './studentProfileAggregate.controller': {},
  });
  return { current: () => current, extraction, started, parentLocks,
    run: async key => { const res = response(); await controller.uploadResume({ user: { id: 'owner' }, file: {
      path: `students/owner/resume/${key}.pdf`, originalname: `${key}.pdf`, mimetype: 'application/pdf', size: 100,
    } }, res); return res; } };
}

for (const oldResult of [readable('old'), '']) test(`old ${oldResult ? 'ready' : 'failed'} extraction cannot overwrite a replacement`, async () => {
  const h = uploads(), old = h.run('a'); await h.started.a.promise;
  const latest = h.run('b'); await h.started.b.promise;
  h.extraction.b.resolve(readable('latest')); const saved = await latest;
  assert.equal(saved.code, 200); assert.equal(saved.body.resume.original_name, 'b.pdf');
  h.extraction.a.resolve(oldResult); const stale = await old;
  assert.equal(stale.code, 200); assert.equal(stale.body.superseded, true);
  assert.equal(stale.body.resume.original_name, 'b.pdf');
  assert.equal(h.current().storage_path, 'students/owner/resume/b.pdf');
  assert.equal(h.current().extracted_text, readable('latest')); assert.equal(h.current().extraction_status, 'ready');
  assert.deepEqual(h.parentLocks, ['UPDATE', 'UPDATE']);
});

test('old result cannot turn a pending replacement ready; latest worker alone finalizes it', async () => {
  const h = uploads(), old = h.run('a'); await h.started.a.promise;
  const latest = h.run('b'); await h.started.b.promise;
  h.extraction.a.resolve(readable('old')); const stale = await old;
  assert.equal(stale.body.superseded, true); assert.equal(stale.body.resume.extraction_status, 'pending');
  assert.equal(h.current().extracted_text, null);
  h.extraction.b.resolve(readable('latest')); await latest;
  assert.equal(h.current().extracted_text, readable('latest'));
});

test('extraction finalization also requires pending status for the same file identity', async () => {
  const h = uploads(), upload = h.run('a'); await h.started.a.promise;
  h.current().extraction_status = 'failed';
  h.extraction.a.resolve(readable('old')); const result = await upload;
  assert.equal(result.body.superseded, true); assert.equal(h.current().extraction_status, 'failed');
  assert.equal(h.current().extracted_text, null);
});

function matching({ profile = true, resume = 'ready', text = readable('resume'), jobs = true } = {}) {
  const sent = [], row = { id: '00000000-0000-4000-8000-000000000001', title: 'Developer', category: 'Software Development', description: 'Python Docker', company: {} };
  const models = { Student: {}, StudentProfile: {}, StudentSkill: {}, Company: {}, JobPostingWorkMode: {},
    StudentFile: { findOne: async () => resume === 'missing' ? null : { extraction_status: resume, extracted_text: text } },
    JobPosting: { sequelize: {}, findAll: async () => jobs ? [row] : [] } };
  const controller = load('controllers/jobMatching.controller.js', {
    '../models': models,
    '../services/jobEligibility': { publishedJobWhere: () => ({ status: 'published' }) },
    '../services/internthDevelopmentData': { companyVisibilityWhere: () => ({}), jobDisplayInformation: () => ({}) },
  });
  const handler = controller.createJobMatchingHandler({
    StudentModel: { findByPk: async () => ({ profileSkills: profile ? [{ category: 'computer', skill_name: 'Python' }] : [] }) },
    StudentFileModel: models.StudentFile,
    callNlp: async payload => { sent.push(payload); return { schema_version: 'job-matching.v1', matches: [] }; },
  });
  return { sent, run: async source => { const res = response(); await handler({ user: { id: 'owner' }, query: source === undefined ? {} : { source } }, res); return res; } };
}

test('Combined has 30/70 metadata, unchanged ranking limits, and keeps valid sources even when no similarity qualifies', async () => {
  const h = matching(), res = await h.run();
  assert.equal(res.code, 200); assert.equal(res.body.matching_analysis.mode, 'combined');
  assert.deepEqual(JSON.parse(JSON.stringify(res.body.matching_analysis.weights)), { profile: 0.3, resume: 0.7 });
  assert.equal(res.body.matching_analysis.fallback_reason, null);
  assert.equal(h.sent[0].candidate.text, 'Python'); assert.match(h.sent[0].candidate.resume_text, /resume/);
  assert.equal(h.sent[0].options.top_k, 10); assert.equal(h.sent[0].options.min_score, 0.05);
  assert.equal(res.body.matches.length, 0);
});

for (const state of ['missing', 'pending', 'failed', 'ready']) test(`Combined fallback uses Skills 100% for unavailable Resume: ${state}`, async () => {
  const h = matching({ resume: state, text: state === 'ready' ? 'too short' : readable('resume') }), res = await h.run();
  assert.equal(res.body.matching_analysis.mode, 'skills');
  assert.equal(res.body.matching_analysis.weights.profile, 1); assert.equal(h.sent[0].candidate.resume_text, undefined);
  assert.equal(res.body.matching_analysis.fallback_reason, `resume_${state === 'ready' ? 'invalid' : state}`);
});

test('Combined without Profile uses Resume 100%, with the actual fallback reason', async () => {
  const h = matching({ profile: false }), res = await h.run();
  assert.equal(res.body.matching_analysis.mode, 'resume'); assert.equal(res.body.matching_analysis.weights.resume, 1);
  assert.equal(res.body.matching_analysis.fallback_reason, 'profile_missing'); assert.equal(h.sent[0].candidate.resume_text, undefined);
});

test('missing inputs retain 422 codes while pending/failed Resume remain distinct from zero similarity', async () => {
  for (const [options, source, code] of [[{ profile: false, resume: 'missing' }, undefined, 'MATCH_CANDIDATE_TEXT_REQUIRED'],
    [{ profile: false }, 'skills', 'MATCH_PROFILE_TEXT_REQUIRED'], [{ resume: 'pending' }, 'resume', 'MATCH_RESUME_TEXT_REQUIRED'],
    [{ resume: 'failed' }, 'resume', 'MATCH_RESUME_TEXT_REQUIRED']]) {
    const h = matching(options), res = await h.run(source);
    assert.equal(res.code, 422); assert.equal(res.body.code, code); assert.equal(h.sent.length, 0);
    if (source === 'resume') assert.equal(res.body.resume_status, options.resume);
  }
  for (const source of ['skills', 'resume']) {
    const h = matching(), res = await h.run(source), analysis = res.body.matching_analysis;
    assert.equal(res.code, 200); assert.equal(analysis.weights[source === 'skills' ? 'profile' : 'resume'], 1);
    assert.equal(analysis.fallback_reason, null);
  }
});
