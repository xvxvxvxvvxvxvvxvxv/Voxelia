// Voxelia 3DS 1.10 - dalla 9.0.4 alla 10.1.3 del browser:
// - le missioni secondarie che seguono la Storia nuova (9.0.4: src/storia/8zzzzzz_missioni.js);
// - il Voxeliaverse (9.1 e 9.2: src/voxeliaverse/): la Riva secca con l'uomo senza forma e quattro porte di fango, una per
//   pagina del libro della dimensione A502; dietro ogni porta un'Aldoria del «e se...» con il suo capitolo a passi, i suoi
//   filmati e il suo boss; la guerra fra le realtà e l'ultima pagina. Sul browser alla Riva si arriva con la settima gemma
//   del Cuore della Corona (che su 3DS non c'è): qui il passaggio si apre nel letto del fiume, dove era sepolto il libro;
// - l'Atto III · La guerra delle realtà (10.0: src/atto3/): la crepa in piazza, il raduno, le battaglie a ondate con i
//   compagni, l'Aldoria perduta, i ponti, il vuoto e l'ombra a tre fasi, i caduti, il cristallo Phobes, i titoli di coda,
//   Aldoria grigia dopo la guerra, il memoriale e la bottega di Ugo tenuta da Nina;
// - Natale a Voxelia (10.1: src/natale/): in dicembre il terreno innevato e la neve che cade nelle zone all'aperto,
//   l'albero con i regali (uno al giorno), le renne, i pupazzi di neve, il cappellino di Natale, le canzoni di Natale e i
//   titoli delle feste.
// Lo stato si salva nei byte liberi dell'estensione (X.future, dopo quelli di story12.c): le partite di prima si aprono ancora.
#include "voxelia.h"
#include "story.h"
#include <time.h>
#define C_TXT C2D_Color32(232, 236, 244, 255)
#define C_MU C2D_Color32(154, 164, 184, 255)
#define C_GOLD C2D_Color32(245, 185, 66, 255)
#define C_RED C2D_Color32(255, 140, 120, 255)
#define C_VV C2D_Color32(200, 168, 255, 255)

#define XK_VVP 46     // una porta di fango della Riva secca (xs: realtà 0..3, 4 = Aldoria)
#define XK_VVO 47     // una cosa da prendere in un passo «col» (xs: indice; res: candela, pozzo, relitto, lume)
#define XK_VVM 48     // il segno di un passo «vai»
#define XK_VVI 49     // il leggio di un passo «leggi»
#define XK_VVPAG 50   // la pagina del libro A502
#define XK_A3PO 51    // una crepa dell'Atto III (res: dove porta)
#define XK_A3MEM 52   // il memoriale dei caduti
#define XK_XM 53      // Natale: xs 0 albero, 1 regali, 2 renna, 3 renna girata, 4 pupazzo di neve
#define XK_RIVA 54    // il passaggio per la Riva secca, nel letto del fiume di Aldoria
#define XK_A3C 55     // un compagno in battaglia (xs: 0 personaggio, 1 alleato con il modello del boss)
enum { XP_VV = 61, XP_A3 = 62, XP_XM = 63 };

extern J *dataRoot(void);
extern void xSetPage(int p);
extern void sqReset(void);
extern void sqAdd(const char *ti, const char *sub, const char *tx);
extern void sqFilm(const char *id);
extern int sqN(void);
extern void sqPlay(void (*cb)(void));
extern char ZFROM[32];
extern void goZoneAt(const char *to, float x, float y);
extern bool t12Lib(void);
extern bool t12DgOpen(const char *dg);
extern int XM_MODE, XM_ZMUS;
extern float spX, spY;
// 1.11: story14.c
bool t14Json(const char *k, J *e, float x, float y); void t14ZonePre(void); void t14Zone(void); void t14Tick(float dt); void t14Kill(Ent *dead); bool t14Die(void);
bool t14Obj(char *out, int n); void t14Marks(void); bool t14Npc(const char *nid); int t14Build(int page); int t14Act(int a, int i); void t14Pause(void);
bool t14Interactable(Ent *e); const char *t14Verb(Ent *e); bool t14ActEnt(Ent *e); bool t14Draw(Ent *e); void t14DrawWorld(void);
static inline float dst(float ax, float ay, float bx, float by) { return hyp(ax - bx, ay - by); }

/* ================= lo stato, nei byte liberi del salvataggio (dopo i 24 di story12.c) ================= */
typedef struct __attribute__((packed)) {
	u8 v;
	u8 vvp;                    // Voxeliaverse: bit 0..3 le pagine, 4 l'ultima pagina, 5 la guerra ascoltata, 6 il prologo visto
	u8 vvs[4], vvkc[4], vvgot[4];   // per ogni realtà: il passo, i contati, le cose prese
	u8 vva;                    // l'arrivo visto in ogni realtà
	u8 a3s, a3kc, a3dead, a3fl;     // Atto III: passo, contati, caduti (1 Tommaso, 2 Aldric, 4 Ugo), 1 fine, 2 Phobes, 4 annuncio
	u8 a3g;                    // le gemme del cristallo Phobes che erano tue
	u8 xm;                     // Natale: 1 spento, 2 cappellino dell'eroe, 4 amico delle renne
	u16 xmgd;                  // il giorno dell'ultimo regalo
	u8 xmgy, xmgn;             // il dicembre dei regali contati, quanti
	u8 xmy[7];                 // l'ultimo anno (dal 2000) di: Natale, Vigilia, Giorno di Natale, Santo Stefano, San Silvestro, Capodanno, Befana
	u8 xmelfo, xmdec, xmlast;  // l'anno dell'Elfo di Natale, i dicembri giocati, l'ultimo
	u16 since;                 // il primo giorno di gioco di questo eroe
	u8 vet;                    // gli anni da veterano
} X13;
_Static_assert(sizeof(X13) <= sizeof(((HeroX *)0)->future) - 24, "X13 troppo grande");
#define B (*(X13 *)(X.future + 24))

static J *XA, *FILMS, *XNPC, *XMM, *XMOK, *VVPORTE, *VVPOS, *VVS, *VVSF, *VVSFN, *VVFIN, *VVGUERRA, *VVCHI, *VVGEN, *VVPOSTO;
static J *A3S, *A3ZN, *A3GRIDO, *A3CADUTI, *A3ROSA, *A3VOCI, *A3TIT, *A3FASI, *MSDG, *MSOLD;
static int NA3;
static void d13(void) {
	if (XA) return;
	J *r = dataRoot(); XA = jget(r, "X10"); FILMS = jget(r, "FILMS"); J *xm = jget(r, "XM"); XNPC = jget(xm, "npc88"); XMM = jget(xm, "xm"); XMOK = jget(xm, "xmok");
	VVPORTE = jget(XA, "VVPORTE"); VVPOS = jget(XA, "VVPOS"); VVS = jget(XA, "VVS"); VVSF = jget(XA, "VVSF"); VVSFN = jget(XA, "VVSFN"); VVFIN = jget(XA, "VVFIN");
	VVGUERRA = jget(XA, "VVGUERRA"); VVCHI = jget(XA, "VVCHI"); VVGEN = jget(XA, "VVGEN"); VVPOSTO = jget(XA, "VVPOSTO");
	A3S = jget(XA, "A3S"); A3ZN = jget(XA, "A3ZN"); A3GRIDO = jget(XA, "A3GRIDO"); A3CADUTI = jget(XA, "A3CADUTI"); A3ROSA = jget(XA, "A3ROSA"); A3VOCI = jget(XA, "A3VOCI");
	A3TIT = jget(XA, "A3TIT"); A3FASI = jget(XA, "A3FASI"); MSDG = jget(XA, "MSDG"); MSOLD = jget(XA, "MSOLD");
	NA3 = 0; JFOR(s, A3S) NA3++;
}
static int jlen(J *a) { int n = 0; JFOR(c, a) n++; return n; }
static int npcModelX(const char *id) { d13(); return (int)jgn(XNPC, id, -1); }
static const char *zbase(void) { static char b[32]; snprintf(b, sizeof b, "%s", Zk); char *a = strchr(b, '@'); if (a) *a = 0; return b; }
static int popc(u32 v) { int n = 0; while (v) { n += v & 1; v >>= 1; } return n; }
static Ent *npcFind(const char *id) { for (int i = 0; i < NENT; i++) if (ents[i].k == K_NPC && ents[i].nid >= 0 && !strcmp(NPCS[ents[i].nid].id, id)) return &ents[i]; return NULL; }
static u32 hsh(const char *s) { u32 h = 2166136261u; for (; *s; s++) h = (h ^ (u8)*s) * 16777619u; return h; }
static void sqText(const char *ti, const char *sub, const char *tx) { sqReset(); sqAdd(ti, sub, tx); sqPlay(NULL); }
static bool filmHas(const char *id) { d13(); return id && id[0] && jget(FILMS, id); }
// una casella camminabile libera vicino a (x,y): niente persone, porte o cose della storia
static bool spot(float fx, float fy, float *ox, float *oy) {
	int x = (int)fx, y = (int)fy;
	for (int r = 0; r < 10; r++) for (int b = -r; b <= r; b++) for (int a = -r; a <= r; a++) {
		if (abs(a) != r && abs(b) != r) continue;
		int u = x + a, v = y + b;
		if (u < 1 || v < 1 || u >= N - 1 || v >= N - 1 || !WK(M[v][u])) continue;
		bool busy = false;
		for (int i = 0; i < NENT && !busy; i++) { Ent *e = &ents[i]; if ((e->k == K_NPC || e->k == K_PO || e->k == K_X) && dst(e->px, e->py, u + .5f, v + .5f) < .9f) busy = true; }
		if (busy) continue;
		*ox = u + .5f; *oy = v + .5f; return true;
	}
	*ox = fx; *oy = fy; return false;
}
static Ent *npcPut(const char *id, float x, float y) {
	int ni = npcIdx(id); if (ni < 0) return NULL;
	float u, v; spot(x, y, &u, &v);
	Ent *e = entNew(K_NPC, u, v); if (!e) return NULL;
	e->nid = ni; e->model = npcModelX(id); snprintf(e->name, sizeof e->name, "%s", NPCS[ni].n); e->wt = 1 + frnd() * 3; e->face = 0;
	return e;
}
// la data di oggi (dell'orologio della console), impacchettata in 16 bit: anni dal 2000, mese, giorno
static void today(int *y, int *m, int *d) { time_t t = time(NULL); struct tm *tm = localtime(&t); *y = tm ? tm->tm_year + 1900 : 2026; *m = tm ? tm->tm_mon + 1 : 1; *d = tm ? tm->tm_mday : 1; }
static u16 dpack(int y, int m, int d) { return (u16)(((y - 2000) & 127) << 9 | (m & 15) << 5 | (d & 31)); }
static u16 dnow(void) { int y, m, d; today(&y, &m, &d); return dpack(y, m, d); }

