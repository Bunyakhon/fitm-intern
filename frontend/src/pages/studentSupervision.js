import { getStudentSupervision } from "../api/supervision.api.js";
import { getStudentToken, subscribeStudentSession } from "../auth/studentAuthStorage.js";
import { element, renderAppointment, renderAppointmentHistory } from "./supervisionView.js";
import { mountSupervisionResult } from "./supervisionResult.js";
import { renderWorkLocation } from './workLocationView.js';
export function initStudentSupervision() {
  const container = document.getElementById("studentSupervisionAppointments"), status = document.getElementById("studentSupervisionStatus");
  let busy = false, sequence = 0;
  const widgets = [], clear = () => widgets.splice(0).forEach(widget => widget.dispose());
  async function load() {
    if (busy || !getStudentToken()) return;
    clear(); busy = true; const ticket = ++sequence, token = getStudentToken(); container.replaceChildren(); status.textContent = "กำลังโหลดนัดนิเทศ...";
    try {
      const result = await getStudentSupervision(); if (ticket !== sequence || token !== getStudentToken()) return;
      for (const request of result.requests || []) { const section = document.createElement('section'), heading = document.createElement('h3'), body = document.createElement('div'); heading.textContent = `สถานที่ปฏิบัติงาน · ${request.company_name}`; section.append(heading, body); renderWorkLocation(body, request.work_location); container.append(section); }
      for (const row of result.appointments) { const card = element(document, "article", "", "supervision-card"), content = document.createElement("div"); renderAppointment(content, row); const history = document.createElement("div"); renderAppointmentHistory(history, result.history.filter(e => e.appointment_id === row.id)); card.append(content, history); container.append(card); widgets.push(mountSupervisionResult({ document, container: card, appointment: row })); }
      status.textContent = result.appointments.length ? "วันเวลาแสดงในเขตเวลา Asia/Bangkok" : "ยังไม่มีนัดนิเทศจากอาจารย์";
    } catch (err) { if (ticket === sequence && token === getStudentToken()) { container.replaceChildren(); status.textContent = err.message; } }
    finally { if (ticket === sequence) busy = false; }
  }
  document.getElementById("studentSupervisionReload").addEventListener("click", load);
  document.getElementById("logoutBtn").addEventListener("click", () => { clear(); ++sequence; container.replaceChildren(); status.textContent = ""; });
  const clearSession = () => { clear(); ++sequence; busy = false; container.replaceChildren(); status.textContent = ''; };
  subscribeStudentSession(clearSession);
  window.addEventListener('pagehide', clearSession);
  load();
}
