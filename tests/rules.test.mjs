/**
 * Rules every change to the mod must keep.
 *
 *   node --test tests/rules.test.mjs
 */
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { test } from 'node:test';

import {
  generatedDirs,
  loadCatalog,
  loadFrameworks,
  MOD_ROOT,
  staleFiles,
} from '../scripts/generate.mjs';

const checkIds = loadCatalog()
  .checks.map((check) => check.id)
  .sort();
const frameworks = loadFrameworks(join(MOD_ROOT, 'catalog', 'frameworks'));
const read = (dir) =>
  readdirSync(join(MOD_ROOT, dir), { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => ({
      name: entry.name,
      text: readFileSync(join(entry.parentPath, entry.name), 'utf8'),
    }));

test('generated files match the catalog', () => {
  assert.deepEqual(staleFiles(), []);
});

test('every check appears in every framework view', () => {
  for (const framework of frameworks) {
    const covered = new Set(framework.requirements.flatMap((requirement) => requirement.checks));
    assert.deepEqual([...covered].sort(), checkIds, framework.id);
  }
});

test('no content from licensed benchmarks is included', () => {
  for (const { name, text } of ['catalog', 'queries', ...generatedDirs()].flatMap(read)) {
    assert.doesNotMatch(text, /\bCIS\b|cis_|Center for Internet/, name);
  }
});

test('no query reads passwords, connection strings or every column', () => {
  for (const { name, text } of read('queries')) {
    assert.doesNotMatch(
      text,
      /password|connection_uri|connection_user|select\s+\*\s+from\s+digitalocean/i,
      name,
    );
  }
});