/* ================= i nemici e le cose della storia: chi è di chi ================= */
enum { TG_VV = 1, TG_VVB, TG_A3, TG_A3B, TG_A3S };
typedef struct { int id; u8 k; } Tag;
static Tag TG[96]; static int NTG;
static void tagSet(Ent *e, u8 k) { if (!e) return; if (NTG < 96) { TG[NTG].id = e->id; TG[NTG].k = k; NTG++; } }
static u8 tagOf(const Ent *e) { if (e->k != K_EN && e->k != K_DEAD) return 0; for (int i = 0; i < NTG; i++) if (TG[i].id == e->id) return TG[i].k; return 0; }
static void tagClear(u8 a, u8 b) {
	for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; if (e->k != K_EN) continue; u8 k = tagOf(e); if (k && (k == a || k == b)) entDel(e); }
}
static int tagAlive(u8 a, u8 b) { int n = 0; for (int i = 0; i < NENT; i++) { Ent *e = &ents[i]; if (e->k != K_EN || e->hp <= 0) continue; u8 k = tagOf(e); if (k && (k == a || k == b)) n++; } return n; }
static void xDelKind(u8 xk) { for (int i = 0; i < NENT; i++) if (ents[i].k == K_X && ents[i].xk == xk) entDel(&ents[i]); }
// un nemico con la forza che segue il livello dell'eroe (a3Mk del browser)
static Ent *mkLv(const char *id, float x, float y, bool lv) {
	int t = enemyIdx(id); if (t < 0) return NULL;
	int z0 = ZLV; if (lv) { int l = P.lv < 60 ? P.lv : 60; if (l > ZLV) ZLV = l; }
	float u, v; spot(x, y, &u, &v);
	Ent *e = mkEn(t, (int)u, (int)v); ZLV = z0;
	if (e) { e->px = u; e->py = v; e->al = 1; }
	return e;
}

/* ================= 9.0.4 · le missioni secondarie seguono la Storia nuova ================= */
static bool storyNew(void) { return P.st >= 1 && !netOk; }
bool t13QBlock(int qi) {
	d13(); if (qi < 0 || !storyNew()) return false;
	const char *id = QT[qi].id;
	JFOR(o, MSOLD) if (!strcmp(jstr(o, ""), id)) return true;
	J *D = jget(MSDG, id); if (!D) return false;
	JFOR(dg, D) if (t12DgOpen(jstr(dg, ""))) return false;
	return true;
}
static void msFix(void) {
	d13();
	static const char *mo4tx0; int q4 = questIdx("mo4");
	if (q4 >= 0) { if (!mo4tx0) mo4tx0 = QT[q4].tx; QT[q4].tx = X.te >= 2 ? jgs(XA, "MO4", mo4tx0) : mo4tx0; }
	if (!storyNew()) return;
	for (int i = 0; i < P.nq; i++) {   // «Il cancello sbarrato» presa prima della 9.0.4 sparisce dal diario
		bool old = false; JFOR(o, MSOLD) if (!strcmp(jstr(o, ""), QT[P.q[i].id].id)) old = true;
		if (old) { for (int k = i; k < P.nq - 1; k++) P.q[k] = P.q[k + 1]; P.nq--; i--; }
	}
}
const char *t13Mo2(void) { d13(); return hasUnl("rovine") ? jgs(XA, "MO2", NULL) : NULL; }

/* ================= il Voxeliaverse ================= */
static const char *VVR[4] = {"ciamb", "pietra", "thal", "occhi"};
static bool vvLib(void) { return t12Lib(); }
static int vvPages(void) { return popc(B.vvp & 15); }
static bool vvFin(void) { return B.vvp & 16; }
static int vvR(void) { if (strncmp(Zk, "vv_", 3)) return -1; for (int r = 0; r < 4; r++) if (!strcmp(Zk + 3, VVR[r])) return r; return -1; }
static bool vvIn(void) { return !strncmp(Zk, "vv", 2); }
static J *vvSteps(int r) { return jget(VVS, VVR[r]); }
static J *vvT(int r) { if (r < 0) return NULL; return jat(vvSteps(r), B.vvs[r]); }
static J *vvPorta(int r) { return jget(VVPORTE, r < 4 ? VVR[r] : "menu"); }
// le caselle di riva (accanto all'acqua), sempre le stesse
static int vvRiva(int n, float (*out)[2]) {
	int tot = 0;
	for (int y = 2; y < N - 2; y++) for (int x = 2; x < N - 2; x++) if (WK(M[y][x]) && M[y][x] != 2 && (M[y][x + 1] == 2 || M[y][x - 1] == 2 || M[y + 1][x] == 2 || M[y - 1][x] == 2)) tot++;
	int step = tot / (n + 1); if (step < 1) step = 1;
	for (int i = 0; i < n; i++) { out[i][0] = N / 2; out[i][1] = N / 2; }
	int k = 0, want = step;
	for (int y = 2; y < N - 2 && k < n; y++) for (int x = 2; x < N - 2 && k < n; x++) if (WK(M[y][x]) && M[y][x] != 2 && (M[y][x + 1] == 2 || M[y][x - 1] == 2 || M[y + 1][x] == 2 || M[y - 1][x] == 2)) {
		if (--want == 0) { out[k][0] = x; out[k][1] = y; k++; want = step; }
	}
	return n;
}
static void vvAt(J *T, int i, float *x, float *y) {
	if (jgn(T, "riva", 0)) { float L[12][2]; int n = (int)jgn(T, "n", 1); if (n > 12) n = 12; if (n < 1) n = 1; vvRiva(n, L); *x = L[i < n ? i : 0][0]; *y = L[i < n ? i : 0][1]; return; }
	J *a = jget(T, "at"); if (!a) { *x = N / 2; *y = N / 2; return; }
	if (jat(a, 0) && jat(a, 0)->t == JARR) a = jat(a, i);
	*x = jnum(jat(a, 0), N / 2); *y = jnum(jat(a, 1), N / 2);
}
static float PAGX, PAGY; static bool PAGOK;
// mette nella zona le cose del passo in corso (all'ingresso e a ogni passo nuovo)
static void vvSetup(void) {
	int r = vvR(); if (r < 0) return;
	xDelKind(XK_VVO); xDelKind(XK_VVM); xDelKind(XK_VVI); xDelKind(XK_VVPAG); tagClear(TG_VV, TG_VVB);
	// i personaggi dei passi al loro posto
	J *PO = jget(VVPOSTO, VVR[r]);
	JFOR(p, PO) {
		const char *id = p->key; bool used = false; JFOR(q, vvSteps(r)) if (!strcmp(jgs(q, "who", ""), id)) used = true;
		if (!used) continue;
		float x, y;
		if (p->t == JSTR) { float L[1][2]; vvRiva(1, L); x = L[0][0]; y = L[0][1]; } else { x = jnum(jat(p, 0), N / 2); y = jnum(jat(p, 1), N / 2); }
		Ent *e = npcFind(id); if (e) entDel(e); npcPut(id, x, y);
	}
	JFOR(q, vvSteps(r)) { const char *w = jgs(q, "who", ""); if (w[0] && !npcFind(w)) npcPut(w, spX + 2, spY + 2); }
	J *T = vvT(r); if (!T) return;
	const char *t = jgs(T, "t", ""); float x, y; Ent *e;
	if (!strcmp(t, "go") || !strcmp(t, "look")) {
		vvAt(T, 0, &x, &y); float u, v; spot(x, y, &u, &v);
		e = xEntNew(!strcmp(t, "go") ? XK_VVM : XK_VVI, u, v);
		if (e) snprintf(e->name, sizeof e->name, "%s", !strcmp(t, "look") ? jgs(T, "ti", "") : "");
	} else if (!strcmp(t, "col")) {
		int n = (int)jgn(T, "n", 1);
		for (int i = 0; i < n && i < 8; i++) {
			if (B.vvgot[r] & (1 << i)) continue;
			vvAt(T, i, &x, &y); float u, v; spot(x, y, &u, &v);
			e = xEntNew(XK_VVO, u, v); if (!e) continue;
			e->xs = i; snprintf(e->res, sizeof e->res, "%s", jgs(T, "kind", "candela")); snprintf(e->name, sizeof e->name, "%s", jgs(T, "it", ""));
		}
	} else if (!strcmp(t, "kill")) {
		vvAt(T, 0, &x, &y); int n = (int)jgn(T, "n", 1);
		for (int i = B.vvkc[r]; i < n; i++) tagSet(mkLv(jgs(T, "e", ""), x + (i % 4) - 1, y + ((i >> 2) % 3) - 1, false), TG_VV);
	} else if (!strcmp(t, "boss")) {
		vvAt(T, 0, &x, &y); tagSet(mkLv(jgs(T, "e", ""), x, y, false), TG_VVB);
	} else if (!strcmp(t, "page")) {
		if (!PAGOK) JFOR(q, vvSteps(r)) if (!strcmp(jgs(q, "t", ""), "boss")) { vvAt(q, 0, &PAGX, &PAGY); PAGX += .5f; PAGY += .5f; }
		e = xEntNew(XK_VVPAG, PAGX, PAGY); if (e) snprintf(e->name, sizeof e->name, "La pagina");
	}
}
static void vvAdv(int r) {
	B.vvs[r]++; B.vvkc[r] = 0; B.vvgot[r] = 0; saveGame();
	tone(660, .1f, W_TRIANGLE, .05f);
	if (vvR() == r) vvSetup();
	npcMarks();
}
static void vvSayAdv(int r, J *T) {
	char ti[64]; snprintf(ti, sizeof ti, "%s", jgs(vvPorta(r), "n", ""));
	vvAdv(r);
	if (jgs(T, "tx", NULL)) sqText(ti, jgs(T, "ob", ""), jgs(T, "tx", ""));
}
static int SAYR = -1; static J *SAYT;
static void vvSayCb(void) { if (SAYR >= 0 && SAYT) vvSayAdv(SAYR, SAYT); SAYR = -1; SAYT = NULL; }
// ascoltare chi parla nel passo: il filmato (se c'è), poi le parole; il passo è fatto anche se si chiude prima
static void vvTalk(void) {
	int r = vvR(); J *T = vvT(r); if (!T || strcmp(jgs(T, "t", ""), "talk")) return;
	char sub[96]; snprintf(sub, sizeof sub, "%s · %s", jgs(vvPorta(r), "n", ""), jgs(T, "ti", ""));
	sqReset(); if (filmHas(jgs(T, "film", NULL))) sqFilm(jgs(T, "film", ""));
	sqAdd(jgs(T, "ti", ""), sub, jgs(T, "tx", ""));
	vvAdv(r); sqPlay(NULL);
}
static void vvPagina(Ent *e) {
	int r = vvR(); if (r < 0) return;
	bool prima = !(B.vvp & (1 << r));
	B.vvp |= 1 << r; entDel(e); PAGOK = false;
	if (prima) { gainXP(800); P.g += 1500; }
	B.vvs[r] = (u8)jlen(vvSteps(r)); saveGame();
	JINGLE(.14f, W_TRIANGLE, 67, 72, 76, 79);
	banner("Una pagina del libro A502", jgs(vvPorta(r), "ti", ""));
	char f[24]; snprintf(f, sizeof f, "vv_%s_b", VVR[r]);
	sqReset(); if (filmHas(f)) sqFilm(f);
	sqAdd("La pagina", jgs(vvPorta(r), "n", ""), "La pagina è tiepida, come una mano. Torna alla porta viola: sulla Riva secca, la porta di questa Aldoria si accenderà.");
	sqPlay(NULL); npcMarks();
}
static void vvGuerra(void) {
	d13(); sqReset();
	int i = 0, n = jlen(VVGUERRA);
	JFOR(p, VVGUERRA) { char sub[48]; snprintf(sub, sizeof sub, "L'uomo senza forma · %d/%d", ++i, n); sqAdd("La guerra fra le realtà", sub, jstr(p, "")); }
	char b[600]; snprintf(b, sizeof b, "«%s»\n\n«%s»", jstr(jat(VVCHI, 0), ""), jstr(jat(VVCHI, 1), ""));
	sqAdd("La guerra fra le realtà", "L'uomo senza forma", b);
	B.vvp |= 32; saveGame(); sqPlay(NULL);
}
static void vvFinale(void) {
	d13(); if (vvPages() < 4) return;
	if (!vvFin()) {
		B.vvp |= 16; P.g += 5000; gainXP(3000); saveGame();
		banner("L'ultima pagina", "Il Voxeliaverse · continua nell'Atto III");
		JINGLE(.16f, W_TRIANGLE, 60, 64, 67, 72, 76);
	}
	sqReset(); int i = 0, n = jlen(VVFIN);
	JFOR(p, VVFIN) { char sub[48]; snprintf(sub, sizeof sub, "L'ultima pagina · %d/%d", ++i, n); sqAdd("Il Voxeliaverse", sub, jstr(p, "")); }
	sqPlay(NULL); npcMarks();
}
static const char *vvSfLine(void) {
	d13();
	if (!vvLib()) return jstr(jat(jget(VVSF, "nolib"), 0), NULL);
	int n = vvPages();
	if (n < 4) return jstr(jat(VVSFN, n), NULL);
	return jstr(jat(jget(VVSF, "tutte"), 0), NULL);
}
static void vvDoor(Ent *e) {
	if (e->xs >= 4) { goZoneAt("town", 0, 0); return; }
	if (!vvLib()) { msg("La porta è di fango secco, e non si apre. «Prima trova il libro», dice l'uomo senza forma. «È sepolto nel fiume di Aldoria.»"); tone(150, .2f, W_SQUARE, .05f); return; }
	char k[16]; snprintf(k, sizeof k, "vv_%s", VVR[e->xs]);
	tone(220, .3f, W_SINE, .05f); goZone(k);
}
static bool vvObj(char *out, int n) {
	if (!strcmp(Zk, "vvriva")) {
		if (!vvLib()) snprintf(out, n, "Voxeliaverse · Trova il libro A502, sepolto nel fiume di Aldoria");
		else if (vvPages() < 4) snprintf(out, n, "Voxeliaverse · Apri una porta di fango: pagine %d/4", vvPages());
		else if (!vvFin()) snprintf(out, n, "Voxeliaverse · Parla con l'uomo senza forma: l'ultima pagina");
		else snprintf(out, n, "Voxeliaverse · Continua nell'Atto III");
		return true;
	}
	int r = vvR(); if (r < 0) return false;
	J *T = vvT(r);
	if (!T) { snprintf(out, n, "Voxeliaverse · Torna alla porta viola"); return true; }
	const char *t = jgs(T, "t", "");
	if (!strcmp(t, "kill") || !strcmp(t, "col")) snprintf(out, n, "Voxeliaverse · %s (%d/%d)", jgs(T, "ob", ""), B.vvkc[r], (int)jgn(T, "n", 1));
	else snprintf(out, n, "Voxeliaverse · %s", jgs(T, "ob", ""));
	return true;
}

