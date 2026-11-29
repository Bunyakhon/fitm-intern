const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { createRequire } = require('node:module');
const { randomUUID } = require('node:crypto');
const validators = require('../src/validators/jobSubmission.validator');
const sessionModule = require('../src/services/companyManagementSession.service');

// Real service/controller code with in-memory persistence and transport only.
// Never load models, .env, a provider, SMTP or a database connection.
function isolated(file, dependencies, globals = {}) {
  const filename = path.resolve(__dirname, '../src', file), module = { exports: {} }, localRequire = createRequire(filename);
  vm.runInNewContext(fs.readFileSync(filename, 'utf8'), { module, exports: module.exports, Buffer, URL, URLSearchParams, Date, console,
    process: { env: {} }, require(name) {
      if (Object.hasOwn(dependencies, name)) return dependencies[name];
      assert.ok(!name.startsWith('.'), 'Uninjected local dependency: ' + name);
      return localRequire(name);
    }, ...globals }, { filename });
  return module.exports;
}
const plain = value => JSON.parse(JSON.stringify(value));
const jobInput = () => ({ title: 'Fixture developer', category: 'Web Development', description: 'Synthetic job description for an isolated regression fixture.',
  quota: 2, compensation: 'ตามตกลง', workDaysPerWeek: 5, workModes: ['onsite'] });
const response = () => ({ code: 200, status(value) { this.code = value; return this; }, json(value) { this.body = value; return this; } });

function fixture() {
  let tokens = 0, recoveries = 0;
  const submissions = [], jobs = [], modes = [], credentials = new Map();
  const tx = { LOCK: { UPDATE: 'UPDATE' } };
  const company = { id: randomUUID(), name: 'Synthetic company', email: 'owner@example.invalid', email_verified_at: new Date('2026-01-01T00:00:00Z') };
  const m = {
    sequelize: { transaction: action => action(tx) },
    Company: { findByPk: async id => id === company.id ? company : null },
    CompanyAccessToken: {
      async create(values) { const row = { ...values, async update(next) { Object.assign(this, next); } }; credentials.set(row.id, row); return row; },
      findByPk: async id => credentials.get(id),
    },
    JobSubmission: {
      async create(values) { const row = { id: randomUUID(), ...values }; submissions.push(row); return row; },
      findOne: async ({ where }) => submissions.find(row => row.id === where.id && row.company_id === where.company_id),
      findByPk: async id => submissions.find(row => row.id === id),
    },
    JobPosting: { async create(values) { const row = { id: randomUUID(), ...values }; jobs.push(row); return row; },
      count: async ({ where }) => jobs.filter(row => row.submission_id === where.submission_id && row.company_id === where.company_id).length },
    JobPostingWorkMode: { bulkCreate: async values => modes.push(...values) },
  };
  const issueRecoveryCapability = () => { recoveries++; return 'synthetic-recovery'; };
  const submission = isolated('services/jobSubmission.service.js', { '../models': m,
    './companyVerification.service': { async issueEmailVerificationToken() { tokens++; return { token: 'synthetic-verification', record: {} }; } },
    './recruitmentRecovery.service': { issueRecoveryCapability } });
  const sessions = sessionModule.createCompanyManagementSessions(m);
  const { createCompanyManagementService } = isolated('services/companyManagement.service.js', {
    '../validators/jobSubmission.validator': validators, './jobSubmission.service': submission,
    './recruitmentRecovery.service': { issueRecoveryCapability }, './companyVerification.service': {}, './companyManagementSession.service': sessionModule,
  });
  const service = createCompanyManagementService(m, sessions);
  async function authenticate() {
    const id = randomUUID(), link = `${id}.${'a'.repeat(64)}`;
    const crypto = require('node:crypto');
    credentials.set(id, { id, company_id: company.id, job_submission_id: null, purpose: 'management_access',
      expires_at: new Date(Date.now() + 15 * 60 * 1000), used_at: null, revoked_at: null,
      token_hash: crypto.createHash('sha256').update(JSON.stringify(['company-management.v1', 'link', company.id, link, company.email])).digest('hex'),
      async update(values) { Object.assign(this, values); } });
    return (await sessions.exchange(link)).raw;
  }
  return { m, company, service, sessions, submission, submissions, jobs, modes, credentials, authenticate,
    get tokens() { return tokens; }, get recoveries() { return recoveries; } };
}

