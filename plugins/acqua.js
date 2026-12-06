module.exports = {
  name: 'Acqua del borgo',
  version: '1.0',
  setup(api) {
    const giorno = minuto => Math.floor(minuto / 1440) + 1;
    function vista(room) {
      const stato = api.durableRoom(room);
      if (stato?.esito === 'carovana' && Date.now() >= stato.arrivo) {
        return {...stato, esito:'consegnata', carico:12,
          giorno:stato.giornoArrivo, rev:2};
      }
      return stato;
    }
    const inBorgo = p => p.room && p.zone === 'tw:0,0';
    api.onClient('stato', p => {
      if (p.room) p.send('stato', {room:p.room, stato:vista(p.room)});
    });
    api.onClient('azione', (p, d) => {
      if (!p.room || !d || typeof d.id !== 'string' || !/^[a-zA-Z0-9-]{1,80}$/.test(d.id)) return;
      const stato = vista(p.room);
      const rispondi = (stato, errore) => p.send('stato', {room:p.room, stato, errore, id:d.id});
      if (stato && [stato.sceltaId, stato.aperturaId].includes(d.id)) return rispondi(stato);
      if (!inBorgo(p)) return rispondi(stato, 'Torna al villaggio per agire sul contratto.');
      let prossimo;
      if (!stato && d.rev === 0 && ['chiusa','carovana'].includes(d.azione)) {
        prossimo = {esito:d.azione, rev:1, da:p.name, sceltaId:d.id};
        if (d.azione === 'carovana') {
          prossimo.arrivo = Date.now() + 150000;
          prossimo.giornoArrivo = giorno(api.gameMinute + 150);
        }
      } else if (stato?.esito === 'chiusa' && d.rev === stato.rev && d.azione === 'apri') {
        prossimo = {...stato, esito:'aperta', rev:2, giorno:giorno(api.gameMinute), aperturaId:d.id};
      } else return rispondi(stato, 'Il borgo ha già aggiornato il contratto. Controlla il registro.');
      try { api.durableRoom(p.room, prossimo); }
      catch (e) { api.log(e.message); return rispondi(stato, 'Salvataggio del borgo fallito. Riprova.'); }
      api.broadcast('stato', {room:p.room, stato:prossimo, id:d.id}, p.room);
    });
  }
};
