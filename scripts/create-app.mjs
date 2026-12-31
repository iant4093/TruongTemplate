#!/usr/bin/env node
// Makes a new desktop app from the template: a working blank app with the sidebar, Settings
// (Theme, Updates, About), the menu bar / tray mini view, the data folder, the error log, the
// quit warning, the updater, CI and installer art. From the TruongTemplate folder:
//
//   node scripts/create-app.mjs --name TruongNotes --description "Quick notes that sync" \
//     --tags "notes,markdown-editor,sync" [--dir ../TruongNotes] [--port 1450] [--icon my-icon.svg] [--skip-install]
//
// `--tags` is up to 5 GitHub tags (topics): what the app is, plus a major library it's built around
// (like ffmpeg for a video editor), not the stack every app shares (tauri, rust, react).
//
// Then, in the new folder: commit, create the GitHub repo, and run the three one-time signing
// commands it prints (GitHub secrets can only be set by the repo's owner).
import { execFileSync, spawnSync } from 'node:child_process';
import {
  copyFileSync,
  cpSync,
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { FILES, LOCK_FILE, SEED_FILES, TEMPLATE_REPO, adapt, hash } from './template-sync.mjs';

const templateRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  return i > 0 && process.argv[i + 1] ? process.argv[i + 1] : fallback;
}

const name = arg('name');
const description = arg('description', '');
const tags = [
  ...new Set(
    arg('tags', '')
      .split(',')
      .map((t) => t.trim())
      .filter(Boolean),
  ),
];
if (!name || !/^Truong[A-Z][A-Za-z0-9]*$/.test(name)) {
  console.error(
    'Usage: node scripts/create-app.mjs --name TruongX --description "One line" --tags "what-it-is,major-library" [--dir ..] [--port 1450] [--icon icon.svg]',
  );
  console.error('The name starts with Truong and a capital letter, letters and digits only.');
  process.exit(1);
}
if (
  tags.length === 0 ||
  tags.length > 5 ||
  tags.some((t) => !/^[a-z0-9][a-z0-9-]{0,49}$/.test(t))
) {
  console.error(
    'Give 1 to 5 GitHub tags with --tags "notes,markdown-editor,sync": what the app is, plus a major library.',
  );
  console.error('Lowercase letters, digits and hyphens only, separated by commas.');
  process.exit(1);
}
const slug = name.toLowerCase();
const dest = resolve(arg('dir', join(templateRoot, '..', name)));
const port = arg('port', String(1420 + Math.floor(Math.random() * 60) * 10));
if (existsSync(dest) && readdirSync(dest).length > 0) {
  console.error(`${dest} already exists and isn't empty.`);
  process.exit(1);
}

const values = {
  APP_NAME: name,
  PRODUCT_NAME: name,
  APP_SLUG: slug,
  IDENTIFIER: `com.iantruong.${slug}`,
  DESCRIPTION: description,
  DEV_PORT: port,
  POPOVER_URL: 'tray.html',
  GITHUB_OWNER: 'iant4093',
  REPO_NAME: name,
};

// 1. The starter app's own files, with placeholders filled.
mkdirSync(dest, { recursive: true });
cpSync(join(templateRoot, 'starter'), dest, { recursive: true });
const fill = (dir) => {
  for (const entry of readdirSync(dir)) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) fill(full);
    else if (
      /\.(json|ts|tsx|rs|toml|html|md|js|mjs|plist|yml)$/.test(entry) ||
      entry.startsWith('.')
    ) {
      writeFileSync(
        full,
        readFileSync(full, 'utf8').replace(/\{\{([A-Z_]+)\}\}/g, (all, k) => values[k] ?? all),
      );
    }
  }
};
fill(dest);

// 2. The shared files, adapted, recorded in template.lock.json for template-sync.mjs.
const head = (() => {
  try {
    return execFileSync('git', ['rev-parse', 'HEAD'], {
      cwd: templateRoot,
      encoding: 'utf8',
    }).trim();
  } catch {
    return 'unknown';
  }
})();
const files = {};
const place = (from, to, track) => {
  const text = adapt(readFileSync(join(templateRoot, from), 'utf8'), from, values);
  const full = join(dest, to);
  mkdirSync(dirname(full), { recursive: true });
  writeFileSync(full, text);
  if (track) files[to] = { from, sha256: hash(text) };
};
for (const [from, to] of Object.entries(FILES)) place(from, to, true);
for (const [from, to] of Object.entries(SEED_FILES)) place(from, to, false);
writeFileSync(
  join(dest, LOCK_FILE),
  `${JSON.stringify({ template: TEMPLATE_REPO, commit: head, values, files }, null, 2)}\n`,
);

// 3. The icon drawing and README.
const icon = arg('icon');
copyFileSync(
  icon ? resolve(icon) : join(templateRoot, 'branding', 'app-icon-base.svg'),
  join(dest, 'icon.svg'),
);
writeFileSync(
  join(dest, 'README.md'),
  `# ${name}\n\n${description}\n\nBuilt from [TruongTemplate](https://github.com/${TEMPLATE_REPO}).\n`,
);

// 4. Install, icons, a first check.
if (!process.argv.includes('--skip-install')) {
  const npm = process.platform === 'win32' ? 'npm.cmd' : 'npm';
  const run = (cmd, args) => {
    const r = spawnSync(cmd, args, {
      cwd: dest,
      stdio: 'inherit',
      shell: process.platform === 'win32',
    });
    if (r.status !== 0) process.exit(r.status ?? 1);
  };
  run(npm, ['install']);
  run(process.execPath, ['scripts/make-icons.mjs', 'icon.svg']);
  run(npm, ['test']);
}

console.log(`
${name} is ready in ${dest}.

Next:
  1. Draw the app's glyph in icon.svg (inside <g id="glyph">), then: node scripts/make-icons.mjs icon.svg
  2. git init && git add -A && git commit -m "Start ${name} from TruongTemplate"
  3. Create the GitHub repo iant4093/${name} and push.
  4. One-time repo setup (only the repo owner can set these), tags first, then signing:
       gh repo edit iant4093/${name} --add-topic "${tags.join(',')}"
       npx tauri signer generate -w ~/.tauri/${slug}.key
       gh secret set TAURI_SIGNING_PRIVATE_KEY -R iant4093/${name} < ~/.tauri/${slug}.key
       gh variable set TAURI_UPDATER_PUBKEY -R iant4093/${name} --body "$(cat ~/.tauri/${slug}.key.pub)"
  5. Run it: npm run app:dev
`);