test('authenticated management creation reuses actual ownership evidence; no verification token, recovery or email', async () => {
  const f = fixture(), raw = await f.authenticate();
  let mails = 0, captchaCalls = 0;
  const { createCompanyManagementController } = isolated('controllers/companyManagement.controller.js', {
    '../services/captcha.service': { CaptchaVerificationError: class extends Error {}, async verifyTurnstileToken() { captchaCalls++; } },
    '../validators/jobSubmission.validator': validators, '../services/companyManagementSession.service': sessionModule,
    '../services/companyManagement.service': { body(input, fields) { if (Object.keys(input).some(key => !fields.includes(key))) sessionModule.fail(400, 'COMPANY_INPUT_INVALID', 'Invalid input'); } },
    '../services/recruitmentRecovery.service': { setRecoveryCookie() { assert.fail('No recovery cookie for a verified submission'); } },
    '../services/companyVerification.service': { CompanyVerificationError: class extends Error {} },
  });
  const controller = createCompanyManagementController({ sessions: f.sessions, service: f.service,
    email: { async sendCompanyVerificationEmail() { mails++; } } });
  const req = { headers: { cookie: `company_management=${raw}` }, ip: '127.0.0.1', get: () => f.company.id,
    body: { jobPostings: [jobInput()], captchaToken: 'synthetic-captcha', submissionKey: randomUUID() } };
  const res = response(); await controller.createSubmission(req, res);
  assert.equal(res.code, 201); assert.equal(res.body.jobStatus, 'pending_review'); assert.equal(res.body.verificationRequired, false);
  assert.equal(res.body.emailSent, false); assert.equal(captchaCalls, 1); assert.equal(mails, 0);
  assert.equal(f.submissions[0].verification_status, 'verified'); assert.equal(f.submissions[0].verified_at, f.company.email_verified_at);
  assert.equal(f.jobs[0].status, 'pending_review'); assert.equal(f.jobs[0].company_id, f.company.id);
  assert.equal(f.tokens, 0); assert.equal(f.recoveries, 0); assert.equal(f.modes.length, 1);
  const replay = response(); await controller.createSubmission(req, replay);
  assert.equal(replay.body.alreadyRecorded, true); assert.equal(f.jobs.length, 1); assert.equal(f.submissions.length, 1); assert.equal(mails, 0);
  req.get = () => randomUUID(); const crossCompany = response(); await controller.createSubmission(req, crossCompany);
  assert.equal(crossCompany.code, 409); assert.equal(crossCompany.body.code, 'COMPANY_CONTEXT_CHANGED'); assert.equal(f.jobs.length, 1);
});

test('invalid, expired, revoked, mailbox-changed and unverified sessions cannot create or verify jobs', async () => {
  for (const kind of ['invalid', 'expired', 'revoked', 'mailbox_changed', 'unverified']) {
    const f = fixture(), raw = await f.authenticate(), record = f.credentials.get(raw.split('.')[0]);
    if (kind === 'expired') record.expires_at = new Date(0);
    if (kind === 'revoked') record.revoked_at = new Date();
    if (kind === 'unverified') f.company.email_verified_at = null;
    if (kind === 'mailbox_changed') f.company.email = 'other@example.invalid';
    await assert.rejects(() => f.service.createSubmission(kind === 'invalid' ? 'invalid' : raw,
      { jobPostings: [jobInput()], captchaToken: 'synthetic', submissionKey: randomUUID() }), error => error.status === 401);
    assert.equal(f.jobs.length, 0); assert.equal(f.submissions.length, 0); assert.equal(f.tokens, 0);
  }
});

