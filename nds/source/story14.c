// Voxelia 3DS 1.11 - le parti del browser che mancavano ancora (src/storia/7_3_*.js e 7_48_*.js):
// - la pesca rifatta della 7.3: lancio a forza, ombre sotto l'acqua, abboccate finte, lotta con la zona dorata, pesci
//   leggendari, il diario del pescatore e i record; la canna di Gino, il pescato da vendere a Nella e Ida;
// - Stefano «il Cavallo Pazzo» e la Puledra: le cinque uscite in mare (scogliera, banco, fossa, grotta, naufragio) con i
//   loro pesci e le sei missioni, fino al Vecchio Testardo e alla canna del Cavallo Pazzo;
// - la battaglia navale dell'Ammiraglio Corvo: i cannoni nella tempesta contro la Vedova Nera (forza del colpo, manovra,
//   barili di rum, palle incatenate, fulmini), poi l'arrembaggio, la stiva e il Capitano Scarlatto;
// - le battaglie di Ryan il Pelato nella caserma: cinque campi, tre corsie, truppe, ordini, abilità, torri e accampamenti,
//   il Generale Varg; le missioni e l'Elmo del Pelato;
// - Thalassa dopo la Regina (7.48): il mistero della Perla rubata (Ilio, Basilio, il relitto, Zefiro, la capanna di Scirocco,
//   l'altare e la benedizione di Quetzal) e le sei Tavolette di Giada.
// Lo stato si salva in X.future2 (dopo i 64 byte di story12.c e story13.c): le partite di prima si aprono ancora.
#include "voxelia.h"
#include "story.h"
#define C_TXT C2D_Color32(232, 236, 244, 255)
#define C_MU C2D_Color32(154, 164, 184, 255)
#define C_GOLD C2D_Color32(245, 185, 66, 255)
#define C_SEA C2D_Color32(140, 210, 255, 255)
#define C_JADE C2D_Color32(110, 255, 192, 255)

#define XK_FS 56      // un punto di pesca (ntx, nty: verso l'acqua)
#define XK_REL 57     // il relitto della barca dalla vela arancione
#define XK_CAP 58     // la capanna di Scirocco nella giungla
#define XK_ALT 59     // l'altare della Perla davanti al tempio
#define XK_TAV 60     // una Tavoletta di Giada (xs: indice)
#define XK_TROOP 61   // una truppa (o una torre) di Aldoria nelle battaglie di Ryan
enum { XP_SEA = 64, XP_FDIA = 65, XP_FSELL = 66, XP_WAR = 67, XP_THAL = 68, XP_ROD = 69 };

extern J *dataRoot(void);
extern void sqReset(void);
extern void sqAdd(const char *ti, const char *sub, const char *tx);
extern int sqN(void);
extern void sqPlay(void (*cb)(void));
extern void goZoneAt(const char *to, float x, float y);
extern void hurtPfrom(float at);
extern char ZFROM[32];
static inline float dst(float ax, float ay, float bx, float by) { return hyp(ax - bx, ay - by); }

/* ================= lo stato ================= */
#define NFI 28
typedef struct __attribute__((packed)) {
	u8 v, rod, per, tav, bl;   // la canna (0..3), la Perla (0..6), le tavolette lette (bit), la benedizione di Quetzal
	u8 bat[5];                 // le battaglie vinte, per campo
	u16 navw;                  // le battaglie navali vinte
	u16 unl;                   // le missioni di Stefano (bit 0..5) e di Ryan (bit 8..12) finite
	u16 fish[NFI];             // i pesci presi, per specie
	float frec[NFI];           // il record di ogni specie, in kg
} X14;
_Static_assert(sizeof(X14) <= sizeof(((HeroX *)0)->future2), "X14 troppo grande");
#define S (*(X14 *)X.future2)

static J *XB, *FISHT, *FGR, *SEAG, *ROD, *FRN, *BATS, *UT, *ABL, *TAV48, *PERS, *NAVJ, *XMW, *XMN;
static int NF;
static void d14(void) {
	if (XB) return;
	J *r = dataRoot(); XB = jget(r, "X11");
	FISHT = jget(XB, "FISHT"); FGR = jget(XB, "FGR"); SEAG = jget(XB, "SEAG"); ROD = jget(XB, "ROD"); FRN = jget(XB, "FRN");
	BATS = jget(XB, "BATS"); UT = jget(XB, "UT"); ABL = jget(XB, "ABL"); TAV48 = jget(XB, "TAV48"); PERS = jget(XB, "PERS"); NAVJ = jget(XB, "NAV");
	J *xm = jget(r, "XM"); XMW = jget(xm, "war"); XMN = jget(xm, "nav");
	NF = 0; JFOR(f, FISHT) NF++; if (NF > NFI) NF = NFI;
}
static J *fishJ(int i) { return jat(FISHT, i); }
static int fishIdx(const char *id) { int i = 0; JFOR(f, FISHT) { if (i >= NFI) break; if (!strcmp(jgs(f, "id", ""), id)) return i; i++; } return -1; }
static bool zoneIs(const char *p) { return !strncmp(Zk, p, strlen(p)); }
static void spotNear(float fx, float fy, float *ox, float *oy) { int u, v; nearFree((int)fx, (int)fy, &u, &v); *ox = u + .5f; *oy = v + .5f; }
static Ent *npcFind(const char *id) { for (int i = 0; i < NENT; i++) if (ents[i].k == K_NPC && ents[i].nid >= 0 && !strcmp(NPCS[ents[i].nid].id, id)) return &ents[i]; return NULL; }
static int enemiesLeft(void) { int n = 0; for (int i = 0; i < NENT; i++) if (ents[i].k == K_EN && ents[i].hp > 0) n++; return n; }
static void fix14(void) { if (S.v != 1) { memset(&S, 0, sizeof S); S.v = 1; } }
static J *qJ(int qi) { return jget(jget(dataRoot(), "QT"), QT[qi].id); }

// le missioni di Stefano e di Ryan: aprono la tappa dopo (P.unl ha solo 12 posti, già quasi tutti presi)
int t14Unl(const char *k, bool add) {
	if (!k) return -1;
	int b = -1;
	if (!strncmp(k, "ste", 3) && k[3] >= '1' && k[3] <= '6' && !k[4]) b = k[3] - '1';
	else if (!strncmp(k, "ry", 2) && k[2] >= '1' && k[2] <= '5' && !k[3]) b = 8 + k[2] - '1';
	if (b < 0) return -1;
	fix14();
	if (add) S.unl |= 1u << b;
	return (S.unl >> b) & 1;
}

/* ================= la pesca ================= */
enum { F_AIM, F_FLY, F_WAIT, F_BITE, F_FIGHT, F_LAND, F_END };
typedef struct { float x, y, vx, vy, s, al; bool ch, flee; } Sh;
static struct {
	bool on; int ph; float pw, pd; bool hold, good, sea, sk;
	float sx, sy, dx, dy, bx, by, k;
	int f; float tw, nb[4]; int nnb; float nibT, te, endT;
	float fp, ft, fs, ftT, zc, zv, zw, pr, dash, dw, jt, jx, jto, deep, nd, nj, ndp; bool inz;
	Sh sh[5]; int nsh;
	float rip[4][3]; int nrip;
	char msg[120];
	int rf; float rkg; bool rnw, rrec;
} F;
static float fnum(int i, const char *k, float d) { return jgn(fishJ(i), k, d); }
static const char *fname(int i) { return jgs(fishJ(i), "n", "?"); }
static int frar(int i) { return (int)fnum(i, "r", 0); }
static const char *fkgS(float k) { static char b[24]; if (k >= 10) snprintf(b, sizeof b, "%.0f kg", k); else if (k >= 1) snprintf(b, sizeof b, "%.1f kg", k); else snprintf(b, sizeof b, "%d g", (int)roundf(k * 1000)); return b; }
static const u32 FRC[5] = {0xc8ccd4, 0x5ad65a, 0x4aa3ff, 0xb866ff, 0xffae2b};
static void fripAdd(float x, float y, float s) { if (F.nrip >= 4) { memmove(F.rip, F.rip + 1, sizeof F.rip[0] * 3); F.nrip = 3; } F.rip[F.nrip][0] = x; F.rip[F.nrip][1] = y; F.rip[F.nrip][2] = gtime; F.nrip++; (void)s; }
static bool isNight(void) { return NK > .5f; }
// quale pesce abbocca: i mari di Stefano hanno i loro pesci e la loro leggenda, il porto i pesci del molo
static int fishPick(bool good) {
	J *G = jget(FGR, Zk); float rb = (S.rod >= 2 ? 1.6f : 1) * (S.rod >= 3 ? 1.3f : 1) * (good ? 1.5f : 1);
	J *T = jget(G, "t");
	if (T) {
		const char *lgid = jgs(G, "leg", ""); int lg = fishIdx(lgid);
		bool qa = false; const char *qid = jgs(G, "q", ""); for (int i = 0; i < P.nq; i++) if (!strcmp(QT[P.q[i].id].id, qid)) qa = true;
		bool got = lg >= 0 && S.fish[lg] > 0;
		if (lg >= 0 && (strcmp(lgid, "vecchio_testardo") || qa || got)) { float ch = (qa && !got ? .1f : .018f) * (good ? 1.6f : 1) * (S.rod >= 3 ? 1.3f : 1); if (frnd() < ch) return lg; }
		float tot = 0; JFOR(w, T) { int i = fishIdx(w->key); if (i >= 0) tot += jnum(w, 0) * (frar(i) >= 2 ? rb : 1); }
		float r = frnd() * tot; int last = -1;
		JFOR(w, T) { int i = fishIdx(w->key); if (i < 0) continue; last = i; if ((r -= jnum(w, 0) * (frar(i) >= 2 ? rb : 1)) < 0) return i; }
		return last >= 0 ? last : 0;
	}
	bool nt = isNight(); float tot = 0;
	for (int i = 0; i < NF; i++) { if (fnum(i, "sea", 0) || (fnum(i, "nt", 0) && !nt) || fnum(i, "w", 0) <= 0) continue; tot += fnum(i, "w", 0) * (fnum(i, "p", 0) >= 30 ? rb : 1); }
	float r = frnd() * tot;
	for (int i = 0; i < NF; i++) { if (fnum(i, "sea", 0) || (fnum(i, "nt", 0) && !nt) || fnum(i, "w", 0) <= 0) continue; if ((r -= fnum(i, "w", 0) * (fnum(i, "p", 0) >= 30 ? rb : 1)) < 0) return i; }
	return 0;
}
static void fishNibbles(float tw) { F.nnb = (int)(frnd() * 3.2f); for (int i = 0; i < F.nnb; i++) F.nb[i] = gtime + 1 + frnd() * fmaxf(.2f, tw - gtime - 1.7f);
	for (int a = 0; a < F.nnb; a++) for (int b = a + 1; b < F.nnb; b++) if (F.nb[b] < F.nb[a]) { float t = F.nb[a]; F.nb[a] = F.nb[b]; F.nb[b] = t; } }
