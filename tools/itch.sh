#!/bin/sh
# 8.17.2: prepara la versione per itch.io in itch/html5/index.html. È voxelia.html con l'indirizzo del server ufficiale
# (window.GAME_SRV) al posto del segnaposto <!--WS-->: su itch.io il gioco gira su un dominio di itch, e senza questo il
# multigiocatore cercherebbe il server lì. Il resto (salvataggi, Studio, versioni precedenti) resta come in un file aperto
# da solo. La usa .github/workflows/itch.yml; VOXELIA_SERVER sceglie un altro server.
set -e
cd "$(dirname "$0")/.."
SRV=${VOXELIA_SERVER:-https://otboi2kx101p-production-9y6zqlkz.europe-west1.suga.run/}
rm -rf itch && mkdir -p itch/html5
sed "s#<!--WS-->#<script>window.GAME_SRV='$SRV'</script>#" voxelia.html > itch/html5/index.html
grep -q "window.GAME_SRV='" itch/html5/index.html || { echo "segnaposto <!--WS--> non trovato in voxelia.html"; exit 1; }
echo "itch/html5/index.html pronto ($(wc -c < itch/html5/index.html) byte, server $SRV)"
