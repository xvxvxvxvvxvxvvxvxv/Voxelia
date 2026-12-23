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

export function buildReport({ globals, rules, hidden, notes, counts, elsewhere, untranslated, aliases, extracted, results, entitySkip, strength, rerolled, invisible, gameRules, removedVariants }) {
  const problems = [], compiled = rules.map(r => ({ ...r, regex: new RegExp(r.path), used: 0 }));
  const fields = [], seen = new Set();
  for (const f of notes.fields) {
    if (seen.has(f.path)) continue;
    seen.add(f.path);
    if (FIXED[f.kind]) { fields.push({ path: f.path, kind: f.kind, ...FIXED[f.kind] }); continue }
    const rule = f.kind === 'funzione' && compiled.find(r => r.regex.test(f.path));
    if (!rule) { problems.push(`${f.kind} senza spiegazione: ${f.path} ${f.source}`); continue }
    rule.used++;
    fields.push({ path: f.path, kind: f.kind, what: rule.what, remake: rule.remake, stage: rule.stage, ...(rule.note ? { note: rule.note } : {}), ...(rule.removed ? { removed: rule.removed } : {}), ...(rule.partial || f.moves ? { partial: true } : {}), ...(results.has(f.path) || rule.result ? { result: results.get(f.path) || rule.result } : {}) });
  }
  const list = globals.map(g => ({ name: g.name, class: g.class, ...(g.domain ? { domain: g.domain } : {}), why: g.why, ...(g.removed ? { removed: g.removed } : {}), ...(extracted.has(g.name) ? { file: extracted.get(g.name) } : elsewhere[g.name] ? { file: elsewhere[g.name] } : {}) }));
  for (const g of list) if (['contenuto', 'editor'].includes(g.class) && !g.file) problems.push(`contenuto senza un file: ${g.name}`);

  const json = {
    fields, hidden, entity_fields: entitySkip, model_props: notes.skipped, strength_fields: strength, empty_slots: notes.empty,
    untranslated, same_model: aliases, rerolled, invisible, rules: gameRules, globals: list,
  };

  // Quello che è stato tolto dal gioco sta in un elenco a parte e non conta come lavoro.
  const functions = fields.filter(f => f.kind === 'funzione' && !f.removed), done = functions.filter(f => f.result && !f.partial), partial = functions.filter(f => f.result && f.partial);
  const open = functions.filter(f => !f.result), empty = fields.filter(f => FIXED[f.kind]), alive = hidden.filter(h => !h.removed);
  const isText = h => / test[oi], /.test(h.what), written = alive.filter(h => !isText(h)), texts = alive.filter(isText);
  const perStage = Object.keys(STAGES).map(s => [s, ...[open, partial, written, texts].map(l => l.filter(x => x.stage === +s).length)]).filter(r => r.slice(1).some(Boolean));
  const removed = [...list.map(g => [g.removed, code(g.name), g.why]), ...fields.map(f => [f.removed, code(f.path), f.what]), ...hidden.map(h => [h.removed, code(h.where), h.what]), ...removedVariants.map(v => [v.removed, code(v.id), v.title])].filter(r => r[0]);
  const ENTITIES = { en: 'nemici', ch: 'forzieri', tc: 'torce', po: 'porte', npc: 'abitanti', res: 'risorse', torst: 'altari', dig: 'mucchi di terra smossa', pap48: 'pappagalli', far50: 'farfalle', luc48: 'lucciole' };
  const rerolledRow = ([key, r]) => [code(key), r.map ? 'sì' : 'no', Object.entries(r.entities).map(([k, n]) => `${n} ${ENTITIES[k] || code(k)}`).join(', ') || '–'];
  const markdown = `# Rapporto dell'estrazione

Generato da \`tools/estrai/estrai.mjs\`: non si modifica a mano. La versione per le macchine è \`report.json\`.

Tutto quello che nel gioco è un **dato** sta nei JSON. Qui c'è, riga per riga, quello che dato non è: funzioni, stato del
momento, cose che il gioco genera mentre si gioca. Per ognuna c'è scritto che cos'è e dove finisce nel remake.

- **${functions.length} campi con una funzione**: di ${done.length} il risultato (un modello, un disegno, un valore) è già nei dati; di ${partial.length}
  c'è un momento solo, perché si muovono; ${open.length} sono codice da riscrivere.
- **${alive.length} contenuti che vivono solo dentro le funzioni**: ${written.length} fra regole, generatori e modelli, e ${texts.length} gruppi di testi. Qui c'è scritto
  dove stanno e che cosa fanno; i valori completi si leggono nel sorgente quando si arriva alla loro tappa.
- **${gameRules.length} funzioni che cambiano vita, forza, oro o esperienza**, trovate cercando nei sorgenti: ${gameRules.filter(r => r.explained).length} sono spiegate qui sotto, le
  altre sono solo elencate, per non dimenticarle.
- **${removed.length} cose tolte dal gioco** ma ancora nel codice e nei dati: fuori dal conto delle tappe, da decidere con l'autore.
- **${empty.length} campi vuoti o fuori mappa** anche nell'originale${Object.keys(notes.empty).length ? `, e ${Object.values(notes.empty).reduce((a, b) => a + b, 0)} posti vuoti negli elenchi di ${Object.keys(notes.empty).join(', ')} (nei JSON sono \`null\`: negli spartiti sono pause)` : ''}.
- **${list.filter(g => !g.file).length} tabelle globali non estratte** perché non sono contenuti, ognuna con il motivo.

${table(['Tappa', 'Funzioni da riscrivere', 'Da rianimare', 'Regole e modelli nel codice', 'Gruppi di testi'], perStage.map(([s, ...n]) => [`${s} · ${STAGES[s]}`, ...n]))}
## Generato mentre si gioca

Di queste cose si porta l'**algoritmo**, non una fotografia.

- **Piani dei dungeon** (\`genDungeon\` e i suoi strati): riscritto in \`scripts/world/dungeon_generator.gd\` e confrontato con
  l'originale casella per casella (vedi \`tests/data/\`).
- **Mondo di Tomorrow**: tappa 7, che comincia solo dopo un piano approvato. Le sue tabelle ci sono già tutte
  (\`tables/tomorrow.json\`); le funzioni da riscrivere sono qui sotto, con tappa 7.
- **Zone rimescolate a ogni ingresso**: la tabella qui sotto dice quali sono, provate entrando due volte con un caso diverso. Il loro
  file è un esemplare: la regola che mette nemici e forzieri è \`genBiome\`, quella della Torre \`torStart\` e \`genWild\`.
- **Eventi del mondo, terra smossa, prezzi del giorno**: dipendono dalla data vera. L'estrazione ferma l'orologio al 15 giugno
  2026, ore 10; i casi importanti sono fra i momenti della storia (\`world/variants.json\`).
- **Forza dei nemici**: vita, attacco ed esperienza nelle zone sono quelli di un eroe di livello 1 a difficoltà normale. Nei
  momenti della storia questi campi non si confrontano, perché li dà una catena di regole: ${strength.map(code).join(', ')}.
  Anche \`definition.lv\` è già alzato: il livello della zona è \`lv0\`, quello dei nemici per un eroe di livello 1 è \`lv\`.
  Un goblin della Foresta (35 di vita, \`lv0\` 1) a difficoltà Normale ha 59 di vita con un eroe di livello 1, 83 al 10, 118 al 20, 155 al 30.
- **Arredi invisibili dei dungeon**: l'originale li mette ma non li disegna. È un suo difetto, nato con le stanze del Cuore (8.9): i modelli
  ci sono, con una nota. Se mostrarli o toglierli si decide con l'autore. ${Object.entries(invisible).map(([c, { note, dungeons }]) => `${code(c)}: ${note.replace('nell\'originale ', '')} (${dungeons.length} dungeon)`).join('; ')}.

${table(['Zona rimescolata', 'Cambia la mappa', 'Che cosa si sposta (fra due ingressi)'], Object.entries(rerolled).map(rerolledRow))}
## Funzioni dentro le tabelle

${table(['Dove', 'Che cos\'è', 'Nel remake', 'Tappa'], fields.filter(f => f.kind === 'funzione').map(f => [code(f.path), f.what + (f.note ? ` (${f.note})` : ''), f.removed ? 'Tolto dal gioco: vedi in fondo' : f.partial && f.result ? `Un momento è nei dati (${f.result}). ${f.remake}` : f.result ? `Già nei dati: ${f.result}. ${f.remake}` : f.remake, f.stage]))}
## Contenuti che vivono solo dentro il codice

Regole, generatori e modelli:

${table(['Dove', 'Che cos\'è', 'Tappa'], written.map(h => [code(h.where), h.what + (h.note ? ` (${h.note})` : ''), h.stage]))}
Testi:

${table(['Dove', 'Che cos\'è', 'Tappa'], texts.map(h => [code(h.where), h.what + (h.note ? ` (${h.note})` : ''), h.stage]))}
## Funzioni che cambiano i numeri

Trovate da \`tools/estrai/regole.mjs\` cercando nei sorgenti chi tocca vita, forza dei nemici, oro o esperienza. Prima di dire finita una
tappa si controlla che le sue siano state guardate tutte.

${table(['Dove', 'Funzione', 'Che cosa tocca', 'Spiegata sopra'], gameRules.map(r => [code(r.where), code(r.name), r.touches.join(', '), r.explained ? 'sì' : '']))}
## Tolto dal gioco

Nessuna strada porta più a queste cose. I dati ci sono, ma non sono lavoro da fare finché l'autore non chiede di recuperarle.

${table(['Che cosa', 'Descrizione', 'Perché non c\'è più'], removed.map(([why, name, what]) => [name, what, why]))}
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
    const names = list.filter(g => g.class === c && !g.file && !g.removed);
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

${Object.keys(byFile).sort().map(f => `## \`${f}\`\n\n${table(['Tabella', 'Che cos\'è'], byFile[f].map(g => [code(g.name), g.why + (g.removed ? ` (tolto dal gioco: ${g.removed})` : '')]))}`).join('\n')}`;

  return { json, markdown, index, problems, unused: compiled.filter(r => !r.used).map(r => r.path) };
}