static void fishShadow(bool fresh) {
	float kg1 = jnum(jat(jget(fishJ(F.f), "kg"), 1), 1), big = fminf(1.6f, .5f + log10f(1 + kg1) * .5f), a = frnd() * 6.28f;
	if (fresh) { int j = 0; for (int i = 0; i < F.nsh; i++) if (!F.sh[i].ch || F.sh[i].flee) F.sh[j++] = F.sh[i]; F.nsh = j; }
	if (F.nsh >= 5) F.nsh = 4;
	memmove(F.sh + 1, F.sh, sizeof(Sh) * F.nsh); F.nsh++;
	F.sh[0] = (Sh){F.bx + cosf(a) * 2.2f, F.by + sinf(a) * 2.2f, 0, 0, big, 1, true, false};
	while (F.nsh < 4) { float b = frnd() * 6.28f, r = 1 + frnd() * 1.8f; F.sh[F.nsh++] = (Sh){F.bx + cosf(b) * r, F.by + sinf(b) * r, 0, 0, .35f + frnd() * .5f, 1, false, false}; }
}
static Ent *FSPOT;
static void fishStart(void) {
	Ent *sp = FSPOT; memset(&F, 0, sizeof F); F.on = true; F.ph = F_AIM; F.pd = 1; F.sea = zoneIs("mare_");
	F.dx = sp ? sp->ntx : P.dr[0]; F.dy = sp ? sp->nty : P.dr[1]; if (F.dx == 0 && F.dy == 0) F.dy = 1;
	P.dr[0] = F.dx; P.dr[1] = F.dy; P.face = faceOf(F.dx, F.dy);
	F.sx = P.px; F.sy = P.py; F.f = -1;
	snprintf(F.msg, sizeof F.msg, "Tieni premuto A per caricare il lancio, poi lascia.");
}
static void fishStop(const char *m) { F.on = false; FSPOT = NULL; if (m) msg("%s", m); }
static bool wat(float a, float b) { int x = (int)a, y = (int)b; return x > 0 && y > 0 && x < N - 1 && y < N - 1 && M[y][x] == 2; }
static void fishCastTo(void) {
	float d = (F.sea ? 1.3f : .9f) + F.pw * (F.sea ? 3.4f : 2.4f), bx = F.sx + F.dx * d, by = F.sy + F.dy * d; bool ok = wat(bx, by);
	for (int k = 1; k <= 12 && !ok; k++) {
		if (wat(bx + F.dx * .25f * k, by + F.dy * .25f * k)) { bx += F.dx * .25f * k; by += F.dy * .25f * k; ok = true; break; }
		if (wat(bx - F.dx * .25f * k, by - F.dy * .25f * k)) { bx -= F.dx * .25f * k; by -= F.dy * .25f * k; ok = true; break; }
	}
	F.bx = bx; F.by = by;
}
static void fishFightStart(void) {
	int r = frar(F.f), rod = S.rod ? S.rod : 1; float d = fnum(F.f, "d", .3f);
	F.ph = F_FIGHT; F.hold = false; tone(520, .08f, W_SQUARE, .05f); shake = fmaxf(shake, .2f);
	F.fp = .5f; F.ft = .5f; F.fs = .12f + d * .42f; F.ftT = 0; F.zc = .5f; F.zv = 0; F.zw = fmaxf(.15f, .27f + (rod - 1) * .04f - .02f * r); F.pr = .32f;
	F.dash = 0; F.dw = 0; F.jt = -1; F.deep = 0; F.nd = 3 + frnd() * 3; F.nj = 5 + frnd() * 4; F.ndp = 6 + frnd() * 4;
	snprintf(F.msg, sizeof F.msg, "%s", r >= 4 ? "È ENORME! Tieni il pesce dentro la zona dorata!" : "Ha abboccato! Tieni il pesce dentro la zona dorata.");
}
static void fishLand(void) {
	int i = F.f; J *kg = jget(fishJ(i), "kg"); float a = jnum(jat(kg, 0), .2f), b = jnum(jat(kg, 1), 1), u = powf(frnd(), 1.8f), w = roundf((a + (b - a) * u) * 100) / 100;
	bool nw = !S.fish[i], rec = !nw && w > S.frec[i];
	if (S.fish[i] < 65000) S.fish[i]++; if (!(S.frec[i] >= w)) S.frec[i] = w;
	F.rf = i; F.rkg = w; F.rnw = nw; F.rrec = rec; F.ph = F_LAND; F.k = 0;
	const char *id = jgs(fishJ(i), "id", ""); int r = frar(i);
	if (!strcmp(id, "stivale")) snprintf(F.msg, sizeof F.msg, "Hai tirato su... uno stivale vecchio.");
	else snprintf(F.msg, sizeof F.msg, "%s%s · %s%s", r >= 4 ? "LEGGENDARIO! " : "Preso! ", fname(i), fkgS(w), nw ? " · nuova specie!" : rec ? " · nuovo record!" : "");
	if (r >= 4) { JINGLE(.09f, W_TRIANGLE, 72, 76, 79, 84, 88, 91); shake = .5f; char b2[64]; snprintf(b2, sizeof b2, "%s · %s", fname(i), fkgS(w)); banner("Pesce leggendario!", b2); }
	else if (r >= 2) JINGLE(.09f, W_TRIANGLE, 72, 76, 79, 84); else JINGLE(.09f, W_TRIANGLE, 67, 72, 76);
	for (int k = 0; k < P.nq; k++) {
		const QuestDef *T = &QT[P.q[k].id]; if (T->t != QK_FISH || qReady(&P.q[k])) continue;
		const char *qf = T->f ? T->f : "any";
		bool ok = !strcmp(qf, "any") ? (strcmp(id, "stivale") && (!jgn(qJ(P.q[k].id), "zb", 0) || zoneIs("mare_"))) : !strcmp(qf, id);
		if (ok) { P.q[k].c++; msg("%s: %d/%d", T->ti, P.q[k].c, T->n ? T->n : 1); if (qReady(&P.q[k])) JINGLE(.1f, W_TRIANGLE, 67, 72); }
	}
	npcMarks(); saveGame();
}
static void fishKey(bool on) {
	if (!F.on) return;
	if (F.ph == F_AIM) { if (on) F.hold = true; else if (F.hold) { F.hold = false; F.good = F.pw >= .62f && F.pw <= .9f; fishCastTo(); F.ph = F_FLY; F.k = 0; snprintf(F.msg, sizeof F.msg, "%s", F.good ? "Lancio perfetto! L'amo vola lontano." : "Lancio!"); tone(300, .1f, W_NOISE, .04f); } }
	else if (F.ph == F_WAIT && on && !F.sk) {
		F.sk = true; if (F.nsh) F.sh[0].flee = true;
		F.tw = gtime + 3.2f + frnd() * 3; fishNibbles(F.tw); F.f = fishPick(F.good); fishShadow(true);
		snprintf(F.msg, sizeof F.msg, "%s", F.nibT > 0 && gtime - F.nibT < .5f ? "Era solo un assaggio! Il pesce è scappato: aspetta che abbocchi davvero." : "Troppo presto! Hai spaventato il pesce.");
		tone(170, .15f, W_SINE, .05f);
	}
	else if (F.ph == F_BITE && on) fishFightStart();
	else if (F.ph == F_FIGHT) F.hold = on;
	else if (F.ph == F_END && on && gtime - F.endT > .5f) fishStart();
}
static void fishFight(float dt) {
	int r = frar(F.f); float d = fnum(F.f, "d", .3f); bool leg = r >= 4;
	F.ftT -= dt;
	if (F.ftT <= 0 || fabsf(F.ft - F.fp) < .02f) { F.ftT = .6f + frnd() * (1.8f - d); float rg = .25f + d * .6f; F.ft = fmaxf(.04f, fminf(.96f, F.fp + (frnd() - .5f) * rg * 2)); }
	if (r >= 3 || leg) {
		F.nd -= dt; if (F.nd <= 0 && F.dw <= 0 && F.jt < 0) { F.dw = .45f; F.nd = (leg ? 3.5f : 5) + frnd() * 3; tone(200, .1f, W_SAW, .04f); }
		if (F.dw > 0) { F.dw -= dt; if (F.dw <= 0) { F.dw = 0; F.dash = .55f; F.ft = F.fp < .5f ? .9f + frnd() * .08f : .02f + frnd() * .08f; shake = fmaxf(shake, .15f); } }
	}
	if (r >= 2 && F.jt < 0) { F.nj -= dt; if (F.nj <= 0) { F.nj = (leg ? 4 : 7) + frnd() * 4; F.jt = 0; F.jx = F.fp; F.jto = fmaxf(.05f, fminf(.95f, F.fp + (frnd() - .5f) * .7f)); tone(400, .08f, W_TRIANGLE, .04f); } }
	if (F.jt >= 0) { F.jt += dt; F.fp = F.jx + (F.jto - F.jx) * fminf(1, F.jt / .9f); if (F.jt >= .9f) { F.jt = -1; fripAdd(F.bx, F.by, 1.4f); sparks(F.bx, F.by, 10, 0xffffff, 60); tone(200, .12f, W_SINE, .04f); } }
	else { float sp = F.fs * (F.dash > 0 ? 2.4f : 1); F.dash = fmaxf(0, F.dash - dt); float df = F.ft - F.fp; F.fp += (df > 0 ? 1 : -1) * fminf(fabsf(df), sp * dt) + (frnd() - .5f) * dt * .05f; F.fp = fmaxf(0, fminf(1, F.fp)); }
	if (leg) { F.ndp -= dt; if (F.ndp <= 0 && F.deep <= 0) { F.deep = 2.6f; F.ndp = 7 + frnd() * 4; snprintf(F.msg, sizeof F.msg, "Va a fondo! La zona si stringe: tieni duro!"); tone(90, .3f, W_SINE, .06f); }
		if (F.deep > 0) { F.deep -= dt; if (F.deep <= 0) snprintf(F.msg, sizeof F.msg, "Tieni il pesce dentro la zona dorata!"); } }
	float zw = F.zw * (F.deep > 0 ? .78f : 1);
	F.zv += (F.hold ? 3.2f : -3.2f) * dt; F.zv *= 1 - 1.8f * dt; F.zc += F.zv * dt;
	if (F.zc < zw / 2) { F.zc = zw / 2; F.zv = -F.zv * .35f; } if (F.zc > 1 - zw / 2) { F.zc = 1 - zw / 2; F.zv = -F.zv * .35f; }
	F.inz = F.jt < 0 && fabsf(F.fp - F.zc) < zw / 2;
	if (F.jt < 0) F.pr += F.inz ? (.3f - .02f * r) * dt : -(.1f + .012f * r) * dt;
	if (F.inz && frnd() < .08f) tone(600 + F.pr * 500, .025f, W_TRIANGLE, .02f);
	if (F.pr >= 1) fishLand();
	else if (F.pr <= 0) { F.ph = F_END; F.endT = gtime; F.rf = -1; snprintf(F.msg, sizeof F.msg, leg ? "%s ha spezzato la lenza ed è tornato negli abissi." : "Il pesce si è liberato ed è scappato.", fname(F.f)); tone(120, .3f, W_SAW, .05f); }
}
static void fishTick(float dt) {
	if (!F.on) return;
	if (PM != PM_NONE) return;
	if (dst(P.px, P.py, F.sx, F.sy) > 1.3f) { fishStop("Hai smesso di pescare."); return; }
	if (F.ph == F_AIM && F.hold) { F.pw += F.pd * dt * 1.05f; if (F.pw > 1) { F.pw = 1; F.pd = -1; } if (F.pw < 0) { F.pw = 0; F.pd = 1; } }
	if (F.ph == F_FLY) { F.k += dt / .65f; if (F.k >= 1) { F.k = 1; F.ph = F_WAIT; F.f = fishPick(F.good); F.tw = gtime + (2.4f + frnd() * 3.8f) * (F.good ? .7f : 1) * (F.sea ? .85f : 1); fishNibbles(F.tw); fishShadow(true);
		snprintf(F.msg, sizeof F.msg, "Il galleggiante dondola... guarda le ombre sotto l'acqua."); tone(260, .07f, W_SINE, .04f); fripAdd(F.bx, F.by, 1.2f); sparks(F.bx, F.by, 8, 0xcfe8ff, 50); } }
	if (F.ph == F_WAIT) {
		for (int i = 0; i < F.nsh; i++) {
			Sh *s = &F.sh[i];
			if (s->flee) { float dx = s->x - F.bx, dy = s->y - F.by, d = hyp(dx, dy); if (d < .01f) d = 1; s->x += dx / d * dt * 4; s->y += dy / d * dt * 4; s->al -= dt * 1.5f; continue; }
			if (s->ch && gtime > F.tw - 1.6f) { s->x += (F.bx - s->x) * fminf(1, dt * 1.6f); s->y += (F.by - s->y) * fminf(1, dt * 1.6f); }
			else { s->vx += (frnd() - .5f) * dt * 3; s->vy += (frnd() - .5f) * dt * 3; float dx = F.bx - s->x, dy = F.by - s->y, d = hyp(dx, dy); if (d > 2.4f) { s->vx += dx / d * dt * 1.4f; s->vy += dy / d * dt * 1.4f; } s->vx *= .97f; s->vy *= .97f; s->x += s->vx * dt; s->y += s->vy * dt; }
		}
		{ int j = 0; for (int i = 0; i < F.nsh; i++) if (!F.sh[i].flee || F.sh[i].al > 0) F.sh[j++] = F.sh[i]; F.nsh = j; }
		if (F.nnb && gtime >= F.nb[0]) { memmove(F.nb, F.nb + 1, sizeof(float) * 3); F.nnb--; F.nibT = gtime; tone(330, .04f, W_SINE, .03f); fripAdd(F.bx, F.by, .5f); }
		if (gtime >= F.tw) { F.ph = F_BITE; F.te = gtime + 1 * (S.rod >= 2 ? 1.15f : 1) * (frar(F.f) >= 4 ? .75f : 1); snprintf(F.msg, sizeof F.msg, "ABBOCCA! Ferra subito (A)!");
			tone(880, .1f, W_TRIANGLE, .05f); tone(660, .12f, W_SQUARE, .04f); fripAdd(F.bx, F.by, 1.6f); sparks(F.bx, F.by, 14, 0xffffff, 70); shake = fmaxf(shake, .12f); }
	}
	if (F.ph == F_BITE && gtime > F.te) { F.ph = F_END; F.endT = gtime; F.rf = -1; snprintf(F.msg, sizeof F.msg, "Troppo lento a ferrare: il pesce ha mangiato l'esca ed è scappato."); tone(150, .2f, W_SINE, .04f); }
	if (F.ph == F_FIGHT) fishFight(dt);
	if (F.ph == F_LAND) { F.k += dt / .8f; if (F.k >= 1) { F.ph = F_END; F.endT = gtime; } }
}
// il galleggiante, la lenza, le ombre e le increspature
static void fishDraw(void) {
	if (!F.on) return;
	for (int i = 0; i < F.nrip; i++) { float k = (gtime - F.rip[i][2]) / 1.4f; if (k < 0 || k > 1) continue; flatRing(F.rip[i][0], F.rip[i][1], -2.5f, .2f + k * 1.2f, .2f + k * 1.2f, .05f, 0xe6f5ff, (u8)((1 - k) * 170)); }
	if (F.ph == F_AIM) {
		float d = (F.sea ? 1.3f : .9f) + F.pw * (F.sea ? 3.4f : 2.4f), x = F.sx + F.dx * d, y = F.sy + F.dy * d; bool good = F.pw >= .62f && F.pw <= .9f;
		for (int i = 1; i <= 10; i++) { float k = i / 10.f, px2 = F.sx + F.dx * d * k, py2 = F.sy + F.dy * d * k, z = 20 + sinf(k * 3.14159f) * 36 * (.4f + F.pw) - k * 23; boxA(px2 - .03f, py2 - .03f, z, .06f, .06f, .6f, 0xffffff, 1.2f, 150); }
		float p = 1 + sinf(gtime * 8) * .1f; flatRing(x, y, -2.5f, .45f * p, .45f * p, .06f, good ? 0xffd75a : 0xffffff, 230);
		return;
	}
	if (F.ph >= F_WAIT && F.ph <= F_FIGHT) for (int i = 0; i < F.nsh; i++) { Sh *s = &F.sh[i]; float a = (s->flee ? s->al : 1) * (F.ph == F_WAIT ? 1 : .4f); flatEllipse(s->x, s->y, -2.8f, .35f * s->s, .2f * s->s, s->ch && frar(F.f) >= 3 ? 0x4a3a10 : 0x0a1a2a, (u8)(110 * a)); }
	float bx = F.bx, by = F.by, bz = -1;
	if (F.ph == F_FLY) { bx = F.sx + (F.bx - F.sx) * F.k; by = F.sy + (F.by - F.sy) * F.k; bz = sinf(F.k * 3.14159f) * 40; }
	else if (F.ph == F_WAIT) bz = -1 + sinf(gtime * 3) * .6f + (gtime - F.nibT < .3f ? -2 : 0);
	else if (F.ph == F_BITE) bz = -3.5f + sinf(gtime * 25) * 1.5f;
	else if (F.ph == F_FIGHT) { bx += (F.fp - .5f) * 1.4f * F.dy; by -= (F.fp - .5f) * 1.4f * F.dx; bz = F.jt >= 0 ? sinf(fminf(1, F.jt / .9f) * 3.14159f) * 30 : -3; }
	else if (F.ph == F_LAND) { bx = F.bx + (P.px - F.bx) * F.k; by = F.by + (P.py - F.by) * F.k; bz = sinf(F.k * 3.14159f) * 30 + F.k * 14; }
	if (F.ph == F_END) return;
	// la lenza: dalla punta della canna al galleggiante
	float tx = P.px + F.dx * .8f, ty = P.py + F.dy * .8f, tz = 34;
	for (int i = 0; i <= 8; i++) { float k = i / 8.f, x = tx + (bx - tx) * k, y = ty + (by - ty) * k, z = tz + (bz - tz) * k - sinf(k * 3.14159f) * (F.ph == F_FIGHT ? 2 : 8); boxA(x - .015f, y - .015f, z, .03f, .03f, .4f, 0xe8e8e8, 1, 200); }
	boxA(P.px + F.dx * .3f - .03f, P.py + F.dy * .3f - .03f, 14, .06f, .06f, 20, 0x8a6a42, 1, 255);
	if (F.ph == F_FIGHT && F.jt >= 0) { boxA(bx - .25f, by - .08f, bz, .5f, .16f, 4, FRC[frar(F.f)], 1.2f, 255); return; }
	boxA(bx - .08f, by - .08f, bz, .16f, .16f, 2, 0xe03a2a, 1.2f, 255); boxA(bx - .08f, by - .08f, bz + 2, .16f, .16f, 1.5f, 0xffffff, 1.2f, 255);
}

