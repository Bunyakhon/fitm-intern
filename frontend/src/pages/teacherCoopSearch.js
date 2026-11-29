import { mountCoopSearch } from './coopSearch.js';
import { teacherRequest } from '../api/teacherProjectAdvisor.api.js';
import { getRoleToken } from '../auth/roleAuthStorage.js';

const root = document.getElementById('teacherCoopSearch');
if (root && document.body.dataset.workflowRole === 'teacher') {
  let workspace;
  const request = (path, options) => teacherRequest('/api/teachers/coop-search' + path, options);
  function mount() { return mountCoopSearch({ root, request, getToken: () => getRoleToken('teacher'),
    onUnauthorized: error => { document.dispatchEvent(new CustomEvent('teacher:coop-session-invalid', { detail: { status: error.status } })); } }); }
  const active = () => document.body.dataset.teacherView === 'teacherCoopSearch';
  workspace = mount(); workspace.setActive(active());
  document.addEventListener('teacher:viewchange', () => workspace.setActive(active()));
  document.addEventListener('teacher:coop-session-invalid', () => workspace.dispose());
  window.addEventListener('pagehide', () => workspace.dispose());
  window.addEventListener('pageshow', event => { if (event.persisted) { workspace = mount(); workspace.setActive(active()); } });
  window.addEventListener('storage', () => { if (!getRoleToken('teacher')) workspace.dispose(); });
}
