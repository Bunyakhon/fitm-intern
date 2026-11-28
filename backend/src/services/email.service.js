const nodemailer = require("nodemailer");

const MENTOR_PAGE_PATH = "/src/mentor_coop/mentor_verify_user.html";
const EMAIL_SUBJECT = "ยืนยันข้อมูลพี่เลี้ยงนักศึกษาสหกิจศึกษา";
const COMPANY_VERIFICATION_PAGE_PATH =
  "/src/recruit_student/recruit_verify_email.html";
const COMPANY_VERIFICATION_SUBJECT =
  "ยืนยันอีเมลสำหรับประกาศรับนักศึกษาสหกิจศึกษา";

function getRequiredSmtpConfig() {
  const {
    SMTP_HOST,
    SMTP_PORT,
    SMTP_SECURE,
    SMTP_USER,
    SMTP_PASS,
    SMTP_FROM,
    SMTP_FROM_NAME,
  } = process.env;

  if (!SMTP_HOST || !SMTP_PORT || !SMTP_USER || !SMTP_PASS || !SMTP_FROM) {
    throw new Error(
      "SMTP configuration is incomplete. Set SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASS, and SMTP_FROM.",
    );
  }

  const port = Number(SMTP_PORT);

  if (!Number.isInteger(port) || port <= 0) {
    throw new Error("SMTP_PORT must be a valid positive number.");
  }

  return {
    transporter: {
      host: SMTP_HOST,
      port,
      secure: SMTP_SECURE === "true",
      auth: {
        user: SMTP_USER,
        pass: SMTP_PASS,
      },
    },
    from: SMTP_FROM,
    fromName: SMTP_FROM_NAME || "FITM Internship System",
  };
}

function createTransporter(overrides = {}) {
  const { transporter } = getRequiredSmtpConfig();
  return nodemailer.createTransport({ ...transporter, ...overrides });
}

async function verifyEmailConnection() {
  const transporter = createTransporter();
  return transporter.verify();
}