/* ================= la battaglia navale ================= */
typedef struct { float x, y, x2, y2, k, T; bool en, hit, perf, ch, bar; } Ball;
static struct {
	bool on; int ph; float hp, ehp, pw, pd; bool hold; float rl, ecd, inc, mcd, ev, t, sink, shk; int chg;
	bool br; float brx, bry, brt, bt, lt, bolt, bx, by;
	Ball b[20]; int nb; bool go;
} V;
static float MEX, MEY, MEW, MEH, ENX, ENY, ENW, ENH;
static bool ARRW;
static void navSetup(void) {
	J *me = jget(NAVJ, "me"), *en = jget(NAVJ, "en");
	MEX = jnum(jat(me, 0), 13); MEY = jnum(jat(me, 1), 27); MEW = jnum(jat(me, 2), 3); MEH = jnum(jat(me, 3), 12);
	V.bx = jnum(jat(en, 0), 32); V.by = jnum(jat(en, 1), 27); ENW = jnum(jat(en, 2), 3); ENH = jnum(jat(en, 3), 12); ENX = V.bx; ENY = V.by;
}
static void navInit(void) { memset(&V, 0, sizeof V); V.on = true; V.hp = 100; V.ehp = 100; V.pd = 1; V.ecd = 3.5f; V.ev = -9; V.inc = -1; V.bt = 7; V.lt = 6; }
static void navGo(void) { navInit(); goZone("mare"); }
static void navStart(void) {
	if (P.lv < 4) { msg("L'Ammiraglio non ti fa salire a bordo: torna al livello 4."); return; }
	uiClose(); d14();
	sqReset(); int k = 0, n = 0; JFOR(c, jget(XB, "STORM")) n++;
	JFOR(c, jget(XB, "STORM")) { char sub[48]; snprintf(sub, sizeof sub, "La Sfida · %d/%d", ++k, n); sqAdd("Battaglia navale", sub, jstr(c, "")); }
	if (sqN()) sqPlay(navGo); else navGo();
}
static void navFire(bool chain) {
	float mx = MEX, ecx = ENX - ENW / 2, tp = (ecx - mx) / 26, err = fabsf(V.pw - tp); bool hit = chain || err <= .065f, perf = chain || err < .018f;
	float lx = mx + V.pw * 26, ly = MEY - MEH / 2 + (frnd() - .5f) * 5;
	Ball b = {mx, ly, hit ? ecx : lx, ENY - ENH / 2 + (frnd() - .5f) * 5, 0, .9f, false, hit, perf, chain, false};
	if (!chain && V.br && fabsf(lx - V.brx) < 1.3f) b = (Ball){mx, ly, V.brx, V.bry, 0, .8f, false, false, false, false, true};
	if (V.nb < 20) V.b[V.nb++] = b;
	V.rl = 1.05f; V.pw = 0; V.pd = 1; V.shk = .15f; tone(70, .25f, W_SQUARE, .08f); sparks(mx, MEY - MEH / 2, 8, 0xffd04a, 60);
}
static void navHold(bool on) { if (!V.on || V.ph) return; if (on) { if (V.rl <= 0) V.hold = true; } else if (V.hold) { V.hold = false; navFire(false); } }
static void navEvade(void) { if (!V.on || V.ph || V.mcd > 0) return; V.ev = V.t; V.mcd = 1.4f; tone(300, .1f, W_NOISE, .04f); msg("Manovra!"); }
static void navChain(void) { if (!V.on || V.ph || V.chg < 3 || V.rl > 0) return; V.chg = 0; navFire(true); msg("Palla incatenata!"); }
static void navLose(void) { V.on = false; banner("La tua nave è affondata", "I pescatori ti riportano al porto"); P.hp = fmaxf(P.hp, P.mx * .5f); goZone("porto"); }
static void navBoard(void) { V.on = false; goZone("arrembaggio"); }
static void navTick(float dt) {
	if (!V.on || strcmp(Zk, "mare")) return;
	if (PM != PM_NONE) return;
	V.t += dt;
	if (V.shk > 0) { V.shk -= dt; shake = fmaxf(shake, .1f); }
	if (!V.ph) {
		ENX = V.bx + sinf(V.t * .45f) * 3.2f; ENY = V.by + sinf(V.t * .3f) * 2;
		V.lt -= dt; if (V.lt <= 0) { V.lt = 6 + frnd() * 7; tone(55, .7f, W_SAW, .06f); V.bolt = .25f;
			if (frnd() < .45f) { if (frnd() < .5f) { V.hp -= 4; flt(P.px, P.py, "Fulmine! -4 scafo", 0xcfe8ff); } else { V.ehp = fmaxf(1, V.ehp - 6); flt(ENX - 1.5f, ENY - 6, "Fulmine! -6", 0xcfe8ff); } } }
		if (V.bolt > 0) V.bolt -= dt;
		if (!V.br) { V.bt -= dt; if (V.bt <= 0) { float x0 = MEX + 4, x1 = ENX - ENW - 4; V.br = true; V.brx = x0 + frnd() * fmaxf(1, x1 - x0); V.bry = MEY - MEH / 2 + (frnd() - .5f) * 8; V.brt = 14; } }
		else { V.brt -= dt; V.bry += sinf(gtime) * dt * .4f; if (V.brt <= 0) { V.br = false; V.bt = 9; } }
	}
	if (V.ph == 1) {
		V.sink += dt; if (frnd() < .35f) sparks(ENX - 1.5f, ENY - 6, 3, 0x777777, 70);
		if (V.sink > 2.6f && !V.go) { V.go = true; d14(); sqReset(); JFOR(c, jget(XB, "BOARD")) sqAdd("All'arrembaggio!", "La Vedova Nera", jstr(c, "")); if (sqN()) sqPlay(navBoard); else navBoard(); }
		return;
	}
	if (V.hold && V.rl <= 0) { V.pw += V.pd * dt * 1.15f; if (V.pw > 1) { V.pw = 1; V.pd = -1; } if (V.pw < 0) { V.pw = 0; V.pd = 1; } }
	V.rl -= dt; V.mcd -= dt; V.ecd -= dt;
	if (V.ecd <= 0 && V.inc < 0) { V.inc = 1.3f; if (V.nb < 20) V.b[V.nb++] = (Ball){ENX - ENW, ENY - ENH / 2, MEX - MEW / 2, MEY - MEH / 2 + (frnd() - .5f) * 6, 0, 1.3f, true}; tone(220, .2f, W_SAW, .05f); }
	if (V.inc >= 0 && (V.inc -= dt) < 0) {
		bool ev = V.t - V.ev < .75f; V.inc = -1; V.ecd = (2.4f + frnd() * 1.8f) * (V.ehp < 40 ? .75f : 1);
		if (ev) { flt(P.px, P.py, "Schivata!", 0x8ce7ff); sparks(MEX - MEW / 2 + 1.5f, MEY - MEH / 2, 8, 0xcfe8ff, 70); }
		else { int d = (int)roundf((9 + frnd() * 6) * DFS[P.df].dm); V.hp -= d; V.shk = .4f; char b[24]; snprintf(b, sizeof b, "-%d scafo", d); flt(P.px, P.py, b, 0xff6666); tone(90, .3f, W_SAW, .08f); sparks(MEX - MEW / 2, MEY - MEH / 2, 14, 0xff8a2a, 80); }
	}
	for (int i = 0; i < V.nb; i++) V.b[i].k += dt;
	int j = 0;
	for (int i = 0; i < V.nb; i++) {
		Ball *b = &V.b[i]; if (b->k < b->T) { V.b[j++] = *b; continue; }
		if (b->en) continue;
		if (b->bar) { if (V.br) { V.br = false; V.bt = 10; V.hp = fminf(100, V.hp + 15); flt(P.px, P.py, "Barile di rum! +15 scafo", 0x8cf08c); sparks(b->x2, b->y2, 12, 0xffd04a, 70); JINGLE(.08f, W_TRIANGLE, 67, 72); } continue; }
		if (b->hit) {
			int d = (int)roundf((10 + frnd() * 5) * (b->perf ? 1.7f : 1) * (1 + P.lv * .02f)); V.ehp = fmaxf(0, V.ehp - d);
			if (!b->ch) V.chg = V.chg < 3 ? V.chg + 1 : 3;
			if (b->ch) { V.ecd += 4; V.inc = -1; msg("Alberi spezzati! La Vedova Nera non può sparare per un po'"); }
			char t[12]; snprintf(t, sizeof t, "-%d", d); flt(b->x2, b->y2, t, b->perf ? 0xffd84a : 0xffffff);
			sparks(b->x2, b->y2, 16, 0xff8a2a, 80); tone(60, .3f, W_SAW, .07f); if (b->perf) msg("Colpo perfetto!");
			if (V.ehp <= 0 && !V.ph) { V.ph = 1; V.inc = -1; banner("All'arrembaggio!", "La Vedova Nera affonda: salta a bordo e affronta la ciurma!"); music(musicFor("boarding")); }
		} else sparks(b->x2, b->y2, 8, 0xcfe8ff, 70);
	}
	V.nb = j;
	if (V.hp <= 0) navLose();
}
static void navDraw(void) {
	if (strcmp(Zk, "mare")) return;
	d14(); int mdl = (int)jgn(XMN, "pirata", -1);
	float sz = V.ph == 1 ? -V.sink * 16 : 0;
	if (mdl >= 0) drawModelFrame(mdl, 0, ENX, ENY, sz + sinf(gtime * 1.1f) * 1.4f, 0, (u8)(V.ph == 1 ? fmaxf(0, 255 - V.sink * 60) : 255));
	if (!V.on) return;
	for (int i = 0; i < V.nb; i++) { Ball *b = &V.b[i]; float k = b->k / b->T, x = b->x + (b->x2 - b->x) * k, y = b->y + (b->y2 - b->y) * k, z = sinf(k * 3.14159f) * 70 + 14;
		boxA(x - .1f, y - .1f, z, .2f, .2f, 4, 0x1a1a1a, 1, 255); if (b->ch) { boxA(x - .1f, y + .4f, z, .2f, .2f, 4, 0x1a1a1a, 1, 255); boxA(x - .02f, y, z + 1, .04f, .4f, 2, 0x5a5a5a, 1, 255); } }
	if (V.br) { float u = sinf(gtime * 2) * 1.5f; boxA(V.brx - .25f, V.bry - .25f, -6 + u, .5f, .5f, 10, 0x8a5a2a, 1, 255); boxA(V.brx - .27f, V.bry - .27f, -2 + u, .54f, .54f, 1.5f, 0x4a4a4a, 1, 255); boxA(V.brx - .1f, V.bry - .1f, 4 + u, .2f, .2f, 1, 0xd4af37, 1.2f, 255); }
}
// arrembaggio e stiva: i pirati con la forza dell'eroe (dal livello 4)
static void pirRescale(void) {
	int z0 = ZLV, lv = P.lv > 4 ? P.lv : 4; if (lv > 60) lv = 60; ZLV = lv;
	for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; if (e->k != K_EN) continue; float x = e->px, y = e->py; int t = e->t; entDel(e); Ent *m = mkEn(t, (int)x, (int)y); if (m) { m->px = x; m->py = y; } }
	ZLV = z0;
}
static void navWinGo(void) {
	int lv = P.lv > 4 ? P.lv : 4, gd = 300 + lv * 60, xp = 200 + lv * 40;
	P.g += gd; gainXP(xp); fix14(); S.navw++;
	Item it = mkItem(lv + 3, 3, SL_W); snprintf(it.n, sizeof it.n, "Sciabola di Scarlatto");
	Ent *d = entNew(K_DR, 12.5f, 16.5f); if (d) d->it = it;
	for (int i = 0; i < 2; i++) { Ent *c = entNew(K_CH, i ? 14.5f : 10.5f, 17.5f); if (c) c->rich = 1; }
	mkPo(12.5f, 3.5f, "porto", PO_GATE, "Torna al Porto");
	char b[96]; snprintf(b, sizeof b, "+%d oro, +%d XP · aprite le due casse del bottino!", gd, xp); banner("Vittoria sul mare!", b);
	JINGLE(.1f, W_TRIANGLE, 72, 76, 79, 84, 88, 91); music(musicFor("town")); saveGame();
}
static void navWin(void) { d14(); sqReset(); JFOR(c, jget(XB, "TREAS")) sqAdd("Il bottino", "La Vedova Nera · stiva", jstr(c, "")); if (sqN()) sqPlay(navWinGo); else navWinGo(); }

