// Voxelia 3DS 1.9 - la Storia dalla 8.13 alla 9.0.3 del browser:
// - l'Atto I · Le voci di Aldoria (8.18: src/storia/8zzzzzu_atto1.js): sette capitoli a passi con i personaggi della città,
//   i dungeon che si aprono solo a capitolo finito, le leggende (domande nuove), le apparizioni del Culto dell'Occhio,
//   Malakar che avverte l'eroe dopo i capitoli 2, 4 e 6, il prologo e il giuramento con l'arrivo dell'Atto I;
// - il Palazzo di Tolomino ad Aldoria Vecchia (8zzzzzv_tolomino.js) e la sede della Gazzetta di Aldoria con i 15 numeri
//   vecchi del giornale (8zzzzzy_gazzetta.js); la prima pagina del vero finale (8zzzzzw_ciambellano.js);
// - il Killer Dragon dell'Ispettore Carlo, ad Andorra (8.20: 8zzzzzz_killerdragon.js);
// - Aldoria che cambia con la storia (9.0: 8zzzzzz_aldoria_fasi.js): cinque città diverse (i file z_town_f1..f4), gli oggetti
//   da guardare, le storie di Nonno Remo, le battute di ogni fase, il libro della dimensione A502.
// La fase segreta dell'Abominio (il Ciambellano e il culto) è in story10.c. I testi arrivano dal browser (data.json: X9, FILMS).
// Lo stato si salva nei 64 byte liberi dell'estensione (X.future): le partite della 1.8 si aprono ancora.
#include "voxelia.h"
#include "story.h"
#define C_TXT C2D_Color32(232, 236, 244, 255)
#define C_MU C2D_Color32(154, 164, 184, 255)
#define C_GOLD C2D_Color32(245, 185, 66, 255)
#define C_RED C2D_Color32(255, 140, 120, 255)

#define XK_A1CU 40
#define XK_TOL 41
#define XK_GZ 42
#define XK_KDI 43
#define XK_ALG 44
#define XK_LIBRO 45
enum { XP_A1 = 60 };

extern J *dataRoot(void);
extern void xSetPage(int p);
extern void sqReset(void);
extern void sqAdd(const char *ti, const char *sub, const char *tx);
extern void sqFilm(const char *id);
extern int sqN(void);
extern void sqPlay(void (*cb)(void));
extern char ZFROM[32];
static inline float dst(float ax, float ay, float bx, float by) { return hyp(ax - bx, ay - by); }

/* ================= lo stato, nei byte liberi del salvataggio ================= */
typedef struct __attribute__((packed)) {
	u8 v;            // 1: stato pronto (le partite di prima si sistemano una volta sola)
	u8 s, kc;        // Atto I: il passo (contato su tutti i capitoli), nemici o pezzi del passo
	u8 ch, cu, leg;  // capitoli finiti, apparizioni viste, leggende ascoltate
	u8 tol, tolR;    // segreti di Tolomino, premio
	u8 np, veste;    // la Gazzetta del vero finale letta, la veste del Ciambellano trovata
	u16 gz; u8 gzR;  // numeri della Gazzetta letti, premio
	u8 kds, kdf;     // Killer Dragon: stato 0..7, finale (1 arresto, 2 libero, 3 morto)
	u16 kdi;         // indizi trovati
	u8 lib;          // il libro A502
	u8 fs;           // filmati visti: 0 prologo, 1 giuramento, 2..4 Malakar
} X12;
_Static_assert(sizeof(X12) <= 24, "X12 troppo grande: i byte dopo il 24 sono di story13.c");
#define A (*(X12 *)X.future)

static J *X9, *FILMS, *XNPC, *A1, *LEG, *A1CU, *A1MK, *A1LOCK, *TOL1, *GZ, *KDI, *KDC, *KDTEO, *KDOB, *ALN, *ALCAMP, *ALST, *ALT, *A502, *NEWS1;
static int NCH, NGZ;
static void d12(void) {
	if (X9) return;
	J *r = dataRoot(); X9 = jget(r, "X9"); FILMS = jget(r, "FILMS"); XNPC = jget(jget(r, "XM"), "npc88");
	A1 = jget(X9, "A1"); LEG = jget(X9, "LEG"); A1CU = jget(X9, "A1CU"); A1MK = jget(X9, "A1MK"); A1LOCK = jget(X9, "A1LOCK"); TOL1 = jget(X9, "TOL1"); GZ = jget(X9, "GZ");
	KDI = jget(X9, "KDI"); KDC = jget(X9, "KDC"); KDTEO = jget(X9, "KDTEO"); KDOB = jget(X9, "KDOB");
	ALN = jget(X9, "ALN"); ALCAMP = jget(X9, "ALCAMP"); ALST = jget(X9, "ALST"); ALT = jget(X9, "ALT"); A502 = jget(X9, "A502"); NEWS1 = jget(X9, "NEWS1");
	NCH = 0; JFOR(c, A1) NCH++; NGZ = 0; JFOR(g, GZ) NGZ++;
}
static int jlen(J *a) { int n = 0; JFOR(c, a) n++; return n; }
static int npcModel9(const char *id) { d12(); return (int)jgn(XNPC, id, -1); }
static const char *zbase(void) { static char b[32]; snprintf(b, sizeof b, "%s", Zk); char *a = strchr(b, '@'); if (a) *a = 0; return b; }
static int shN(void) { int n = 0; for (int i = 0; i < 6; i++) if (P.sh & (1u << i)) n++; return n; }
static Ent *npcFind(const char *id) { for (int i = 0; i < NENT; i++) if (ents[i].k == K_NPC && ents[i].nid >= 0 && !strcmp(NPCS[ents[i].nid].id, id)) return &ents[i]; return NULL; }
static Ent *npcSpawn(const char *id, float x, float y) {
	int ni = npcIdx(id); if (ni < 0) return NULL;
	Ent *e = entNew(K_NPC, x, y); if (!e) return NULL;
	e->nid = ni; e->model = npcModel9(id); snprintf(e->name, sizeof e->name, "%s", NPCS[ni].n); e->wt = 1 + frnd() * 3; e->face = 0;
	return e;
}
static void nearIn(float fx, float fy, int *x, int *y) { int a = (int)fx, b = (int)fy; if (a < 1) a = 1; if (b < 1) b = 1; if (a > N - 2) a = N - 2; if (b > N - 2) b = N - 2; nearFree(a, b, x, y); }
static void sqText(const char *ti, const char *sub, const char *tx) { sqReset(); sqAdd(ti, sub, tx); sqPlay(NULL); }

