// Come si scrivono i file: JSON con una voce per riga (così le differenze si leggono) e traduzioni in formato PO.

// `depth` dice fino a che livello andare a capo; `deeper` lo cambia per qualche chiave del primo livello.
export function formatJson(value, depth, deeper = {}) {
  const write = (v, levels, indent) => {
    if (levels <= 0 || v === null || typeof v !== 'object') return JSON.stringify(v);
    const next = indent + '\t';
    if (Array.isArray(v)) return v.length ? `[\n${v.map(x => next + write(x, levels - 1, next)).join(',\n')}\n${indent}]` : '[]';
    const keys = Object.keys(v);
    return keys.length ? `{\n${keys.map(k => `${next}${JSON.stringify(k)}: ${write(v[k], (indent === '' && deeper[k]) || levels - 1, next)}`).join(',\n')}\n${indent}}` : '{}';
  };
  return write(value, depth, '') + '\n';
}

const quote = s => '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n').replace(/\t/g, '\\t').replace(/\r/g, '\\r') + '"';

// La chiave è la frase italiana dell'originale: l'italiano non ha bisogno di un file.
export function formatPo(texts) {
  const head = `# Testi dell'originale in inglese. Generato da tools/estrai/estrai.mjs: non si modifica a mano.
# La chiave (msgid) è la frase italiana del gioco. {0}, {1}… sono le parti che cambiano: tr("…").format([…]).
msgid ""
msgstr ""
"Project-Id-Version: Voxelia\\n"
"Language: en\\n"
"MIME-Version: 1.0\\n"
"Content-Type: text/plain; charset=UTF-8\\n"
"Content-Transfer-Encoding: 8bit\\n"
`;
  return head + Object.entries(texts).filter(([k]) => k).map(([k, v]) => `\nmsgid ${quote(k)}\nmsgstr ${quote(v)}\n`).join('');
}
