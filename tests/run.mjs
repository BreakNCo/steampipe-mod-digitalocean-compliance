#!/usr/bin/env node
/**
 * Runs the whole mod with the real Powerpipe CLI against stand-in tables and
 * compares every result with expected.json.
 *
 *   node tests/run.mjs            test
 *   node tests/run.mjs --update   also rewrite tests/sample-report.json
 *
 * Needs powerpipe, initdb, pg_ctl and psql on PATH. It starts a temporary Postgres
 * and removes it afterwards. No DigitalOcean account is contacted.
 */
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const tests = dirname(fileURLToPath(import.meta.url));
const root = resolve(tests, '..');
const work = mkdtempSync(join(tmpdir(), 'do-mod-'));
const data = join(work, 'data');

const freePort = () =>
  new Promise((done, fail) => {
    const server = createServer();
    server.once('error', fail);
    server.listen(0, '127.0.0.1', () => {
      const { port } = server.address();
      server.close(() => done(port));
    });
  });

function collect(node, into = []) {
  for (const control of node.controls ?? []) into.push(control);
  for (const group of node.groups ?? []) collect(group, into);
  return into;
}

let started = false;
let failures = 0;
try {
  const port = await freePort();
  execFileSync('initdb', ['-D', data, '-U', 'modtest', '-A', 'trust'], { stdio: 'ignore' });
  execFileSync(
    'pg_ctl',
    [
      '-D',
      data,
      '-w',
      '-l',
      join(work, 'pg.log'),
      '-o',
      `-p ${port} -h 127.0.0.1 -k ${work}`,
      'start',
    ],
    { stdio: 'ignore' },
  );
  started = true;
  const url = `postgres://modtest@127.0.0.1:${port}/postgres`;
  execFileSync('psql', [url, '-q', '-v', 'ON_ERROR_STOP=1', '-f', join(tests, 'fixtures.sql')], {
    stdio: ['ignore', 'ignore', 'inherit'],
  });

  const run = spawnSync(
    'powerpipe',
    [
      'benchmark',
      'run',
      'all_controls',
      '--database',
      `${url}?sslmode=disable`,
      '--output',
      'json',
      '--progress=false',
    ],
    {
      cwd: root,
      encoding: 'utf8',
      maxBuffer: 20 * 1024 * 1024,
      env: { ...process.env, POWERPIPE_UPDATE_CHECK: 'false', POWERPIPE_TELEMETRY: 'none' },
    },
  );
  if (run.error) throw run.error;
  let report;
  try {
    report = JSON.parse(run.stdout);
  } catch {
    throw new Error(`Powerpipe did not return a report (exit ${run.status}): ${run.stderr}`);
  }

  const expected = JSON.parse(readFileSync(join(tests, 'expected.json'), 'utf8'));
  const actual = {};
  for (const control of collect(report)) {
    const id = control.control_id.split('.').pop();
    if (control.run_error) {
      console.error(`${id}: ${control.run_error}`);
      failures += 1;
    }
    actual[id] = Object.fromEntries((control.results ?? []).map((r) => [r.resource, r.status]));
  }
  for (const id of new Set([...Object.keys(expected), ...Object.keys(actual)])) {
    for (const resource of new Set([
      ...Object.keys(expected[id] ?? {}),
      ...Object.keys(actual[id] ?? {}),
    ])) {
      const want = expected[id]?.[resource];
      const got = actual[id]?.[resource];
      if (want !== got) {
        failures += 1;
        console.error(`${id} ${resource}: expected ${want}, got ${got}`);
      }
    }
  }
  if (!failures && process.argv.includes('--update')) {
    writeFileSync(join(tests, 'sample-report.json'), `${JSON.stringify(report, null, 2)}\n`);
  }
  const total = Object.values(expected).reduce((n, rows) => n + Object.keys(rows).length, 0);
  console.log(failures ? `${failures} mismatch(es).` : `All ${total} results match.`);
} catch (error) {
  failures += 1;
  console.error(error instanceof Error ? error.message : error);
} finally {
  if (started) spawnSync('pg_ctl', ['-D', data, '-m', 'immediate', 'stop'], { stdio: 'ignore' });
  rmSync(work, { recursive: true, force: true });
}
process.exit(failures ? 1 : 0);