/* ================= Atto I · Le voci di Aldoria ================= */
static const char *A1DG[7] = {"tana", "cripta", "piramide", "cristallo", "fucina", "abisso", "cittadella"};
static J *chAt(int c) { return jat(A1, c); }
static int chLen(int c) { return jlen(jget(chAt(c), "passi")); }
static bool chDone(int c) { return A.ch & (1u << c); }
// il passo attuale: capitolo e passo, oppure -1
static bool a1Cur(int *c, int *p) {
	d12(); if (P.st < 1) return false;
	int s = A.s;
	for (int k = 0; k < NCH; k++) { int L = chLen(k); if (s < L) { *c = k; *p = s; return true; } s -= L; }
	return false;
}
static J *a1T(void) { int c, p; if (!a1Cur(&c, &p)) return NULL; return jat(jget(chAt(c), "passi"), p); }
// il primo passo dei capitoli 2–6 aspetta il frammento del dungeon prima, il capitolo 7 tutti e sei
static bool a1Ready(void) {
	int c, p; if (!a1Cur(&c, &p)) return false;
	if (p) return true;
	if (c >= 1 && c <= 5) return P.sh & (1u << (c - 1));
	if (c == 6) return shN() >= 6;
	return true;
}
static int chIdx(const char *id) { for (int c = 0; c < NCH; c++) if (!strcmp(jgs(chAt(c), "id", ""), id)) return c; return -1; }
bool t12Obj(char *out, int n) {
	J *T = a1T(); if (!T) return false;
	if (!a1Ready()) { snprintf(out, n, "Atto I · %s", jgs(T, "rq", "")); return true; }
	const char *t = jgs(T, "t", "");
	if (!strcmp(t, "kill") || !strcmp(t, "col")) snprintf(out, n, "Atto I · %s (%d/%d)", jgs(T, "ob", ""), A.kc, (int)jgn(T, "n", 1));
	else snprintf(out, n, "Atto I · %s", jgs(T, "ob", ""));
	return true;
}
// un dungeon dell'Atto I si apre solo quando il suo capitolo è finito
static bool a1Open(const char *dg) { d12(); for (int c = 0; c < 7 && c < NCH; c++) if (!strcmp(A1DG[c], dg)) return chDone(c); return true; }
bool t12DgOpen(const char *dg) { return a1Open(dg); }
bool t12Lib(void) { return A.lib; }
static void a1Adv(void) {
	int c, p; if (!a1Cur(&c, &p)) return;
	J *C = chAt(c); int L = chLen(c);
	A.s++; A.kc = 0;
	const char *cid = jgs(C, "id", "");
	if (!strcmp(cid, "c2") && p == 2) addUnl("rovine");   // il Moreau apre il cancello ovest
	if (!strcmp(cid, "c4") && p == 2) { Ent *l = npcFind("a1_figlio"); if (l) entDel(l); }   // Livio torna dal padre
	if (p == L - 1) {
		A.ch |= 1u << c;
		int d = dgIdx(jgs(C, "dg", "")); char a[96], b[96];
		snprintf(a, sizeof a, "Atto I · %s", jgs(C, "ti", "")); snprintf(b, sizeof b, d >= 0 ? "Si apre: %s" : " ", d >= 0 ? DG[d].n : "");
		banner(a, b); JINGLE(.14f, W_TRIANGLE, 67, 72, 76, 79);
		// Malakar avverte l'eroe dopo i capitoli 2, 4 e 6
		const char *f = jgs(A1MK, cid, NULL); int fb = !strcmp(cid, "c2") ? 2 : !strcmp(cid, "c4") ? 3 : 4;
		if (f && !(A.fs & (1 << fb))) { A.fs |= 1 << fb; sqFilm(f); }
	} else tone(660, .1f, W_TRIANGLE, .05f);
	npcMarks(); saveGame();
}
// il racconto del passo, poi si va avanti (il passo è già fatto anche se si chiude il racconto)
static void a1Say(J *T) {
	int c, p; if (!a1Cur(&c, &p)) return;
	char sub[80]; snprintf(sub, sizeof sub, "Atto I · %s", jgs(chAt(c), "ti", ""));
	const char *tx = jgs(T, "tx", "");
	{ extern const char *t13Mo2(void); const char *m2 = !strcmp(jgs(T, "who", ""), "moreau") && !strcmp(jgs(chAt(c), "id", ""), "c2") ? t13Mo2() : NULL; if (m2) tx = m2; }   // 9.0.4: il cancello ovest già aperto
	sqReset(); sqAdd(jgs(T, "ti", ""), sub, tx);
	a1Adv(); sqPlay(NULL);
}
// le partite di prima: i capitoli dei frammenti già presi contano come fatti
static void a1Fix(void) {
	if (A.v) return;
	d12(); memset(&A, 0, sizeof A); A.v = 1;
	if (P.st < 1) return;
	int s = 0;
	for (int c = 0; c < NCH; c++) {
		bool done = P.st >= 3 || (c < 6 && (P.sh & (1u << c)));
		if (!done) break;
		A.ch |= 1u << c; s += chLen(c);
	}
	A.s = (u8)s; A.fs = 0x1f;
	if (A.ch & 2) addUnl("rovine");
}
bool t12Forge(void) {
	d12(); if (NCH >= 7 && !chDone(6)) { msg("Il Re ha bisogno di tempo: prima c'è ancora qualcosa da fare in città."); tone(150, .2f, W_SQUARE, .05f); return false; }
	return true;
}
// il prologo (partita nuova) e il giuramento con l'arrivo dell'Atto I (missione del Re accettata)
void t12NewGame(void) { d12(); A.v = 1; if (jget(FILMS, "prologo")) { A.fs |= 1; sqReset(); sqFilm("prologo"); sqPlay(NULL); } }
void t12Oath(void) {
	d12(); sqReset(); sqAdd("La missione del Re", NULL, STORY_INTRO);
	if (!(A.fs & 2)) { A.fs |= 2; sqFilm("giuramento"); sqFilm("a1_arrivo"); }
	sqPlay(NULL);
}
// le leggende: domande nuove per i personaggi, quando il capitolo «dopo» è finito
int t12Qa(const char *id, const char **Q, const char **An, int n, int max) {
	d12(); if (P.st < 1) return n;
	int k = 0;
	JFOR(L, LEG) {
		const char *dp = jgs(L, "dopo", ""); int c = dp[0] ? chIdx(dp) : -1;
		bool on = dp[0] ? (c >= 0 && chDone(c)) : true;
		J *w = jget(jget(L, "who"), id);
		if (on && w && n < max) { Q[n] = jstr(jat(w, 0), ""); An[n] = jstr(jat(w, 1), ""); n++; A.leg |= 1 << (k & 7); }
		k++;
	}
	return n;
}
// Livio sul passo dei Picchi
static void a1Livio(void) {
	J *T = a1T(); if (!T || strcmp(zbase(), "peaks") || strcmp(jgs(T, "who", ""), "a1_figlio") || npcFind("a1_figlio")) return;
	float gx = P.px, gy = P.py; for (int i = 0; i < NENT; i++) if (ents[i].k == K_PO && !strcmp(ents[i].to, "town")) { gx = ents[i].px; gy = ents[i].py; break; }
	int x, y; nearIn(gx + 3, gy + 2, &x, &y); npcSpawn("a1_figlio", x + .5f, y + .5f);
}