/* ================= l'Atto III · La guerra delle realtà ================= */
static bool a3On(void) { return P.st >= 1 && vvFin(); }
static bool a3Fin(void) { return B.a3fl & 1; }
static bool a3War(void) { return a3On() && !a3Fin() && B.a3s >= 1; }
static J *a3T(void) { d13(); return a3On() && !a3Fin() ? jat(A3S, B.a3s) : NULL; }
static bool a3Dead(const char *id) { int b = !strcmp(id, "tommaso") ? 1 : !strcmp(id, "aldric") ? 2 : !strcmp(id, "ugo") ? 4 : 0; return b && (B.a3dead & b); }
static bool a3Zone(const char *k) { return !strcmp(k, "a3rovine") || !strcmp(k, "a3ponti") || !strcmp(k, "a3vuoto"); }
static bool a3In(void) { return a3On() && !a3Fin() && a3Zone(Zk); }
bool a3Ph(void) { return B.a3fl & 2; }
int t13TownF(void) { if (!a3On()) return 0; if (a3Fin()) return 6; if (B.a3s >= 1) return 5; return 0; }
static float PHCD;   // quando il cristallo è di nuovo pronto (gtime)
static void a3Setup(void);
static void a3Adv(void) { B.a3s++; B.a3kc = 0; saveGame(); tone(660, .1f, W_TRIANGLE, .05f); a3Setup(); npcMarks(); }
// le ondate: al massimo w insieme, finché non sono usciti tutti gli n; in città e nell'Aldoria perduta escono dalla fontana
static void a3Ondata(void) {
	J *T = a3T(); if (!T || strcmp(jgs(T, "t", ""), "kill") || strcmp(Zk, jgs(T, "z", ""))) return;
	int n = (int)jgn(T, "n", 1), w = (int)jgn(T, "w", 5), vivi = tagAlive(TG_A3, 0), fuori = B.a3kc + vivi;
	J *E3 = jget(T, "e"), *SP = jget(T, "sp"); int ne = jlen(E3), ns = jlen(SP); if (!ne) return; if (!ns) ns = 1;
	bool fonte = !strcmp(Zk, "town") || !strcmp(Zk, "a3rovine");
	for (int k = 0; vivi + k < w && fuori + k < n; k++) {
		int i = fuori + k; float x, y;
		if (fonte) { float a = i * 2.39996f; x = 36.5f + cosf(a) * 2.6f; y = 36.5f + sinf(a) * 2.6f; }
		else { J *s = jat(SP, i % ns); x = jnum(jat(s, 0), N / 2) + (k % 3) - 1; y = jnum(jat(s, 1), N / 2) + ((k >> 1) % 3) - 1; }
		Ent *e = mkLv(jstr(jat(E3, i % ne), ""), x, y, true); tagSet(e, TG_A3);
		if (e) fxRing(e->px, e->py, .8f, .5f, 0xc8a8ff);
	}
}
/* ---- i compagni in battaglia ---- */
typedef struct { const char *id; u8 da; float rng; u32 c; } CompDef;
static const CompDef A3COMP[4] = {{"malakar_re", 4, 4.2f, 0xc46bff}, {"aldric_p", 5, 1.5f, 0}, {"lia", 7, 1.4f, 0}, {"ugo", 8, 1.4f, 0}};
static float CDT[16];
static void a3Compagni(void) {
	xDelKind(XK_A3C);
	J *T = a3T(); if (!T) return; const char *t = jgs(T, "t", "");
	if ((strcmp(t, "kill") && strcmp(t, "boss")) || strcmp(Zk, jgs(T, "z", ""))) return;
	struct { int nid, mdl; u8 en; float rng; u32 c; char n[48]; } L[8]; int nl = 0;
	for (int i = 0; i < 4; i++) {
		const CompDef *c = &A3COMP[i]; const char *dk = !strcmp(c->id, "aldric_p") ? "aldric" : c->id;
		if (B.a3s <= c->da || a3Dead(dk)) continue;
		int ni = npcIdx(c->id); if (ni < 0) continue;
		L[nl].nid = ni; L[nl].mdl = npcModelX(c->id); L[nl].en = 0; L[nl].rng = c->rng; L[nl].c = c->c; snprintf(L[nl].n, 48, "%s", NPCS[ni].n); nl++;
	}
	int na = 0; for (int i = 0; i < NDG && i < 12 && na < 3; i++) if (X.bossCh[i] > 0 && DG[i].boss >= 0) {
		L[nl].nid = -1; L[nl].mdl = E[DG[i].boss].mdl; L[nl].en = 1; L[nl].rng = 1.6f; L[nl].c = 0; snprintf(L[nl].n, 48, "%s", E[DG[i].boss].n); nl++; na++; }
	if (!na) for (int g = 0; g < 2; g++) { int ni = npcIdx(g ? "guardia2" : "guardia"); L[nl].nid = ni; L[nl].mdl = npcModelX(g ? "guardia2" : "guardia"); L[nl].en = 0; L[nl].rng = 1.4f; L[nl].c = 0; snprintf(L[nl].n, 48, "Soldato di Aldoria"); nl++; }
	for (int i = 0; i < nl; i++) {
		float u, v; spot(P.px - 1.5f + (i % 3) * 1.5f, P.py + 1 + i / 3, &u, &v);
		Ent *e = xEntNew(XK_A3C, u, v); if (!e) continue;
		e->xs = L[i].en; e->nid = L[i].nid; e->model = L[i].mdl; e->r = L[i].rng; e->col = L[i].c; e->ast = (u8)i; snprintf(e->name, sizeof e->name, "%s", L[i].n);
		CDT[i & 15] = frnd() * .6f;
	}
}
static bool cMove(Ent *e, float tx, float ty, float dt) {
	float dx = tx - e->px, dy = ty - e->py, d = hyp(dx, dy); if (d < .05f) return false;
	float s = fminf(d, 2.7f * dt), nx = e->px + dx / d * s, ny = e->py + dy / d * s;
	if (!blk(nx, ny)) { e->px = nx; e->py = ny; } else if (!blk(nx, e->py)) e->px = nx; else if (!blk(e->px, ny)) e->py = ny; else return false;
	e->face = faceOf(dx, dy); e->mvT = gtime; return true;
}
static void a3CompTick(float dt) {
	for (int i = 0; i < NENT; i++) {
		Ent *c = &ents[i]; if (c->k != K_X || c->xk != XK_A3C) continue;
		float *cd = &CDT[c->ast & 15]; *cd -= dt;
		Ent *q = NULL; float qd = 9;
		for (int j = 0; j < NENT; j++) { Ent *n = &ents[j]; if (n->k != K_EN || n->hp <= 0) continue; float d = dst(n->px, n->py, c->px, c->py); if (d < qd) { qd = d; q = n; } }
		if (q) {
			if (qd > c->r) cMove(c, q->px, q->py, dt);
			else {
				c->face = faceOf(q->px - c->px, q->py - c->py);
				if (*cd <= 0) {
					*cd = c->r > 2 ? 1.3f : .9f; c->atkT = gtime;
					int d = (int)roundf((26 + P.lv * 4) * (c->nid >= 0 && !strcmp(NPCS[c->nid].id, "malakar_re") ? 1.3f : 1));
					if (c->r > 2) fxRing(q->px, q->py, .7f, .5f, c->col ? c->col : 0xc46bff);
					hurtEnemyRaw(q, d, false);
				}
			}
		} else {
			float a = c->ast * 1.1f, tx = P.px + cosf(a) * 1.8f, ty = P.py + sinf(a) * 1.8f;
			if (dst(tx, ty, c->px, c->py) > 1.2f) cMove(c, tx, ty, dt);
		}
	}
}
/* ---- l'ombra: le tre fasi ---- */
static int OMBID = -1, OMBPH; static float OMBT;
static void a3OmbraTick(float dt) {
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_EN || e->hp <= 0 || e->t < 0 || strcmp(E[e->t].id, "a3_ombra")) continue;
		int f = e->hp > e->mx * 2 / 3 ? 1 : e->hp > e->mx / 3 ? 2 : 3;
		if (OMBID != e->id) { OMBID = e->id; OMBPH = f; OMBT = 2; }
		if (OMBPH != f) {
			OMBPH = f;
			if (f == 2) { e->r = 5.5f; e->cd = 1.1f; }
			if (f == 3) { e->sp = E[e->t].sp * 1.8f; e->cd = .8f; e->r = 3; }
			char k[4]; snprintf(k, sizeof k, "%d", f); J *b = jget(A3FASI, k);
			if (b) banner(jstr(jat(b, 0), ""), jstr(jat(b, 1), ""));
			shake = fmaxf(shake, .6f); tone(90, .4f, W_SAW, .06f);
		}
		if ((OMBT -= dt) <= 0 && f < 3) {
			OMBT = f == 1 ? 6 : 8;
			int n = 0; for (int j = 0; j < NENT; j++) if (ents[j].k == K_EN && ents[j].hp > 0 && &ents[j] != e) n++;
			if (n < 8) for (int k = 0; k < (f == 1 ? 2 : 1); k++) tagSet(mkLv(f == 1 ? "a3_spet" : "a3_mago", e->px + (k ? 2 : -2), e->py + 1.5f, true), TG_A3S);
		}
		return;
	}
}
/* ---- i portali della guerra ---- */
static void a3Portali(void) {
	xDelKind(XK_A3PO);
	if (!a3War()) return;
	J *T = a3T(); const char *dove = T ? jgs(T, "z", "town") : "town";
	static const char *A3Z[3] = {"a3rovine", "a3ponti", "a3vuoto"};
	int i = -1; for (int k = 0; k < 3; k++) if (!strcmp(A3Z[k], dove)) i = k;
	Ent *e; float u, v;
	if (!strcmp(Zk, "town")) { spot(36.5f, 38.5f, &u, &v); e = xEntNew(XK_A3PO, u, v); if (e) { snprintf(e->res, sizeof e->res, "%s", i >= 0 ? dove : ""); snprintf(e->name, sizeof e->name, "La crepa"); } return; }
	int j = -1; for (int k = 0; k < 3; k++) if (!strcmp(A3Z[k], Zk)) j = k;
	if (j < 0) return;
	bool rv = j == 0;
	spot(rv ? 36.5f : 3.5f, rv ? 41.5f : 3.5f, &u, &v); e = xEntNew(XK_A3PO, u, v); if (e) { snprintf(e->res, sizeof e->res, "town"); snprintf(e->name, sizeof e->name, "La crepa per Aldoria"); }
	if (i > j) { spot(rv ? 36.5f : N - 3.5f, rv ? 30.5f : N - 3.5f, &u, &v); e = xEntNew(XK_A3PO, u, v); if (e) { snprintf(e->res, sizeof e->res, "%s", A3Z[j + 1]); snprintf(e->name, sizeof e->name, "La crepa più avanti"); } }
}
// chi è caduto non c'è più; Aldric, liberato, non è più in cella; l'uomo senza forma non sta sulla Riva in guerra
static void a3Tidy(void) {
	if (!a3On()) return;
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_NPC || e->nid < 0) continue; const char *id = NPCS[e->nid].id;
		bool del = (!strcmp(id, "ugo") && a3Dead("ugo")) || (!strcmp(id, "tommaso") && a3Dead("tommaso"))
			|| (!strcmp(id, "aldric_p") && (a3Dead("aldric") || (B.a3s > 4 && !a3Fin())))
			|| (!strcmp(id, "senzaforma") && !strcmp(Zk, "vvriva") && (a3War() || a3Fin()))
			|| (!strcmp(id, "senzaforma") && !strcmp(Zk, "town") && !a3War());
		if (del) entDel(e);
	}
	// in guerra chi passeggia per la città è al castello con Elara; restano negozi, missioni e la storia
	if (!strcmp(Zk, "town") && a3War()) for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_NPC || e->nid < 0 || !e->wd) continue;
		const NpcDef *d = &NPCS[e->nid]; bool keep = d->nqs || d->role;
		JFOR(q, A3S) if (!strcmp(jgs(q, "who", ""), d->id)) keep = true;
		if (!keep) entDel(e);
	}
	if (!strcmp(Zk, "town") && a3Dead("ugo") && !npcFind("ugo_app")) npcPut("ugo_app", 47.5f, 30.5f);
}
static bool FILMP;
static void a3FilmOra(void);
static void a3Setup(void) {
	if (!a3On()) return;
	tagClear(TG_A3, TG_A3B); tagClear(TG_A3S, 0);
	a3Tidy(); a3Portali();
	J *T = a3T();
	if (T && !strcmp(Zk, jgs(T, "z", ""))) {
		const char *t = jgs(T, "t", "");
		if (!strcmp(t, "talk") && !npcFind(jgs(T, "who", ""))) { J *a = jget(T, "at"); npcPut(jgs(T, "who", ""), a ? jnum(jat(a, 0), N / 2) : N / 2, a ? jnum(jat(a, 1), N / 2) : N / 2); }
		if (!strcmp(t, "kill")) a3Ondata();
		if (!strcmp(t, "boss")) { J *a = jget(T, "at"); Ent *e = mkLv(jgs(T, "e", ""), a ? jnum(jat(a, 0), N / 2) : N / 2, a ? jnum(jat(a, 1), N / 2) : N / 2, true); tagSet(e, TG_A3B); OMBID = -1; }
		if (!strcmp(t, "film")) FILMP = true;   // parte appena la zona è pronta
	}
	a3Compagni();
}
static void a3Dopo(void);
static void a3Fine(void);
static int FILMS0;
static void a3FilmCb(void) {
	J *T = jat(A3S, FILMS0); if (!T || B.a3s != FILMS0) return;
	const char *dead = jgs(T, "dead", NULL);
	if (dead) B.a3dead |= !strcmp(dead, "tommaso") ? 1 : !strcmp(dead, "aldric") ? 2 : 4;
	if (jgn(T, "end", 0)) { a3Fine(); return; }
	bool rel = FILMS0 == 0 && !strcmp(Zk, "town");   // dopo la crepa la piazza è un'altra: si ricarica la città
	a3Adv();
	if (jgs(T, "tx", NULL)) sqText(jgs(T, "ob", ""), "Atto III", jgs(T, "tx", ""));
	if (rel) goZoneAt("town", P.px, P.py);
}
static void a3FilmOra(void) {
	J *T = a3T(); if (!T || strcmp(jgs(T, "t", ""), "film") || strcmp(Zk, jgs(T, "z", ""))) return;
	FILMS0 = B.a3s; sqReset();
	if (filmHas(jgs(T, "film", ""))) sqFilm(jgs(T, "film", ""));
	if (sqN()) sqPlay(a3FilmCb); else a3FilmCb();
}
static void a3Talk(void) {
	J *T = a3T(); if (!T || strcmp(jgs(T, "t", ""), "talk")) return;
	char sub[80]; snprintf(sub, sizeof sub, "Atto III · %s", jgs(T, "ti", ""));
	sqReset(); sqAdd(jgs(T, "ti", ""), sub, jgs(T, "tx", "")); a3Adv(); sqPlay(NULL);
}
// le sette gemme: le sei della Corona e quella del Voxeliaverse; quelle che mancano le completa il Viandante
static void a3Phobes(void) {
	if (a3Ph()) return;
	int g = 0; for (int i = 0; i < 6; i++) if (P.sh & (1u << i)) g++; if (vvFin()) g++; if (g > 7) g = 7;
	B.a3g = (u8)g; B.a3fl |= 2;
	titleAdd(6); recalc(); P.hp = P.mx; saveGame();
}
static void a3Continua(void) { sqText("Continua...", "", "Continua..."); }
static void a3Casa(void) { goZoneAt("town", 0, 0); }
static void a3Trono(void) { sqReset(); if (filmHas("a3_trono")) sqFilm("a3_trono"); sqAdd("Continua...", "", "Continua..."); sqPlay(a3Casa); }
static void a3Dopo(void) { sqReset(); if (filmHas("a3_dopo")) sqFilm("a3_dopo"); if (sqN()) sqPlay(a3Trono); else a3Trono(); }
static void a3Fine(void) {
	if (a3Fin()) return;
	B.a3fl |= 1; B.a3s = (u8)NA3; saveGame(); a3Phobes();
	// i titoli di coda, con la musica del funerale
	music(musicFor("a3_funerale"));
	static char TB[1400]; int o = 0;
	JFOR(l, A3TIT) {
		const char *k = jstr(jat(l, 0), ""), *a = jstr(jat(l, 1), ""), *b = jstr(jat(l, 2), "");
		if (!strcmp(k, "r") && !strcmp(b, "@")) b = P.name;
		if (!strcmp(k, "h") || !strcmp(k, "s")) o += snprintf(TB + o, sizeof TB - o, "%s\n", a);
		else if (!strcmp(k, "g")) o += snprintf(TB + o, sizeof TB - o, "\n");
		else if (!strcmp(k, "r")) o += snprintf(TB + o, sizeof TB - o, "%s · %s\n", a, b);
		else if (!strcmp(k, "m")) o += snprintf(TB + o, sizeof TB - o, "  %s\n", a);
		else o += snprintf(TB + o, sizeof TB - o, "%s\n", a);
		if (o >= (int)sizeof TB - 8) break;
	}
	sqReset(); sqAdd("Titoli di coda", "Atto III · La guerra delle realtà", TB); sqPlay(a3Dopo);
	(void)a3Continua;
}
static bool a3Obj(char *out, int n) {
	if (!a3On()) return false;
	if (a3Fin()) { snprintf(out, n, "Atto III concluso · Aldoria si rialza. Continua..."); return true; }
	J *T = a3T(); if (!T) return false;
	if (!strcmp(jgs(T, "t", ""), "kill")) snprintf(out, n, "Atto III · %s (%d/%d)", jgs(T, "ob", ""), B.a3kc, (int)jgn(T, "n", 1));
	else snprintf(out, n, "Atto III · %s", jgs(T, "ob", ""));
	return true;
}
// Aldoria dopo la guerra è grigia (e l'Aldoria perduta sempre)
static bool a3Ald(const char *k) {
	static const char *NO[] = {"in_pal48", "in_tem48", "in_sir48", "in_mar48", "in_capanna", "in_tenda", "in_rifugio"};
	for (int i = 0; i < 7; i++) if (!strcmp(k, NO[i])) return false;
	return !strcmp(k, "town") || !strcmp(k, "nord") || !strcmp(k, "campi") || !strcmp(k, "porto") || !strncmp(k, "in_", 3) || !strncmp(k, "cas_", 4);
}
bool t13Gray(void) { return started && ((a3Fin() && a3Ald(Zk)) || !strcmp(Zk, "a3rovine")); }
// il cristallo Phobes: annienta i nemici vicini, ai boss toglie un pezzo di vita; si ricarica in 30 secondi
int t13PhobesCd(void) { if (!started || !a3Ph()) return -1; float r = PHCD - gtime; return r > 0 ? (int)ceilf(r) : 0; }
void t13Phobes(void) {
	if (!started || P.hp <= 0 || !a3Ph()) return;
	if (PHCD > gtime) { msg("Phobes: pronto tra %ds", (int)ceilf(PHCD - gtime)); return; }
	PHCD = gtime + 30; int n = 0;
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_EN || e->hp <= 0 || dst(e->px, e->py, P.px, P.py) > 6) continue; n++;
		if (e->boss) hurtEnemyRaw(e, (int)roundf(e->mx * .15f), true); else hurtEnemyRaw(e, (int)e->hp + 9999, true);
	}
	fxRing(P.px, P.py, 6, .5f, 0xc8a8ff); fxRing(P.px, P.py, 4.2f, .4f, 0xffffff); shake = fmaxf(shake, .8f);
	tone(70, .5f, W_SAW, .08f); tone(880, .3f, W_SINE, .04f);
	msg(n ? "Phobes: il vuoto si chiude intorno a te." : "Phobes: intorno a te non c'è nessuno.");
}
float t13Mul(void) { return started && a3Ph() ? 1.2f : 1; }

