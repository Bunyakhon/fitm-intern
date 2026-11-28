// Frontend catalog shared by recruitment, company editors and browsing.
// Keep aligned with backend/src/constants/jobCategories.js. The services have
// separate Docker build contexts; neither may import the other's source files.
export const JOB_CATEGORIES = Object.freeze([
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

// Display/search compatibility only. Never offer these for a new posting.
export const LEGACY_JOB_CATEGORIES = Object.freeze({
  information_technology: 'เทคโนโลยีสารสนเทศ',
  business: 'ธุรกิจและการจัดการ',
  design: 'ออกแบบและสื่อดิจิทัล',
  engineering: 'วิศวกรรม',
  other: 'อื่น ๆ',
});

export const isJobCategory = value => JOB_CATEGORIES.includes(value);
export const jobCategoryLabel = value => Object.hasOwn(LEGACY_JOB_CATEGORIES, value)
  ? LEGACY_JOB_CATEGORIES[value] : value;

export function populateJobCategorySelect(select, { includeLegacy = false } = {}) {
  const previous = select.value;
  const doc = select.ownerDocument;
  // Preserve the caller's empty placeholder and its selection on reset.
  for (const option of [...select.options]) if (option.value) option.remove();
  for (const label of JOB_CATEGORIES) {
    const option = doc.createElement('option'); option.value = label; option.textContent = label;
    select.append(option);
  }
  if (includeLegacy) {
    const group = doc.createElement('optgroup'); group.label = 'หมวดหมู่เดิม (ประกาศเก่า)';
    for (const [value, label] of Object.entries(LEGACY_JOB_CATEGORIES)) {
      const option = doc.createElement('option'); option.value = value; option.textContent = label; group.append(option);
    }
    select.append(group);
  }
  select.value = previous;
  if (select.selectedIndex < 0) select.value = '';
}
