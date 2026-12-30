#!/usr/bin/env node
/**
 * HUD launcher — `hud setup` copies this file to <config dir>/hud/statusline.mjs.
 *
 * Plugins install into a versioned directory (.../joo-on-claude/0.15.0), so a
 * fixed link to one goes stale on the next update. Instead, look up the current
 * install path in installed_plugins.json on every run and load the HUD from there.
 * Keep this file small: installed copies do not update with the plugin.
 */
import { existsSync, readFileSync } from 'fs';
import { dirname, join } from 'path';
import { fileURLToPath, pathToFileURL } from 'url';

const configDir = dirname(dirname(fileURLToPath(import.meta.url)));

function findHud() {
  const record = join(configDir, 'plugins', 'installed_plugins.json');
  const { plugins } = JSON.parse(readFileSync(record, 'utf8'));
  return Object.entries(plugins)
    .filter(([id]) => id.startsWith('joo-on-claude@'))
    .flatMap(([, installs]) => installs)
    .sort((a, b) => String(b.lastUpdated).localeCompare(String(a.lastUpdated)))
    .map(({ installPath }) => join(installPath, 'statusline', 'statusline.mjs'))
    .find((path) => existsSync(path));
}

try {
  const hud = findHud();
  if (!hud) throw new Error('no installed copy of joo-on-claude has a statusline');
  await import(pathToFileURL(hud).href);
} catch (err) {
  process.stderr.write(`[joo-on-claude HUD] ${err?.stack || err}\n`);
  process.stdout.write('HUD: plugin not found or failed to load, run /joo-on-claude:hud status\n');
}
