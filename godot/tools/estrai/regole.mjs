// Cerca nei sorgenti dell'originale le funzioni che cambiano vita, forza dei nemici, oro o esperienza.
// Le regole già spiegate stanno in nascosti.json; questo elenco serve a non dimenticare le altre quando arriva la loro tappa.
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

// Lo Studio, il disegno e le traduzioni non hanno regole di gioco.
const FOLDERS = ['base', 'combattimento', 'storia', 'sistemi', 'atto3', 'corona', 'voxeliaverse', 'tomorrow', 'controller', 'natale'];
const EFFECTS = {
  vita: /\b[a-zA-Z]\w*\.(?:hp|mx)\s*(?:[-+*/]=|=(?!=))|\bhurt[EP]\(/,
  'forza dei nemici': /\.(?:at|sp|cd|ag)\s*[-+*/]=/,
  oro: /\bP\.g\s*[-+]=|\bpay\(/,
  esperienza: /\bgainXP\(|\.xp\s*[-+*/]=/,
};
const CHANCE = /(?:Math\.random\(\)|\b(?:R|r|rn|rnd)\(\))\s*[<>]|\bri\(/;
const NAME = /function\s+([\w$]+)|([\w$.]+)=(?:async\s*)?(?:function\b|\([^()]*\)=>|[\w$]+=>)/;

// Nei sorgenti ogni definizione comincia a inizio riga; quello che segue rientrato è ancora suo.
function chunks(text) {
  const out = [];
  text.split('\n').forEach((line, i) => {
    if (/^[\w$({[;'"`]/.test(line) || !out.length) out.push({ line: i + 1, text: line });
    else out[out.length - 1].text += '\n' + line;
  });
  return out;
}

export function findRules(source, hidden) {
  const rules = [];
  for (const folder of FOLDERS) for (const file of readdirSync(join(source, folder)).filter(f => f.endsWith('.js')).sort()) {
    const where = `src/${folder}/${file}`, list = chunks(readFileSync(join(source, folder, file), 'utf8'));
    list.forEach((c, i) => {
      const code = c.text.replace(/\/\*[\s\S]*?\*\/|(^|[^:'"])\/\/.*$/gm, '$1'), touches = Object.keys(EFFECTS).filter(k => EFFECTS[k].test(code));
      const name = code.match(NAME);
      if (!touches.length || !name) return;
      if (CHANCE.test(code)) touches.push('a sorte');
      const next = list[i + 1]?.line ?? Infinity;
      const explained = hidden.some(h => { const [f, line] = h.where.split(':'); return f === where && +line >= c.line && +line < next && !/ test[oi], /.test(h.what) });
      rules.push({ where: `${where}:${c.line}`, name: name[1] || name[2], touches, explained });
    });
  }
  return rules;
}