/* ---- il Culto dell'Occhio ti osserva: una o due apparizioni per capitolo ---- */
static bool cuTime(const char *q) {
	float h = gHour();
	return !strcmp(q, "sempre") || (!strcmp(q, "sera") && h >= 17 && h < 21) || (!strcmp(q, "notte") && (h >= 21 || h < 5)) || (!strcmp(q, "giorno") && h >= 7 && h < 18);
}
static void cuSpawn(void) {
	int c, p; if (!a1Cur(&c, &p)) return;
	const char *cap = jgs(chAt(c), "id", ""); int i = 0;
	JFOR(q, A1CU) {
		int k = i++;
		if (strcmp(jgs(q, "cap", ""), cap) || strcmp(jgs(q, "z", ""), zbase()) || (A.cu & (1 << k)) || !cuTime(jgs(q, "quando", "sempre"))) continue;
		bool on = false; for (int j = 0; j < NENT; j++) if (ents[j].k == K_X && ents[j].xk == XK_A1CU && ents[j].xs == k) on = true;
		if (on) continue;
		bool fig = !strcmp(jgs(q, "tipo", ""), "figura"); float a = frnd() * 6.283f, r = fig ? 6.5f : 3.5f; int x, y;
		nearIn(roundf(P.px + cosf(a) * r), roundf(P.py + sinf(a) * r), &x, &y);
		Ent *e = xEntNew(XK_A1CU, x + .5f, y + .5f); if (!e) continue;
		e->xs = k; e->xo = fig; e->t0 = gtime; snprintf(e->name, sizeof e->name, "%s", fig ? "" : jgs(q, "ti", "Qualcosa"));
	}
}
static void cuTick(float dt) {
	static float T; if ((T -= dt) <= 0) { T = 1; cuSpawn(); }
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_X || e->xk != XK_A1CU || !e->xo || dst(e->px, e->py, P.px, P.py) >= 4) continue;
		J *q = jat(A1CU, e->xs); sparks(e->px, e->py, 26, 0x1a0a0a, 80); A.cu |= 1 << e->xs; entDel(e);
		if (q) msg("%s", jgs(q, "tx", "")); tone(110, .4f, W_SAW, .04f); saveGame();
	}
}
static void cuRead(Ent *e) {
	J *q = jat(A1CU, e->xs); A.cu |= 1 << e->xs; entDel(e); tone(140, .5f, W_SAW, .04f); saveGame();
	if (q) uiOpenText(jgs(q, "ti", ""), jgs(q, "tx", ""), NULL);
}

/* ================= il Palazzo di Tolomino ================= */
static int tolN(void) { int n = 0; for (int i = 0; i < 8; i++) if (A.tol & (1 << i)) n++; return n; }
static void tolRead(Ent *e) {
	J *q = jat(TOL1, e->xs); if (!q) return;
	int NT = jlen(TOL1); char sub[64]; snprintf(sub, sizeof sub, "Il Palazzo di Tolomino · %d/%d", e->xs + 1, NT);
	static char sb[64]; snprintf(sb, sizeof sb, "%s", sub); uiOpenText(jgs(q, "ti", ""), jgs(q, "tx", ""), sb);
	tone(480, .12f, W_SINE, .05f);
	if (A.tol & (1 << e->xs)) return;
	A.tol |= 1 << e->xs; gainXP(40);
	char b[64]; snprintf(b, sizeof b, "Segreti di Tolomino: %d/%d", tolN(), NT); banner(jgs(q, "ti", ""), b);
	if (tolN() >= NT && !A.tolR) { A.tolR = 1; P.g += 800; banner("I segreti di Tolomino", "Il culto ha trovato il modo di cambiare la storia · +800 oro"); JINGLE(.14f, W_TRIANGLE, 64, 67, 71, 76); }
	saveGame();
}

/* ================= la Gazzetta di Aldoria ================= */
static char GB[2600];
// un numero del giornale come testo: titolo, occhiello, accuse, articoli, trafiletto
static const char *gzText(J *q) {
	int o = snprintf(GB, sizeof GB, "%s\n\n%s", jgs(q, "titolo", ""), jgs(q, "occhiello", ""));
	const char *dd = jgs(q, "didasc", ""); if (dd[0]) o += snprintf(GB + o, sizeof GB - o, "\n\n(%s)", dd);
	J *ac = jget(q, "accuse"); if (ac && ac->kid) { o += snprintf(GB + o, sizeof GB - o, "\n\nLe accuse:"); JFOR(a, ac) o += snprintf(GB + o, sizeof GB - o, "\n- %s", jstr(a, "")); }
	JFOR(p, jget(q, "pezzi")) if (o < (int)sizeof GB - 8) o += snprintf(GB + o, sizeof GB - o, "\n\n%s. %s", jstr(jat(p, 0), ""), jstr(jat(p, 1), ""));
	J *tr = jget(q, "trafiletto"); if (tr && tr->kid && o < (int)sizeof GB - 8) o += snprintf(GB + o, sizeof GB - o, "\n\n%s. %s", jstr(jat(tr, 0), ""), jstr(jat(tr, 1), ""));
	return GB;
}
static void gzShow(int i, bool rivedi) {
	J *q = jat(GZ, i); if (!q) return;
	char sub[64]; snprintf(sub, sizeof sub, "Anno %d della Corona", (int)jgn(q, "anno", 0));
	sqText(jgs(NEWS1, "testata", "LA GAZZETTA DI ALDORIA"), sub, gzText(q)); tone(330, .15f, W_TRIANGLE, .05f);
	if (rivedi || (A.gz & (1u << i))) return;
	A.gz |= 1u << i; gainXP(30);
	int n = 0; for (int k = 0; k < 16; k++) if (A.gz & (1u << k)) n++;
	char b[64]; snprintf(b, sizeof b, "Numeri della Gazzetta: %d/%d", n, NGZ); banner(jgs(q, "titolo", ""), b);
	if (n >= NGZ && !A.gzR) { A.gzR = 1; P.g += 1000; banner("L'archivio della Gazzetta", "Hai letto tutti i numeri · +1000 oro"); JINGLE(.14f, W_TRIANGLE, 64, 67, 71, 76); }
	saveGame();
}
// la prima pagina del vero finale: dentro le pagine del filmato (story10.c), tra verofinale_a e verofinale_b
void t12News(void) {
	d12(); if (!NEWS1) return;
	char sub[80]; snprintf(sub, sizeof sub, "%s · Giorno %d", jgs(NEWS1, "motto", ""), gDay());
	sqAdd(jgs(NEWS1, "testata", "LA GAZZETTA DI ALDORIA"), sub, gzText(NEWS1)); A.np = 1;
}
void t12Veste(void) { A.veste = 1; }