/* ================= le battaglie di Ryan ================= */
#define MAXTR 80
enum { UT_FANTI, UT_LANCIERI, UT_ARCIERI, UT_CAVALIERI, UT_CATAPULTA, UT_GEN };
static const char *UTK[6] = {"fanti", "lancieri", "arcieri", "cavalieri", "catapulta", "gen"};
typedef struct { int id; u8 side, ut, lane, wp, bld, big; float stk, igT; } Tr;
static Tr TRS[MAXTR]; static int NTR;
typedef struct { float x0, y0, z0, x1, y1, t, d; u8 k, side, rain; int tg; float dmg; } Shot;
static Shot SH[64]; static int NSH;
static struct {
	bool on; char id[32]; J *b; float t, sup[2], boost, ai, ot, cd[3], arrT, arrX, arrY; int lane, ord, over, gen, kills[2], first;
	int base[2];
} W;
static const float WA[2] = {6.5f, 35.5f}, WE[2] = {35.5f, 6.5f};
static int eidW = 900000;   // gli id delle truppe (lontani da quelli dei nemici veri)
// e->hc tiene il posto della truppa in TRS (+1): così trOf non scorre la tabella
static Tr *trOf(const Ent *e) { if (!W.on || e->hc <= 0 || e->hc > NTR) return NULL; if (e->k != K_EN && !(e->k == K_X && e->xk == XK_TROOP)) return NULL; Tr *t = &TRS[e->hc - 1]; return t->id == e->id ? t : NULL; }
static Ent *entById(int id) { for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; if ((e->k == K_EN || (e->k == K_X && e->xk == XK_TROOP)) && e->id == id) return e; } return NULL; }
static J *utJ(int ut) { return jget(UT, UTK[ut < 5 ? ut : 0]); }
static int utIdx(const char *k) { for (int i = 0; i < 6; i++) if (!strcmp(UTK[i], k)) return i; return -1; }
static bool bHas(const char *list, const char *k) { JFOR(q, jget(W.b, list)) if (!strcmp(jstr(q, ""), k)) return true; return false; }
static int lanePts(int side, int l, float out[3][2]) {
	const float *a = side ? WE : WA, *b = side ? WA : WE; out[0][0] = a[0]; out[0][1] = a[1];
	if (l == 0 || l == 2) { float m = l == 0 ? 7.5f : 34.5f; out[1][0] = m; out[1][1] = m; out[2][0] = b[0]; out[2][1] = b[1]; return 3; }
	out[1][0] = b[0]; out[1][1] = b[1]; return 2;
}
static int warModel(int side, const char *ut) {
	J *u = jget(XMW, "u"); const char *fac = side ? jgs(W.b, "fac", "banditi") : "aldoria";
	return (int)jgn(jget(u, fac), ut, jgn(jget(u, fac), "fanti", -1));
}
static Ent *trNew(int side, int ut, float x, float y, bool bld, bool big) {
	int slot = -1; for (int i = 0; i < NTR; i++) if (!TRS[i].id) { slot = i; break; } if (slot < 0 && NTR < MAXTR) slot = NTR++;
	if (slot < 0) return NULL;
	Ent *e = side ? entNew(K_EN, x, y) : xEntNew(XK_TROOP, x, y); if (!e) return NULL;
	e->id = eidW++; e->face = side ? faceOf(-1, 1) : faceOf(1, -1); e->al = 1;
	if (side) { e->t = enemyIdx("bandito"); if (e->t < 0) e->t = 0; e->uid = 0x80000000u | (u32)e->id; }
	TRS[slot] = (Tr){e->id, (u8)side, (u8)ut, 1, 1, bld, big, 0, 0}; e->hc = slot + 1;
	return e;
}
static void trDel(Ent *e) { Tr *t = trOf(e); if (t) t->id = 0; e->hc = 0; while (NTR > 0 && !TRS[NTR - 1].id) NTR--; }
static int warCount(int side) { int n = 0; for (int i = 0; i < NENT; i++) { Tr *t = trOf(&ents[i]); if (t && t->side == side && !t->bld) n++; } return n; }
static Ent *mkBld(int side, bool big, float x, float y) {
	int lv = P.lv > 1 ? P.lv : 1; float diff = jgn(W.b, "diff", 1), tw = jgn(W.b, "tw", 1);
	Ent *e = trNew(side, 0, x, y, true, big); if (!e) return NULL;
	e->hp = e->mx = roundf((big ? 4200 : 1000) * (1 + lv * .05f) * (side && !big ? tw : 1) * (side ? .85f + .3f * diff : 1));
	e->at = big ? 10 : 16; e->r = big ? 4.5f : 5.5f; e->cd = big ? 1.6f : 1.3f; e->cdt = 1; e->xp = big ? 200 : 60; e->sp = 0; e->face = 0;
	J *bm = jget(jget(XMW, "b"), side ? jgs(W.b, "fac", "banditi") : "aldoria"); e->model = (int)jnum(jat(bm, big ? 1 : 0), -1);
	snprintf(e->name, sizeof e->name, "%s", side ? (big ? "Accampamento nemico" : "Torre nemica") : (big ? "Il tuo accampamento" : "Torre di Aldoria"));
	return e;
}
static float bRad(const Ent *e) { Tr *t = trOf(e); return t && t->bld ? (t->big ? 1.45f : .55f) : 0; }
static bool warFree(float x, float y, float dx, float dy, float *ox, float *oy) {
	if (!blk(x, y)) { *ox = x; *oy = y; return true; }
	for (float k = .25f; k <= 5; k += .25f) { float u = x + dx * k, v = y + dy * k; if (!blk(u, v)) { *ox = u; *oy = v; return true; } }
	spotNear(x, y, ox, oy); return true;
}
static bool warSpawn(int side, int ut, int lane, bool free) {
	if (!W.on || W.over) return false;
	J *U = utJ(ut); int c = (int)jgn(U, "c", 25);
	if (warCount(side) >= 30) { if (!side) msg("Ryan: «Il campo è pieno, soldato! Aspetta che si liberi.»"); return false; }
	if (!free) { if (W.sup[side] < c) return false; W.sup[side] -= c; }
	int lv = P.lv > 1 ? P.lv : 1; float diff = jgn(W.b, "diff", 1), hm = (1 + lv * .06f) * (side ? .8f + .4f * diff : 1), am = (1 + lv * .05f) * (side ? .8f + .3f * diff : 1);
	const float *base = side ? WE : WA; float pts[3][2]; lanePts(side, lane, pts); float d0x = pts[1][0], d0y = pts[1][1], dd = hyp(d0x - base[0], d0y - base[1]);
	int sq = (int)jgn(U, "sq", 3); int mdl = warModel(side, UTK[ut]);
	for (int i = 0; i < sq; i++) {
		float ox = (d0x - base[0]) / dd * 2.2f + (frnd() - .5f) * 1.2f, oy = (d0y - base[1]) / dd * 2.2f + (frnd() - .5f) * 1.2f, sx, sy;
		warFree(base[0] + ox, base[1] + oy, (d0x - base[0]) / dd, (d0y - base[1]) / dd, &sx, &sy);
		Ent *e = trNew(side, ut, sx, sy, false, false); if (!e) break;
		Tr *t = trOf(e); t->lane = (u8)lane; t->wp = 1;
		e->hp = e->mx = roundf(jgn(U, "hp", 100) * hm); e->at = jgn(U, "at", 10) * am; e->r = jgn(U, "r", 1.1f); e->sp = jgn(U, "sp", 2); e->cd = jgn(U, "cd", 1); e->cdt = .5f + frnd() * .5f;
		e->xp = 8 + lv; e->model = mdl; e->face = faceOf(d0x - base[0], d0y - base[1]);
		snprintf(e->name, sizeof e->name, "%s", jgs(U, "n", ""));
	}
	if (!side) { tone(520, .06f, W_TRIANGLE, .04f); sparks(base[0], base[1], 8, 0x7ad0ff, 50); }
	return true;
}
static void warGen(void) {
	int lv = P.lv > 1 ? P.lv : 1;
	Ent *e = trNew(1, UT_GEN, WE[0] - 2, WE[1] + 2, false, false); if (!e) return;
	Tr *t = trOf(e); t->lane = 1; t->wp = 1;
	e->hp = e->mx = roundf(3200 * (1 + lv * .06f)); e->at = 26 * (1 + lv * .05f); e->r = 1.6f; e->sp = 1.4f; e->cd = 1.3f; e->cdt = 1; e->xp = 600;
	e->model = warModel(1, "gen"); snprintf(e->name, sizeof e->name, "Generale Varg");
	banner("Il Generale Varg scende in campo!", "Fermalo prima che raggiunga il tuo accampamento"); shake = .6f; tone(70, .6f, W_SAW, .07f);
}
static void warSetup(const char *id) {
	d14(); memset(&W, 0, sizeof W); NTR = 0; NSH = 0;
	J *b = jget(BATS, id); if (!b) return;
	W.on = true; snprintf(W.id, sizeof W.id, "%s", id); W.b = b; W.sup[0] = 50; W.sup[1] = 50 * jgn(b, "diff", 1); W.lane = 1; W.ai = 2;
	int bi = 0; JFOR(q, BATS) { if (!strcmp(q->key, id)) break; bi++; } W.first = bi < 5 ? !S.bat[bi] : 1;
	Ent *a = mkBld(0, true, WA[0], WA[1]), *z = mkBld(1, true, WE[0], WE[1]); W.base[0] = a ? a->id : -1; W.base[1] = z ? z->id : -1;
	static const float TW[3][2] = {{6.5f, 26.5f}, {13.5f, 28.5f}, {15.5f, 35.5f}};
	for (int i = 0; i < 3; i++) { mkBld(0, false, TW[i][0], TW[i][1]); mkBld(1, false, 41 - TW[i][0], 41 - TW[i][1]); }
	music(musicFor("guerra"));
	char sb[64]; snprintf(sb, sizeof sb, "Contro: %s", jgs(b, "fn", "")); banner(jgs(b, "n", ""), sb);
	msg("Ryan: «Scegli la corsia, poi manda le truppe! Distruggi il loro accampamento!»");
}
static int batIdx(const char *id) { int i = 0; JFOR(q, BATS) { if (!strcmp(q->key, id)) return i; i++; } return -1; }
static void warEnd(bool win, const char *why) {
	if (!W.on || W.over) return;
	W.over = win ? 1 : -1; W.ot = 0; W.ord = 0;
	if (win) {
		J *b = W.b; float f = W.first ? 1 : .35f; int g = (int)roundf(jnum(jat(jget(b, "rw"), 0), 400) * f), x = (int)roundf(jnum(jat(jget(b, "rw"), 1), 300) * f);
		int bi = batIdx(W.id); if (bi >= 0 && bi < 5 && S.bat[bi] < 255) S.bat[bi]++;
		P.g += g; gainXP((int)roundf(x * DFS[P.df].x));
		for (int i = 0; i < P.nq; i++) { const QuestDef *T = &QT[P.q[i].id]; if (T->t == QK_BAT && !qReady(&P.q[i]) && !strcmp(jgs(qJ(P.q[i].id), "b", ""), W.id)) P.q[i].c = T->n ? T->n : 1; }
		npcMarks(); shake = 1; JINGLE(.12f, W_SQUARE, 60, 64, 67, 72, 76, 79, 84);
		char m[96]; snprintf(m, sizeof m, "%s · +%d oro, +%d XP", jgs(b, "n", ""), g, x); banner("Vittoria!", m);
		for (int i = 0; i < 5; i++) sparks(WE[0] + (frnd() - .5f) * 3, WE[1] + (frnd() - .5f) * 3, 18, i & 1 ? 0xffd84a : 0x2a5aa8, 120);
	} else { tone(90, .6f, W_SAW, .06f); banner("Sconfitta", why ? why : "Ritirata!"); P.hp = fmaxf(P.hp, roundf(P.mx * .5f)); }
	saveGame();
}
static void warLeave(void) { goZoneAt("in_caserma", 0, 0); }
static void shotAdd(Ent *src, Ent *tg, int k, float dmg, int side) {
	if (NSH >= 64) return; Tr *t = trOf(src); bool st = k == 1;
	SH[NSH++] = (Shot){src->px, src->py, t && t->bld ? 40 : st ? 14 : 18, tg->px, tg->py, 0, st ? 1.1f : .35f + dst(src->px, src->py, tg->px, tg->py) * .06f, (u8)k, (u8)side, 0, tg == NULL ? -1 : tg->id, dmg};
	if (frnd() < .4f) tone(st ? 140 : 900, .04f, st ? W_SAW : W_TRIANGLE, .02f);
}
// un colpo a una truppa: le nostre (e la nostra base) le tiene la 3DS, le loro passano dal gioco (numeri, morte, esperienza)
static void warHitE(Ent *o, float d, bool hero) {
	int dd = (int)roundf(d); if (dd < 1) dd = 1;
	if (o->k == K_EN) { if (o->hp <= 0) return; if (hero) hurtEnemyRaw(o, dd, false); else { o->hp -= dd; o->fl = .12f; if (frnd() < .35f) { char b[12]; snprintf(b, sizeof b, "%d", dd); flt(o->px, o->py, b, 0xffffff); } if (o->hp <= 0) hurtEnemyRaw(o, 1, false); } return; }
	if (o->hp <= 0) return; o->hp -= dd; o->fl = .12f; if (frnd() < .35f) { char b[12]; snprintf(b, sizeof b, "%d", dd); flt(o->px, o->py, b, 0xffb0a0); }
	if (o->hp <= 0) {
		Tr *t = trOf(o); bool bld = t && t->bld, big = t && t->big;
		if (bld) { sparks(o->px, o->py, 30, 0xffb040, 120); shake = fmaxf(shake, .6f); tone(60, .5f, W_SAW, .08f); msg(big ? "Il tuo accampamento è caduto!" : "Hanno distrutto una tua torre!"); }
		else { W.kills[0]++; W.sup[1] += 2; }
		trDel(o); o->k = K_DEAD; o->t0 = gtime; o->fl = 0;
	}
}
static void warHit(Ent *o, float d) { if (!o) return; if (o == (Ent *)&P) { hurtPfrom(d); return; } warHitE(o, d, false); }
// chi colpisce chi: i nemici attaccano le nostre truppe, le nostre torri e l'eroe
static void warMove(Ent *e, Tr *tr, float x, float y, float dt, bool boost) {
	float dx = x - e->px, dy = y - e->py, d = hyp(dx, dy); if (d < .05f) return;
	float sp = e->sp * dt * (boost ? 1.45f : 1);
	if (blk(e->px, e->py)) { float u, v; spotNear(e->px, e->py, &u, &v); float ex = u - e->px, ey = v - e->py, ed = hyp(ex, ey); if (ed < .01f) ed = 1; float s = fminf(ed, sp); e->px += ex / ed * s; e->py += ey / ed * s; e->face = faceOf(ex, ey); e->mvT = gtime; return; }
	if (e->pn > e->pi && tr->igT > gtime) {
		float wx = e->path[e->pi][0] + .5f - e->px, wy = e->path[e->pi][1] + .5f - e->py, wd = hyp(wx, wy);
		if (wd < .3f) e->pi++; else { float s = fminf(wd, sp), x0 = e->px, y0 = e->py; mv(&e->px, &e->py, wx / wd * s, wy / wd * s); e->face = faceOf(wx, wy); e->mvT = gtime; if (hyp(e->px - x0, e->py - y0) < s * .2f) e->pn = 0; }
		return;
	}
	float s = fminf(d, sp), x0 = e->px, y0 = e->py; mv(&e->px, &e->py, dx / d * s, dy / d * s); e->face = faceOf(dx, dy); e->mvT = gtime;
	if (hyp(e->px - x0, e->py - y0) < s * .25f) { tr->stk += dt; if (tr->stk > .5f) { tr->stk = 0; int gx = (int)x, gy = (int)y; if (gx < 1 || gy < 1 || gx >= N - 1 || gy >= N - 1 || !WK(M[gy][gx])) nearFree(gx, gy, &gx, &gy);
		e->pn = (u8)pathFind((int)e->px, (int)e->py, gx, gy, e->path, 24); e->pi = 0; tr->igT = gtime + 8; } }
	else tr->stk = 0;
}
static void warTick(float dt) {
	if (!W.on || strncmp(Zk, "bat_", 4) || !started) return;
	if (PM != PM_NONE) return;
	W.t += dt;
	if (W.over) { W.ot += dt; return; }
	J *b = W.b; float diff = jgn(b, "diff", 1);
	W.sup[0] += dt * 5; W.sup[1] += dt * 5 * diff; W.boost = fmaxf(0, W.boost - dt); for (int i = 0; i < 3; i++) W.cd[i] = fmaxf(0, W.cd[i] - dt);
	if (jgn(b, "gen", 0) && !W.gen && W.t > 90) { W.gen = 1; warGen(); }
	if (W.arrT > 0 && (W.arrT -= dt) <= 0) { int lv = P.lv > 1 ? P.lv : 1; for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; Tr *t = trOf(e); if (t && t->side && !t->bld && hyp(e->px - W.arrX, e->py - W.arrY) < 2.4f) warHitE(e, 55 * (1 + lv * .05f), true); } }
	// l'esercito nemico decide
	if ((W.ai -= dt) <= 0) {
		W.ai = 1.4f + frnd() * 1.8f; int mine[6] = {0}, lc[3] = {0};
		for (int i = 0; i < NTR; i++) if (TRS[i].id && !TRS[i].side && !TRS[i].bld) { mine[TRS[i].ut]++; lc[TRS[i].lane]++; }
		int top = -1; for (int k = 0; k < 5; k++) if (mine[k] && (top < 0 || mine[k] > mine[top])) top = k;
		static const int CTR[5] = {UT_ARCIERI, UT_FANTI, UT_CAVALIERI, UT_LANCIERI, UT_CAVALIERI};
		int ne = 0; JFOR(q, jget(b, "eu")) ne++;
		int ut = top >= 0 && frnd() < .55f ? CTR[top] : utIdx(jstr(jat(jget(b, "eu"), fri(0, ne - 1)), "fanti"));
		if (!bHas("eu", UTK[ut])) ut = utIdx(jstr(jat(jget(b, "eu"), fri(0, ne - 1)), "fanti"));
		if (ut >= 0 && W.sup[1] >= jgn(utJ(ut), "c", 25) && (frnd() < .75f || W.sup[1] > 140)) {
			int lane = fri(0, 2); if (frnd() < .5f) { lane = 0; for (int k = 1; k < 3; k++) if (lc[k] > lc[lane]) lane = k; }
			warSpawn(1, ut, lane, false);
		}
	}
	// squadre, torri e accampamenti
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; Tr *tr = trOf(e); if (!tr || e->hp <= 0) continue;
		int side = tr->side; bool boost = !side && W.boost > 0;
		e->fl = fmaxf(0, e->fl - (e->k == K_X ? dt : 0)); if (e->k == K_X) e->cdt -= dt;
		J *U = tr->ut < 5 ? utJ(tr->ut) : NULL; bool rng = U && jgn(U, "rng", 0), cat = tr->ut == UT_CATAPULTA && !tr->bld;
		float ag = tr->bld ? e->r : cat ? 8 : rng ? 6 : 4.6f;
		// il bersaglio: il più vicino fra i nemici (per le truppe nemiche anche l'eroe)
		Ent *tg = NULL; bool tgHero = false; float bd = 1e9f;
		for (int k = 0; k < NENT; k++) { Ent *o = &ents[k]; Tr *ot = trOf(o); if (!ot || ot->side == side || o->hp <= 0) continue; if (fabsf(o->px - e->px) > ag + 1.5f || fabsf(o->py - e->py) > ag + 1.5f) continue;   /* DS: niente radice per chi è lontano (bRad <= 1,45) */ float d = dst(e->px, e->py, o->px, o->py) - bRad(o); if (cat && ot->bld && d < e->r) { tg = o; bd = d; break; } if (d < ag && d < bd) { bd = d; tg = o; } }
		if (side && P.hp > 0) { float d = dst(e->px, e->py, P.px, P.py); if (d < ag && d < bd) { bd = d; tg = NULL; tgHero = true; } }
		if (tr->bld) {
			if ((tg || tgHero) && e->cdt <= 0) { e->cdt = e->cd; if (tgHero) { Ent hp = {0}; hp.px = P.px; hp.py = P.py; hp.id = -7; shotAdd(e, &hp, 0, e->at, side); } else shotAdd(e, tg, 0, e->at, side); }
			continue;
		}
		bool retreat = !side && W.ord == 2, hold = !side && W.ord == 1;
		if (retreat) { float d = hyp(WA[0] - e->px, WA[1] - e->py); if (d > 2.4f) warMove(e, tr, WA[0], WA[1], dt, boost); else e->hp = fminf(e->mx, e->hp + e->mx * .15f * dt); continue; }
		if (tg || tgHero) {
			float tx = tgHero ? P.px : tg->px, ty = tgHero ? P.py : tg->py;
			if (bd > e->r) warMove(e, tr, tx, ty, dt, boost);
			else if (e->cdt <= 0) {
				e->cdt = e->cd * (boost ? .75f : 1); e->atkT = gtime; float dx = tx - e->px, dy = ty - e->py, dd = hyp(dx, dy); if (dd < .01f) dd = 1; e->atkD[0] = dx / dd; e->atkD[1] = dy / dd; e->face = faceOf(dx, dy);
				float vs = 1; if (U && tg) { Tr *tt = trOf(tg); if (tt) vs = jgn(jget(U, "vs"), UTK[tt->ut < 6 ? tt->ut : 0], 1); }
				if (tr->ut == UT_GEN && tg) { Tr *tt = trOf(tg); if (tt && tt->ut == UT_LANCIERI) vs = 1; }
				float dmg = e->at * vs * (boost ? 1.5f : 1) * (.85f + frnd() * .3f); if (tg) { Tr *tt = trOf(tg); if (tt && tt->bld) dmg *= cat ? 3 : .9f; }
				if (tgHero) { if (rng || cat) { Ent hp = {0}; hp.px = P.px; hp.py = P.py; hp.id = -7; shotAdd(e, &hp, cat, dmg, side); } else hurtPfrom(dmg); }
				else if (cat) shotAdd(e, tg, 1, dmg, side); else if (rng) shotAdd(e, tg, 0, dmg, side); else warHit(tg, dmg);
			}
			continue;
		}
		if (hold) { float pts[3][2]; lanePts(0, tr->lane, pts); float hx = pts[0][0] + (pts[1][0] - pts[0][0]) * .35f, hy = pts[0][1] + (pts[1][1] - pts[0][1]) * .35f; if (hyp(hx - e->px, hy - e->py) > 1) warMove(e, tr, hx, hy, dt, boost); continue; }
		float pts[3][2]; int np = lanePts(side, tr->lane, pts); int wp = tr->wp < np ? tr->wp : np - 1;
		if (hyp(pts[wp][0] - e->px, pts[wp][1] - e->py) < 1.4f && tr->wp < np - 1) { tr->wp++; wp = tr->wp; }
		warMove(e, tr, pts[wp][0], pts[wp][1], dt, boost);
	}
	// non si ammucchiano
	for (int i = 0; i < NENT; i++) { Ent *a = &ents[i]; Tr *ta = trOf(a); if (!ta || ta->bld) continue;
		for (int j = i + 1; j < NENT; j++) { Ent *c = &ents[j]; if (fabsf(c->px - a->px) > .5f || fabsf(c->py - a->py) > .5f) continue; Tr *tc = trOf(c); if (!tc || tc->bld) continue; float dx = c->px - a->px, dy = c->py - a->py, d = dx * dx + dy * dy;
			if (d < .25f && d > 1e-6f) { float dd = sqrtf(d), k = (.5f - dd) * .5f; mv(&a->px, &a->py, -dx / dd * k, -dy / dd * k); mv(&c->px, &c->py, dx / dd * k, dy / dd * k); } } }
	// proiettili
	for (int i = 0; i < NSH; i++) {
		Shot *p = &SH[i]; p->t += dt; if (p->t < p->d) continue;
		if (p->tg == -9) { p->t = 99; continue; }
		Ent *tg = p->tg == -7 ? NULL : entById(p->tg);
		if (p->k == 1) {
			sparks(p->x1, p->y1, 12, 0xa89878, 90); tone(80, .15f, W_SAW, .05f); shake = fmaxf(shake, .12f);
			for (int k = 0; k < NENT; k++) { Ent *o = &ents[k]; Tr *ot = trOf(o); if (!ot || ot->side == p->side || o->hp <= 0) continue; if (dst(o->px, o->py, p->x1, p->y1) - bRad(o) < 1.3f) warHit(o, o == tg ? p->dmg : p->dmg * .55f); }
			if (p->side && dst(P.px, P.py, p->x1, p->y1) < 1.3f) hurtPfrom(p->tg == -7 ? p->dmg : p->dmg * .55f);
		} else if (p->tg == -7) { if (dst(P.px, P.py, p->x1, p->y1) < 1.2f) hurtPfrom(p->dmg); }
		else if (tg && tg->hp > 0 && dst(tg->px, tg->py, p->x1, p->y1) - bRad(tg) < 1.2f) warHit(tg, p->dmg);
		p->t = 99;
	}
	{ int j = 0; for (int i = 0; i < NSH; i++) if (SH[i].t < 90) SH[j++] = SH[i]; NSH = j; }
	Ent *b0 = entById(W.base[0]), *b1 = entById(W.base[1]);
	if ((!b1 || b1->hp <= 0) && !W.over) warEnd(true, NULL); else if ((!b0 || b0->hp <= 0) && !W.over) warEnd(false, "Il tuo accampamento è caduto.");
}
static void warCmd(int k, int a) {
	if (!W.on || W.over) return;
	if (k == 0) { if (!bHas("pu", UTK[a])) return; if (!warSpawn(0, a, W.lane, false)) { tone(150, .1f, W_SQUARE, .04f); msg("Rifornimenti insufficienti"); } }
	else if (k == 1) { W.lane = a; tone(600, .04f, W_TRIANGLE, .04f); }
	else if (k == 2) { W.ord = a; tone(500, .05f, W_TRIANGLE, .04f); static const char *O[3] = {"Ryan: «Avanti, avanti, AVANTI!»", "Ryan: «Tenete la posizione!»", "Ryan: «Ritirata! Tutti all'accampamento!»"}; msg("%s", O[a]); }
	else if (k == 3) {
		const char *ab = jstr(jat(jget(W.b, "ab"), a), NULL); if (!ab || W.cd[a] > 0) return; W.cd[a] = jgn(jget(ABL, ab), "cd", 30);
		if (!strcmp(ab, "carica")) { W.boost = 8; tone(392, .3f, W_SQUARE, .05f); banner("Carica!", "Le tue truppe si lanciano in avanti"); if (W.ord == 2) W.ord = 0; }
		else if (!strcmp(ab, "frecce")) {
			Ent *best = NULL; int bn = 0;
			for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; Tr *t = trOf(e); if (!t || !t->side || t->bld) continue; int n = 0; for (int j = 0; j < NENT; j++) { Ent *o = &ents[j]; Tr *ot = trOf(o); if (ot && ot->side && !ot->bld && dst(e->px, e->py, o->px, o->py) < 2.2f) n++; } if (n > bn) { bn = n; best = e; } }
			float pts[3][2]; int np = lanePts(0, W.lane, pts); W.arrX = best ? best->px : (pts[0][0] + pts[np - 1][0]) / 2; W.arrY = best ? best->py : (pts[0][1] + pts[np - 1][1]) / 2; W.arrT = 1.1f;
			for (int i = 0; i < 18 && NSH < 64; i++) SH[NSH++] = (Shot){WA[0], WA[1], 80, W.arrX + (frnd() - .5f) * 4, W.arrY + (frnd() - .5f) * 4, -frnd() * .4f, .9f, 0, 0, 1, -9, 0};
			tone(900, .2f, W_TRIANGLE, .03f);
		}
		else if (!strcmp(ab, "rinforzi")) { warSpawn(0, UT_FANTI, W.lane, true); banner("Rinforzi!", "Una squadra di fanti arriva al campo"); }
	}
}
static void warDraw(void) {
	if (!W.on || strncmp(Zk, "bat_", 4)) return;
	if (!W.over) { float pts[3][2]; int np = lanePts(0, W.lane, pts); for (int s = 0; s < np - 1; s++) { float L = hyp(pts[s + 1][0] - pts[s][0], pts[s + 1][1] - pts[s][1]); for (float k = 0; k < L; k += .9f) { float x = pts[s][0] + (pts[s + 1][0] - pts[s][0]) * k / L, y = pts[s][1] + (pts[s + 1][1] - pts[s][1]) * k / L; boxA(x - .12f, y - .12f, .3f, .24f, .24f, .2f, 0x78beff, 1.2f, 120); } } }
	for (int i = 0; i < NSH; i++) { Shot *p = &SH[i]; if (p->t < 0) continue; float k = fminf(1, p->t / p->d), x = p->x0 + (p->x1 - p->x0) * k, y = p->y0 + (p->y1 - p->y0) * k, z = p->z0 * (1 - k) + sinf(k * 3.14159f) * (p->k == 1 ? 70 : p->rain ? 20 : 18);
		if (p->k == 1) boxA(x - .09f, y - .09f, z, .18f, .18f, 5, 0x6a6a72, 1, 255); else boxA(x - .04f, y - .04f, z, .08f, .08f, 1.5f, p->side ? 0x5a3a2a : 0xe8e0d0, 1, 255); }
}

