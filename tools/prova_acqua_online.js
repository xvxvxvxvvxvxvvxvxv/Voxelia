// Verifica il protocollo del plugin con un archivio condiviso tra due avvii.
const assert = require('node:assert/strict');
const servizio = require('../server/tomorrow/acqua');
const archivio = new Map(), utenti = [];
let minuto = 480;
function avvia() {
  const azioni = {};
  servizio.setup({
    get gameMinute() { return minuto; },
    durableRoom(room, value) {
      if (value) archivio.set(room, JSON.stringify(value));
      return archivio.has(room) ? JSON.parse(archivio.get(room)) : null;
    },
    onClient(event, handler) { azioni[event] = handler; },
    broadcast(event, data, room) {
      for (const p of utenti.filter(p => p.room === room)) p.send(event, data);
    }
  });
  return azioni;
}
function entra(name, room) {
  const p = {name, room, zone:'tw:0,0', ricevuti:[],
    send(event, data) { this.ricevuti.push(data); }};
  utenti.push(p);
  return p;
}
const ultimo = p => p.ricevuti.at(-1);
let server = avvia();
const anna = entra('Anna','prima'), bruno = entra('Bruno','prima'), carlo = entra('Carlo','seconda');
const ripara = {azione:'chiusa', rev:0, id:'anna'};
server.azione(anna, ripara);
server.azione(bruno, {azione:'carovana', rev:0, id:'bruno'});
assert.deepEqual(ultimo(anna).stato, ultimo(bruno).stato);
assert.ok(ultimo(bruno).errore);
assert.equal(carlo.ricevuti.length, 0);
server.azione(anna, ripara);
assert.equal(ultimo(anna).errore, undefined);
server.azione(bruno, {azione:'apri', rev:1, id:'bruno-apre'});
assert.equal(ultimo(anna).stato.esito, 'aperta');
utenti.length = 0;
server = avvia();
const dora = entra('Dora','prima');
server.stato(dora);
assert.equal(ultimo(dora).stato.esito, 'aperta');
server.stato(carlo);
assert.equal(ultimo(carlo).stato, null);
utenti.push(carlo);
const clock = Date.now;
try {
  Date.now = () => 1000;
  server.azione(carlo, {azione:'carovana', rev:0, id:'carlo'});
  assert.equal(ultimo(carlo).stato.esito, 'carovana');
  Date.now = () => 151001;
  minuto += 150;
  server = avvia();
  server.stato(carlo);
  assert.equal(ultimo(carlo).stato.esito, 'consegnata');
  assert.equal(ultimo(carlo).stato.carico, 12);
  const consegna = ultimo(carlo).stato;
  server.stato(carlo);
  assert.deepEqual(ultimo(carlo).stato, consegna);
} finally { Date.now = clock; }
console.log('Scelte incompatibili, retry, ingresso tardivo, isolamento e consegna verificati.');