/* ================= il Killer Dragon ================= */
static const char *KDK[10] = {"sacco", "toppa", "registro", "corda", "fiori", "scatola", "giacca", "parete", "marisol", "teo"};
static const u8 KDPP[] = {0, 1, 2}, KDPM[] = {3, 4, 8, 9}, KDPT[] = {5, 6};
static bool kdHasL(const u8 *L, int n) { for (int i = 0; i < n; i++) if (!(A.kdi & (1u << L[i]))) return false; return true; }
static int kdCnt(const u8 *L, int n) { int k = 0; for (int i = 0; i < n; i++) if (A.kdi & (1u << L[i])) k++; return k; }
static void kdObj(char *out, int n) {
	out[0] = 0; if (A.kds < 1 || A.kds > 6) return;
	char k[4]; snprintf(k, sizeof k, "%d", A.kds); const char *t = jgs(KDOB, k, ""); char b[200]; snprintf(b, sizeof b, "%s", t);
	char *q = strstr(b, "(0/"); if (q) q[1] = '0' + (A.kds == 1 ? kdCnt(KDPP, 3) : A.kds == 3 ? kdCnt(KDPM, 4) : kdCnt(KDPT, 2));
	snprintf(out, n, "%s", b);
}
void t12QuestNote(char *out, int n) { d12(); char b[200]; kdObj(b, sizeof b); if (b[0]) { int l = strlen(out); snprintf(out + l, n - l, "\n%s", b); } }
static void kdCheck(void) {
	const char *b = NULL;
	if (A.kds == 1 && kdHasL(KDPP, 3)) { A.kds = 2; b = "Torna dall'Ispettore Carlo, alla Gazzetta"; }
	else if (A.kds == 3 && kdHasL(KDPM, 4)) { A.kds = 4; b = "La casa blu di Teo, in fondo alla via"; }
	else if (A.kds == 4 && kdHasL(KDPT, 2)) { A.kds = 5; b = "Dietro la libreria c'è una porta"; if (!strcmp(Zk, "in_teo")) mkPo(10.5f, 1.5f, "in_stanza", PO_DOOR, "Dietro la libreria"); }
	if (b) banner("Il Killer Dragon", b);
	npcMarks(); saveGame();
}
static void kdMark(int i) { if (A.kdi & (1u << i)) return; A.kdi |= 1u << i; gainXP(60); kdCheck(); }
static void kdScopertoEnd(void) {
	if (strcmp(Zk, "in_stanza")) loadZone("in_stanza", "in_teo");
	Ent *t = npcFind("teo"); if (!t) t = npcSpawn("teo", 7.5f, 9.5f);
	if (t) { int x, y; nearIn(t->px, t->py - 2.2f, &x, &y); P.px = x + .5f; P.py = y + .5f; uiOpenNpc(t); }
}
static void kdRead(Ent *e) {
	int i = e->xs; J *q = jget(KDI, KDK[i]); if (!q) return;
	bool first = !(A.kdi & (1u << i));
	sqReset(); sqAdd(jgs(q, "ti", ""), "Il Killer Dragon · indizio", jgs(q, "tx", "")); tone(420, .12f, W_SINE, .05f);
	if (first) kdMark(i);
	if (i == 7 && first && A.kds == 5) { A.kds = 6; saveGame(); sqFilm("kd_scoperto"); sqPlay(kdScopertoEnd); return; }
	sqPlay(NULL);
}
// cosa c'è in ogni zona, a seconda di quanto è avanti la missione
static void kdPlace(void) {
	const char *z = zbase();
	for (int i = 0; i < 8; i++) {
		J *q = jget(KDI, KDK[i]); if (!q || strcmp(jgs(q, "z", ""), z)) continue;
		bool on = (i <= 2 && A.kds >= 1) || (!strcmp(z, "montalbo") && A.kds >= 3) || (!strcmp(z, "in_teo") && A.kds >= 4) || (!strcmp(z, "in_stanza") && A.kds >= 5);
		if (!on) continue;
		Ent *e = xEntNew(XK_KDI, jgn(q, "x", 1) + .5f, jgn(q, "y", 1) + .5f); if (!e) continue;
		e->xs = i; snprintf(e->res, sizeof e->res, "%s", jgs(q, "look", "note")); snprintf(e->name, sizeof e->name, "%s", jgs(q, "ti", "Indizio"));
	}
	if (!strcmp(z, "porto") && A.kds >= 3 && A.kds < 7) mkPo(24.5f, 49.5f, "montalbo", PO_GATE, "Nave per Andorra");
	if (!strcmp(z, "montalbo") && A.kds >= 6) { Ent *t = npcFind("teo"); if (t) entDel(t); }
	if (!strcmp(z, "in_teo") && A.kds >= 5) mkPo(10.5f, 1.5f, "in_stanza", PO_DOOR, "Dietro la libreria");
	if (!strcmp(z, "in_stanza") && A.kds == 6 && !npcFind("teo")) npcSpawn("teo", 7.5f, 9.5f);
}
static void kdFine(int f) { A.kds = 7; A.kdf = f; Ent *t = npcFind("teo"); if (t) entDel(t); npcMarks(); saveGame(); }
static const char *KDNEWS = "PRESO IL KILLER DRAGON\n\nAd Andorra arrestato Teo Lanza, della scientifica: era lui il Macellaio di Montalbo. A trovarlo, un eroe venuto da Aldoria.\n\n"
	"Le accuse:\n- Undici omicidi in tre anni, ad Andorra e ad Aldoria\n- Aver gettato in mare i resti delle vittime, chiusi in sacchi di tela\n- Aver lasciato su ogni scena la sua firma: una toppa rossa con un drago nero\n- Aver lavorato tre anni al fianco dell'ispettore che gli dava la caccia\n\n"
	"L'Ispettore Carlo: «Non me lo perdonerò mai». «Lavoravamo nella stessa stanza. Gli portavo il caffè.» L'ispettore ringrazia l'eroe di Aldoria e torna a casa, ad Andorra, per la prima volta in tre anni.\n\n"
	"Montalbo non ci crede. Al mercato del pesce Marisol scuote la testa: «Così gentile. Comprava il ghiaccio da me ogni settimana».\n\n"
	"Via i fiori dal molo. Qualcuno, stanotte, ha tolto i biglietti di ringraziamento legati al palo. Qualcun altro ne ha legato uno nuovo: «Perché?».\n\n"
	"La caccia è finita. Ricompensa all'eroe: 1500 monete d'oro dalla città di Andorra.";
