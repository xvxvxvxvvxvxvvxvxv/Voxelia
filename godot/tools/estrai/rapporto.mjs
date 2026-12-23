// Il rapporto delle cose che non sono finite nei JSON, spiegate una per una, e l'indice di quelle che ci sono.
// Una cosa senza spiegazione è un problema: l'estrazione si ferma finché non la si scrive in funzioni.json o in globali.json.

const FIXED = {
  vuoto: { what: 'Campo dichiarato ma senza valore anche nell\'originale', remake: 'Niente da portare', stage: 1 },
  'caselle oltre il bordo': { what: 'Un edificio sporge oltre il bordo della mappa: quelle caselle il gioco non le guarda mai', remake: 'Tagliate; l\'edificio resta con le sue misure', stage: 1 },
};
const STAGES = { 1: 'dati', 2: 'direzione artistica', 3: 'fetta verticale', 4: 'storia', 5: 'attività', 6: 'multigiocatore', 7: 'Tomorrow', 8: 'Studio ed esportazioni' };
const CLASSES = {
  motore: 'Motore: la pagina, il disegno, i dispositivi. Lo fa Godot.',
  stato: 'Stato della partita in corso: cambia giocando, non è un contenuto. La partita nuova è in `world/new_game.json`.',
  grafica2d: 'Servizio della vecchia grafica: immagini già pronte, ordinamento, ombre. In Godot non serve.',
  interfaccia: 'Interfaccia HTML: si rifà da zero (tappe 2 e 3).',
  sviluppo: 'Strumenti di prova dello sviluppatore. Il remake ha i suoi.',
  telemetria: 'Invio di statistiche. Non si porta.',
  contenuto: 'Contenuto con un posto suo.',
  editor: 'Contenuto di Voxelia Studio con un posto suo.',
};
const cell = s => String(s ?? '').replace(/\|/g, '\\|').replace(/\s*\n\s*/g, ' ');
const code = s => '`' + String(s).replace(/`/g, 'ˋ') + '`';
const table = (head, rows) => rows.length ? `| ${head.join(' | ')} |\n|${head.map(() => '---').join('|')}|\n${rows.map(r => `| ${r.map(cell).join(' | ')} |`).join('\n')}\n` : 'Niente.\n';

export function buildReport({ globals, rules, hidden, notes, counts, elsewhere, untranslated, aliases, extracted, results, entitySkip, strength }) {
  const problems = [], compiled = rules.map(r => ({ ...r, regex: new RegExp(r.path), used: 0 }));
  const fields = [], seen = new Set();
  for (const f of notes.fields) {
    if (seen.has(f.path)) continue;
    seen.add(f.path);
    if (FIXED[f.kind]) { fields.push({ path: f.path, kind: f.kind, ...FIXED[f.kind] }); continue }
    const rule = f.kind === 'funzione' && compiled.find(r => r.regex.test(f.path));
    if (!rule) { problems.push(`${f.kind} senza spiegazione: ${f.path} ${f.source}`); continue }
    rule.used++;
    fields.push({ path: f.path, kind: f.kind, what: rule.what, remake: rule.remake, stage: rule.stage, ...(rule.note ? { note: rule.note } : {}), ...(results.has(f.path) || rule.result ? { result: results.get(f.path) || rule.result } : {}) });
  }
  const list = globals.map(g => ({ name: g.name, class: g.class, ...(g.domain ? { domain: g.domain } : {}), why: g.why, ...(extracted.has(g.name) ? { file: extracted.get(g.name) } : elsewhere[g.name] ? { file: elsewhere[g.name] } : {}) }));
  for (const g of list) if (['contenuto', 'editor'].includes(g.class) && !g.file) problems.push(`contenuto senza un file: ${g.name}`);

  const json = {
    fields, hidden, entity_fields: entitySkip, model_props: notes.skipped, strength_fields: strength, empty_slots: notes.empty,
    untranslated, same_model: aliases, globals: list,
  };

  const done = fields.filter(f => f.result), functions = fields.filter(f => f.kind === 'funzione'), open = functions.filter(f => !f.result), empty = fields.filter(f => FIXED[f.kind]);
  const perStage = Object.keys(STAGES).map(s => [s, open.filter(f => f.stage === +s).length, hidden.filter(h => h.stage === +s).length]).filter(r => r[1] || r[2]);
  const markdown = `# Rapporto dell'estrazione

Generato da \`tools/estrai/estrai.mjs\`: non si modifica a mano. La versione per le macchine è \`report.json\`.

Tutto quello che nel gioco è un **dato** sta nei JSON. Qui c'è, riga per riga, quello che dato non è: funzioni, stato del
momento, cose che il gioco genera mentre si gioca. Per ognuna c'è scritto che cos'è e dove finisce nel remake.

- **${functions.length} campi con una funzione**: di ${done.length} il risultato (un modello, un disegno, un valore) è già nei dati; ${open.length} sono codice da riscrivere.
- **${hidden.length} contenuti che vivono solo dentro le funzioni**: numeri, frasi e regole senza una tabella loro.
- **${empty.length} campi vuoti o fuori mappa** anche nell'originale${Object.keys(notes.empty).length ? `, e ${Object.values(notes.empty).reduce((a, b) => a + b, 0)} posti vuoti negli elenchi di ${Object.keys(notes.empty).join(', ')} (nei JSON sono \`null\`: negli spartiti sono pause)` : ''}.
- **${list.filter(g => !g.file).length} tabelle globali non estratte** perché non sono contenuti, ognuna con il motivo.

${table(['Tappa', 'Funzioni da riscrivere', 'Contenuti dentro il codice'], perStage.map(([s, a, b]) => [`${s} · ${STAGES[s]}`, a, b]))}
## Generato mentre si gioca

Di queste cose si porta l'**algoritmo**, non una fotografia.

- **Piani dei dungeon** (\`genDungeon\` e i suoi strati): riscritto in \`scripts/world/dungeon_generator.gd\` e confrontato con
  l'originale casella per casella (vedi \`tests/data/\`).
- **Mondo di Tomorrow**: tappa 7, che comincia solo dopo un piano approvato. Le sue tabelle ci sono già tutte
  (\`tables/tomorrow.json\`); le funzioni da riscrivere sono qui sotto, con tappa 7.
- **Campi e Mestieri** (\`campi\`) e i **dieci piani della Torre** (\`torre1\`…\`torre10\`): nel gioco qualche posizione cambia a
  ogni ingresso. Nei dati c'è un esemplare con il caso fissato, buono come base.
- **Eventi del mondo, terra smossa, prezzi del giorno**: dipendono dalla data vera. L'estrazione ferma l'orologio al 15 giugno
  2026, ore 10; i casi importanti sono fra i momenti della storia (\`world/variants.json\`).
- **Forza dei nemici**: vita, attacco ed esperienza nelle zone sono quelli di un eroe di livello 1 a difficoltà normale. Nei
  momenti della storia questi campi non si confrontano, perché li dà una formula: ${strength.map(code).join(', ')}.

## Funzioni dentro le tabelle

${table(['Dove', 'Che cos\'è', 'Nel remake', 'Tappa'], functions.map(f => [code(f.path), f.what + (f.note ? ` (${f.note})` : ''), f.result ? `Già nei dati: ${f.result}` : f.remake, f.stage]))}
## Contenuti che vivono solo dentro il codice

${table(['Dove', 'Che cos\'è', 'Tappa'], hidden.map(h => [code(h.where), h.what, h.stage]))}
## Campi vuoti o fuori mappa

${table(['Dove', 'Spiegazione'], empty.map(f => [code(f.path), f.what]))}
## Campi lasciati fuori di proposito

Nelle entità delle zone:

${table(['Campo', 'Motivo'], Object.entries(entitySkip).map(([k, v]) => [code(k), v]))}
Nei modelli:

${table(['Proprietà', 'Motivo'], Object.entries(notes.skipped).map(([k, v]) => [code(k), v]))}
## Testi senza traduzione

${untranslated.length ? untranslated.map(t => `- ${t}`).join('\n') + '\n' : 'Nessuno: tutti i testi dei dizionari hanno il loro inglese.\n'}
## Tabelle globali non estratte

${Object.keys(CLASSES).map(c => {
    const names = list.filter(g => g.class === c && !g.file);
    if (!names.length) return '';
    return `### ${CLASSES[c]}\n\n${table(['Tabella', 'Motivo'], names.map(g => [code(g.name), g.why]))}\n`;
  }).join('')}`;

  const byFile = {};
  for (const g of list) if (g.file) (byFile[g.file] ||= []).push(g);
  const index = `# Indice dei dati