/* ================= la Perla rubata e le Tavolette di Giada ================= */
static float QGT = -99; static float QGX, QGY;
static int perP(void) { return S.per; }
static void perSet(int v) { fix14(); if (v > S.per) S.per = (u8)v; saveGame(); }
static void tavRead(int i) {
	d14(); J *T = jat(TAV48, i); if (!T) return;
	bool nw = !(S.tav & (1 << i)); fix14(); S.tav |= 1 << i;
	int n = 0; for (int k = 0; k < 6; k++) if (S.tav & (1 << k)) n++;
	static char tx[700]; snprintf(tx, sizeof tx, "%s\n\n(%d tavolette su 6)", jgs(T, "tx", ""), n);
	char ti[80]; snprintf(ti, sizeof ti, "Tavoletta di Giada · %s", jgs(T, "n", ""));
	uiOpenText(ti, tx, NULL);
	if (nw) { tone(520, .2f, W_TRIANGLE, .05f); if (n >= 6) { P.g += 600; gainXP(600); banner("Hai letto tutta la storia di Thalassa", "+600 oro · titolo «Storico di Thalassa»"); titleAdd(21); } }
	saveGame();
}
static void perAltar(Ent *e) {
	perSet(5); int ti = -1; for (int i = 0; i < NDG; i++) if (!strcmp(DG[i].id, "tempio48")) ti = i;
	bool sp = ti >= 0 && X.bossCh[ti] > 0;
	JINGLE(.1f, W_TRIANGLE, 60, 64, 67, 72, 76, 79, 84); sparks(e->px, e->py, 40, 0x6affc0, 160);
	if (sp) { S.bl = 1; recalc(); QGT = gtime; QGX = e->px + 1.5f; QGY = e->py - 1.5f;
		uiOpenText("Quetzal", "Dal tempio scende un'ombra enorme, verde e lucente. È Quetzal, il Serpente che hai risparmiato. Si china sulla Perla, chiude gli occhi… e per la prima volta il suo respiro è calmo.\n\n«Mi hai lasciato vivere quando potevi uccidermi, e mi hai ridato il cuore. Porta con te la mia benedizione.»\n\nBenedizione di Quetzal: +5% di vita massima, per sempre.", NULL); }
	else uiOpenText("L'altare di giada", "Appena la Perla tocca l'altare, le pietre del tempio si illuminano di verde, una dopo l'altra. Il Serpente non c'è più, ma la giungla sembra respirare di nuovo: gli uccelli tornano a cantare.\n\nTorna dalla Regina Nerea.", NULL);
	saveGame();
}
static void perReward(void) {
	if (perP() != 5) return; perSet(6);
	P.g += 2500; gainXP(2000);
	Item it = mkItem(P.lv > 16 ? P.lv : 16, 3, SL_S); snprintf(it.n, sizeof it.n, "Scudo della Perla"); it.hp += 80; gain(it);
	titleAdd(22); banner("Il mistero della Perla è risolto", "2500 oro, lo Scudo della Perla e il titolo «Custode della Perla»");
	JINGLE(.09f, W_TRIANGLE, 60, 64, 67, 72, 76, 79); saveGame();
}
static int SCIID = -1;
static void capAct(Ent *e) {
	int p = perP();
	if (p < 3) { msg("Una capanna di canne e foglie. Non c'è nessuno."); return; }
	if (p == 3) {
		for (int i = 0; i < NENT; i++) if (ents[i].k == K_EN && ents[i].id == SCIID && ents[i].hp > 0) { msg("Scirocco è ancora qui!"); return; }
		float u, v; spotNear(e->px + 1, e->py + 2, &u, &v); Ent *m = mkEn(enemyIdx("scirocco48"), (int)u, (int)v);
		if (m) { m->px = u; m->py = v; m->al = 1; SCIID = m->id; snprintf(m->name, sizeof m->name, "Scirocco il contrabbandiere"); }
		static const float O[2][2] = {{-2, 2}, {3, 1}};
		for (int i = 0; i < 2; i++) { spotNear(e->px + O[i][0], e->py + O[i][1], &u, &v); Ent *s = mkEn(enemyIdx("scimmia48"), (int)u, (int)v); if (s) { s->px = u; s->py = v; s->al = 1; } }
		banner("«Chi ti manda? Zefiro?»", "Scirocco il contrabbandiere difende il suo bottino"); tone(200, .3f, W_SAW, .05f); return;
	}
	msg("La capanna è vuota: Scirocco è scappato verso il mare.");
}

