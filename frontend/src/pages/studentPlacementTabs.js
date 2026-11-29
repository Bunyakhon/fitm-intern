// Presentation only: move the existing DOM once so each workflow keeps its
// controls, listeners, draft and API lifecycle. No data or eligibility is shared.
export function mountStudentPlacementTabs({ document, onNavigate }) {
  const groups = [
    { parent: 'panel-evaluate', extra: 'panel-company-recommendation', primary: 'studentEvaluationTab', merged: true },
    { parent: 'panel-daily', extra: 'panel-work-location', primary: 'studentWorkLogTab', labels: ['บันทึกการปฏิบัติงาน', 'สถานที่ปฏิบัติงาน'] },
  ];
  for (const group of groups) {
    const parent = document.getElementById(group.parent), extra = document.getElementById(group.extra);
    parent.classList.add('student-placement-group');
    const primary = document.createElement('div'); primary.id = group.primary;
    const header = parent.querySelector('.panel-header');
    for (const child of [...parent.children]) if (child !== header) primary.append(child);
    extra.classList.remove('content-panel');
    if (group.merged) { group.panels = [primary, extra]; parent.append(primary, extra); select(group.parent); continue; }
    const tabs = document.createElement('div'); tabs.className = 'student-placement-tabs';
    tabs.setAttribute('role', 'tablist'); tabs.setAttribute('aria-label', group.labels[0]);
    group.panels = [primary, extra]; group.buttons = [];
    group.panels.forEach((panel, index) => {
      const tab = document.createElement('button'); tab.type = 'button'; tab.id = `${panel.id}Button`;
      tab.textContent = group.labels[index]; tab.setAttribute('role', 'tab');
      tab.setAttribute('aria-controls', panel.id);
      panel.setAttribute('role', 'tabpanel'); panel.setAttribute('aria-labelledby', tab.id); panel.tabIndex = 0;
      tab.addEventListener('click', () => onNavigate(index ? group.extra : group.parent));
      tab.addEventListener('keydown', event => {
        const next = event.key === 'Home' ? 0 : event.key === 'End' ? 1
          : ['ArrowLeft', 'ArrowRight'].includes(event.key) ? 1 - index : null;
        if (next === null) return;
        event.preventDefault(); group.buttons[next].focus();
        onNavigate(next ? group.extra : group.parent);
      });
      group.buttons.push(tab); tabs.append(tab);
    });
    parent.append(tabs, primary, extra);
    select(group.parent);
  }
  function resolve(id) { return groups.find(g => g.extra === id)?.parent || id; }
  function select(id) {
    const group = groups.find(g => g.parent === id || g.extra === id);
    if (!group?.panels) return;
    if (group.merged) { group.panels.forEach(panel => { panel.hidden = false; }); return; }
    const selected = id === group.extra ? 1 : 0;
    group.panels.forEach((panel, i) => { panel.hidden = i !== selected; });
    group.buttons.forEach((button, i) => { button.setAttribute('aria-selected', String(i === selected)); button.tabIndex = i === selected ? 0 : -1; });
  }
  function isActive(id) {
    const group = groups.find(g => g.extra === id);
    return !!group && document.getElementById(group.parent).classList.contains('active') && !document.getElementById(id).hidden;
  }
  return { resolve, select, isActive };
}