Generato da \`tools/estrai/estrai.mjs\`: non si modifica a mano. Il formato è spiegato in \`tools/estrai/LEGGIMI.md\`, quello che
manca (e perché) in \`RAPPORTO.md\`.

| Che cosa | Quanti |
|---|---|
${Object.entries({ zone: counts.zones, dungeon: counts.dungeons, personaggi: counts.characters, 'tipi di nemici': `${counts.enemies} (${counts.bosses} boss)`, missioni: counts.quests, filmati: `${counts.films} (${counts.scenes} scene)`, brani: counts.tracks, 'tipi di arma': counts.weapons, 'testi in inglese': counts.texts, tabelle: counts.tables, modelli: `${counts.models} (${counts.blocks} blocchi)`, 'entità nelle zone': counts.entities, 'momenti della storia': `${counts.variants} (${counts.variant_states} stati di zona diversi)` }).map(([k, v]) => `| ${k} | ${v} |`).join('\n')}

- \`world/index.json\`: le zone con nome, misura e livello. \`world/zones/\`: una zona per file. \`world/geometry/\`: com'è disegnata nell'originale.
- \`world/new_game.json\`: la partita appena cominciata. \`world/variants.json\`: i momenti della storia; \`world/variants/\`: che cosa cambia in ogni zona.
- \`models/\`: i modelli a blocchi, un file per categoria.
- \`tables/\`: le tabelle del gioco, con il loro nome originale.
- \`../i18n/game.en.po\`: i testi in inglese.

${Object.keys(byFile).sort().map(f => `## \`${f}\`\n\n${table(['Tabella', 'Che cos\'è'], byFile[f].map(g => [code(g.name), g.why]))}`).join('\n')}`;

  return { json, markdown, index, problems, unused: compiled.filter(r => !r.used).map(r => r.path) };
}
