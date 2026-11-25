// app.js — the front end only ever calls relative /api/... paths.
// Compose and Swarm: the web container's nginx proxies /api to the api service.
// Kubernetes: the Ingress routes /api straight to the api Service.
const rows = document.getElementById('rows');
const statusEl = document.getElementById('status');

async function loadVersion() {
  try {
    const res = await fetch('/api/version');
    const v = await res.json();
    document.getElementById('version').textContent = `API ${v.version} · served by ${v.host}`;
  } catch {
    document.getElementById('version').textContent = 'API unreachable';
  }
}

async function loadBookings() {
  try {
    const res = await fetch('/api/bookings');
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || res.statusText);
    rows.innerHTML = data.length
      ? data.map(b => `<tr><td>${b.id}</td><td>${escapeHtml(b.guest_name)}</td><td>${escapeHtml(b.room)}</td><td>${b.nights}</td></tr>`).join('')
      : '<tr><td colspan="4">No bookings yet</td></tr>';
  } catch (err) {
    rows.innerHTML = `<tr><td colspan="4">Could not load bookings: ${escapeHtml(err.message)}</td></tr>`;
  }
}

function escapeHtml(s) {
  return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

document.getElementById('booking-form').addEventListener('submit', async (e) => {
  e.preventDefault();
  const form = new FormData(e.target);
  const body = Object.fromEntries(form.entries());
  body.nights = parseInt(body.nights, 10) || 1;
  const res = await fetch('/api/bookings', {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  statusEl.textContent = res.ok ? `Booking #${data.id} saved` : `Failed: ${data.error || res.status}`;
  if (res.ok) { e.target.reset(); loadBookings(); }
});

document.getElementById('refresh').addEventListener('click', loadBookings);
loadVersion();
loadBookings();
