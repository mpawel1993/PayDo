// Generates PrimeIcons SVGs for AppIcon: node claude-code/gen-primeicons.mjs <@primeicons/core package dir> mobile/assets/icons <name>...
// Get the package with `npm pack @primeicons/core` + `tar xzf` in a scratch dir. Output file = camelCase name (chevron-down -> chevronDown.svg).
import { pathToFileURL } from 'node:url';
import { writeFileSync } from 'node:fs';
const [pkg, out, ...names] = process.argv.slice(2);
for (const name of names) {
  const mod = await import(pathToFileURL(`${pkg}/dist/esm/icons/${name}.mjs`).href);
  const icon = Object.values(mod)[0];
  const attrs = (o) => Object.entries(o).map(([k, v]) => `${k}="${v === 'currentColor' ? '#000000' : v}"`).join(' ');
  const nodes = icon.nodes.map(([tag, a]) => `<${tag} ${attrs(a)}/>`).join('');
  const file = name.replace(/-(\w)/g, (_, c) => c.toUpperCase());
  writeFileSync(`${out}/${file}.svg`, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${icon.svg.viewBox}" fill="none">${nodes}</svg>`);
}