static void kdArresta(void) {
	kdFine(1); P.g += 1500; gainXP(900);
	sqReset(); sqFilm("kd_arresto"); sqAdd(jgs(NEWS1, "testata", "LA GAZZETTA DI ALDORIA"), "Teo Lanza nella cella della Guardia di Andorra", KDNEWS); sqPlay(NULL);
	banner("Il Killer Dragon", "Arrestato · +1500 oro"); JINGLE(.14f, W_TRIANGLE, 64, 67, 71, 76);
}
static void kdLibera(void) { kdFine(2); gainXP(600); sqReset(); sqFilm("kd_libero"); sqPlay(NULL); banner("Il Killer Dragon", "L'hai lasciato andare"); }
static void kdSveglia(void) {
	loadZone("town", "in_teo");
	sqReset();
	JFOR(v, jget(X9, "KDVOCE")) sqAdd(P.name, "Il tuo racconto", jstr(v, ""));
	sqPlay(NULL); banner("Il Killer Dragon", "Teo è ancora libero");
}
static void kdUccidi(void) {
	kdFine(3); P.hp = P.mx;
	int k = P.kills, dn = 0; for (int i = 0; i < 10; i++) dn += P.done[i]; int sh = shN(), gold = P.g;
	char b[400]; const char *T = "Il Killer Dragon · Il tavolo";
	sqReset(); sqFilm("kd_ko");
	sqAdd(T, NULL, "Ti svegli. Non riesci a muoverti: sei legato a un tavolo, avvolto nella plastica. Sopra di te, una lampada bassa.");
	sqAdd(T, "Teo", "«Ben svegliato. Sai perché sei qui? Perché anche tu hai una lista. Solo che non l'hai mai letta.»");
	if (k) snprintf(b, sizeof b, "«Hai ucciso %d creature. Alcune dormivano nelle loro tane, altre difendevano i loro piccoli.»", k); else snprintf(b, sizeof b, "«Non hai ancora ucciso nessuno? Peccato. Ho controllato meglio di te.»");
	sqAdd(T, "Teo", b);
	if (dn) snprintf(b, sizeof b, "«Sei sceso %d volte nei dungeon e ne sei uscito sempre con le tasche piene. Porti addosso %d monete d'oro: dimmi, quante erano tue?»", dn, gold);
	else snprintf(b, sizeof b, "«Porti addosso %d monete d'oro. Le hai trovate addosso ai morti, vero?»", gold);
	sqAdd(T, "Teo", b);
	sqAdd(T, "Teo", "«Sei entrato nelle case della gente come se fossero tue. Hai aperto forzieri, frugato nei cassetti, preso quello che volevi. Anche qui, stanotte.»");
	if (sh) { snprintf(b, sizeof b, "«Hai strappato %d frammenti della Corona a chi li custodiva. Li chiamano eroi, quelli come te. Io li chiamo per quello che sono.»", sh); sqAdd(T, "Teo", b); }
	sqAdd(T, "Teo", "«E stanotte sei venuto qui per uccidermi. Ecco: questo è il tuo ultimo crimine.»");
	sqAdd(T, "Teo", "«Non ti preoccupare. Non fa male, se non ti muovi.» Una lama riflette la luce della lampada. Poi, il buio.");
	sqAdd("BUIO", NULL, "...");
	sqPlay(kdSveglia);
}

/* ================= Aldoria che cambia con la storia ================= */
int t12TownF(void) { extern int t13TownF(void); int f13 = t13TownF(); if (f13) return f13; if (X.a2s >= 7) return 4; if (X.te >= 2) return 3; if (P.st >= 5) return 2; if (P.st >= 3) return 1; return 0; }
static J *altFor(const char *look) {
	for (int f = t12TownF(); f >= 0; f--) { char k[4]; snprintf(k, sizeof k, "%d", f); J *q = jget(jget(ALT, k), look); if (q && q->t == JARR) return q; }
	return NULL;
}
static void algLook(Ent *e) {
	char lk[24]; snprintf(lk, sizeof lk, "%s%s", e->res, e->xs ? "_c" : "");
	J *q = altFor(lk); if (!q) q = altFor(e->res); if (!q) return;
	uiOpenText(jstr(jat(q, 0), e->name), jstr(jat(q, 1), ""), "Aldoria"); tone(380, .1f, W_SINE, .05f);
}
static const char *ALNPC[] = {"remo", "banditore", "al_sop1", "al_sop2", "al_sop3", "al_scriba1", "al_scriba2", "capomastro", "muratore", "nino"};
static const char *alLine(const char *nid) {
	J *L = jget(ALN, nid); if (!L) return NULL;
	for (int f = t12TownF(); f >= 0; f--) { char k[4]; snprintf(k, sizeof k, "%d", f); J *a = jget(L, k); int n = jlen(a); if (n) return jstr(jat(a, ((int)(gtime / 6)) % n), NULL); }
	return NULL;
}
static void a502Show(void) {
	sqReset(); int i = 0, n = jlen(A502);
	JFOR(p, A502) { char sub[48]; snprintf(sub, sizeof sub, "Dimensione A502 · %d/%d", ++i, n); sqAdd(jgs(p, "ti", ""), sub, jgs(p, "tx", "")); }
	sqPlay(NULL);
}
static void libDig(Ent *e) {
	A.lib = 1; entDel(e); tone(260, .15f, W_SQUARE, .05f); gainXP(150);
	banner("Il libro della dimensione A502", "Trovato nel letto del fiume"); saveGame(); a502Show();
	extern void t13LibFound(void); t13LibFound();   // 1.10: il passaggio per la Riva secca
}

