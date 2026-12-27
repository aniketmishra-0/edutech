import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { logger } from 'hono/logger';
import { join } from 'node:path';
import {
  COHORTS,
  DEFAULT_ANNOUNCEMENT,
  DEFAULT_POLICY,
  db,
  getKv,
  setKv,
} from './db';

const app = new Hono();
const publicDir = join(import.meta.dir, '..', 'public');

app.use('*', logger());
app.use('/api/*', cors());

// ---------- HEALTH & BOOTSTRAP ----------
app.get('/api/health', (c) =>
  c.json({ ok: true, runtime: 'bun', framework: 'hono', timestamp: new Date().toISOString() }),
);

app.get('/api/cohorts', (c) => c.json({ cohorts: COHORTS }));

app.get('/api/bootstrap', (c) => {
  const testRows = db
    .query('SELECT payload FROM published_tests ORDER BY created_at DESC')
    .all() as { payload: string }[];
  const tests = testRows.map((r) => JSON.parse(r.payload));
  const announcement = getKv<string>('announcement', DEFAULT_ANNOUNCEMENT);
  const policy = getKv('policy', DEFAULT_POLICY);
  return c.json({ cohorts: COHORTS, announcement, policy, tests });
});

// ---------- PUBLISHED TESTS (synced PenPencil Admin → Student App) ----------
app.get('/api/tests', (c) => {
  const exam = c.req.query('exam');
  const rows = exam
    ? (db
        .query('SELECT payload FROM published_tests WHERE exam = ? ORDER BY created_at DESC')
        .all(exam) as { payload: string }[])
    : (db
        .query('SELECT payload FROM published_tests ORDER BY created_at DESC')
        .all() as { payload: string }[]);
  return c.json({ tests: rows.map((r) => JSON.parse(r.payload)) });
});

app.post('/api/tests', async (c) => {
  const body = await c.req.json();
  const id = String(body?.id || `adm-${Date.now()}`);
  const exam = String(body?.exam || 'jee');
  const cat = String(body?.cat || 'full');
  const title = String(body?.title || 'Untitled Mock Test');
  const payload = { ...body, id, exam, cat, title, isCustom: true };
  db.query(
    'INSERT INTO published_tests (id, exam, cat, title, payload, created_at) VALUES (?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO UPDATE SET payload = excluded.payload, title = excluded.title',
  ).run(id, exam, cat, title, JSON.stringify(payload), new Date().toISOString());
  return c.json({ ok: true, test: payload }, 201);
});

app.delete('/api/tests/:id', (c) => {
  const id = c.req.param('id');
  db.query('DELETE FROM published_tests WHERE id = ?').run(id);
  return c.json({ ok: true, deleted: id });
});

// ---------- LIVE ANNOUNCEMENT ----------
app.get('/api/announcement', (c) =>
  c.json({ announcement: getKv<string>('announcement', DEFAULT_ANNOUNCEMENT) }),
);

app.put('/api/announcement', async (c) => {
  const body = await c.req.json();
  const text = String(body?.announcement ?? '').trim();
  setKv('announcement', text);
  return c.json({ ok: true, announcement: text });
});

// ---------- PROCTORING POLICY ----------
app.get('/api/policy', (c) => c.json({ policy: getKv('policy', DEFAULT_POLICY) }));

app.put('/api/policy', async (c) => {
  const body = await c.req.json();
  const merged = { ...DEFAULT_POLICY, ...getKv('policy', DEFAULT_POLICY), ...body };
  setKv('policy', merged);
  return c.json({ ok: true, policy: merged });
});

// ---------- FLAGGED PROCTORING LOGS ----------
app.get('/api/flags', (c) => {
  const rows = db
    .query('SELECT id, name, email, test_title AS test, reason, created_at AS time FROM flagged_attempts ORDER BY id DESC')
    .all();
  return c.json({ flags: rows });
});

app.post('/api/flags', async (c) => {
  const body = await c.req.json();
  const name = String(body?.name || 'Student');
  const email = String(body?.email || 'unknown@softprep.in');
  const testTitle = String(body?.test || 'Proctored Mock');
  const reason = String(body?.reason || 'Tab switch violation');
  const now = new Date().toISOString();
  db.query(
    'INSERT INTO flagged_attempts (name, email, test_title, reason, created_at) VALUES (?, ?, ?, ?, ?)',
  ).run(name, email, testTitle, reason, now);
  return c.json({ ok: true }, 201);
});

// ---------- DOUBTS ----------
app.get('/api/doubts', (c) => {
  const rows = db
    .query('SELECT id, author, subject, question, answer, created_at FROM doubts ORDER BY created_at DESC')
    .all();
  return c.json({ doubts: rows });
});

app.post('/api/doubts', async (c) => {
  const body = await c.req.json();
  const id = `d-${Date.now()}`;
  const author = String(body?.author || 'Student');
  const subject = String(body?.subject || 'Physics');
  const question = String(body?.question || '').trim();
  if (!question) return c.json({ error: 'Question is required' }, 400);
  const answer = `Assigned to ${subject} faculty mentor! Video breakdown will appear shortly.`;
  db.query(
    'INSERT INTO doubts (id, author, subject, question, answer, created_at) VALUES (?, ?, ?, ?, ?, ?)',
  ).run(id, author, subject, question, answer, new Date().toISOString());
  return c.json({ ok: true, id, answer }, 201);
});

// ---------- SERVE SAME APP FOR DESKTOP & MOBILE WEBSITE ----------
async function serveHtml(fileName: string) {
  const file = Bun.file(join(publicDir, fileName));
  if (!(await file.exists())) return null;
  return new Response(file, {
    headers: { 'content-type': 'text/html; charset=utf-8' },
  });
}

app.get('/', async (c) => (await serveHtml('index.html')) ?? c.text('SoftPrep web bundle missing', 404));
app.get('/admin', async (c) => (await serveHtml('admin.html')) ?? c.text('PenPencil Admin bundle missing', 404));
app.get('/admin/', (c) => c.redirect('/admin'));

const port = Number(process.env.PORT || 3000);
console.log(`SoftPrep (Bun + Hono) running on http://localhost:${port}`);
console.log(`  • Student Web App : http://localhost:${port}/`);
console.log(`  • PenPencil Admin : http://localhost:${port}/admin`);
console.log(`  • API Health      : http://localhost:${port}/api/health`);

export default {
  port,
  fetch: app.fetch,
};
