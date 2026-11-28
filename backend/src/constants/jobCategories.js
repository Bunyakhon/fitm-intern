// Keep aligned with frontend/src/data/jobCategories.js across the separately
// packaged services. New writes accept only JOB_CATEGORIES.
const JOB_CATEGORIES = Object.freeze([
  'Software Development',
  'Web Development',
  'Mobile Application Development',
  'Network & Infrastructure',
  'Cybersecurity',
  'Cloud Computing & DevOps',
  'Data Science & Analytics',
  'Artificial Intelligence & Machine Learning',
  'Database Administration',
  'IT Support',
  'Software Testing / QA',
  'IoT & Embedded Systems',
]);
const LEGACY_JOB_CATEGORIES = Object.freeze([
  'information_technology', 'business', 'design', 'engineering', 'other',
]);
const READABLE_JOB_CATEGORIES = Object.freeze([...JOB_CATEGORIES, ...LEGACY_JOB_CATEGORIES]);

module.exports = { JOB_CATEGORIES, LEGACY_JOB_CATEGORIES, READABLE_JOB_CATEGORIES };