/* ================= Natale a Voxelia ================= */
static bool xmDec(void) { int y, m, d; today(&y, &m, &d); return m == 12; }
static bool xmOn(void) { return xmDec() && !(B.xm & 1); }
static bool xmSnowZ(void) {
	static const char *S[] = {"town", "forest", "peaks", "nord", "campi", "porto", "montalbo", "vecchia_viva"};
	if (!xmOn() || ZINT) return false;
	for (int i = 0; i < 8; i++) if (!strcmp(Zk, S[i])) return true;
	return false;
}
static void xmMusic(void) { XM_MODE = xmOn() ? 1 | (xmSnowZ() ? 2 : 0) : 0; XM_ZMUS = ZMUS; }
// il terreno innevato: il prato (verde) si mescola con il bianco come nel browser (0,62)
void t13Boxes(QBox *b, int n) {
	xmMusic();
	if (!xmSnowZ() || !b) return;
	for (int i = 0; i < n; i++) {
		QBox *q = &b[i]; if (q->z + q->h > 8 || q->a < 200) continue;
		if (!(q->g > q->r + 6 && q->g >= q->b)) continue;   // solo l'erba: strade, acqua e pietre restano
		bool alt = (q->tile + q->tile / (N ? N : 1)) & 1;
		int tr = alt ? 0xe4 : 0xee, tg = alt ? 0xeb : 0xf3, tb = alt ? 0xf2 : 0xf8;
		q->r = (u8)(q->r + (tr - q->r) * .62f); q->g = (u8)(q->g + (tg - q->g) * .62f); q->b = (u8)(q->b + (tb - q->b) * .62f);
	}
}
static bool xmGiftOk(void) { return B.xmgd != dnow(); }
static void xmTitleCheck(void);
static void xmGift(void) {
	if (!xmGiftOk()) { uiOpenText("Regali", "Il tuo regalo di oggi l'hai già aperto. Domani sotto l'albero ce ne sarà un altro.", NULL); return; }
	int y, m, d; today(&y, &m, &d);
	B.xmgd = dnow(); int g = 40 + P.lv * 12, x = 25 + P.lv * 6; P.g += g; gainXP(x);
	JINGLE(.08f, W_SINE, 76, 79, 84, 88, 91, 96);
	if (B.xmgy != (u8)(y - 2000)) { B.xmgy = (u8)(y - 2000); B.xmgn = 0; }
	B.xmgn++;
	char b[96]; snprintf(b, sizeof b, "+%d oro e +%d esperienza · regali aperti in questo dicembre: %d", g, x, B.xmgn);
	banner("Un regalo per te!", b);
	if (B.xmgn >= 10 && B.xmelfo != (u8)(y - 2000)) { B.xmelfo = (u8)(y - 2000); X.titles &= ~(1u << 19); titleAdd(19); }
	saveGame();
}
static void xmPlace(void) {
	d13(); if (!xmSnowZ()) return;
	float u, v;
	if (!strcmp(Zk, "town")) {
		// l'albero in piazza (accanto alla fontana), i regali sotto, due renne
		bool ok = false;
		for (int r = 3; r <= 12 && !ok; r++) for (int b = -r; b <= r && !ok; b++) for (int a = -r; a <= r && !ok; a++) {
			if (abs(a) != r && abs(b) != r) continue; int x = 36 + a, y = 40 + b; bool fr = true;
			for (int j = -1; j <= 1 && fr; j++) for (int i = -1; i <= 1 && fr; i++) if (x + i < 1 || y + j < 1 || x + i >= N - 1 || y + j >= N - 1 || !WK(M[y + j][x + i])) fr = false;
			for (int k = 0; k < NENT && fr; k++) if (ents[k].k && fabsf(ents[k].px - (x + .5f)) < 1.6f && fabsf(ents[k].py - (y + .5f)) < 1.6f) fr = false;
			if (!fr) continue; ok = true;
			Ent *t = xEntNew(XK_XM, x + .5f, y + .5f); if (t) { t->xs = 0; snprintf(t->name, sizeof t->name, "Albero di Natale"); }
			Ent *g = xEntNew(XK_XM, x + .5f, y + 1.55f); if (g) { g->xs = 1; snprintf(g->name, sizeof g->name, "Regali"); }
			for (int k = 0; k < 2; k++) { spot(x + (k ? -3 : 3), y + (k ? 1 : -1), &u, &v); Ent *r2 = xEntNew(XK_XM, u, v); if (r2) { r2->xs = 2 + k; r2->ph = k ? 3.7f : 1.3f; snprintf(r2->name, sizeof r2->name, "Renna"); } }
		}
	}
	// i pupazzi di neve: sempre negli stessi posti di ogni zona
	u32 sd = 7; for (const char *c = Zk; *c; c++) sd = sd * 31 + (u8)*c;
	for (int n = 0, tr = 0; n < 3 && tr < 400; tr++) {
		sd = sd * 1103515245u + 12345u; int x = 2 + (int)((sd >> 8) % (u32)(N - 4)); sd = sd * 1103515245u + 12345u; int y = 2 + (int)((sd >> 8) % (u32)(N - 4));
		if (!WK(M[y][x]) || fabsf(x - P.px) + fabsf(y - P.py) < 4) continue;
		bool fr = true; for (int k = 0; k < NENT && fr; k++) if (ents[k].k && fabsf(ents[k].px - (x + .5f)) < 1.6f && fabsf(ents[k].py - (y + .5f)) < 1.6f) fr = false;
		if (!fr) continue;
		Ent *s = xEntNew(XK_XM, x + .5f, y + .5f); if (s) { s->xs = 4; snprintf(s->name, sizeof s->name, "Pupazzo di neve"); n++; }
	}
}
// il cappellino: gli abitanti che non hanno già qualcosa in testa (la lista viene dal browser), e l'eroe se l'ha scelto
bool t13HatNpc(const Ent *e) {
	d13(); if (!started || !xmOn() || e->nid < 0) return false;
	const char *id = NPCS[e->nid].id; JFOR(k, XMOK) if (!strcmp(jstr(k, ""), id)) return true;
	return false;
}
bool t13HatHero(void) { return started && xmDec() && (B.xm & 2); }
// la neve che cade, intorno all'eroe
void t13DrawWorld(void) {
	t14DrawWorld();
	if (!started || !xmSnowZ()) return;
	for (int i = 0; i < 70; i++) {
		u32 h = (u32)i * 2654435761u; float fx = (h & 1023) / 1023.f, fy = ((h >> 10) & 1023) / 1023.f, sp = 18 + ((h >> 20) & 15);
		float z = 90 - fmodf(gtime * sp + fy * 90, 90);
		float x = P.px - 8 + fx * 16 + sinf(gtime + i) * .3f, y = P.py - 8 + fmodf(fy * 16 + gtime * .15f, 16);
		boxA(x, y, z, .07f, .07f, .5f, 0xffffff, 1.3f, 220);
	}
}
// i titoli: da quando gioca questo eroe, i veterani e le feste
static const char *XMTN[7] = {"Natale", "Vigilia di Natale", "Giorno di Natale", "Santo Stefano", "Notte di San Silvestro", "Capodanno", "La Befana"};
const char *t13TitleName(int id) {
	static char b[48];
	if (id == 8) { snprintf(b, sizeof b, "Eroe dal %d", 2000 + (B.since >> 9)); return b; }
	if (id == 9) { if (B.vet <= 1) return "Veterano · 1 anno"; snprintf(b, sizeof b, "Veterano · %d anni", B.vet); return b; }
	if (id >= 10 && id <= 16) { snprintf(b, sizeof b, "%s %d", XMTN[id - 10], 2000 + B.xmy[id - 10]); return b; }
	if (id == 17) return "Veterano del Natale";
	if (id == 18) return "Leggenda del Natale";
	if (id == 19) { snprintf(b, sizeof b, "Elfo di Natale %d", 2000 + B.xmelfo); return b; }
	if (id == 20) return "Amico delle renne";
	if (id == 21) return "Storico di Thalassa";
	if (id == 22) return "Custode della Perla";
	return "";
}
static void xmYear(int k, int y) { if (B.xmy[k] != (u8)(y - 2000)) { B.xmy[k] = (u8)(y - 2000); X.titles &= ~(1u << (10 + k)); titleAdd(10 + k); } }
static void xmTitleCheck(void) {
	if (!started) return;
	int y, m, d; today(&y, &m, &d); u16 now = dpack(y, m, d);
	if (!B.since || B.since > now) B.since = now;
	if (!(X.titles & (1u << 8))) titleAdd(8);
	int y0 = 2000 + (B.since >> 9), yrs = y - y0 - ((now & 511) < (B.since & 511) ? 1 : 0);
	if (yrs >= 1 && yrs > B.vet) { B.vet = (u8)yrs; X.titles &= ~(1u << 9); titleAdd(9); }
	if (m == 12) {
		if (B.xmlast != (u8)(y - 2000)) { B.xmlast = (u8)(y - 2000); B.xmdec++; saveGame(); }
		xmYear(0, y);
		if (d == 24) xmYear(1, y); if (d == 25) xmYear(2, y); if (d == 26) xmYear(3, y); if (d == 31) xmYear(4, y);
	}
	if (m == 1 && d == 1) xmYear(5, y);
	if (m == 1 && d == 6) xmYear(6, y);
	if (B.xmdec >= 2 && !(X.titles & (1u << 17))) titleAdd(17);
	if (B.xmdec >= 5 && !(X.titles & (1u << 18))) titleAdd(18);
}