/* ================= ganci ================= */
bool t14Json(const char *k, J *e, float x, float y) {
	d14();
	if (!strcmp(k, "fs")) { Ent *q = xEntNew(XK_FS, x, y); if (q) { q->ntx = jgn(e, "ox", 0); q->nty = jgn(e, "oy", 1); snprintf(q->name, sizeof q->name, "Punto di pesca"); } return true; }
	if (!strcmp(k, "rel48")) { Ent *q = xEntNew(XK_REL, x, y); if (q) snprintf(q->name, sizeof q->name, "Relitto"); return true; }
	if (!strcmp(k, "cap48")) { Ent *q = xEntNew(XK_CAP, x, y); if (q) snprintf(q->name, sizeof q->name, "Capanna nella giungla"); return true; }
	if (!strcmp(k, "alt48")) { Ent *q = xEntNew(XK_ALT, x, y); if (q) snprintf(q->name, sizeof q->name, "Altare della Perla"); return true; }
	if (!strcmp(k, "tav48")) { Ent *q = xEntNew(XK_TAV, x, y); if (q) { q->xs = (u8)jgn(e, "i", 0); snprintf(q->name, sizeof q->name, "Tavoletta di Giada"); } return true; }
	return false;
}
void t14ZonePre(void) {
	d14(); fix14();
	if (F.on) fishStop(NULL);
	if (W.on && strncmp(Zk, "bat_", 4)) { W.on = false; NTR = 0; NSH = 0; }
	if (!strncmp(Zk, "bat_", 4)) warSetup(Zk + 4);
	if (!strcmp(Zk, "mare")) { if (!V.on) navInit(); navSetup(); }
	else V.on = false;
	if (!strcmp(Zk, "arrembaggio") || !strcmp(Zk, "stiva")) { ARRW = false; pirRescale(); }
}
void t14Zone(void) {
	if (!strcmp(Zk, "mare")) { banner("Battaglia navale", "Tieni la rotta nella tempesta e rispondi al fuoco della Vedova Nera!"); P.px = 21.5f; P.py = 21.5f; }
	if (!strcmp(Zk, "in_caserma") && !strncmp(ZFROM, "bat_", 4)) { Ent *r = npcFind("ryan"); if (r) { float u, v; spotNear(r->px, r->py + 1.2f, &u, &v); P.px = u; P.py = v; }
		if (W.over == 1) msg("Ryan: «Che spettacolo, soldato! Vieni a prendere la tua ricompensa!»"); W.on = false; }
	if (!strcmp(Zk, "porto") && (!strcmp(ZFROM, "mare") || !strncmp(ZFROM, "mare_", 5) || !strcmp(ZFROM, "stiva"))) { P.px = 11.5f; P.py = 45.5f; if (strcmp(ZFROM, "mare")) msg("Si torna al porto. HIIIH!"); }
	if (zoneIs("mare_")) { J *g = jget(FGR, Zk); banner("La Puledra salpa!", jgs(g, "n", "")); }
}
void t14Tick(float dt) {
	if (!started) return;
	fishTick(dt); navTick(dt); warTick(dt);
	if (!strcmp(Zk, "stiva") && !ARRW && !enemiesLeft() && PM == PM_NONE) { ARRW = true; navWin(); }
}
void t14Kill(Ent *dead) {
	if (!strcmp(Zk, "arrembaggio") && !ARRW && !enemiesLeft()) { ARRW = true; mkPo(14.5f, 14.5f, "stiva", PO_DOWN, "Botola · stiva"); banner("Il ponte è vostro!", "La botola è aperta: il Capitano Scarlatto si è rintanato nella stiva."); tone(300, .3f, W_SAW, .05f); }
	if (dead->t >= 0 && !strcmp(E[dead->t].id, "scirocco48") && perP() == 3) { perSet(4); banner("Hai la Perla di Giada!", "Scirocco scappa verso il mare. Riporta la Perla sull'altare del Tempio"); }
}
// le truppe nemiche e le torri: le guida warTick, non il cervello dei mostri
bool t14AI(Ent *e, float dt) { (void)dt; return trOf(e) != NULL; }
// la morte di una truppa nemica: niente oro, niente bottino (e un po' d'esperienza se l'eroe era lì)
bool t14KillEnt(Ent *e) {
	Tr *t = trOf(e); if (!t) return false;
	bool bld = t->bld, big = t->big, gen = t->ut == UT_GEN && !bld;
	if (bld) { sparks(e->px, e->py, 40, 0xffb040, 140); shake = fmaxf(shake, 1); tone(60, .5f, W_SAW, .08f); msg(big ? "L'accampamento nemico crolla!" : "Torre nemica distrutta!"); gainXP((int)roundf(e->xp * DFS[P.df].x)); }
	else { W.kills[1]++; W.sup[0] += 3; if (gen) { banner("Il Generale Varg è caduto!", "La Legione vacilla"); gainXP((int)roundf(e->xp * DFS[P.df].x)); } else if (dst(e->px, e->py, P.px, P.py) < 2.2f) gainXP((int)roundf(e->xp * DFS[P.df].x * .5f)); }
	trDel(e); e->k = K_DEAD; e->t0 = gtime; e->fl = 0;
	return true;
}
bool t14Die(void) {
	if (W.on && !W.over && !DFS[P.df].pm && !strncmp(Zk, "bat_", 4)) { P.hp = 1; warEnd(false, "Sei stato ferito: i tuoi soldati ti portano al sicuro."); return true; }
	return false;
}
bool t14Lock(void) { return F.on || (V.on && !strcmp(Zk, "mare")); }
bool t14HideHero(void) { return started && !strcmp(Zk, "mare"); }
float t14HpMul(void) { return S.v == 1 && S.bl ? 1.05f : 1; }
void t14QTurn(int qi) {
	J *q = qJ(qi); int rod = (int)jgn(q, "rod", 0);
	if (rod > S.rod) { S.rod = (u8)rod; banner("Canna del Cavallo Pazzo", "Zona dorata più larga e pesci leggendari più vicini"); saveGame(); }
	if (!strcmp(jgs(q, "it", ""), "h")) { Item it = mkItem(P.lv + 4, 3, SL_H); snprintf(it.n, sizeof it.n, "Elmo del Pelato"); gain(it); banner("Elmo del Pelato", "Ryan ti regala il suo elmo. «Tanto a me non serve: lo porto lucido!»"); saveGame(); }
}
bool t14Obj(char *out, int n) {
	if (!strncmp(Zk, "bat_", 4) && W.on && !W.over) { snprintf(out, n, "%s: distruggi l'accampamento nemico. Truppe, corsie e ordini sul touch.", jgs(W.b, "n", "")); return true; }
	if (!strcmp(Zk, "mare") && V.on) { snprintf(out, n, "Affonda la Vedova Nera: tieni premuto A e lascia con il segno nella zona verde."); return true; }
	if (!strcmp(Zk, "arrembaggio")) { snprintf(out, n, "All'arrembaggio! Sconfiggi la ciurma della Vedova Nera."); return true; }
	if (!strcmp(Zk, "stiva")) { snprintf(out, n, "Nella stiva: sconfiggi il Capitano Scarlatto."); return true; }
	return false;
}
const char *t14Line(Ent *e) { (void)e; return NULL; }
void t14Marks(void) {
	int p = perP();
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_NPC || e->nid < 0) continue; const char *id = NPCS[e->nid].id;
		if (p == 1 && (!strcmp(id, "ilio48") || !strcmp(id, "basilio48"))) e->qm = '!';
		if (p == 3 && !strcmp(id, "zefiro48")) e->qm = '!';
		if (X.olS >= 5 && !strcmp(id, "nerea48") && (p == 0 || p == 5)) e->qm = '!';
	}
}

