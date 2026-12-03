// Voxelia 3DS 1.9 - il combattimento più reattivo della 8.13 (src/combattimento/8zzzzzr_reattivo.js):
// - i nemici avvisano prima di colpire: si fermano, sopra compare un «!» rosso e per terra un cerchio rosso che si riempie
//   in mezzo secondo (un po' meno per i boss); quando è pieno colpisce, ma solo se sei ancora dentro e non stai rotolando;
// - la schivata perfetta: una capriola partita meno di tre decimi di secondo prima del colpo rallenta il tempo per un attimo
//   e il colpo dopo è un contrattacco con il doppio della forza;
// - il colpo si sente: un fermo immagine di qualche centesimo di secondo, il nemico bianco che scivola indietro;
// - il terzo colpo della catena fa barcollare i nemici normali (e perdono l'attacco che stavano preparando).
// La catena dell'arma (pressioni prenotate, colpo prima, coda saltata, «Perfetto!» al momento giusto) è in game.c.
#include "voxelia.h"
#include "story.h"

extern void hurtPfrom(float at);
extern float shake;
static float rxStop, rxSlow, rxDodgeT = -9;
static bool rxCtr;

// il tempo del mondo: fermo durante il fermo immagine, al 35% durante il rallentatore della schivata perfetta
float rxScale(float dt) {
	if (rxStop > 0) { rxStop -= dt; return 0; }
	if (rxSlow > 0) { rxSlow -= dt; return .35f; }
	return 1;
}
void rxHitstop(float t, Ent *e) {
	if (rxStop < t) rxStop = t;
	if (e && e->k == K_EN) e->fl = fmaxf(e->fl, .12f);
}
void rxStagger(Ent *e) { e->t1.rxS = gtime + .45f; e->t1.rxT = 0; flt(e->px, e->py, "Barcolla", 0xffe08a); }
bool rxStaggered(Ent *e) { return e->t1.rxS > gtime; }
void rxOnDodge(void) { rxDodgeT = gtime; }
float rxCounterMul(void) { if (!rxCtr) return 1; rxCtr = false; return 2; }

// un nemico vicino decide di colpire: comincia a prepararsi (true), il colpo arriva in rxTick
bool rxWind(Ent *e) {
	if (e->t1.rxT > 0 || rxStaggered(e)) return true;
	float w = e->boss ? .4f : .5f;
	e->t1.rxT = gtime + w; e->t1.rxW = w;
	e->t1.rxX = e->px + e->atkD[0] * .55f; e->t1.rxY = e->py + e->atkD[1] * .55f; e->t1.rxR = e->boss ? 1.45f : 1.05f;
	flt(e->px, e->py, "!", 0xff3a3a);
	return true;
}
bool rxBusy(Ent *e) { return e->t1.rxT > 0 || rxStaggered(e); }
void rxTick(float dt) {
	(void)dt;
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i];
		if (e->k != K_EN || e->t1.rxT <= 0 || gtime < e->t1.rxT) continue;
		e->t1.rxT = 0;
		if (e->hp <= 0) continue;
		bool in = hyp(P.px - e->t1.rxX, P.py - e->t1.rxY) < e->t1.rxR + .2f;
		if (!in) { flt(e->px, e->py, "A vuoto", 0x9a9aaa); continue; }
		if (P.iv > 0) {
			if (gtime - rxDodgeT < .3f && !rxCtr) { rxCtr = true; rxSlow = .5f; flt(P.px, P.py, "Schivata perfetta!", 0x8ce7ff); tone(1320, .08f, W_TRIANGLE, .05f); }
			else flt(P.px, P.py, "Schivata!", 0x8ce7ff);
			continue;
		}
		hurtPfrom(e->at);
		shake = fmaxf(shake, .2f);
	}
}
// il cerchio rosso che si riempie
extern void rStream(int s);
extern void flatEllipse(float cx, float cy, float z, float rx, float ry, u32 c, u8 a);
extern void flatRing(float cx, float cy, float z, float rx, float ry, float th, u32 c, u8 a);
void rxDraw(Ent *e) {
	if (e->t1.rxT <= 0) return;
	float k = 1 - (e->t1.rxT - gtime) / fmaxf(.05f, e->t1.rxW); if (k < 0) k = 0; if (k > 1) k = 1;
	float r = e->t1.rxR;
	rStream(2);
	flatRing(e->t1.rxX, e->t1.rxY, .3f, r, r, .07f, 0xff3a3a, 200);
	flatEllipse(e->t1.rxX, e->t1.rxY, .28f, r * k, r * k, 0xd02020, 110);
	rStream(1);
}