/* ================= agganci (chiamati da story12.c, game.c, world.c, draw.c) ================= */
static void fix13(void) { if (B.v) return; memset(&B, 0, sizeof B); B.v = 1; B.since = dnow(); }
bool t13Json(const char *k, J *e, float x, float y) {
	d13();
	if (t14Json(k, e, x, y)) return true;
	if (!strcmp(k, "vvp")) {
		const char *r = jgs(e, "r", ""); int i = 4; for (int k2 = 0; k2 < 4; k2++) if (!strcmp(VVR[k2], r)) i = k2;
		Ent *q = xEntNew(XK_VVP, x, y); if (q) { q->xs = (u8)i; snprintf(q->name, sizeof q->name, "%s", i < 4 ? jgs(e, "n", "") : "La porta per Aldoria"); }
		return true;
	}
	if (!strcmp(k, "a3mem")) { if (!a3Fin()) return true; Ent *q = xEntNew(XK_A3MEM, x, y); if (q) snprintf(q->name, sizeof q->name, "Il memoriale dei caduti"); return true; }
	if (!strcmp(k, "vvc") || !strcmp(k, "a3d") || !strcmp(k, "a3po")) return true;   // già nella zona (le crepe le mette a3Portali)
	return false;
}
void t13ZonePre(void) {
	d13(); fix13(); NTG = 0; FILMP = false; PAGOK = false;
	msFix();
	if (!strcmp(Zk, "town") && vvLib()) {   // il passaggio per la Riva secca, dove era sepolto il libro
		float u, v; spot(30.5f, 67.5f, &u, &v);
		Ent *q = xEntNew(XK_RIVA, u, v); if (q) snprintf(q->name, sizeof q->name, "La Riva secca");
	}
	if (!strcmp(Zk, "vvriva") && (a3War() || a3Fin())) { Ent *s = npcFind("senzaforma"); if (s) entDel(s); }
	if (vvR() >= 0) vvSetup();
	{ J *T = a3T(); if (T && !strcmp(jgs(T, "t", ""), "kill") && !strcmp(jgs(T, "z", ""), Zk)) B.a3kc = 0; }   // la battaglia riparte da capo
	a3Setup();
	xmMusic();
	t14ZonePre();
}
void t13Zone(void) {
	d13();
	// da dove si arriva: dalla Riva secca al letto del fiume, da una realtà davanti alla sua porta
	if (!strcmp(Zk, "vvriva") && !strncmp(ZFROM, "vv_", 3)) for (int r = 0; r < 4; r++) if (!strcmp(ZFROM + 3, VVR[r])) {
		J *p = jget(VVPOS, VVR[r]); float u, v; spot(jnum(jat(p, 0), 8) + .5f, jnum(jat(p, 1), 8) + 1.5f, &u, &v); P.px = u; P.py = v; }
	if (!strcmp(Zk, "town") && !strcmp(ZFROM, "vvriva")) for (int i = 0; i < NENT; i++) if (ents[i].k == K_X && ents[i].xk == XK_RIVA) { float u, v; spot(ents[i].px, ents[i].py - 1, &u, &v); P.px = u; P.py = v; }
	// i compagni partono accanto all'eroe
	for (int i = 0, k = 0; i < NENT; i++) if (ents[i].k == K_X && ents[i].xk == XK_A3C) { float u, v; spot(P.px - 1.5f + (k % 3) * 1.5f, P.py + 1 + k / 3, &u, &v); ents[i].px = u; ents[i].py = v; k++; }
	// i filmati del Voxeliaverse: il prologo la prima volta alla Riva, l'arrivo la prima volta in ogni realtà
	if (!strcmp(Zk, "vvriva")) {
		if (!(B.vvp & 64)) { B.vvp |= 64; saveGame(); sqReset(); if (filmHas("vv_prologo")) sqFilm("vv_prologo"); if (sqN()) sqPlay(NULL); }
		else banner("La Riva secca", "Il fiume continua anche dove la città finisce");
	}
	int r = vvR();
	if (r >= 0) {
		banner(jgs(vvPorta(r), "n", ""), jgs(vvPorta(r), "ti", ""));
		if (!(B.vva & (1 << r))) { B.vva |= 1 << r; saveGame(); char f[24]; snprintf(f, sizeof f, "vv_%s_a", VVR[r]); if (filmHas(f)) { sqReset(); sqFilm(f); sqPlay(NULL); } }
	}
	if (a3On() && !a3Fin()) {
		J *T = a3T();
		if (T && !strcmp(jgs(T, "z", ""), Zk) && a3Zone(Zk)) banner("Atto III · La guerra delle realtà", jgs(A3ZN, Zk, ""));
		if (FILMP) { FILMP = false; a3FilmOra(); }
	}
	if (a3Fin() && a3Ph() && !(B.a3fl & 4) && !strcmp(Zk, "town")) {
		B.a3fl |= 4; saveGame();
		banner("Il cristallo Phobes", B.a3g < 7 ? "Le gemme che mancavano le ha completate il potere del Viandante. Pulsante Phobes, sotto." : "Le sette gemme sono una sola. Pulsante Phobes, sotto.");
	}
	if (xmSnowZ()) xmPlace();   // dopo l'arrivo: i pupazzi di neve non nascono addosso all'eroe
	xmTitleCheck();
	t14Zone();
	npcMarks();
}
void t13Tick(float dt) {
	if (!started) return;
	t14Tick(dt);
	d13();
	int r = vvR();
	if (r >= 0 && PM == PM_NONE) {   // i passi «vai»: quando arrivi al segno
		J *T = vvT(r);
		if (T && !strcmp(jgs(T, "t", ""), "go")) for (int i = 0; i < NENT; i++) {
			Ent *m = &ents[i]; if (m->k != K_X || m->xk != XK_VVM || dst(m->px, m->py, P.px, P.py) > 1.4f) continue;
			entDel(m); SAYR = r; SAYT = T;
			const char *f = jgs(T, "film", NULL);
			if (filmHas(f)) { sqReset(); sqFilm(f); sqPlay(vvSayCb); } else vvSayCb();
			break;
		}
	}
	if (a3On() && !a3Fin()) {
		a3CompTick(dt); a3OmbraTick(dt);
		if (FILMP && PM == PM_NONE && !uiBlocking()) { FILMP = false; a3FilmOra(); }   // i filmati dei passi partono appena si può
	}
	static float tt; if ((tt -= dt) <= 0) { tt = 60; xmTitleCheck(); }
}
void t13Kill(Ent *dead) {
	t14Kill(dead);
	d13(); u8 k = tagOf(dead); if (!k) return;
	if (k == TG_VV || k == TG_VVB) {
		int r = vvR(); J *T = vvT(r); if (!T) return;
		const char *t = jgs(T, "t", "");
		if (k == TG_VV && !strcmp(t, "kill")) {
			int n = (int)jgn(T, "n", 1); B.vvkc[r]++; msg("%s: %d/%d", jgs(T, "ob", ""), B.vvkc[r], n); saveGame();
			if (B.vvkc[r] >= n) vvSayAdv(r, T);
		}
		if (k == TG_VVB && !strcmp(t, "boss")) { PAGX = dead->px; PAGY = dead->py; PAGOK = true; vvAdv(r); }
		return;
	}
	J *T = a3T(); if (!T) return;
	const char *t = jgs(T, "t", "");
	if (k == TG_A3 && !strcmp(t, "kill")) {
		int n = (int)jgn(T, "n", 1); B.a3kc++;
		if (B.a3kc % 4 == 0 || B.a3kc >= n) msg("%s: %d/%d", jgs(T, "ob", ""), B.a3kc, n);
		if (B.a3kc >= n) { tagClear(TG_A3S, 0); a3Adv(); return; }
		a3Ondata();
	}
	if (k == TG_A3B && !strcmp(t, "boss")) { tagClear(TG_A3S, TG_A3); a3Adv(); }   // il filmato dopo parte da t13Tick
}
// morire nel Voxeliaverse: ci si risveglia alla Riva secca; in una battaglia dell'Atto III la battaglia ricomincia. Senza perdere niente.
bool t13Die(void) {
	if (!started) return false;
	if (t14Die()) return true;
	if (vvIn()) { P.hp = P.mx; P.dmk = 0; goZone("vvriva"); msg("Ti risvegli sulla Riva secca. L'uomo senza forma ti guarda: «Le Aldorie degli altri non perdonano.»"); return true; }
	J *T = a3T();
	if (T && (!strcmp(jgs(T, "t", ""), "kill") || !strcmp(jgs(T, "t", ""), "boss")) && !strcmp(Zk, jgs(T, "z", ""))) {
		P.hp = P.mx; P.dmk = 0; B.a3kc = 0; char z[32]; snprintf(z, sizeof z, "%s", Zk); goZone(z);
		msg("Lia ti rialza: «Non ancora. Non qui.» La battaglia ricomincia.");
		return true;
	}
	return false;
}
bool t13NoQuests(void) { return vvIn() || a3In(); }
bool t13Obj(char *out, int n) { d13(); if (t14Obj(out, n)) return true; if (vvIn() && vvObj(out, n)) return true; return a3Obj(out, n); }
void t13Marks(void) {
	d13();
	int r = vvR(); J *T = r >= 0 ? vvT(r) : a3T();
	const char *who = T && !strcmp(jgs(T, "t", ""), "talk") && (r >= 0 || !strcmp(jgs(T, "z", ""), Zk)) ? jgs(T, "who", "") : NULL;
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_NPC || e->nid < 0) continue;
		if (vvIn() && strcmp(Zk, "vvriva")) e->qm = 0;
		if (who && !strcmp(NPCS[e->nid].id, who)) e->qm = '!';
		if (!strcmp(Zk, "vvriva") && !strcmp(NPCS[e->nid].id, "senzaforma") && vvPages() >= 4 && !vvFin()) e->qm = '!';
	}
	t14Marks();
}
const char *t13Line(Ent *e) {
	d13(); if (e->nid < 0) return NULL;
	const char *id = NPCS[e->nid].id;
	if (!strcmp(Zk, "vvriva") && !strcmp(id, "senzaforma")) return vvSfLine();
	int r = vvR(); if (r >= 0) return jgs(VVGEN, VVR[r], NULL);
	if (!a3On()) return NULL;
	int day = gDay();
	if (!strcmp(id, "rosa") && a3Dead("tommaso")) { int n = jlen(A3ROSA); if (n) return jstr(jat(A3ROSA, (int)((hsh("rosa") + day) % n)), NULL); }
	if (a3Fin() && a3Ald(Zk) && !NPCS[e->nid].nqs) {
		static const char *NO[] = {"malakar_re", "elara", "lia", "ugo_app", "re", "guardia", "guardia2"};
		for (int i = 0; i < 7; i++) if (!strcmp(NO[i], id)) return NULL;
		int n = jlen(A3VOCI); if (n) return jstr(jat(A3VOCI, (int)((hsh(id) + day) % n)), NULL);
	}
	return NULL;
}
bool t13Npc(const char *nid) {
	d13(); bool any = false;
	int r = vvR(); J *T = r >= 0 ? vvT(r) : a3T();
	if (T && !strcmp(jgs(T, "t", ""), "talk") && !strcmp(jgs(T, "who", ""), nid) && (r >= 0 || !strcmp(jgs(T, "z", ""), Zk))) {
		char l[96]; snprintf(l, sizeof l, "Ascolta · %s", jgs(T, "ti", "")); uiXOpt(l, r >= 0 ? "Voxeliaverse" : "Atto III", XARG(260, 0), C_GOLD, false); any = true;
	}
	if (!strcmp(Zk, "vvriva") && !strcmp(nid, "senzaforma") && vvLib()) {
		uiXOpt("La guerra fra le realtà", B.vvp & 32 ? "Riascolta" : "Ascolta", XARG(261, 0), C_VV, false); any = true;
		if (vvPages() >= 4) { uiXOpt("L'ultima pagina", vvFin() ? "Riascolta" : "Ascolta", XARG(262, 0), C_GOLD, false); any = true; }
	}
	if (t14Npc(nid)) any = true;
	return any;
}
// la pagina del Diario: il Voxeliaverse, l'Atto III, Natale
static char DB[1600];
int t13Build(int page) {
	d13();
	if (page == XP_VV) {
		int o = snprintf(DB, sizeof DB, "La Riva secca è nel letto del fiume di Aldoria, dove era sepolto il libro A502. Pagine: %d/4.", vvPages());
		for (int r = 0; r < 4; r++) {
			J *S = vvSteps(r); int n = jlen(S); J *T = jat(S, B.vvs[r]);
			o += snprintf(DB + o, sizeof DB - o, "\n%s %s · %s", B.vvp & (1 << r) ? "✔" : "○", jgs(vvPorta(r), "n", ""), B.vvp & (1 << r) ? "pagina presa" : T ? jgs(T, "ob", "") : "");
			(void)n;
		}
		if (vvFin()) o += snprintf(DB + o, sizeof DB - o, "\n\nL'ultima pagina: il fiume è il confine fra le Aldorie. Il letto asciutto è la strada dell'uomo senza forma.");
		uiXTitle("Il Voxeliaverse", DB);
		if (B.vvp & 32) uiXOpt("La guerra fra le realtà", "Rileggi", XARG(261, 0), C_TXT, false);
		if (vvFin()) uiXOpt("L'ultima pagina", "Rileggi", XARG(263, 0), C_GOLD, false);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false);
		return 1;
	}
	if (page == XP_A3) {
		int o = snprintf(DB, sizeof DB, "%s", a3Fin() ? "La guerra è finita. Abbiamo vinto. Ma a che prezzo." : "");
		if (!a3Fin()) { char ob[160]; if (a3Obj(ob, sizeof ob)) o += snprintf(DB + o, sizeof DB - o, "Passo %d di %d.\n%s", B.a3s + 1, NA3, ob); }
		if (B.a3dead) o += snprintf(DB + o, sizeof DB - o, "\n\nCaduti:%s%s%s", B.a3dead & 1 ? " il piccolo Tommaso" : "", B.a3dead & 2 ? " · Aldric" : "", B.a3dead & 4 ? " · il mercante Ugo" : "");
		if (a3Ph()) o += snprintf(DB + o, sizeof DB - o, "\n\nIl cristallo Phobes: %d gemme tue, %d completate dal potere del Viandante. +20%% di vita e di danno; il pulsante Phobes annienta i nemici vicini (30 s).", B.a3g, 7 - B.a3g);
		uiXTitle("Atto III · La guerra delle realtà", DB);
		if (a3Fin()) uiXOpt("Il memoriale dei caduti", "Leggi", XARG(264, 0), C_TXT, false);
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false);
		return 1;
	}
	if (page == XP_XM) {
		int y, m, d; today(&y, &m, &d);
		snprintf(DB, sizeof DB, "%s\n\nRegali aperti in questo dicembre: %d. I titoli delle feste e dei veterani si scelgono nella Cronaca.",
			m == 12 ? "Fino al 31 dicembre Voxelia è in festa: neve, l'albero in piazza con i regali (uno al giorno), le renne, i pupazzi di neve, le canzoni di Natale e il cappellino." : "Natale a Voxelia torna in dicembre.",
			B.xmgy == (u8)(y - 2000) ? B.xmgn : 0);
		uiXTitle("Natale a Voxelia", DB);
		if (m == 12) {
			uiXOpt("Tema natalizio", B.xm & 1 ? "spento" : "acceso", XARG(265, 0), B.xm & 1 ? C_MU : C_GOLD, false);
			uiXOpt("Cappellino di Natale dell'eroe", B.xm & 2 ? "sì" : "no", XARG(266, 0), B.xm & 2 ? C_GOLD : C_MU, false);
		}
		uiXOpt("Chiudi", "", XARG(1, 0), 0, false);
		return 1;
	}
	return t14Build(page);
}
static void memShow(void) {
	d13(); static char tx[900]; int o = snprintf(tx, sizeof tx, "Sulla pietra, incisi a mano:");
	JFOR(c, A3CADUTI) o += snprintf(tx + o, sizeof tx - o, "\n\n%s, %s", jstr(jat(c, 0), ""), jstr(jat(c, 1), ""));
	snprintf(tx + o, sizeof tx - o, "\n\nE tutti quelli che qui non hanno un nome, ma che Aldoria non dimenticherà.");
	uiOpenText("Il memoriale dei caduti", tx, "Dove c'era la fontana"); tone(330, .2f, W_SINE, .04f);
}
int t13Act(int a, int i) {
	d13(); (void)i;
	switch (a) {
	case 260: uiClose(); if (vvR() >= 0) vvTalk(); else a3Talk(); return 1;
	case 261: uiClose(); vvGuerra(); return 1;
	case 262: uiClose(); vvFinale(); return 1;
	case 263: { uiClose(); sqReset(); int k = 0, n = jlen(VVFIN); JFOR(p, VVFIN) { char sub[48]; snprintf(sub, sizeof sub, "L'ultima pagina · %d/%d", ++k, n); sqAdd("Il Voxeliaverse", sub, jstr(p, "")); } sqPlay(NULL); return 1; }
	case 264: uiClose(); memShow(); return 1;
	case 265: {
		B.xm ^= 1; saveGame(); xmMusic();
		if (started) loadZone(Zk, ZFROM);   // la neve, l'albero e le musiche cambiano subito
		return 0; }
	case 266: B.xm ^= 2; saveGame(); return 0;
	}
	return t14Act(a, i);
}
void t13Pause(void) {
	d13();
	if (vvLib() || vvPages()) uiXOpt("Il Voxeliaverse", "", XARG(XA_GO, XP_VV), C_VV, false);
	if (a3On()) uiXOpt("Atto III · La guerra delle realtà", "", XARG(XA_GO, XP_A3), C_GOLD, false);
	if (xmDec()) uiXOpt("Natale a Voxelia", "", XARG(XA_GO, XP_XM), C_RED, false);
	t14Pause();
}

