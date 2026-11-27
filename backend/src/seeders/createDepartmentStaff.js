require("dotenv").config();

const { DepartmentStaff, Teacher, sequelize } = require("../models");

const REQUIRED_ENVIRONMENT = [
  "DEPARTMENT_STAFF_FIRST_NAME",
  "DEPARTMENT_STAFF_LAST_NAME",
  "DEPARTMENT_STAFF_EMAIL",
  "DEPARTMENT_STAFF_PASSWORD",
  "DEPARTMENT_STAFF_DEPARTMENT",
];

async function main() {
  if (process.env.NODE_ENV === "production") {
    throw new Error("Department staff creation is disabled in production");
  }

  const missing = REQUIRED_ENVIRONMENT.filter((key) => !process.env[key]);
  if (missing.length > 0) {
    throw new Error(`Missing required environment variables: ${missing.join(", ")}`);
  }

  // An explicit administrator assignment only; never infer a department from email.
  const department = process.env.DEPARTMENT_STAFF_DEPARTMENT?.trim();
  if (!department || department.length > 255)
    throw new Error('DEPARTMENT_STAFF_DEPARTMENT must be non-empty text (maximum 255 characters)');
  await sequelize.authenticate();
  const staff = await sequelize.transaction(async transaction => {
    const assignedDepartment = await Teacher.findOne({ where: { department }, attributes: ['id'], transaction, lock: transaction.LOCK.SHARE });
    if (!assignedDepartment) throw new Error('The explicitly assigned department must exactly match an existing Teacher department');
    return DepartmentStaff.create({
      first_name: process.env.DEPARTMENT_STAFF_FIRST_NAME.trim(),
      last_name: process.env.DEPARTMENT_STAFF_LAST_NAME.trim(),
      email: process.env.DEPARTMENT_STAFF_EMAIL,
      password: process.env.DEPARTMENT_STAFF_PASSWORD,
      is_active: true,
      department,
    }, { transaction, fields: ['id', 'first_name', 'last_name', 'email', 'password', 'password_hash', 'department', 'is_active'], returning: ['id'] });
  });

  console.log(`Department staff account created: ${staff.id}`);
}

main()
  .catch((error) => {
    console.error("Unable to create department staff account:", error.message);
    process.exitCode = 1;
  })
  .finally(async () => {
    await sequelize.close();
  });
