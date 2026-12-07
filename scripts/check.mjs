import { readFileSync } from 'node:fs';
import vm from 'node:vm';

const html = readFileSync('public/index.html', 'utf8');
if (html.length < 10_000) throw new Error('public/index.html looks unexpectedly small');
if (/window\.claude\.hot/.test(html)) throw new Error('Found leftover window.claude.hot hook in output');

const scripts = [...html.matchAll(/<script[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]);
if (scripts.length === 0) throw new Error('No <script> blocks found in public/index.html');
scripts.forEach((code, idx) => {
  new vm.Script(code, { filename: `public/index.html#script-${idx}` });
});

const data = JSON.parse(readFileSync('data/data.json', 'utf8'));
const keys = Object.keys(data.lineups || {});
if (keys.length === 0) throw new Error('data/data.json has no lineups');
for (const k of keys) {
  if (!Array.isArray(data.lineups[k]) || data.lineups[k].length !== 24) {
    throw new Error(`Lineup ${k} does not have 24 slots`);
  }
}

console.log(`check OK: ${scripts.length} script blocks parsed, ${keys.length} lineups verified (24 slots each)`);
