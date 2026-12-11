// Checks that every page that existed before the Astro rebuild is still in dist/
// with exactly the same bytes, so the URLs used by the apps and Google Play keep working.
import { createHash } from 'node:crypto';
import { readFileSync, existsSync } from 'node:fs';

const { files } = JSON.parse(readFileSync(new URL('./legacy-files.json', import.meta.url), 'utf8'));
const dist = new URL('../dist/', import.meta.url);
let failed = 0;

for (const { path, sha256 } of files) {
  const file = new URL(path, dist);
  if (!existsSync(file)) {
    console.error(`MISSING  /${path}`);
    failed++;
    continue;
  }
  const actual = createHash('sha256').update(readFileSync(file)).digest('hex');
  if (actual !== sha256) {
    console.error(`CHANGED  /${path}`);
    failed++;
  } else {
    console.log(`ok       /${path}`);
  }
}

// New pages that must exist as well.
for (const path of ['index.html', 'tolonglah/index.html', 'tolonglah/en/index.html', 'tolonglah/ms/index.html', 'tolonglah/zh/index.html', 'neonsnake/privacy/index.html', '.well-known/assetlinks.json', 'robots.txt', 'sitemap-index.xml']) {
  if (existsSync(new URL(path, dist))) console.log(`ok       /${path}`);
  else { console.error(`MISSING  /${path}`); failed++; }
}

// English is the default language: /tolonglah/ is English, and the old /tolonglah/en/ redirects there.
const read = (path) => existsSync(new URL(path, dist)) ? readFileSync(new URL(path, dist), 'utf8') : '';
const expect = (ok, message) => { if (ok) console.log(`ok       ${message}`); else { console.error(`WRONG    ${message}`); failed++; } };
expect(/<html lang="en"/.test(read('tolonglah/index.html')), '/tolonglah/ is English');
expect(/<html lang="ms"/.test(read('tolonglah/ms/index.html')), '/tolonglah/ms/ is Malay');
expect(/<html lang="zh-CN"/.test(read('tolonglah/zh/index.html')), '/tolonglah/zh/ is Chinese');
expect(/http-equiv="refresh"[^>]*url=\/tolonglah\/"/i.test(read('tolonglah/en/index.html')), '/tolonglah/en/ redirects to /tolonglah/');

if (failed) {
  console.error(`\n${failed} problem(s) found.`);
  process.exit(1);
}
console.log(`\nAll ${files.length} legacy files unchanged.`);