/* ---- i personaggi ---- */
bool t14Npc(const char *nid) {
	d14(); int ni = npcIdx(nid); if (ni < 0) return false; const NpcDef *d = &NPCS[ni]; bool any = false; int p = perP();
	if (d->role == R_FISHER && S.rod < 2) { char r[24]; snprintf(r, sizeof r, "%d oro", px(S.rod ? "rod2" : "rod1", S.rod ? 300 : 60)); uiXOpt(S.rod ? "Canna di quercia (pesci rari più facili)" : "Canna da pesca", r, XARG(270, 0), C_GOLD, false); any = true; }
	if (d->role == R_BUYER && d->buy && !strcmp(d->buy, "fish")) { uiXOpt("Vendi il pescato", "", XARG(XA_GO, XP_FSELL), C_GOLD, false); any = true; }
	if (d->role == R_NAVAL) { char r[24]; snprintf(r, sizeof r, "vinte: %d", S.navw); uiXOpt("Salpa con la Sfida: battaglia navale", r, XARG(271, 0), C_GOLD, P.lv < 4); any = true; }
	if (!strcmp(nid, "stefano")) { uiXOpt(zoneIs("mare_") ? "Dove andiamo adesso?" : "Salpa con la Puledra", "", XARG(XA_GO, XP_SEA), C_SEA, false); any = true; }
	if (!strcmp(nid, "ryan")) { uiXOpt("Sul campo di battaglia", "", XARG(XA_GO, XP_WAR), C_GOLD, false); any = true; }
	if (p == 1 && (!strcmp(nid, "ilio48") || !strcmp(nid, "basilio48"))) { uiXOpt("Chiedi della notte del furto", "La Perla rubata", XARG(272, 0), C_JADE, false); any = true; }
	if (p == 3 && !strcmp(nid, "zefiro48")) { uiXOpt("Mostra la sciarpa arancione", "La Perla rubata", XARG(273, 0), C_JADE, false); any = true; }
	return any;
}
// la Regina Nerea, dopo la sua missione: la Perla (story2.c chiama qui prima delle sue battute)
bool t14Nerea(void) {
	if (X.olS < 5) return false;
	int p = perP();
	if (p == 0) { uiXTitle("Regina Nerea", "«Resta ancora un mistero, eroe. Quetzal si è svegliato perché qualcuno ha rubato la Perla di Giada dall'altare. Senza di lei il tempio non troverà pace. Chi l'ha presa? E perché? Chiedi ai pescatori: di notte sono sempre al molo.»");
		uiXOpt("Troverò la Perla", "", XARG(274, 0), C_JADE, false); uiXOpt("Più tardi", "", XARG(1, 0), 0, false); return true; }
	if (p == 5) { int ti = -1; for (int i = 0; i < NDG; i++) if (!strcmp(DG[i].id, "tempio48")) ti = i; bool sp = ti >= 0 && X.bossCh[ti] > 0; static char b[600];
		snprintf(b, sizeof b, "«La Perla è di nuovo al suo posto. %s E Scirocco? Lo metterò a lavorare al faro con il vecchio Basilio: un po' di luce gli farà bene.»", sp ? "E Quetzal ti ha benedetto: lo sento anche da qui, il suo cuore è tornato calmo." : "Il tempio si è illuminato per la prima volta dopo tanto tempo.");
		uiXTitle("Regina Nerea", b); uiXOpt("Grazie, Maestà", "", XARG(275, 0), C_GOLD, false); return true; }
	if (p >= 1 && p < 5) { static char b[300]; snprintf(b, sizeof b, "«%s»", jstr(jat(PERS, p), "")); uiXTitle("Regina Nerea", b); uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return true; }
	return false;
}
static char DB[1800];
static const char *rodName(int r) { return jstr(jat(ROD, r < 3 ? r : 3), ""); }
int t14Build(int page) {
	d14(); fix14();
	if (page == XP_SEA) {
		bool onb = zoneIs("mare_");
		uiXTitle(onb ? "Dove andiamo adesso?" : "Salpa con la Puledra", "«IIIIH-HIHIHI! Il mare ti chiama, ragazzo!» Stefano porta la Puledra dove nuotano i pesci veri.");
		if (!S.rod) uiXOpt("Fatti prestare una canna", "", XARG(276, 0), C_GOLD, false);
		int i = 0; JFOR(g, SEAG) {
			const char *k = jstr(jat(g, 0), ""), *n = jstr(jat(g, 1), ""), *req = jstr(jat(g, 3), NULL);
			if (strcmp(k, Zk)) { bool ok = !req || t14Unl(req, false) == 1; char l[64]; snprintf(l, sizeof l, "%s %s", ok ? "Salpa:" : "Chiuso:", n); uiXOpt(l, ok ? "" : "prima la missione di Stefano", XARG(277, i), ok ? C_SEA : C_MU, !ok); }
			i++;
		}
		if (onb) uiXOpt("Torna al porto di Aldoria", "", XARG(278, 0), C_GOLD, false);
		uiXOpt("Diario del pescatore", "", XARG(XA_GO, XP_FDIA), C_TXT, false);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return 1;
	}
	if (page == XP_FDIA) {
		int tot = 0, o = 0; for (int i = 0; i < NF; i++) if (S.fish[i]) tot++;
		o += snprintf(DB + o, sizeof DB - o, "Specie trovate: %d/%d · %s", tot, NF, rodName(S.rod));
		for (int r = 0; r <= 4; r++) for (int i = 0; i < NF; i++) { if (frar(i) != r) continue;
			if (S.fish[i]) o += snprintf(DB + o, sizeof DB - o, "\n%s (%s) ×%d · record %s", fname(i), jstr(jat(FRN, r), ""), S.fish[i], fkgS(S.frec[i]));
			else o += snprintf(DB + o, sizeof DB - o, "\n??? (%s) · %s", jstr(jat(FRN, r), ""), fnum(i, "leg", 0) ? "leggenda dei mari" : "non ancora preso"); }
		uiXTitle("Diario del pescatore", DB);
		if (FSPOT) uiXOpt("Torna a pescare", "", XARG(279, 0), C_SEA, false);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return 1;
	}
	if (page == XP_FSELL) {
		snprintf(DB, sizeof DB, "Compro pesce fresco · hai %d oro.", P.g); uiXTitle("Vendi il pescato", DB); bool any = false;
		for (int i = 0; i < NF; i++) { if (!S.fish[i]) continue; any = true; char l[64], r[24]; int pz = px(jgs(fishJ(i), "id", ""), (int)fnum(i, "p", 1)); snprintf(l, sizeof l, "%s ×%d", fname(i), S.fish[i]); snprintf(r, sizeof r, "%d oro l'uno", pz); uiXOpt(l, r, XARG(280, i), C_TXT, false); }
		if (!any) uiXOpt("Non hai pesce da vendere.", "", XARG(1, 0), C_MU, true);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return 1;
	}
	if (page == XP_WAR) {
		uiXTitle("Sul campo di battaglia", "«Le battaglie non si vincono con la forza. Si vincono con gli ordini giusti al momento giusto!» Ripetere una battaglia già vinta paga meno, ma è un ottimo allenamento.");
		int i = 0; JFOR(b, BATS) {
			int qi = -1; for (int k = 0; k < NQT; k++) if (QT[k].t == QK_BAT && !strcmp(jgs(qJ(k), "b", ""), b->key)) qi = k;
			bool ok = qi < 0 || !QT[qi].req || t14Unl(QT[qi].req, false) == 1 || (i < 5 && S.bat[i]);
			bool act = false; for (int k = 0; k < P.nq; k++) if (P.q[k].id == qi) act = true;
			char r[32] = ""; if (i < 5 && S.bat[i]) snprintf(r, sizeof r, "vinta %d×", S.bat[i]); else if (act) snprintf(r, sizeof r, "missione attiva"); else if (!ok) snprintf(r, sizeof r, "prima la precedente");
			uiXOpt(jgs(b, "n", ""), r, XARG(281, i), ok ? C_GOLD : C_MU, !ok); i++;
		}
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return 1;
	}
	if (page == XP_THAL) {
		int n = 0; for (int k = 0; k < 6; k++) if (S.tav & (1 << k)) n++; int p = perP();
		snprintf(DB, sizeof DB, "La Perla rubata: %s\n\nTavolette di Giada lette: %d/6.%s", p ? jstr(jat(PERS, p < 6 ? p : 6), "") : "la Regina Nerea ha ancora qualcosa da chiederti.", n, S.bl ? "\n\nBenedizione di Quetzal: +5% di vita massima." : "");
		uiXTitle("Thalassa · la Perla e le Tavolette", DB);
		for (int k = 0; k < 6; k++) if (S.tav & (1 << k)) uiXOpt(jgs(jat(TAV48, k), "n", ""), "Rileggi", XARG(282, k), C_JADE, false);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false); return 1;
	}
	return 0;
}
int t14Act(int a, int i) {
	d14(); fix14();
	switch (a) {
	case 270: { if (S.rod >= 2) return 0; int lv = S.rod ? 2 : 1, c = px(lv == 1 ? "rod1" : "rod2", lv == 1 ? 60 : 300); if (pay(c)) { S.rod = (u8)lv; msg(lv == 1 ? "Hai una canna da pesca! Cerca i galleggianti rossi sui moli." : "Canna di quercia: zona di presa più larga e più pesci rari."); JINGLE(.1f, W_TRIANGLE, 67, 72, 76); saveGame(); } return 1; }
	case 271: uiClose(); navStart(); return 1;
	case 272: uiClose(); perSet(2); uiOpenText("La notte del furto", "«La notte del furto? Ero qui a pescare. Ho visto una barca con la vela arancione che scendeva dal fiume, veloce, senza lanterne. È andata a sbattere sugli scogli in fondo alla spiaggia, a ovest: si vede ancora quello che resta.»", NULL); npcMarks(); return 1;
	case 273: uiClose(); uiOpenText("Zefiro", "«Una sciarpa arancione… questa è di mio cugino Scirocco! Fa il contrabbandiere, vende di tutto a chiunque. Deve aver pensato che una perla del genere valesse una fortuna oltre il mare. Vive in una capanna nella giungla, a nord-ovest. Ti prego… non fargli troppo male. È uno stupido, non un mostro.»", NULL); return 1;
	case 274: uiClose(); perSet(1); banner("Nuova missione: la Perla rubata", "Chiedi ai pescatori del molo"); npcMarks(); return 1;
	case 275: uiClose(); perReward(); npcMarks(); return 1;
	case 276: S.rod = 1; flt(P.px, P.py, "+canna", 0x9adcff); msg("Stefano ti presta una canna da pesca!"); saveGame(); return 0;
	case 277: { J *g = jat(SEAG, i); if (!g) return 1; if (!S.rod) { S.rod = 1; msg("Stefano ti presta una canna da pesca!"); } uiClose(); goZone(jstr(jat(g, 0), "mare_scogliera")); return 1; }
	case 278: uiClose(); goZone("porto"); return 1;
	case 279: uiClose(); if (FSPOT) fishStart(); return 1;
	case 280: { if (i < 0 || i >= NF || !S.fish[i]) return 0; int pz = px(jgs(fishJ(i), "id", ""), (int)fnum(i, "p", 1)), gd = pz * S.fish[i]; S.fish[i] = 0; P.g += gd; char b[24]; snprintf(b, sizeof b, "+%d oro", gd); flt(P.px, P.py, b, 0xffd84a); tone(700, .08f, W_TRIANGLE, .05f); saveGame(); return 0; }
	case 281: { J *b = jat(BATS, i); if (!b) return 1; uiClose(); char z[24]; snprintf(z, sizeof z, "bat_%s", b->key); goZone(z); return 1; }
	case 282: uiClose(); tavRead(i); return 1;
	}
	return -1;
}
void t14Pause(void) {
	d14(); bool any = false; for (int i = 0; i < NF; i++) if (S.fish[i]) any = true;
	if (any || S.rod) uiXOpt("Diario del pescatore", "", XARG(XA_GO, XP_FDIA), C_SEA, false);
	if (X.olS >= 5 || S.tav) uiXOpt("Thalassa · la Perla e le Tavolette", "", XARG(XA_GO, XP_THAL), C_JADE, false);
}

/* ---- le entità ---- */
bool t14Interactable(Ent *e) { return e->xk >= XK_FS && e->xk <= XK_TAV; }
const char *t14Verb(Ent *e) {
	switch (e->xk) {
	case XK_FS: return "Pesca al"; case XK_REL: return "Guarda il"; case XK_CAP: return "Entra nella"; case XK_ALT: return "Guarda l'"; case XK_TAV: return "Leggi la";
	}
	return NULL;
}
bool t14ActEnt(Ent *e) {
	d14(); int p = perP();
	switch (e->xk) {
	case XK_FS: if (!S.rod) { msg("Ti serve una canna da pesca: la vende il Pescatore Gino, sulla banchina del Porto."); tone(150, .15f, W_SINE, .04f); return true; } FSPOT = e; fishStart(); return true;
	case XK_REL:
		if (p < 2) { msg("I resti di una barca sugli scogli. Una vela arancione strappata sventola nel vento."); return true; }
		if (p == 2) { perSet(3); uiOpenText("Il relitto", "Tra le assi spezzate trovi una sciarpa arancione, di quelle che vende il Mercante Zefiro, e una mappa bagnata: c'è una croce nella giungla, a nord-ovest, accanto a un disegno di capanna.", NULL); banner("Indizio: la mappa del relitto", "Una capanna nella giungla, a nord-ovest"); npcMarks(); return true; }
		msg("Il relitto non ha altro da dire."); return true;
	case XK_CAP: capAct(e); return true;
	case XK_ALT: if (p < 4) { msg("Un altare di giada con una conca vuota al centro. Manca qualcosa."); return true; } if (p == 4) { perAltar(e); npcMarks(); return true; } msg("La Perla di Giada brilla sull'altare."); return true;
	case XK_TAV: tavRead(e->xs); return true;
	}
	return false;
}
bool t14Draw(Ent *e) {
	switch (e->xk) {
	case XK_FS: case XK_REL: case XK_CAP: case XK_TAV: return true;   // già disegnati nella zona
	case XK_ALT: if (perP() >= 5) { float f = sinf(gtime * 2) * .5f + .5f; boxA(e->px - .12f, e->py - .12f, 14 + f, .24f, .24f, 4, 0x6affc0, 1.6f + f * .3f, 255); } return true;
	case XK_TROOP: {
		Tr *t = trOf(e); if (t && t->bld) { drawModelFrame(e->model, 0, e->px, e->py, 0, e->fl > 0, 255); return true; }
		bool mv = e->mvT > gtime - .2f, at = e->atkT > 0 && gtime - e->atkT < .3f;
		int fr = at ? 3 : mv ? (int)(gtime * 6 + e->id) % 3 : 0;
		drawModelFrame(e->model, (e->face & 7) * 4 + fr, e->px, e->py, 0, e->fl > 0, 255);
		if (e->hp < e->mx) { float k = fmaxf(0, e->hp / e->mx); boxA(e->px - .3f, e->py, 30, .6f, .04f, .8f, 0x202020, 1, 200); boxA(e->px - .3f, e->py, 30.1f, .6f * k, .05f, .8f, 0x4a9ae8, 1.2f, 255); }
		return true; }
	}
	return false;
}
void t14DrawWorld(void) {
	if (!started) return;
	fishDraw(); navDraw(); warDraw();
	if (QGT > 0 && gtime - QGT < 14) { int t = enemyIdx("quetzal48"); float a = fminf(1, (gtime - QGT) / 1.5f); if (t >= 0) drawModelFrame(E[t].mdl, (faceOf(P.px - QGX, P.py - QGY) & 7) * 4, QGX, QGY, 10 + sinf(gtime * 1.5f) * 3, 0, (u8)(190 * a)); }
}