function escapeHtml(value) {
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function buildVerificationUrl(token) {
  const frontendUrl = process.env.FRONTEND_URL;

  if (!frontendUrl) {
    throw new Error("FRONTEND_URL is required to send a verification email.");
  }

  return `${frontendUrl.replace(/\/$/, "")}${MENTOR_PAGE_PATH}?token=${encodeURIComponent(token)}`;
}

async function sendMentorVerificationEmail({ to, firstName, lastName, token, student }) {
  if (!to || !token) {
    throw new Error("Recipient email and verification token are required.");
  }
  if (!student || typeof student !== "object" || Array.isArray(student)) {
    throw new Error("Student details are required for a mentor verification email.");
  }

  const verificationUrl = buildVerificationUrl(token);
  const mentorName =
    [firstName, lastName].filter(Boolean).join(" ") || "พี่เลี้ยง";
  const safeMentorName = escapeHtml(mentorName);
  const safeVerificationUrl = escapeHtml(verificationUrl);
  const value = raw => String(raw ?? "").trim();
  const unspecified = "ยังไม่ระบุ";
  const names = [value(student.firstName), value(student.lastName)];
  const studentName = value(student.prefix) + (names.some(Boolean) ? names.map(name => name || unspecified).join(" ") : unspecified);
  const studentMajor = value(student.major) || unspecified;
  const studentFaculty = value(student.faculty) || unspecified;

  const text = `เรียน คุณ${mentorName}

นักศึกษาได้ระบุข้อมูลของท่านเป็นพี่เลี้ยงสหกิจศึกษา กรุณาตรวจสอบ แก้ไข และยืนยันข้อมูล

ข้อมูลนักศึกษาที่ท่านจะดูแล

ชื่อ–นามสกุล: ${studentName}
สาขาวิชา: ${studentMajor}
คณะ: ${studentFaculty}

ตรวจสอบและยืนยันข้อมูล:
${verificationUrl}

ลิงก์นี้มีอายุจำกัดและใช้สำหรับการยืนยันข้อมูลเท่านั้น

FITM Internship System`;

  const html = `
    <div lang="th" style="max-width:600px;margin:0 auto;padding:24px 16px;font-family:Tahoma,Arial,sans-serif;font-size:16px;line-height:1.7;color:#1f2937;background-color:#ffffff;overflow-wrap:anywhere;">
      <p style="margin:0 0 16px;">เรียน คุณ${safeMentorName}</p>
      <p style="margin:0 0 20px;">นักศึกษาได้ระบุข้อมูลของท่านเป็นพี่เลี้ยงสหกิจศึกษา กรุณาตรวจสอบ แก้ไข และยืนยันข้อมูล</p>
      <div style="border:1px solid #d1d5db;border-radius:8px;padding:16px;margin:0 0 20px;">
        <h2 style="font-size:18px;line-height:1.5;margin:0 0 12px;">ข้อมูลนักศึกษาที่ท่านจะดูแล</h2>
        <p style="margin:0 0 8px;"><strong>ชื่อ–นามสกุล:</strong> ${escapeHtml(studentName)}</p>
        <p style="margin:0 0 8px;"><strong>สาขาวิชา:</strong> ${escapeHtml(studentMajor)}</p>
        <p style="margin:0;"><strong>คณะ:</strong> ${escapeHtml(studentFaculty)}</p>
      </div>
      <p style="margin:0 0 20px;"><a href="${safeVerificationUrl}" style="display:inline-block;background:#2563eb;color:#ffffff;text-decoration:none;padding:12px 16px;border-radius:6px;">ตรวจสอบและยืนยันข้อมูล</a></p>
      <p style="margin:0 0 16px;">ลิงก์นี้มีอายุจำกัดและใช้สำหรับการยืนยันข้อมูลเท่านั้น</p>
      <p style="margin:0;">FITM Internship System</p>
    </div>
  `;

  const { from, fromName } = getRequiredSmtpConfig();
  const transporter = createTransporter();

  return transporter.sendMail({
    from: `"${fromName}" <${from}>`,
    to,
    subject: EMAIL_SUBJECT,
    text,
    html,
  });
}

function buildCompanyVerificationUrl(token) {
  const frontendUrl = process.env.FRONTEND_URL;
  if (!frontendUrl) {
    throw new Error(
      "FRONTEND_URL is required to send a company verification email.",
    );
  }
  const base = new URL(frontendUrl);
  if (!["http:", "https:"].includes(base.protocol) || base.username || base.password || base.search || base.hash) {
    throw new Error("FRONTEND_URL must be an HTTP(S) URL without credentials or query parameters");
  }
  const url = new URL(COMPANY_VERIFICATION_PAGE_PATH, base);
  url.searchParams.set("token", token);
  return url.toString();
}

async function sendCompanyVerificationEmail({ to, companyName, token }) {
  if (!to || !token) {
    throw new Error("Recipient email and verification token are required.");
  }
  const verificationUrl = buildCompanyVerificationUrl(token);
  const safeCompanyName = escapeHtml(companyName || "สถานประกอบการ");
  const safeVerificationUrl = escapeHtml(verificationUrl);
  const text = `เรียน ${companyName || "สถานประกอบการ"}

กรุณายืนยันอีเมลสำหรับประกาศรับนักศึกษาสหกิจศึกษาผ่านลิงก์นี้:
${verificationUrl}

ลิงก์มีอายุจำกัดและใช้ได้เพียงครั้งเดียว
FITM Internship System`;
  const html = `
    <p>เรียน ${safeCompanyName}</p>
    <p>กรุณายืนยันอีเมลสำหรับประกาศรับนักศึกษาสหกิจศึกษาผ่านลิงก์ด้านล่าง</p>
    <p><a href="${safeVerificationUrl}">ยืนยันอีเมล</a></p>
    <p>ลิงก์มีอายุจำกัดและใช้ได้เพียงครั้งเดียว</p>
    <p>FITM Internship System</p>
  `;
  const { from, fromName } = getRequiredSmtpConfig();
  const transporter = createTransporter({ connectionTimeout: 8000, greetingTimeout: 8000, socketTimeout: 10000 });
  const delivery = await transporter.sendMail({
    from: `"${fromName}" <${from}>`,
    to,
    subject: COMPANY_VERIFICATION_SUBJECT,
    text,
    html,
  });
  if (!Array.isArray(delivery.accepted) || !delivery.accepted.length)
    throw Object.assign(new Error('Verification email was not accepted by SMTP'), { code: 'SMTP_RECIPIENT_NOT_ACCEPTED' });
  return delivery;
}

async function sendCompanyManagementEmail({ to, links }) {
  if (!to || !Array.isArray(links) || !links.length) throw new Error('Management email recipient and links required');
  const base = new URL(process.env.FRONTEND_URL);
  if (!['http:', 'https:'].includes(base.protocol) || base.username || base.password || base.search || base.hash)
    throw new Error('Invalid company management frontend URL');
  const entries = links.map(link => {
    const url = new URL('/src/company_management/company_management.html', base);
    url.hash = new URLSearchParams({ management_token: link.raw }).toString();
    return { name: link.name, url: url.toString() };
  });
  const { from, fromName } = getRequiredSmtpConfig();
  return createTransporter().sendMail({ from: `"${fromName}" <${from}>`, to,
    subject: 'ลิงก์จัดการสถานประกอบการ | CWIE-IT CoopConnect',
    text: `เลือกบริษัทที่ต้องการจัดการ แต่ละลิงก์ใช้ได้ครั้งเดียวภายใน 15 นาที โปรดเก็บลิงก์เป็นความลับ หากไม่ได้ขอให้ละเว้นอีเมลนี้\n\n${entries.map(item => `${item.name}\n${item.url}`).join('\n\n')}`,
    html: `<p>เลือกบริษัทที่ต้องการจัดการ แต่ละลิงก์ใช้ได้ครั้งเดียวภายใน 15 นาที โปรดเก็บลิงก์เป็นความลับ</p><ul>${entries.map(item => `<li><a href="${escapeHtml(item.url)}">${escapeHtml(item.name)}</a></li>`).join('')}</ul><p>หากไม่ได้ขอให้ละเว้นอีเมลนี้</p>` });
}

async function sendMentorReviewEmail({ to, token }) {
  const base = new URL(process.env.FRONTEND_URL);
  if (!["http:", "https:"].includes(base.protocol) || base.username || base.password) throw new Error("Invalid frontend URL");
  const url = new URL(MENTOR_PAGE_PATH, base);
  url.hash = new URLSearchParams({ review_token: token }).toString();
  const { from, fromName } = getRequiredSmtpConfig();
  return createTransporter().sendMail({ from: `"${fromName}" <${from}>`, to, subject: "ตรวจบันทึกฝึกงานประจำสัปดาห์", text: `บันทึกประจำสัปดาห์พร้อมตรวจ โปรดเก็บลิงก์นี้เป็นความลับ ลิงก์มีอายุ 7 วัน\n${url}` });
}

async function sendSupervisionEmail({ to, token }) {
  const base = new URL(process.env.FRONTEND_URL);
  if (!["http:", "https:"].includes(base.protocol) || base.username || base.password || base.search || base.hash) throw Error("Invalid frontend URL");
  const url = new URL(MENTOR_PAGE_PATH, base);
  url.hash = new URLSearchParams({ appointment_token: token }).toString();
  const { from, fromName } = getRequiredSmtpConfig();
  return createTransporter().sendMail({ from: `"${fromName}" <${from}>`, to, subject: "ตรวจสอบข้อมูลและยืนยันนัดนิเทศสหกิจศึกษา", text: `กรุณาตรวจสอบข้อมูลส่วนบุคคลและนัดนิเทศก่อนยืนยัน ลิงก์ใช้ได้เฉพาะนัดฉบับนี้ มีอายุไม่เกิน 7 วันหรือเวลานัด และใช้ยืนยันได้ครั้งเดียว หากข้อมูลไม่ถูกต้องกรุณาติดต่ออาจารย์ โปรดเก็บลิงก์เป็นความลับ\n${url}` });
}

module.exports = {
  sendCompanyManagementEmail,
  sendSupervisionEmail,
  sendMentorReviewEmail,
  buildCompanyVerificationUrl,
  verifyEmailConnection,
  sendCompanyVerificationEmail,
  sendMentorVerificationEmail,
};