test('client ownership/status/verified fields are rejected; legacy pending jobs remain untouched on replay', async () => {
  const f = fixture(), raw = await f.authenticate(), base = { jobPostings: [jobInput()], captchaToken: 'synthetic', submissionKey: randomUUID() };
  for (const key of ['company_id', 'email_verified', 'company_verified', 'status', 'permission', 'verifiedEmailAt']) {
    assert.throws(() => f.service.createSubmission(raw, { ...base, [key]: 'published' }), error => error.status === 400);
  }
  assert.throws(() => f.service.createSubmission(raw, { ...base, jobPostings: [{ ...jobInput(), status: 'published' }] }), error => error.status === 400);
  f.submissions.push({ id: base.submissionKey, company_id: f.company.id, verification_status: 'pending_email_verification' });
  const result = await f.service.createSubmission(raw, base);
  assert.equal(result.alreadyRecorded, true); assert.equal(result.submission.verification_status, 'pending_email_verification');
  assert.equal(f.jobs.length, 0); assert.equal(f.tokens, 0);
});

test('public context requires verification even when the supplied company already has a verified mailbox', async () => {
  for (const verified of [false, true]) {
    const f = fixture(); if (!verified) f.company.email_verified_at = null;
    const result = await f.submission.createCompanyJobSubmission(f.company, [jobInput()], f.m, { LOCK: {} }, randomUUID());
    assert.equal(result.submission.verification_status, 'pending_email_verification'); assert.equal(result.submission.verified_at, undefined);
    assert.equal(result.jobPostings[0].status, 'pending_email_verification'); assert.equal(f.tokens, 1); assert.equal(f.recoveries, 1);
  }
});

test('initial/resend verification template shares branding, escaping, secure URL and plain text; magic email remains distinct', async () => {
  const mails = [], env = { FRONTEND_URL: 'https://portal.example.invalid', SMTP_HOST: 'smtp.example.invalid', SMTP_PORT: '587',
    SMTP_USER: 'synthetic', SMTP_PASS: 'synthetic', SMTP_FROM: 'system@example.invalid', SMTP_FROM_NAME: 'Existing legacy name' };
  const service = isolated('services/email.service.js', { nodemailer: { createTransport: () => ({ async sendMail(mail) { mails.push(mail); return { accepted: [mail.to] }; } }) } }, { process: { env } });
  const input = { to: 'owner@example.invalid', companyName: '<Company & "Name">', province: '<Province>', token: 'synthetic+/=?&value' };
  await service.sendCompanyVerificationEmail(input); await service.sendCompanyVerificationEmail(input);
  assert.deepEqual(plain(mails[0]), plain(mails[1]));
  const mail = mails[0]; assert.equal(mail.from.name, 'CWIE-IT CoopConnect'); assert.equal(mail.from.address, env.SMTP_FROM);
  assert.equal(mail.subject, 'ยืนยันอีเมลสำหรับลงประกาศรับสมัครนักศึกษาสหกิจศึกษา | CWIE-IT CoopConnect');
  assert.ok(mail.html.includes('&lt;Company &amp; &quot;Name&quot;&gt;')); assert.ok(mail.html.includes('&lt;Province&gt;'));
  assert.ok(!mail.html.includes(input.companyName)); assert.ok(mail.html.includes('24 ชั่วโมง')); assert.ok(mail.text.includes('24 ชั่วโมง'));
  assert.ok(mail.html.includes('ยืนยันอีเมลสถานประกอบการ</a>')); assert.ok(mail.text.includes(input.companyName));
  const href = mail.html.match(/href="([^"]+)"/)[1].replaceAll('&amp;', '&'), url = new URL(href);
  assert.equal(url.pathname, '/src/recruit_student/recruit_verify_email.html'); assert.equal(url.searchParams.get('token'), input.token);
  assert.equal(mail.html.replace(/<[^>]*>/g, '').includes(input.token), false);
  await service.sendCompanyManagementEmail({ to: input.to, links: [{ name: 'Synthetic company', province: 'Synthetic province', raw: 'synthetic-management' }] });
  assert.equal(mails[2].subject, 'ลิงก์จัดการสถานประกอบการ | CWIE-IT CoopConnect'); assert.ok(mails[2].text.includes('15 นาที'));
  assert.ok(mails[2].html.includes('management_token='));
  env.FRONTEND_URL = 'javascript:invalid'; await assert.rejects(() => service.sendCompanyVerificationEmail(input));
  assert.equal(mails.length, 3);
});