/* ================= agganci ================= */
// le entità nuove dei file delle zone
bool t12Json(const char *k, J *e, float x, float y) {
	extern bool t13Json(const char *, J *, float, float); if (t13Json(k, e, x, y)) return true;
	d12(); Ent *q = NULL;
	if (!strcmp(k, "a1tol")) {
		const char *id = jgs(e, "id", ""); int i = 0, f = -1; JFOR(t, TOL1) { if (!strcmp(jgs(t, "id", ""), id)) f = i; i++; }
		if (f < 0 || !(q = xEntNew(XK_TOL, x, y))) return true;
		q->xs = f; snprintf(q->res, sizeof q->res, "%s", jgs(e, "look", "note")); snprintf(q->name, sizeof q->name, "%s", jgs(jat(TOL1, f), "ti", ""));
	} else if (!strcmp(k, "a1gz")) {
		const char *id = jgs(e, "id", ""); int i = 0, f = -1; JFOR(t, GZ) { if (!strcmp(jgs(t, "id", ""), id)) f = i; i++; }
		if (f < 0 || !(q = xEntNew(XK_GZ, x, y))) return true;
		q->xs = f; snprintf(q->name, sizeof q->name, "Gazzetta · anno %d", (int)jgn(jat(GZ, f), "anno", 0));
	} else if (!strcmp(k, "alg")) {
		const char *t = jgs(e, "t", "");
		if (!strcmp(t, "libro")) { if (A.lib || t12TownF() < 4) return true; q = xEntNew(XK_LIBRO, x, y); if (q) snprintf(q->name, sizeof q->name, "Qualcosa nel fango"); return true; }
		q = xEntNew(XK_ALG, x, y); if (!q) return true;
		snprintf(q->res, sizeof q->res, "%s", jgs(e, "look", "")); q->xs = jgn(e, "cant", 0) != 0; snprintf(q->name, sizeof q->name, "%s", jgs(e, "n", ""));
	} else if (!strcmp(k, "kdi") || !strcmp(k, "a1cu") || !strcmp(k, "a1veste") || !strcmp(k, "a1sign") || !strcmp(k, "alv") || !strcmp(k, "a1dec")
		|| !strcmp(k, "kdr") || !strcmp(k, "kdl") || !strcmp(k, "kde") || !strcmp(k, "kdb") || !strcmp(k, "kdp")) return true;   // decorazioni già nella zona
	else return false;
	return true;
}
void t12ZonePre(void) {
	d12(); a1Fix();
	kdPlace();
	{ extern void t13ZonePre(void); t13ZonePre(); }
	if (!strcmp(Zk, "town") && t12TownF() >= 4 && !A.lib) {   // il libro è nel file della fase 4; se manca, lo si mette
		bool has = false; for (int i = 0; i < NENT; i++) if (ents[i].k == K_X && ents[i].xk == XK_LIBRO) has = true;
		if (!has) { Ent *q = xEntNew(XK_LIBRO, 30.5f, 68.5f); if (q) snprintf(q->name, sizeof q->name, "Qualcosa nel fango"); }
	}
}
void t12Zone(void) {
	d12();
	a1Livio();
	J *T = a1T();
	if (T && a1Ready() && !strcmp(jgs(T, "t", ""), "go") && !strcmp(zbase(), jgs(T, "z", ""))) a1Say(T);
	if (!strcmp(Zk, "porto") && !strcmp(ZFROM, "montalbo")) { int x, y; nearFree(24, 47, &x, &y); P.px = x + .5f; P.py = y + .5f; }
	extern void t13Zone(void); t13Zone();
}
void t12Tick(float dt) {
	if (!started) return;
	d12();
	static float nt; if ((nt -= dt) <= 0) {
		nt = .5f;
		J *T = a1T();
		if (T && !uiBlocking() && a1Ready() && !strcmp(jgs(T, "t", ""), "notte") && !strcmp(Zk, jgs(T, "z", "")) && NK > .5f) a1Say(T);
	}
	if (PM == PM_NONE) cuTick(dt);
	extern void t13Tick(float); t13Tick(dt);
}
void t12Kill(Ent *dead) {
	{ extern void t13Kill(Ent *); t13Kill(dead); }
	d12(); J *T = a1T(); if (!T || dead->t < 0 || !a1Ready()) return;
	const char *t = jgs(T, "t", ""); bool col = !strcmp(t, "col");
	if (strcmp(t, "kill") && !col) return;
	bool in = false; JFOR(x, jget(T, "e")) if (!strcmp(jstr(x, ""), E[dead->t].id)) in = true;
	if (!in) return;
	const char *z = jgs(T, "z", ""); if (z[0] && strcmp(zbase(), z)) return;
	float ch = jgn(T, "ch", 0); if (ch <= 0) ch = .6f;
	if (col && frnd() > ch) return;
	int n = (int)jgn(T, "n", 1); A.kc++;
	const char *it = jgs(T, "it", ""); msg("%s: %d/%d", it[0] ? it : jgs(T, "ob", ""), A.kc, n);
	if (col) { char b[48]; snprintf(b, sizeof b, "+%s", it); flt(dead->px, dead->py, b, 0x7aff7a); }
	if (A.kc >= n) a1Say(T);
}
// i dungeon chiusi dell'Atto I, la porta della casa blu
bool t12PoBlock(Ent *e) {
	d12(); a1Fix();
	char d[32]; snprintf(d, sizeof d, "%s", e->to); char *a = strchr(d, '@'); if (a) *a = 0;
	for (int c = 0; c < 7; c++) if (!netOk && !strcmp(A1DG[c], d) && !a1Open(d)) { msg("%s", jgs(A1LOCK, d, "Il passaggio è sbarrato.")); tone(150, .2f, W_SQUARE, .05f); return true; }   // nel mondo condiviso restano aperti (9.0.2)
	if (!strcmp(e->to, "in_teo") && A.kds < 4) { msg("La porta della casa blu è chiusa. Non hai ancora un motivo per entrare."); tone(150, .2f, W_SQUARE, .05f); return true; }
	return false;
}
// i punti sopra le teste
void t12Marks(void) {
	d12(); J *T = a1T(); const char *who = T && a1Ready() && !strcmp(jgs(T, "t", ""), "talk") ? jgs(T, "who", "") : NULL;
	for (int i = 0; i < NENT; i++) {
		Ent *e = &ents[i]; if (e->k != K_NPC || e->nid < 0) continue; const char *id = NPCS[e->nid].id;
		if (who && !strcmp(id, who)) e->qm = '!';
		if (!strcmp(id, "re") && P.st == 2 && NCH >= 7 && !chDone(6)) e->qm = who && !strcmp(who, "re") ? '!' : 0;
		if (!strcmp(id, "carlo")) { if (A.kds == 0) e->qm = '!'; else if (A.kds == 2) e->qm = '?'; }
	}
	extern void t13Marks(void); t13Marks();
}
// la battuta di un personaggio (senza le virgolette: le mette il riquadro)
const char *t12Line(Ent *e) {
	{ extern const char *t13Line(Ent *); const char *l = t13Line(e); if (l) return l; }
	d12(); if (e->nid < 0) return NULL;
	const char *id = NPCS[e->nid].id;
	if (!strcmp(id, "carlo")) {
		char k[12]; if (A.kds >= 7) snprintf(k, sizeof k, "7%s", A.kdf == 1 ? "arresto" : A.kdf == 2 ? "libero" : "morto"); else snprintf(k, sizeof k, "%d", A.kds);
		return jgs(KDC, k, NULL);
	}
	if (!strcmp(id, "teo") && !strcmp(Zk, "in_stanza") && A.kds == 6) return "Allora? Decidi. Io ho tutto il tempo del mondo.";
	if ((!strcmp(id, "teo") || !strcmp(id, "kd_marisol")) && !strcmp(Zk, "montalbo") && A.kds >= 3 && A.kds < 6) return jgs(KDTEO, !strcmp(id, "teo") ? "teo" : "marisol", NULL);
	if (!strcmp(Zk, "town")) {
		const char *l = alLine(id); if (l) return l;
		bool al = false; for (int i = 0; i < 10; i++) if (!strcmp(ALNPC[i], id)) al = true;
		if (t12TownF() == 2 && !al && !NPCS[e->nid].nqs && strcmp(id, "re") && strcmp(id, "moreau")) { int n = jlen(ALCAMP); if (n) return jstr(jat(ALCAMP, ((int)(gtime / 6)) % n), NULL); }
	}
	return NULL;
}
// le scelte nel riquadro di un personaggio
bool t12Npc(const char *nid) {
	d12(); bool any = false;
	{ extern bool t13Npc(const char *); if (t13Npc(nid)) any = true; }
	J *T = a1T();
	if (T && a1Ready() && !strcmp(jgs(T, "t", ""), "talk") && !strcmp(jgs(T, "who", ""), nid)) {
		char l[96]; snprintf(l, sizeof l, "Ascolta · %s", jgs(T, "ti", "")); uiXOpt(l, "Atto I", XARG(230, 0), C_GOLD, false); any = true;
	}
	if (!strcmp(nid, "carlo")) {
		if (A.kds == 0) { uiXOpt("Posso aiutarla a trovarlo?", "Il caso", XARG(240, 0), C_GOLD, false); any = true; }
		if (A.kds == 2) { uiXOpt("Parto per Andorra", "Il caso", XARG(241, 0), C_GOLD, false); any = true; }
	}
	if (!strcmp(nid, "teo") && !strcmp(Zk, "in_stanza") && A.kds == 6) {
		uiXOpt("Uccidilo", "", XARG(242, 0), C_RED, false); uiXOpt("Arrestalo", "", XARG(243, 0), C_GOLD, false); uiXOpt("Lascialo andare", "", XARG(244, 0), C_TXT, false); any = true;
	}
	if (A.kds == 3 && !strcmp(Zk, "montalbo")) { if (!strcmp(nid, "kd_marisol")) kdMark(8); if (!strcmp(nid, "teo")) kdMark(9); }
	if (!strcmp(nid, "remo") && !strcmp(Zk, "town")) { J *q = jat(ALST, t12TownF()); if (q) { char l[96]; snprintf(l, sizeof l, "Ascolta una storia · %s", jgs(q, "ti", "")); uiXOpt(l, "", XARG(250, 0), C_GOLD, false); any = true; } }
	return any;
}
// il Diario dell'Atto I e delle cronache di Aldoria
static char DB[1800];
int t12Build(int page) {
	{ extern int t13Build(int); if (t13Build(page)) return 1; }
	if (page != XP_A1) return 0;
	d12(); int o = 0;
	if (P.st >= 1) {
		o += snprintf(DB + o, sizeof DB - o, "Atto I · Le voci di Aldoria:");
		for (int c = 0; c < NCH; c++) o += snprintf(DB + o, sizeof DB - o, "%s%s %s", c ? " ·" : "", chDone(c) ? " ✔" : " ○", jgs(chAt(c), "ti", ""));
		char ob[200]; if (t12Obj(ob, sizeof ob)) o += snprintf(DB + o, sizeof DB - o, "\n%s", ob);
	}
	int gn = 0; for (int k = 0; k < 16; k++) if (A.gz & (1u << k)) gn++;
	o += snprintf(DB + o, sizeof DB - o, "\n\nSegreti di Tolomino: %d/%d · Numeri della Gazzetta: %d/%d", tolN(), jlen(TOL1), gn, NGZ);
	char kb[200]; kdObj(kb, sizeof kb);
	if (kb[0]) o += snprintf(DB + o, sizeof DB - o, "\n%s", kb);
	else if (A.kds >= 7) o += snprintf(DB + o, sizeof DB - o, "\nIl Killer Dragon: %s", A.kdf == 1 ? "arrestato." : A.kdf == 2 ? "l'hai lasciato andare." : "Teo è ancora libero.");
	uiXTitle("Le cronache di Aldoria", DB);
	int i = 0; JFOR(q, TOL1) { if (A.tol & (1 << i)) uiXOpt(jgs(q, "ti", ""), "Tolomino", XARG(251, i), C_TXT, false); i++; }
	i = 0; JFOR(q, GZ) { if (A.gz & (1u << i)) { char l[96]; snprintf(l, sizeof l, "%d · %s", (int)jgn(q, "anno", 0), jgs(q, "titolo", "")); uiXOpt(l, "Gazzetta", XARG(252, i), C_TXT, false); } i++; }
	if (A.np) uiXOpt(jgs(NEWS1, "titolo", "La prima pagina"), "Gazzetta", XARG(253, 0), C_GOLD, false);
	if (A.lib) uiXOpt("Il libro della dimensione A502", "", XARG(254, 0), C_GOLD, false);
	if (A.veste) uiXOpt("La veste del Ciambellano", "", XARG(255, 0), C_TXT, false);
	uiXOpt("Chiudi", "", XARG(1, 0), 0, false);
	return 1;
}
int t12Act(int a, int i) {
	{ extern int t13Act(int, int); int r = t13Act(a, i); if (r >= 0) return r; }
	d12();
	switch (a) {
	case 230: { J *T = a1T(); uiClose(); if (T) a1Say(T); return 1; }
	case 240: if (A.kds) return 0; A.kds = 1; saveGame(); banner("Missione · Il Killer Dragon", "Cerca indizi al Porto di Aldoria"); JINGLE(.14f, W_TRIANGLE, 60, 64, 67); npcMarks(); uiClose(); return 1;
	case 241: if (A.kds != 2) return 0; A.kds = 3; saveGame(); banner("Il Killer Dragon", "La nave per Andorra ti aspetta al molo grande del Porto"); npcMarks(); uiClose(); return 1;
	case 242: uiClose(); kdUccidi(); return 1;
	case 243: uiClose(); kdArresta(); return 1;
	case 244: uiClose(); kdLibera(); return 1;
	case 250: { J *q = jat(ALST, t12TownF()); uiClose(); if (q) { sqText(jgs(q, "ti", ""), "Nonno Remo racconta", jgs(q, "tx", "")); tone(330, .12f, W_SINE, .05f); } return 1; }
	case 251: { J *q = jat(TOL1, i); uiClose(); if (q) sqText(jgs(q, "ti", ""), "Il Palazzo di Tolomino", jgs(q, "tx", "")); return 1; }
	case 252: uiClose(); gzShow(i, true); return 1;
	case 253: { uiClose(); char sub[80]; snprintf(sub, sizeof sub, "%s", jgs(NEWS1, "motto", "")); sqText(jgs(NEWS1, "testata", ""), sub, gzText(NEWS1)); return 1; }
	case 254: uiClose(); a502Show(); return 1;
	case 255: uiClose(); uiOpenText("La veste del Ciambellano", "Una veste viola, intera, senza un graffio. Dentro non c'è niente: niente ossa, niente sangue. Sul colletto, ricamato in filo nero, un occhio aperto.\n\nNessuno saprà mai se Orsino è morto qui sotto, o se è stato lui a lasciarla.", NULL); return 1;
	}
	return -1;
}
void t12Pause(void) { extern void t13Pause(void); t13Pause(); d12(); if (P.st >= 1 || A.kds || A.tol || A.gz) uiXOpt("Le cronache di Aldoria (Atto I, Gazzetta, Killer Dragon)", "", XARG(XA_GO, XP_A1), C_GOLD, false); }