/* ---- lo schermo di sotto: pesca, cannoni, comando della battaglia ---- */
static void btn(float x, float y, float w, float h, u32 c, const char *l, float sc) { rect(x, y, w, h, c); rect(x, y, w, 1, C2D_Color32(245, 185, 66, 120)); txtC(x + w / 2, y + h / 2 - 7, sc, C_TXT, l); }
static bool in(touchPosition *tp, float x, float y, float w, float h) { return tp->px >= x && tp->px < x + w && tp->py >= y && tp->py < y + h; }
static void hbar(float x, float y, float w, float h, float k, u32 c, const char *l) { rect(x, y, w, h, C2D_Color32(0, 0, 0, 160)); rect(x, y, w * fmaxf(0, fminf(1, k)), h, c); if (l) txtC(x + w / 2, y, .38f, C_TXT, l); }
bool t14Bottom(void) {
	d14();
	if (F.on) {
		rect(0, 0, 320, 240, C2D_Color32(12, 26, 40, 255));
		J *G = jget(FGR, Zk); txt(6, 4, .5f, C_SEA, G ? jgs(G, "n", "") : ZNAME); txtR(314, 6, .4f, C_MU, rodName(S.rod ? S.rod : 1));
		rect(8, 30, 304, 96, C2D_Color32(20, 48, 72, 255));
		if (F.ph == F_AIM) {
			txtC(160, 36, .42f, C_TXT, "Forza del lancio");
			rect(20, 64, 280, 26, C2D_Color32(0, 0, 0, 150)); rect(20 + 280 * .62f, 64, 280 * .28f, 26, C2D_Color32(212, 175, 55, 120));
			rect(20, 64, 280 * F.pw, 26, F.pw >= .62f && F.pw <= .9f ? C2D_Color32(255, 215, 90, 220) : C2D_Color32(120, 200, 255, 200));
			txtC(160, 96, .38f, C_MU, "Lascia A dentro la zona dorata: lancio perfetto");
		} else if (F.ph == F_FIGHT) {
			float zw = F.zw * (F.deep > 0 ? .78f : 1);
			txtC(160, 34, .42f, C_TXT, "Tieni premuto A: la zona va a destra · lascia: torna a sinistra");
			rect(20, 56, 280, 30, C2D_Color32(0, 0, 0, 150));
			rect(20 + 280 * (F.zc - zw / 2), 56, 280 * zw, 30, F.inz ? C2D_Color32(255, 215, 90, 200) : C2D_Color32(212, 175, 55, 110));
			{ float fx = 20 + 280 * F.fp; u32 c = FRC[frar(F.f)]; rect(fx - 5, F.jt >= 0 ? 50 : 61, 10, 20, C2D_Color32(c >> 16, (c >> 8) & 255, c & 255, 255)); }
			hbar(20, 96, 280, 14, F.pr, C2D_Color32(90, 214, 90, 255), "Recupero");
		} else if (F.ph == F_WAIT || F.ph == F_FLY) {
			txtC(160, 60, .5f, C_TXT, "...");
			txtC(160, 90, .38f, C_MU, "Aspetta che abbocchi davvero: le prime toccate sono assaggi");
		} else if (F.ph == F_BITE) { rect(60, 50, 200, 50, C2D_Color32(200, 60, 40, 255)); txtC(160, 64, .7f, C_TXT, "FERRA! (A)"); }
		else if ((F.ph == F_LAND || F.ph == F_END) && F.rf >= 0) {
			u32 c = FRC[frar(F.rf)]; txtC(160, 44, .6f, C2D_Color32(c >> 16, (c >> 8) & 255, c & 255, 255), fname(F.rf));
			char b[64]; snprintf(b, sizeof b, "%s · %s", jstr(jat(FRN, frar(F.rf)), ""), fkgS(F.rkg)); txtC(160, 70, .45f, C_TXT, b);
			if (F.rnw) txtC(160, 92, .42f, C_GOLD, "Nuova specie nel diario!"); else if (F.rrec) txtC(160, 92, .42f, C_GOLD, "Nuovo record!");
		}
		txtWrapMax(10, 132, 300, .42f, C_TXT, F.msg, 40);
		static const char *LAB[7] = {"A: lancia (tieni)", "...", "A: ferra", "A: FERRA!", "A: recupera (tieni)", "...", "A: lancia di nuovo"};
		btn(6, 196, 150, 38, F.ph == F_BITE ? C2D_Color32(200, 60, 40, 255) : C2D_Color32(42, 80, 120, 255), LAB[F.ph], .46f);
		btn(162, 196, 74, 38, C2D_Color32(42, 51, 80, 255), "Diario", .44f);
		btn(240, 196, 74, 38, C2D_Color32(80, 42, 42, 255), "B: smetti", .44f);
		{ int tot = 0; for (int i = 0; i < NF; i++) if (S.fish[i]) tot++; char b[48]; snprintf(b, sizeof b, "Specie: %d/%d", tot, NF); txtR(314, 178, .38f, C_MU, b); }
		return true;
	}
	if (V.on && !strcmp(Zk, "mare")) {
		rect(0, 0, 320, 240, C2D_Color32(14, 22, 36, 255));
		txt(6, 4, .5f, C_GOLD, "Battaglia navale nella tempesta");
		hbar(8, 26, 304, 14, V.hp / 100, C2D_Color32(74, 214, 106, 255), "Il tuo scafo");
		hbar(8, 46, 304, 14, V.ehp / 100, C2D_Color32(224, 74, 58, 255), "La Vedova Nera");
		float tp = (ENX - ENW / 2 - MEX) / 26;
		rect(8, 72, 304, 30, C2D_Color32(0, 0, 0, 150));
		rect(8 + 304 * (tp - .065f), 72, 304 * .13f, 30, C2D_Color32(74, 214, 106, 150));
		if (V.br) { float bp = (V.brx - MEX) / 26; rect(8 + 304 * (bp - .05f), 72, 304 * .1f, 30, C2D_Color32(212, 175, 55, 140)); }
		rect(8 + 304 * V.pw - 2, 68, 4, 38, C2D_Color32(255, 255, 255, 255));
		txtWrapMax(10, 110, 300, .38f, C_MU, V.ph ? "La Vedova Nera affonda!" : V.rl > 0 ? "Ricarica dei cannoni..." : "Tieni premuto A (o Fuoco) e lascia con il segno nella zona verde. Il barile di rum dorato ripara lo scafo.", 40);
		btn(6, 160, 150, 34, V.rl > 0 ? C2D_Color32(60, 60, 70, 255) : C2D_Color32(170, 70, 40, 255), "A: Fuoco", .48f);
		btn(162, 160, 152, 34, V.mcd > 0 ? C2D_Color32(60, 60, 70, 255) : C2D_Color32(42, 80, 120, 255), "B: Manovra", .48f);
		char b[40]; snprintf(b, sizeof b, "X: Palla incatenata %d/3", V.chg); btn(6, 200, 308, 34, V.chg >= 3 ? C2D_Color32(140, 110, 30, 255) : C2D_Color32(42, 51, 80, 255), b, .46f);
		return true;
	}
	if (W.on && !strncmp(Zk, "bat_", 4)) {
		rect(0, 0, 320, 240, C2D_Color32(16, 19, 26, 255));
		Ent *b0 = entById(W.base[0]), *b1 = entById(W.base[1]);
		txtC(160, 2, .44f, C_GOLD, jgs(W.b, "n", ""));
		hbar(4, 18, 154, 12, b0 ? b0->hp / b0->mx : 0, C2D_Color32(42, 90, 168, 255), "Il tuo accampamento");
		hbar(162, 18, 154, 12, b1 ? b1->hp / b1->mx : 0, C2D_Color32(168, 42, 26, 255), jgs(W.b, "fn", ""));
		char b[64];
		if (W.over) {
			txtC(160, 60, .7f, W.over == 1 ? C_GOLD : C2D_Color32(255, 120, 100, 255), W.over == 1 ? "Vittoria!" : "Sconfitta");
			txtC(160, 90, .42f, C_TXT, W.over == 1 ? "Il nemico è in rotta. Ryan esulta!" : "I tuoi soldati si ritirano. Riprova con un'altra strategia.");
			btn(20, 130, 280, 36, C2D_Color32(42, 80, 120, 255), "Torna in caserma da Ryan", .48f);
			if (W.over != 1) btn(20, 176, 280, 36, C2D_Color32(120, 80, 30, 255), "Riprova la battaglia", .48f);
			return true;
		}
		snprintf(b, sizeof b, "Vita %d/%d · Rifornimenti %d", (int)fmaxf(0, P.hp), P.mx, (int)W.sup[0]); txt(4, 32, .4f, C_TXT, b);
		if (W.boost > 0) { snprintf(b, sizeof b, "CARICA! %ds", (int)ceilf(W.boost)); txtR(316, 32, .4f, C_GOLD, b); }
		int k = 0;
		for (int u = 0; u < 5; u++) { if (!bHas("pu", UTK[u])) continue; J *U = utJ(u); int c = (int)jgn(U, "c", 25); bool can = W.sup[0] >= c;
			float x = 4 + k * 63; rect(x, 48, 60, 42, can ? C2D_Color32(42, 51, 80, 255) : C2D_Color32(32, 34, 44, 255)); rect(x, 48, 60, 1, C2D_Color32(122, 154, 216, 255));
			txtC(x + 30, 50, .38f, can ? C_TXT : C_MU, jgs(U, "n", "")); snprintf(b, sizeof b, "%d · ×%d", c, (int)jgn(U, "sq", 3)); txtC(x + 30, 70, .36f, C_GOLD, b); k++; }
		static const char *LN[3] = {"Alta", "Centro", "Bassa"}, *OR[3] = {"Avanza", "Difendi", "Ritirata"};
		for (int i = 0; i < 3; i++) { btn(4 + i * 52, 96, 50, 26, W.lane == i ? C2D_Color32(42, 110, 180, 255) : C2D_Color32(42, 51, 80, 255), LN[i], .4f);
			btn(162 + i * 52, 96, 50, 26, W.ord == i ? C2D_Color32(140, 100, 30, 255) : C2D_Color32(42, 51, 80, 255), OR[i], .4f); }
		k = 0; JFOR(a, jget(W.b, "ab")) { if (k >= 3) break; J *A = jget(ABL, jstr(a, "")); char l[32]; if (W.cd[k] > 0) snprintf(l, sizeof l, "%ds", (int)ceilf(W.cd[k])); else snprintf(l, sizeof l, "%s", jgs(A, "n", ""));
			btn(4 + k * 80, 128, 78, 28, W.cd[k] > 0 ? C2D_Color32(60, 40, 40, 255) : C2D_Color32(110, 86, 30, 255), l, .4f); k++; }
		snprintf(b, sizeof b, "Pozione (%d)", P.pot); btn(244, 128, 72, 28, C2D_Color32(42, 90, 60, 255), b, .38f);
		txtWrapMax(6, 162, 308, .36f, C_MU, "Tocca una truppa per mandarla nella corsia scelta. Lancieri battono cavalieri, cavalieri arcieri, arcieri fanti, fanti lancieri. L'eroe combatte con i tasti di sempre.", 30);
		btn(4, 204, 150, 32, C2D_Color32(80, 42, 42, 255), "Abbandona la battaglia", .4f);
		snprintf(b, sizeof b, "Nemici abbattuti: %d", W.kills[1]); txtR(316, 214, .38f, C_MU, b);
		return true;
	}
	return false;
}
// i tasti e il touch quando c'è una di queste finestre (true: il tocco è suo)
static bool aWas;
bool t14Input(u32 kd, u32 kh, touchPosition *tp, bool touched, bool tdown) {
	if (F.on) {
		bool a = (kh & KEY_A) || (touched && in(tp, 6, 196, 150, 38)) || (touched && in(tp, 8, 30, 304, 96));
		if (a && !aWas) fishKey(true); else if (!a && aWas) fishKey(false);
		aWas = a;
		if (kd & KEY_B) { fishStop("Hai smesso di pescare."); aWas = false; return true; }
		if (tdown && in(tp, 240, 196, 74, 38)) { fishStop("Hai smesso di pescare."); aWas = false; return true; }
		if (tdown && in(tp, 162, 196, 74, 38)) { aWas = false; xOpen(XP_FDIA); return true; }
		return !(kd & (KEY_START | KEY_SELECT));
	}
	if (V.on && !strcmp(Zk, "mare")) {
		bool a = (kh & KEY_A) || (touched && in(tp, 6, 160, 150, 34));
		if (a && !aWas) navHold(true); else if (!a && aWas) navHold(false);
		aWas = a;
		if ((kd & KEY_B) || (tdown && in(tp, 162, 160, 152, 34))) navEvade();
		if ((kd & KEY_X) || (tdown && in(tp, 6, 200, 308, 34))) navChain();
		return !(kd & (KEY_START | KEY_SELECT));
	}
	aWas = false;
	if (W.on && !strncmp(Zk, "bat_", 4) && tdown) {
		if (W.over) { if (in(tp, 20, 130, 280, 36)) warLeave(); else if (W.over != 1 && in(tp, 20, 176, 280, 36)) { char z[24]; snprintf(z, sizeof z, "bat_%s", W.id); goZone(z); } return true; }
		int k = 0; for (int u = 0; u < 5; u++) { if (!bHas("pu", UTK[u])) continue; if (in(tp, 4 + k * 63, 48, 60, 42)) { warCmd(0, u); return true; } k++; }
		for (int i = 0; i < 3; i++) { if (in(tp, 4 + i * 52, 96, 50, 26)) { warCmd(1, i); return true; } if (in(tp, 162 + i * 52, 96, 50, 26)) { warCmd(2, i); return true; } }
		for (int i = 0; i < 3; i++) if (in(tp, 4 + i * 80, 128, 78, 28)) { warCmd(3, i); return true; }
		if (in(tp, 244, 128, 72, 28)) { potion(); return true; }
		if (in(tp, 4, 204, 150, 32)) { warEnd(false, "Hai suonato la ritirata."); return true; }
		return true;
	}
	return false;
}