/* ---- le entità ---- */
bool t13Interactable(Ent *e) { return (e->xk >= XK_VVP && e->xk <= XK_A3C && e->xk != XK_VVM) || t14Interactable(e); }
const char *t13Verb(Ent *e) {
	switch (e->xk) {
	case XK_VVP: return e->xs >= 4 ? "Torna con la" : "Apri la";
	case XK_VVO: return "Prendi";
	case XK_VVI: return "Leggi";
	case XK_VVPAG: return "Prendi";
	case XK_A3PO: return "Entra nella";
	case XK_A3MEM: return "Leggi";
	case XK_XM: return e->xs == 1 ? "Apri i" : e->xs >= 2 && e->xs <= 3 ? "Accarezza la" : "Guarda";
	case XK_RIVA: return "Scendi alla";
	case XK_A3C: return "Parla con";
	}
	return t14Verb(e);
}
bool t13ActEnt(Ent *e) {
	d13();
	switch (e->xk) {
	case XK_VVP: vvDoor(e); return true;
	case XK_VVO: {
		int r = vvR(); J *T = vvT(r); if (!T || strcmp(jgs(T, "t", ""), "col")) return true;
		B.vvgot[r] |= 1 << e->xs; B.vvkc[r] = (u8)popc(B.vvgot[r]); int n = (int)jgn(T, "n", 1);
		char b[64]; snprintf(b, sizeof b, "+%.40s", e->name); flt(P.px, P.py, b, 0xd8c8ff);
		entDel(e); tone(520, .08f, W_TRIANGLE, .05f); msg("%s: %d/%d", jgs(T, "it", ""), B.vvkc[r], n); saveGame();
		if (B.vvkc[r] >= n) vvSayAdv(r, T);
		return true; }
	case XK_VVI: {
		int r = vvR(); J *T = vvT(r); if (!T || strcmp(jgs(T, "t", ""), "look")) return true;
		entDel(e); tone(380, .1f, W_SINE, .05f);
		char sub[64]; snprintf(sub, sizeof sub, "%s", jgs(vvPorta(r), "n", ""));
		vvAdv(r); sqText(jgs(T, "ti", ""), sub, jgs(T, "tx", ""));
		return true; }
	case XK_VVPAG: vvPagina(e); return true;
	case XK_A3PO:
		if (!e->res[0]) { msg("Dalla crepa arriva un vento freddo. Non è ancora il momento di entrare."); tone(150, .2f, W_SQUARE, .05f); return true; }
		tone(220, .3f, W_SINE, .05f); goZone(e->res); return true;
	case XK_A3MEM: memShow(); return true;
	case XK_XM:
		if (e->xs == 0) uiOpenText("L'albero di Natale di Aldoria", "Abete dei Picchi Gelidi, palline del mercato e una stella d'oro in cima. Sotto ci sono i regali: uno al giorno per ogni eroe.", NULL);
		else if (e->xs == 1) xmGift();
		else if (e->xs <= 3) { uiOpenText("Renna", "La renna ti annusa la mano, scuote le corna e il campanello tintinna. Sembra contenta di vederti.", "Natale ad Aldoria"); JINGLE(.09f, W_SINE, 84, 88, 91); if (!(X.titles & (1u << 20))) titleAdd(20); }
		else uiOpenText("Pupazzo di neve", "Ha una carota per naso e la sciarpa rossa. Qualcuno giura che sia la sciarpa del Re.", NULL);
		return true;
	case XK_RIVA: tone(220, .3f, W_SINE, .05f); goZone("vvriva"); return true;
	case XK_A3C: { const char *id = e->nid >= 0 ? NPCS[e->nid].id : ""; msg("%s", jgs(A3GRIDO, id, "«Avanti!»")); return true; }
	}
	return t14ActEnt(e);
}
static void glow(Ent *e, float z, u32 c) { float u = sinf(gtime * 3 + e->px) * 2; boxA(e->px - .07f, e->py - .07f, z + u, .14f, .14f, .6f, c, 2, 255); boxA(e->px - .03f, e->py - .03f, z - 2 + u, .06f, .06f, 4, 0xc8a8ff, 1.6f, 255); }
// la porta di fango (davanti verso +y, il lato che si vede)
static void mudDoor(float x, float y, u32 c, bool lit, bool shut) {
	float g = lit ? 1.5f : 1;
	boxA(x - .7f, y - .25f, 0, .15f, .5f, 3, 0x5a4630, 1, 255); boxA(x + .55f, y - .25f, 0, .15f, .5f, 3, 0x5a4630, 1, 255);
	boxA(x - .6f, y - .2f, 0, .25f, .4f, 24, 0x6a5236, 1, 255); boxA(x + .35f, y - .2f, 0, .25f, .4f, 24, 0x6a5236, 1, 255);
	boxA(x - .6f, y - .2f, 24, 1.2f, .4f, 5, 0x5a4630, 1, 255); boxA(x - .45f, y - .15f, 0, .9f, .3f, 23, 0x1a1220, 1, 255);
	boxA(x - .38f, y + .16f, 2, .76f, .04f, 20, c, g, 255); boxA(x - .62f, y + .15f, 24, 1.24f, .06f, 4, 0x7a6244, 1, 255); boxA(x - .3f, y + .2f, 26, .6f, .03f, 1.6f, 0xe8dcc0, 1.2f, 255);
	if (lit) boxA(x - .1f, y + .22f, 12, .2f, .03f, 6, 0xfff6d8, 1.8f, 255);
	if (shut) { boxA(x - .4f, y + .2f, 8, .8f, .05f, 1, 0x3a2a1a, 1, 255); boxA(x - .4f, y + .2f, 14, .8f, .05f, 1, 0x3a2a1a, 1, 255); }
}
// il cappellino di Natale sopra la testa (top: l'altezza della testa; w: la sua larghezza)
void t13HatAt(float cx, float cy, float top, float w) {
	float a = w * .42f; const u32 R = 0xc8202e;
	boxA(cx - w / 2 - .02f, cy - w / 2 - .02f, top, w + .04f, w + .04f, 2.2f, 0xf2f2f2, 1, 255);
	boxA(cx - a, cy - a, top + 2.2f, 2 * a, 2 * a, 3.2f, R, 1, 255);
	boxA(cx - a * .72f + .03f, cy - a * .72f, top + 5.4f, a * 1.44f, a * 1.44f, 3, R, 1, 255);
	boxA(cx - a * .46f + .07f, cy - a * .46f, top + 8.4f, a * .92f, a * .92f, 2.8f, R, 1, 255);
	boxA(cx - a * .26f + .12f, cy - a * .26f, top + 11.2f, a * .52f, a * .52f, 2.2f, R, 1, 255);
	boxA(cx + .13f, cy - .05f, top + 12.2f, .1f, .1f, 2.6f, 0xffffff, 1.2f, 255);
}
bool t13Draw(Ent *e) {
	d13();
	if (t14Draw(e)) return true;
	switch (e->xk) {
	case XK_VVP: {
		static const u32 C[5] = {0x7a2a2a, 0x8a8a94, 0x2a6a9a, 0x6a2a8a, 0xd4af37};
		bool fatta = e->xs < 4 && (B.vvp & (1 << e->xs));
		mudDoor(e->px, e->py, C[e->xs < 5 ? e->xs : 4], fatta || e->xs >= 4, !vvLib() && e->xs < 4);
		return true; }
	case XK_RIVA: mudDoor(e->px, e->py, 0x6a2a8a, true, false); if (dst(e->px, e->py, P.px, P.py) < 4) glow(e, 32, 0xd8c8ff); return true;
	case XK_VVM: { float f = sinf(gtime * 3) * .5f + .5f; boxA(e->px - .3f, e->py - .3f, 0, .6f, .6f, .2f, 0xc8a8ff, 1.3f + f * .4f, 255); boxA(e->px - .05f, e->py - .05f, .2f, .1f, .1f, 26 + f * 4, 0xd8c8ff, 1.4f, 255); boxA(e->px - .15f, e->py - .15f, 30 + f * 4, .3f, .3f, .3f, 0xffffff, 1.8f, 255); return true; }
	case XK_VVI: { float x = e->px, y = e->py; boxA(x - .06f, y - .06f, 0, .12f, .12f, 10, 0x5a3a1e, 1, 255); boxA(x - .3f, y - .2f, 10, .6f, .4f, 1, 0x6a4a2a, 1, 255); boxA(x - .26f, y + .02f, 10.6f, .52f, .16f, 1.6f, 0xefe4c8, 1, 255); boxA(x - .05f, y + .1f, 13, .1f, .1f, 1.4f, 0xffd060, 1.7f, 255); glow(e, 26, 0xd8c8ff); return true; }
	case XK_VVPAG: { float z = 8 + sinf(gtime * 2) * 1.5f; boxA(e->px - .18f, e->py - .02f, z, .36f, .04f, 4, 0xf4ecd8, 1.4f, 255); boxA(e->px - .14f, e->py + .02f, z + 1.6f, .24f, .02f, .3f, 0x4a2a5a, 1, 255); boxA(e->px - .04f, e->py - .04f, 0, .08f, .08f, .6f, 0xd8c8ff, 1.6f, 255); return true; }
	case XK_VVO: {
		float x = e->px, y = e->py, f = sinf(gtime * 3) * .5f + .5f;
		if (!strcmp(e->res, "pozzo")) { boxA(x - .45f, y - .45f, 0, .9f, .9f, 5, 0x8a8a94, 1, 255); boxA(x - .4f, y - .4f, 5, .8f, .8f, .6f, 0xc8c4b8, 1, 255); boxA(x - .05f, y - .05f, 5.6f, .1f, .1f, 2 + f * 2, 0xc8a8ff, 1.5f, 255); }
		else if (!strcmp(e->res, "relitto")) { boxA(x - .35f, y - .12f, 0, .7f, .24f, 1.6f, 0x2a8a6a, 1, 255); boxA(x - .25f, y - .1f, 1.6f, .5f, .2f, .6f, 0x3aa07a, 1, 255); boxA(x - .03f, y - .03f, 2.2f, .06f, .06f, 1 + f, 0x9affd8, 1.5f, 255); }
		else if (!strcmp(e->res, "lume")) { boxA(x - .06f, y - .06f, 0, .12f, .12f, 22, 0x2a1a1a, 1, 255); boxA(x - .2f, y - .2f, 22, .4f, .4f, 4, 0x3a1a1a, 1, 255); boxA(x - .14f, y, 23, .28f, .22f, 2.4f, 0xff2a2a, 1.8f, 255); }
		else { boxA(x - .2f, y - .2f, 0, .4f, .4f, .3f, 0xc8b898, 1, 255); boxA(x - .08f, y - .08f, .3f, .16f, .16f, 9, 0xf4f0e0, 1, 255); boxA(x - .05f, y - .05f, 9.3f, .1f, .1f, 1.6f + f, 0xfff6d8, 1.9f, 255); }
		glow(e, 26, 0xd8c8ff); return true; }
	case XK_A3PO: { float f = sinf(gtime * 3) * .5f + .5f;
		boxA(e->px - .5f, e->py - .12f, 0, 1, .24f, .3f, 0x1a0a2a, 1, 255); boxA(e->px - .42f, e->py - .06f, .3f, .84f, .12f, 30 + f * 2, 0x2a0a3a, 1.2f, 255);
		boxA(e->px - .3f, e->py - .02f, 4, .6f, .06f, 22, 0xc8a8ff, 1.5f + f * .4f, 255); boxA(e->px - .12f, e->py + .02f, 8, .24f, .04f, 14, 0xffffff, 1.9f, 255); return true; }
	case XK_A3MEM: { float f = sinf(gtime * 3) * .5f + .5f, x = e->px, y = e->py;
		boxA(x - .7f, y - .7f, 0, 1.4f, 1.4f, 1.2f, 0x6a6458, 1, 255); boxA(x - .55f, y - .55f, 1.2f, 1.1f, 1.1f, 1, 0x7a7468, 1, 255); boxA(x - .3f, y - .25f, 2.2f, .6f, .5f, 22, 0x8a8478, 1, 255); boxA(x - .34f, y - .29f, 24.2f, .68f, .58f, 1.6f, 0x6a6458, 1, 255);
		for (int k = 0; k < 3; k++) boxA(x - .2f, y + .26f, 8 + k * 3, .4f, .02f, .4f, 0xd4af37, 1.2f, 255);
		static const float C[4][2] = {{-.6f, .5f}, {.45f, .5f}, {-.6f, -.5f}, {.45f, -.5f}};
		for (int k = 0; k < 4; k++) { boxA(x + C[k][0], y + C[k][1], 1.2f, .12f, .12f, 1.6f, 0xf4f0e0, 1, 255); boxA(x + C[k][0] + .03f, y + C[k][1] + .03f, 2.8f, .06f, .06f, .6f + f * .5f, 0xffd060, 1.9f, 255); }
		return true; }
	case XK_XM: {
		static const char *K[5] = {"tree", "gift", "renna", "renna2", "pupazzo"};
		int m = (int)jgn(XMM, K[e->xs < 5 ? e->xs : 0], -1); if (m < 0) return true;
		int fr = 0; if (e->xs == 2 || e->xs == 3) fr = sinf(gtime * .7f + e->ph) > .6f ? 1 : 0;   // la renna bruca
		drawModelFrame(m, fr, e->px, e->py, 0, 0, 255);
		if (e->xs == 1 && xmGiftOk()) { float u = sinf(gtime * 4) * 2; boxA(e->px - .03f, e->py - .03f, 15 + u, .06f, .06f, .06f, 0xfff2a0, 1.6f, 255); }
		return true; }
	case XK_A3C: {
		bool mv = e->mvT > gtime - .2f, at = e->atkT > 0 && gtime - e->atkT < .3f;
		int fr = e->xs ? (at ? 3 : mv ? (int)(gtime * 6 + e->ast) % 3 : 0) : (mv ? 1 + ((int)(gtime * 5) & 1) : 0);
		drawModelFrame(e->model, (e->face & 7) * (e->xs ? 4 : 3) + fr, e->px, e->py, 0, 0, 255);
		return true; }
	}
	return false;
}
// l'occhio rosso sopra l'ombra (chiuso, poi aperto), disegnato a parte perché cambia con le fasi
void t13DrawEnemy(Ent *e) {
	if (e->t < 0 || strcmp(E[e->t].id, "a3_ombra") || e->hp <= 0) return;
	int f = OMBID == e->id ? OMBPH : 1; float p = sinf(gtime * 4) * .5f + .5f, z = 89 + sinf(gtime * 1.3f);
	if (f == 1) boxA(e->px - .45f, e->py + .63f, z, .9f, .04f, .8f, 0xff2a2a, 1.6f + p * .4f, 255);
	else { boxA(e->px - .55f, e->py + .63f, z - 2.6f, 1.1f, .05f, 5.5f, 0xff2a2a, 2.2f, 255); boxA(e->px - .22f, e->py + .68f, z - 1.2f, .44f, .04f, 2.6f, 0xffd0d0, 2.5f + p * .3f, 255); boxA(e->px - .08f, e->py + .71f, z - .4f, .16f, .03f, 1, 0x1a0000, 1, 255); }
	if (f == 3) for (int i = 0; i < 5; i++) { float k = fmodf(gtime * .8f + i * .2f, 1); boxA(e->px - 1.6f + i * .7f, e->py + .3f, 80 - k * 80, .4f, .4f, .4f, 0x1a0a2a, 1, 255); }
}
// dopo che il libro è stato trovato: il passaggio si apre subito
void t13LibFound(void) {
	if (strcmp(Zk, "town")) return;
	float u, v; spot(30.5f, 67.5f, &u, &v);
	Ent *q = xEntNew(XK_RIVA, u, v); if (q) snprintf(q->name, sizeof q->name, "La Riva secca");
	msg("Dove c'era il libro, il letto del fiume continua verso il basso: la Riva secca.");
}