/* ---- le entità ---- */
bool t12Interactable(Ent *e) { extern bool t13Interactable(Ent *); if (t13Interactable(e)) return true; return e->xk == XK_TOL || e->xk == XK_GZ || e->xk == XK_KDI || e->xk == XK_ALG || e->xk == XK_LIBRO || (e->xk == XK_A1CU && !e->xo); }
const char *t12Verb(Ent *e) {
	{ extern const char *t13Verb(Ent *); const char *v = t13Verb(e); if (v) return v; }
	switch (e->xk) { case XK_TOL: case XK_KDI: case XK_A1CU: return "Esamina"; case XK_GZ: return "Leggi la"; case XK_ALG: return "Guarda"; case XK_LIBRO: return "Scava"; }
	return NULL;
}
bool t12ActEnt(Ent *e) {
	{ extern bool t13ActEnt(Ent *); if (t13ActEnt(e)) return true; }
	switch (e->xk) {
	case XK_TOL: tolRead(e); return true;
	case XK_GZ: gzShow(e->xs, false); return true;
	case XK_KDI: kdRead(e); return true;
	case XK_ALG: algLook(e); return true;
	case XK_LIBRO: libDig(e); return true;
	case XK_A1CU: if (!e->xo) cuRead(e); return true;
	}
	return false;
}
static void glow(Ent *e, bool on, float z, u32 c) { if (!on || dst(e->px, e->py, P.px, P.py) >= 3.6f) return; float u = sinf(gtime * 4 + e->px) * 2; boxA(e->px - .03f, e->py - .03f, z + u, .06f, .06f, .06f, c, 1.6f, 255); }
static void look(Ent *e, const char *lk) {
	float x = e->px, y = e->py;
	if (!strcmp(lk, "book")) { boxA(x - .15f, y - .11f, 0, .3f, .22f, .9f, 0x5a2a1a, 1, 255); boxA(x - .13f, y - .09f, .9f, .26f, .18f, .5f, 0xe8e0c8, 1, 255); boxA(x - .15f, y - .11f, 1.4f, .3f, .22f, .4f, 0x6a3a22, 1, 255); }
	else if (!strcmp(lk, "box")) { boxA(x - .25f, y - .18f, 0, .5f, .36f, 4, 0x6a4a2a, 1, 255); boxA(x - .26f, y - .19f, 4, .52f, .38f, .8f, 0x5a3a1a, 1, 255); boxA(x - .05f, y + .17f, 2.4f, .1f, .03f, 1, 0xd4af37, 1.2f, 255); }
	else if (!strcmp(lk, "registro")) { boxA(x - .2f, y - .15f, 0, .4f, .3f, 1.2f, 0x2a3a5a, 1, 255); boxA(x - .18f, y - .13f, 1.2f, .36f, .26f, .3f, 0xefe4c8, 1, 255); }
	else { boxA(x - .14f, y - .1f, 0, .28f, .2f, .3f, 0xe8dcc0, 1, 255); boxA(x - .1f, y - .06f, .3f, .14f, .03f, .1f, 0x3a2a1a, 1, 255); }
}
bool t12Draw(Ent *e) {
	{ extern bool t13Draw(Ent *); if (t13Draw(e)) return true; }
	switch (e->xk) {
	case XK_TOL: look(e, e->res); glow(e, !(A.tol & (1 << e->xs)), 7, 0xd8c8ff); return true;
	case XK_GZ: boxA(e->px - .2f, e->py - .14f, 0, .4f, .28f, .5f, 0xe8dcc0, 1, 255); boxA(e->px - .17f, e->py - .1f, .5f, .16f, .08f, .1f, 0x2a2018, 1, 255); boxA(e->px - .17f, e->py + .02f, .5f, .3f, .03f, .1f, 0x6a6050, 1, 255);
		glow(e, !(A.gz & (1u << e->xs)), 5, 0xfff2c0); return true;
	case XK_KDI: look(e, e->res); glow(e, !(A.kdi & (1u << e->xs)), 7, 0xffb0a0); return true;
	case XK_ALG: return true;   // il modello è già nella zona
	case XK_LIBRO: { float u = sinf(gtime * 3) * .6f; boxA(e->px - .4f, e->py - .3f, 0, .8f, .6f, .25f, 0x5a4630, 1, 255); boxA(e->px - .25f, e->py - .18f, .25f, .5f, .36f, .5f, 0x3a1a3a, 1, 255);
		boxA(e->px - .22f, e->py - .15f, .75f, .44f, .3f, .3f, 0xe8e0c8, 1, 255); boxA(e->px - .25f, e->py - .18f, 1.05f, .5f, .36f, .4f, 0x4a2a5a, 1, 255); boxA(e->px - .02f, e->py - .02f, 6 + u, .04f, .04f, .04f, 0xd8c8ff, 1.6f, 255); return true; }
	case XK_A1CU: {
		float al = fminf(1, (gtime - e->t0) / 1.2f); u8 a = (u8)(255 * al);
		if (e->xo) { float w = sinf(gtime * 2) * .03f;
			boxA(e->px - .26f, e->py - .24f, 0, .52f, .48f, 16, 0x0e0a0c, 1, a); boxA(e->px - .22f, e->py - .2f + w, 16, .44f, .4f, 10, 0x141014, 1, a);
			boxA(e->px - .17f, e->py - .15f, 26, .34f, .3f, 9, 0x1a1418, 1, a); boxA(e->px - .1f, e->py + .12f, 29, .2f, .04f, 4, 0x050305, 1, a); }
		else { float f = 1 + sinf(gtime * 9) * .15f; boxA(e->px - .05f, e->py - .05f, 0, .1f, .1f, 4, 0x141014, 1, a); boxA(e->px - .02f, e->py - .02f, 4, .04f, .04f, 1.6f * f, 0xffb04a, 1.5f, a); }
		return true; }
	}
	return false;
}
