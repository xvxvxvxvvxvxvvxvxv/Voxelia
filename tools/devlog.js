// (dic. 2026) il devlog di itch.io per una versione, preso dalla sua voce nel changelog inglese (CHANGELOG.md).
// node tools/devlog.js [versione]   → stampa titolo, tipo e testo in Markdown (senza la versione: quella del gioco)
// Lo usa .github/workflows/itch.yml dopo ogni caricamento: il testo finisce nel riepilogo del lavoro su GitHub,
// pronto da incollare nella pagina «Create devlog» di itch.io. Le righe per chi sviluppa restano fuori.
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..');
const ver = process.argv[2] || (fs.readFileSync(path.join(root, 'src/base/1_core.js'), 'utf8').match(/GAME_VER='([^']+)'/) || [])[1];
const md = fs.readFileSync(path.join(root, 'CHANGELOG.md'), 'utf8');
const esc = ver.replace(/\./g, '\\.');
const m = md.match(new RegExp('^## ' + esc + ' — (.+?)\\s*(?:\\(([^)]+)\\))?\\s*$([\\s\\S]*?)(?=^---\\s*$|^## )', 'm'));
if (!m) { console.error('Versione ' + ver + ' non trovata in CHANGELOG.md'); process.exit(1); }
const title = m[1].trim(), body = m[3]
  .split('\n')
  .filter(l => !/^- (For developers|Developer panel)\b/i.test(l))            // le note per chi sviluppa
  .join('\n').replace(/\n{3,}/g, '\n\n').trim();
const patch = /^maintenance\b/i.test(title);
const out = `**Title:** ${ver} — ${title}\n\n**Type:** ${patch ? 'Patch' : 'Major update'}\n\n---\n\n${body}\n\n` +
  `Play it right here in your browser, or download the desktop client for Windows and Linux. Everything that changed is also in the game, under "What's new".\n`;
process.stdout.write(out);
