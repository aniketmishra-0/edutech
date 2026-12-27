import { Database } from 'bun:sqlite';
import { mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';

const dbPath = join(import.meta.dir, '..', 'data', 'softprep.sqlite');
mkdirSync(dirname(dbPath), { recursive: true });

export const db = new Database(dbPath, { create: true });

db.exec(`
  CREATE TABLE IF NOT EXISTS kv (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS published_tests (
    id TEXT PRIMARY KEY,
    exam TEXT NOT NULL,
    cat TEXT NOT NULL,
    title TEXT NOT NULL,
    payload TEXT NOT NULL,
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS flagged_attempts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    test_title TEXT NOT NULL,
    reason TEXT NOT NULL,
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS doubts (
    id TEXT PRIMARY KEY,
    author TEXT NOT NULL,
    subject TEXT NOT NULL,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    created_at TEXT NOT NULL
  );
`);

export const DEFAULT_POLICY = {
  autoFullscreen: true,
  blockScreenshots: true,
  tabSwitchLimit: 3,
  watermark: true,
  disableCopy: true,
  shuffleQuestions: true,
};

export const DEFAULT_ANNOUNCEMENT =
  'Sunday 10 AM · All India Live Test #09 is open for registration!';

export const COHORTS = [
  { id: 'jee', short: 'JEE', name: 'JEE Main & Adv', subtitle: 'Engineering Entrance', daysLeft: 34, learners: '14.2L' },
  { id: 'neet', short: 'NEET', name: 'NEET UG', subtitle: 'Medical Entrance', daysLeft: 128, learners: '21.8L' },
  { id: 'ssc', short: 'SSC', name: 'SSC CGL', subtitle: 'Tier 1 + Tier 2', daysLeft: 72, learners: '18.5L' },
  { id: 'upsc', short: 'UPSC', name: 'UPSC CSE', subtitle: 'Prelims & Mains', daysLeft: 151, learners: '9.4L' },
];

export function getKv<T>(key: string, fallback: T): T {
  const row = db.query('SELECT value FROM kv WHERE key = ?').get(key) as { value: string } | null;
  if (!row) return fallback;
  try {
    return JSON.parse(row.value) as T;
  } catch {
    return fallback;
  }
}

export function setKv(key: string, value: unknown): void {
  db.query(
    'INSERT INTO kv (key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
  ).run(key, JSON.stringify(value));
}

// Seed default KV values once
if (!db.query('SELECT 1 FROM kv WHERE key = ?').get('announcement')) {
  setKv('announcement', DEFAULT_ANNOUNCEMENT);
}
if (!db.query('SELECT 1 FROM kv WHERE key = ?').get('policy')) {
  setKv('policy', DEFAULT_POLICY);
}
if ((db.query('SELECT COUNT(*) as c FROM flagged_attempts').get() as { c: number }).c === 0) {
  const now = new Date().toISOString();
  db.query(
    'INSERT INTO flagged_attempts (name, email, test_title, reason, created_at) VALUES (?, ?, ?, ?, ?)',
  ).run('Rohan K.', 'rohan.k@gmail.com', 'JEE Main Live Test #08', '3 Tab Switches (Auto-Submitted)', now);
  db.query(
    'INSERT INTO flagged_attempts (name, email, test_title, reason, created_at) VALUES (?, ?, ?, ?, ?)',
  ).run('Vivek M.', 'vivek.m@gmail.com', 'SSC CGL Rapid Mock #14', 'Screenshot Attempt (PrintScreen)', now);
}
