# Voxelia changelog – The Lost Kingdom

Every change to the game, newest first.
This English changelog has the full notes from version 8.6 on, and a short list of every earlier version at the end. The full history of every earlier version, from the very first one, is
in Italian in [CHANGELOG.it.md](CHANGELOG.it.md) (in the game: switch the language to Italiano and open "What's new").

---

## 10.1.1 — Maintenance: really one Christmas gift a day, English HUD and Tomorrow, no ghost signs in the dungeons (December 17, 2026)

- **The gift under the Aldoria tree is now really one a day.** The day of the last gift opened was not stored in the
  hero's save: reloading the page and continuing the game, today's gift was back under the tree, with more gold, more
  experience and one step closer to the "Christmas Elf" title. Now the day is saved with the hero.
- **The difficulty in the HUD is now in English.** Next to the hero's level, the game in English still showed
  "(Normale)", "(Facile)", "(Difficile)" or "(Incubo)": the brackets kept the word from being translated. Now it reads
  "(Normal)", "(Easy)", "(Hard)" and "(Nightmare)".
- **The multiplayer status is now in English.** While connecting to the server, or after losing the connection, the HUD
  showed "connessione…" and "riconnessione…" even in English: now it reads "connecting…" and "reconnecting…".
- **What's new in Tomorrow is now in English.** The town's water, the "Tomorrow" quick-actions button and the seasonal
  world (added in 10.0.3) were still in Italian in the English game: the cistern register, the sluice, the water caravan,
  the town's supplies, the map alerts, the seasonal world's menu and archive, the six monthly themes with their towns and
  rewards, and the server messages for water and seasonal caravans. Now they're all in English (singular too: "1 day of
  supplies", "1 caravan on the road").
- **The seasonal world test no longer fails at random.** `tools/prova_stagione.js` moves the server's clock by writing a
  file: if the server read it halfway through (empty), it thought it was 1970 and kicked a player ("La stagione si è
  conclusa"). Now the file is written aside and then renamed. The Tomorrow tests look for buttons by their Italian text,
  so they now play in Italian.
- **No more casino and motel signs in the dungeons.** Entering a dungeon from the town, the glowing signs of Aldoria's
  casino and motel stayed "hanging" in the dungeon, in the same spot they had in town (you could see them in the
  Infernal Forge and the Crystal Caverns, for example). The game kept the list of buildings of the previous area: now
  every area starts with its own. For the same reason, after Act III, areas without houses no longer work out the smoke
  above houses that aren't there.
- **"📖 New place" is now in English.** The text that floats above the hero on discovering a new place, and the other
  floating texts with an icon inside, stayed in Italian in the English game.
- **Dungeon room names are now in English.** Entering a room ("✦ La sala delle catene") the name stayed in Italian in
  the English game, because the capital first letter kept its translation from being found; the ossuary's was missing
  too. Now it reads "✦ The hall of chains", "✦ The ossuary".

## 10.1.0 — Christmas in Voxelia, Santa hat, veteran and holiday titles (December 17, 2026)

- **All of December, Voxelia celebrates, by itself.** It follows the date on the computer or phone you play on. On January 1
  everything goes back to normal without touching anything, and it comes back the next December. It's built into the game,
  not a plugin, so menu and interface celebrate too. In December, Settings → General → Christmas can switch it off.
- **Snow everywhere outdoors.** Aldoria, the Forest, the Frozen Peaks, the North, the Fields, the Harbour, Montalbo and Old
  Aldoria: it snows and the ground is white. There's snow on the roofs, and Christmas lights run along the eaves of the
  houses, lighting the street at night.
- **The Christmas tree in the Aldoria square,** with baubles and a golden star, two reindeer that graze and jingle their bells,
  and the gifts underneath: **one gift a day for every hero** (gold and experience). In the other areas there are snowmen.
  Now and then Santa's sleigh crosses the sky.
- **Santa hats.** The townsfolk wear one (not those who already have a hat, helmet, crown or hood, and not the animals).
  Your hero can wear one too: in **Hero appearance** there's the new **Santa hat** option. The button exists only in December:
  afterwards it disappears, the hat stays saved but isn't drawn, and both come back the next December. Other players see it.
- **Christmas music.** Real Christmas songs, arranged with sleigh bells, chimes, plucked strings and brass in the choruses:
  Deck the Halls and We Wish You a Merry Christmas in the menu, Jingle Bells (verse and chorus) in Aldoria by day, Joy to the
  World in the other snowy areas, God Rest Ye Merry, Gentlemen on the Frozen Peaks and Silent Night at night in town.
  They are traditional, public-domain tunes rewritten for the game's synthesizer. The game's other tracks stay as they are.
- **Festive menu and interface, in voxel style like the game:** a garland of cube bulbs lighting up in turn, snow falling as
  little cubes, a Santa hat and two Christmas trees made of cubes on the title (drawn by the same engine as the world),
  square red and green frames and a greeting with everything there is to discover.
- **Veteran titles.** They count the years since you started playing Voxelia in this browser: «Hero since 2026», «Veteran · 1
  year», «Veteran · 2 years» and so on. There are no accounts, so it's the browser that counts. Those who already played get
  the date of the oldest version they saw.
- **Holiday titles,** by year: «Christmas 2026» (playing in December), «Christmas Eve», «Christmas Day», «Boxing Day», «New
  Year's Eve», «New Year's Day», «Epiphany», «Christmas veteran» (two Decembers), «Christmas legend» (five), «Christmas Elf»
  (10 gifts opened in one December) and «Reindeer friend». They belong to your profile, so every one of your heroes gets them.
  You choose them in the Chronicle (Journal, K): a new title, of any kind, is never worn by itself, it shows above your hero
  only after you pick it.
- For developers: the theme lives in `src/natale/8zzzzzzzz_natale.js`. `?natale=1` in the address turns it on in any month.
  New `tools/prova_natale.js` stops the clock on 7 dates: in and out of December, Christmas Eve, New Year's Day, veterans,
  a second December. `tools/prova_modelli.js` also checks the hats, the tree, the gifts, the reindeer and the snowman
  against the exact drawing.

---

## 10.0.3 — Act III: Malakar's strike, redone (December 6, 2026)

- **A new film, "Malakar's strike".** When his speech is over, the Wanderer collapses to the ground. Malakar crosses the
  void slowly, grips his staff with both hands (the stone at the top lights up brighter and brighter), raises it and
  says: "This is for my brother. And for all the people who died." The staff comes down: the crack of light goes out,
  the eight-coloured cubes fly off and the body crumbles into dust. Malakar stays on his knees, the staff planted in the stone.
- **A new film, "The oath".** Malakar speaks to the Champion and to the last ones left: "We have won this battle. But the
  war is just around the corner. I don't know what the future holds for us. But I am sure of one thing: together we will
  get to the end of this story, and we will find out who did all this to us." One by one, they raise their weapons. With
  a new track, "The oath".
- The old strike (standing, halfway through his sentence) is gone. Both films can be watched again from "Prologue and films".
- For developers: `node tools/prova_atto3.js` (54 tests).
- **Tomorrow:** Sassofosca’s water contract lets you repair the aqueduct or send a supply caravan. In shared rooms, everyone sees the same decision and water supply. Monthly seasonal worlds have separate saves, community goals and an archive of past seasons.
- **Tomorrow quick actions:** open the journal, contracts, caravans and world map from one menu. The map shows low supplies and travelling caravans.
- **Controller:** choose a region and set a waypoint on the Tomorrow map with the D-pad or left stick. Prompts near doors and characters show the button assigned to Interact, including remapped controls.
- **Crown and companions:** the menu gems follow the order of the mode buttons, and traded companions keep their training, element, size and forms.
- **Tomorrow fixes:** the open Quick Journal updates when anyone in the room chooses how to supply the village. Continuing a saved game restores procedural contract targets, including active Infestations.
- **Rendering and server performance:** the 2D view skips off-screen terrain, and you can keep playing in 2D while the 3D scene is prepared. The server reduces work for multiplayer presence updates and compresses game versions in the background.
- **Tomorrow online:** shared water contracts and seasonal worlds now run directly in the game server, without separate plugins. Existing saved data is still used.

---

## 10.0.2 — Act III: fixes after the first playthrough (December 5, 2026)

- **Every enemy comes out of the fountain.** In the city (and in the lost Aldoria) the waves come out of the broken
  fountain, just outside the basin, with a purple ring: no more enemies in awkward corners or inside the rubble.
- **The lost Aldoria replaces the room with the four doors.** The battle after the walls is no longer on the Dry Bank:
  through the crack you reach an Aldoria from another reality, already taken by the shadow. Collapsed houses, fires, ash,
  burnt trees, nobody. Aldric's film is shot there too.
- **Malakar's strike fixed.** The flash is no longer a big white cube but a glow over the whole screen; Malakar comes in
  from the side and no longer hides the Wanderer, and the staff really goes through him. The other flashes of the act
  (Aldric, Ugo, the revelation, Phobes, the throne) are fixed the same way.
- For developers: `node tools/prova_atto3.js` (53 tests).
- **More Act III and interface fixes:** the fountain rubble stays in place after Aldric’s film. The Formless Man uses his animated model until the reveal. Phobes can be activated from touch controls, floating building signs stay in the foreground, and on mobile the controller opens the quick menu without showing redundant touch controls.

---

## 10.0.1 — The Voxeliaverse right away, from the developer panel (December 5, 2026)

- In the developer panel, "⚔ Hero and story" tab, there is a **🌌 The Voxeliaverse** row: "Unlock now" gives the seventh
  gem on the Crown and book A502 (the doors on the Dry Bank open), "Go to the Dry Bank" takes the hero there.
- For developers: a new test in `tools/prova_voxeliaverse.js` (32 tests).

---

## 10.0.0 — Act III · The War of Realities (December 4, 2026)

The story of Voxelia reaches its ending.

- **Act III.** After "The last page" of the Voxeliaverse, the fountain of Aldoria collapses and a crack opens in its
  place: the realities taken by the shadow from the prologue pour into the city. The formless man asks you to gather
  everyone.
- **Six chapters, twenty-one steps:** the crack, the gathering (King Malakar, his brother Aldric in his cell, Queen Elara,
  Lia, Ugo, little Tommaso), the walls of Aldoria, the Dry Bank, the bridges between realities, the void. The objective is
  always at the top, the "!" shows who to listen to, dialogues come in pages.
- **Your companions fight with you:** Malakar with his staff, Aldric, Lia, Ugo and the bosses you spared (or the soldiers
  of Aldoria). If you die you start the battle again, without losing anything.
- **New zones:** the broken square with the crack, fires and rubble; the bridges between realities, with the islands from
  the prologue and the armies of the other realities; the void, where the shadow waits, a three-phase boss.
- **Eight new enemies**, the assimilated realities: knights, soldiers, broken mages, wraiths, the corrupted kings of the
  Aldorias.
- **Eleven films, the end credits and a scene after the credits**, with **seven new tracks**. Some characters don't come
  home. You can watch everything again from "Prologue and films".
- **The Phobes crystal:** the seven gems fuse (the story completes the ones you're missing). The Phobes skill (key 5 or the
  💠 button), +20% health and damage, the title "Bearer of Phobes".
- **Aldoria after the war:** the sky is grey and the city has lost its colour; heavy damage in the centre, light at the
  edges and in the districts, but everything keeps working. The memorial stands where the fountain was.
- For developers: `node tools/prova_atto3.js` (48 tests, including a full run of the act).

---

## 9.2.1 — The right buttons for the controller and the keyboard (December 4, 2026)

- **Key prompts follow what you're using.** Touch the controller and its buttons appear; press a key or move the mouse and the keyboard and mouse come back. The switch is instant.
- **Your controller's symbols:** A/B/X/Y for Xbox, ✕/○/□/△ for PlayStation, the Nintendo buttons, with their colours. If you changed the keys in Settings → Controls it shows yours, for the keyboard too.
- **Where it changes:** the bar and the wheel, the skill buttons, messages, hints (horse, digging, taming, 3D view, Tomorrow), the help and the loading-screen tips. In Italian and in English.
- With the controller "key" becomes "button" and "WASD" becomes "left stick". Actions without a button of their own (Leaderboard, Players, some Tomorrow keys) point to the wheel button, from where you reach them.
- Voxelia Studio and Settings stay as they were.
- For developers: `node tools/prova_tasti.js` (16 tests).

---

## 9.2.0 — The Voxeliaverse: real chapters, films, music and the war between realities (December 4, 2026)

- **Real chapters in every Aldoria of "what if...".** Instead of "talk to two people and look at three lecterns", each reality has 7–9 steps: dialogues, places to reach, things to find, waves of enemies, a register to read, the boss and the page. **The objective is always written at the top**, with the count when needed, and there's a "!" above the person to listen to. Dialogues are read page by page, with the portrait, as in Act I.
  - **The Chamberlain's throne:** Ugo takes you for a pilgrim, Lia sends you to find the three white candles of the Light, eight cult guardians defend the temple, and in the cult's register you find out that the old King was poisoned. At the fountain you hear the Chamberlain talking to the Eye.
  - **The Stone Queen:** Marcus arrests you, Tommaso gets you out of the cell, the three walled wells count in low voices, Elara forbids you to open them. With Nino's pickaxe you open the big well.
  - **Thalassa sunken:** the two Kings are together on the balcony. Then the green wrecks on the bank, the Moreau's letter never sent, the fish-men, and Malakar's jade bell.
  - **The city of closed eyes:** Marcus takes you for a ghost, you take the key from the blind guards and free Malakar from his cell, then put out the four lamps of the Eye.
- **The films.** A **prologue** the first time you reach the Dry Bank: hundreds of realities floating in the void like islands, armies marching on the bridges between them, islands going dark, and an enormous shadow at the edges that you never see clearly. Then a film on arrival, one halfway through and one at the end of each Aldoria: the Chamberlain at the fountain, the arrest, the two Kings on the balcony, Malakar breaking the Crown. You can watch them again from "Prologue and films".
- **The war between realities.** On the Dry Bank, the formless man tells you about the Aldorias that are fighting and those that have already fallen: "It's still too early for you. First I must show you some things. Then we will join the others to defeat it." You can ask him **"Defeat whom?"**, and he answers: "Not yet. Finding out who it is will be a heavy revelation, and I don't know if you will be ready to receive it." After each page he reveals a little more, about himself and the war.
- **Six new tracks:** the Dry Bank, the war (in the prologue) and one for each Aldoria.
- On the Dry Bank too the objective is written at the top (find the book, open a door, listen to the last page).
- Anyone who had already done a reality in 9.1 does it again with the new steps, but keeps the page and doesn't get the reward twice.
- For developers: `node tools/prova_voxeliaverse.js` (31 tests).

---

## 9.1.0 — The Voxeliaverse rebuilt: the Aldorias of "what if..." (December 4, 2026)

The Voxeliaverse now continues the story. Instead of the room behind the Crown and the random realities, there are the Aldorias where the story went another way, built with the real maps of the old versions of the game.

- **The Dry Bank.** From the seventh fragment (right after the film, or from the seventh gem of the Crown in the menu) you arrive on the dry bed of Aldoria's river, which goes on into the purple void. The formless man waits there, and there are four mud doors, one for each page of the book of dimension A502. The doors only open if you have found the book in Aldoria's river.
- **Four Aldorias of "what if..."**, each on the map of an old version:
  - **The Chamberlain's throne** (what if the hero had never come?): the village of 2.0, with four houses and a fountain. The cult has taken the throne and the old King died waiting for a hero.
  - **The Stone Queen** (what if Elara had not gone down into the fog?): the city of 4.0. The wells are walled up, the brothers in exile, and beneath the city nobody ever stopped the Abomination.
  - **Thalassa sunken** (what if Aldric had listened to his brother?): the city with the river of 5.1. Aldoria is celebrating with two kings, but the wrecks of Thalassa wash in from the sea.
  - **The city of closed eyes** (what if Malakar had not broken the Crown?): the first big city of 6.0. People have their eyelids sewn shut, Malakar is in a cell and the King smiles, with the Eye open above the Crown.
- **One chapter per Aldoria:** the people you know, changed by their choices; three clues to look at; that reality's boss; and the page of the book, which lights up its door on the Dry Bank. House doors and gates are walled up; the purple door takes you back to the Bank. If you die in a reality you wake up on the Dry Bank, without losing anything.
- **"The last page".** With the four pages the formless man tells you why only in your Aldoria did the river dry up: the river is the border between the Aldorias, and now the dry bed is his road. "Now you know where to wait for me." You can read it again from the Journal.
- The saved realities of the old Voxeliaverse are gone.
- For developers: `tools/mappe_vecchie.js` copies the maps from the builds in `releases/` into `src/voxeliaverse/8zzzzv_mappe.js`; `node tools/prova_voxeliaverse.js` (20 tests). The test of the old Voxeliaverse has been removed from `tools/prova.js`.

---

## 9.0.5 — Arms that swing while walking (December 4, 2026)

- **When the hero walks, the arms now move too.** Each arm swings forward together with the opposite leg, and lifts a little when it's in front. The weapon and shield follow the hand. This also applies to the other players in multiplayer.
- For developers: a new test in `node tools/prova_armeria.js` checks that the arms swing in opposite directions and that the torso and legs stay as before (16 tests).

---

## 9.0.4 — Side quests follow the new Story (December 4, 2026)

- **The Moreau's "The barred gate" is gone from the Story:** the Moreau himself opens the Ash Borough gate, in the Act I chapter "The Bells of the Night". If you had already taken it, it disappears from your journal. If the gate was already open, the Moreau no longer says "I'll open the gate for you" in that chapter, and sends you straight to Old Ada.
- **Quests in dungeons that are still closed now wait.** Before, you could take them right away even though you couldn't reach the place yet. Now they come when the story opens the dungeon. There are 21 of them:
  - in the Crypt: Lia, Gilda, Gerald, the Astronomer;
  - in the Abyss: Nino, Baldo, Anselmo, Captain Ferro;
  - in the Crystal Caverns and the Forge: Borin, Mira, Ottavia;
  - in the Pyramid: Gerald, with the Sphinx;
  - in the Den: the rat quests.
- **After the true ending:**
  - the Moreau no longer says that "nobody knows what happened that night": now everyone knows. After Act II he talks about the scribes and Old Aldoria filling up again;
  - "The truth about Vexmoor" no longer talks about the fire: Vexmoor had nothing to do with it, but his ghost still needs to be laid to rest.
- Outside the Story (multiplayer, Tomorrow, dimensions) quests stay as they were.
- For developers: `node tools/prova_missioni.js` (8 tests).

---

## 9.0.3 — Clean models, no flicker, real loading screens, and the Story starts properly (December 3, 2026)

- **Models without overlaps or flicker.** Many models had pieces passing through each other, so they flickered or showed the wrong colour wherever they overlapped. Every model is now cut where pieces meet and drawn back to front, so you only see the part that is really in front. This works at every graphics quality, Low included. Objects at the same depth also keep a fixed drawing order, so they no longer swap places from one frame to the next.
- **Details on the side you can see.** Some details sat inside a block or on its back face: the bookcase's books, the stall sign, Gazette paper, notice-board posters, door handles, portal glow, moss on the Thalassa temple, the lines on a stone tablet. Before, they only showed because they were drawn over everything. They are now on the front or the top, and thin details are moved there automatically. The notice-board posts now stand behind the board instead of passing through it. The King's crown sits on his hair instead of inside it.
- **Characters clean in dialogues and cutscenes too.** The dialogue portrait and the cutscene actors are drawn the same way. Characters with a hand-made model (Inspector Carlo, for example) were a jumble of pieces in their portrait; now they are drawn in order and facing you. Actors at the same depth in a cutscene keep a fixed order, so they no longer blend into each other.
- **Loading screens that mean something.** They used to be a fixed 3.8-second animation that two clicks skipped. Now the game does the real work underneath, step by step, and the bar follows it: online it waits for the server to confirm you entered the world (up to 8 seconds), it draws the area ahead of time so the first steps don't stutter, it saves your game and reads your quests. The line under the bar says which job is running. A panel reminds you where you left off: hero and level, area, time of day, your current objective and, online, the world and who's there. Clicks and keys can't skip it before the work is done; once it's ready, one click or key lets you in, or you go in by yourself after a moment to read. On gem travel, loading the destination city is one of the steps, mid-flight as before.
- **Fixed: no prologue for a new character.** The prologue only played for the very first character ever made in the browser. Now every new character starts with it. It can be skipped like any cutscene, and it doesn't play if story scenes are turned off.
- **Fixed: black screen after the Chamberlain.** The oath cutscene and the Act I arrival started at the same time, so sometimes you saw one and sometimes the other. When the Act I one won, the game stayed frozen on a black screen after the Chamberlain's line. They are now **one cutscene, «The Oath – Act I»**, with no pause back to the game in between, and the game always picks up again afterwards. Cutscenes in general now play one at a time: if a second one starts, it waits its turn.
- **Drawn exactly, checked against a perfect reference.** The order of the pieces is now worked out from each piece's real outline on screen. Before, a rectangle around it was used, so pieces that weren't even touching were put in order against each other. That sometimes left a beard over a face or a piece in front of the wrong one. When three pieces block each other in a circle, one of them is cut until a correct order exists. The King's beard sits just behind his eyes, so they no longer seem to poke through it.
- For developers: new `tools/prova_modelli.js` draws every character (216 sheets, 4 directions), every enemy and the hero in the faction outfits twice. One drawing is the game's, the other a pixel-exact ray trace; the test fails if a model differs by more than 25 pixels. Today they all match (the hero is off by at most 18 pixels where two faces coincide). `tools/prova_atto1.js` checks the prologue, the merged cutscene and the loading screen (38 tests). `tools/prova_armeria.js` accepts two pieces touching only when the one drawn later covers the other.

---

## 9.0.2 — The new Story online too, and cutscenes in your language (December 3, 2026)

- **Fixed: on the server the old Story came back.** Act I (The Voices of Aldoria, since 8.18) switched itself off whenever you played connected to a server with a room code: no Chamberlain, no chapters, no Malakar warnings, no cult watching you, and the old true ending instead of the new one with the Gazette. Alone it worked, so it only showed online. Now the new Story is the same online and alone. In a shared world the dungeons stay open to everyone, so friends can still go in together; the chapters, dialogue, quests and cutscenes are all there.
- **Cutscenes in English while they type.** The text under a cutscene was typed in Italian and translated a sentence at a time: the sentence being written stayed Italian until it was finished. Now the whole line is translated first and typed in your language, at its own pace (the dream at the motel too). One missing line of the Tomorrow intro is translated.
- **Clean-up:** four cutscenes that could never play are gone: two old copies of the prologue (the one you see is the 8.14 remake) and the two Voxelia Dimension cutscenes (the mode has been gone since 8.4). The prologue's three songs stay.
- For developers: `tools/prova_atto1.js` checks Act I connected to a server too (35 tests).

---

## 9.0.1 — The wall of names the right way round (December 3, 2026)

- **The wall of names was facing the wrong way:** the carved names were on the side towards the wall and couldn't be seen. Now they face the street and sit on stretches of wall that no building hides.
- The same mistake, now fixed, on other new things from 9.0:
  - **the posters:** the sheet was on the back of the board;
  - **the painted eye:** the pupil was behind the white;
  - **the memorial:** the names, Elara's portrait and the candles were on the back;
  - **the Champion's statue:** the plaque and gifts were behind it. On the building site the plank that hid the statue is gone.
- **Taller, so they can be seen:** the flowers by the wall, the black candles, the rubble, the stone cart and the broken tower.
- For developers: two new tests check that details face the player and that the murals sit against the wall. A third checks the English texts (37 tests).

---

## 9.0.0 — Aldoria changes with the story (December 3, 2026)

- **Aldoria is no longer always the same: it changes in five phases, one for each stage of the main story.**
  - **At the start:** Aldric's blue banners, "Wanted: the Lich King" posters, flowers left in secret at the wall of Old Aldoria.
  - **After the Crown is reforged:** a festival in the square with golden flags and a stage, twice as many guards, the Town Crier. At night the cult leaves black candles and paints a red eye on a wall.
  - **When you are Champion:** your statue is being carved in the square, and people greet you in the street.
  - **After the true ending:** Aldric's banners torn down and King Malakar's purple ones, the memorial to Elara and the 312, the survivors of Old Aldoria telling of that night.
  - **After Act II:** the earthquakes have done damage. Four houses have partly collapsed, the east wall tower is broken and there are cracks in the streets. Bricklayers rebuild on scaffolding, led by Master Builder Gualdo, and the scribes of Eldora visit the city and the wall of names.
- **The river to the south drops in stages:** first the bank dries out with the boats stranded, then mud, pools and dead fish, and finally a dry bed of cracked mud, stones, rubbish and grass. Where it starts, in the west wall, there is a sewer outlet closed by a grate, and every time you look at it it tells you a little more.
- **Grandpa Remo, the storyteller in the square:** he tells a different story in each phase. First the King's version, then, after the true ending, the truth, and he apologises.
- **Things to look at:** posters, candles, the eye on the wall, the statue, the memorial, the wall of names, the outlet. Each one has a text that changes with the phase.
- **The book of dimension A502:** when the river is dry, the corner of a cover sticks out of the mud. Dig it out with the pickaxe. It tells of an Aldoria where the story went another way: what if Malakar had not broken the Crown? What if Aldric had listened to his brother? The last page is signed by a formless wanderer. It can be read again from the Journal.
- Fixed: both changelogs still had leftover marks from a version merge (the lines with `<<<<<<<`).
- For developers: `node tools/prova_aldoria.js` tests the five phases (34 tests).

---

## 8.20.2 — Andorra in Palermo style (December 3, 2026)

- **The Montalbo quarter is rebuilt in Palermo style.**
  - **The palazzi:** tall, packed side by side, in ochre, sand and old-rose tufa. They have wrought-iron balconies, green shutters, light cornices and arched doorways. On top are roof terraces with pots and white laundry, or tiled roofs.
  - **The church:** it has three red domes.
  - **The Quattro Canti:** a square where the two straight streets cross, with the fountain and four statues.
  - **The Vucciria:** the fish market, with striped stalls and crates of ice.
  - **The streets:** washing hung between the houses, votive shrines with little candles, colourful boats bobbing in the cove, the seafront with its palm trees and streets of grey lava stone.
- The clues, the characters and Teo's blue house stay where they were.

---

## 8.20.1 — The harbour master's log (December 3, 2026)

- **The Killer Dragon's third clue is now inside the Harbour Master's office**, no longer on the street in front of it. It looks like a real log book: a big open ledger on a wooden lectern, with written pages, a red ribbon, an inkwell and a quill.

---

## 8.20.0 — The Killer Dragon (December 2, 2026)

- **A new quest: the hunt for the Killer Dragon.** He's the Montalbo Butcher, Inspector Carlo's case: in every sack he leaves a round red patch with a black dragon. At the Gazette Carlo asks for your help, with a **!** over his head.
  - **The Port of Aldoria:** the sack in the nets, the dragon patch caught in the rope, the harbour master's log with the ship from Andorra and a nameless passenger.
  - **The ship to Andorra:** from the big pier in the Port you sail to the **Montalbo** quarter, a new zone to explore: sand, palm trees, coloured houses, the pier and the fish market. There you'll find ropes just like the sack's, thank-you flowers on the pier, Marisol the fishmonger and Teo Lanza, the forensics analyst who works with Carlo.
  - **Teo's blue house:** the tin box with eleven patches, the jacket with the mark of a missing patch, and behind the bookcase the door to the **hidden room**: plastic sheeting everywhere, a table with straps, a tray of instruments, the wall with the victims' photographs.
- **Teo finds you**, and it's your choice:
  - **Arrest him:** Carlo arrives, and the Gazette comes out with the front page "The Killer Dragon caught". Reward: 1500 gold.
  - **Let him go:** Teo leaves Andorra, and a patch with the dragon is left on the table.
  - **Kill him:** Teo is faster. You wake up strapped to his table, wrapped in plastic, and he reads you your crimes, taken from what you've really done in the game: the creatures killed, the dungeons, the gold, the shards. Then darkness. You wake up in Aldoria, and it's **the only time in the whole game the hero speaks**: he tells what happened himself, in the dialogue box.
- The objective shows at the top right and in the quests panel; Carlo comments on each ending.
- For developers: `src/storia/8zzzzzz_killerdragon.js`; `node tools/prova_killer.js` tests the whole quest and the three endings.

---

## 8.19.5 — Inspector Carlo fixed (December 2, 2026)

- **Inspector Carlo no longer looks broken into pieces.** His model was drawn without sorting its blocks, so he looked squashed and jumbled: his head hollow like a bucket, his coat like a table. Now he's drawn like the hero and the other townsfolk, with his blocks in order, and he turns towards you when you're close or talking to him.
- The model is also cleaner: arms along his sides, the notebook in his right hand and the pen in his left (they move with his arms), shorter coat tails so his legs show, the collar turned up only at the back and sides, and finer short grey hair.
- The same goes for the man without form, who had the same problem.

---

## 8.19.4 — Inspector Carlo at the Gazette (December 2, 2026)

- **Inspector Carlo has arrived in Aldoria.** You'll find him in the Gazette's office, next to the archive. He comes from Andorra, the tropical city across the sea to the south, and he's hunting the Montalbo Butcher, as the papers call him.
- Eight questions tell the case. There are eleven victims, and every one of them had committed crimes: a moneylender, a smuggler, a corrupt judge. The Andorra fishermen found their remains at the bottom of the sea, shut in canvas sacks tied with ship's rope. A month ago an identical sack ended up in the nets at the Port of Aldoria. He gives the answers himself, in the box at the top, like the legends of Act I.

---

## 8.19.3 — The man without form (December 2, 2026)

- **The man from Tolomino's diary has a body, almost.** He came out of the switched-off portal, he has walked through the multiverse, and the Cult of the Eye follows him. He has no form of his own: a body of void with stars inside and a crack of light on the chest, rippling all the time and crumbling into cubes that fall and come back. He wears pieces of other worlds: a knight's arm, the sleeve of a modern padded jacket, a scrap of a mage's cloak. His face changes every few moments: a gold mask, half a skull, a turned-up collar. The ring of worlds spins around him, eight cubes of eight colours, and the top of his head comes undone upwards. He's taller than the hero.
- He has his name and three lines, in Italian and English. Like Inspector Carlo, he's ready but not in any zone yet: he'll join the story later.
- For developers: `src/storia/8zzzzzz_senzaforma.js` (12 phases worked out once); to place him in a zone, `N2('senzaforma',x,y)` in the generator.

---

## 8.19.2 — Inspector Carlo, and "What's new" without stray marks (December 2, 2026)

- **A new character, waiting in the wings.** Inspector Carlo has his own model: a long beige trench coat, white shirt and dark tie, a gold badge round his neck, a black notebook and a blue pen in hand, grey hair at the sides and a greying beard. He has his name and three lines, in Italian and English, but he isn't in any zone yet: he'll join the story later.
- For developers: `src/storia/8zzzzzz_carlo.js`; to place him in a zone, `N2('carlo',x,y)` in the generator.
- The "What's new" screen showed some stray lines of code-like marks (`<<<<<<<`, `=======`, `>>>>>>>`) between version 8.18.0 and version 8.17.2, left over when two lines of work were joined. They're gone, and both sets of notes are there in full.
- The version shown at the top of the README is right again.

---

## 8.19.1 — No more parts passing through each other (December 2, 2026)

- **Model parts no longer pass through each other.** Two blocks that went into each other (the belt into the body, the blade into the arm during a strike, the trim into the pauldron, the shield on the arm, the crest into the helmet) were drawn in the wrong order: one went through the other, or covered it completely and it vanished. Now, before drawing them, the shared part is taken away from one of the two (it can't be seen anyway): what's left are blocks that only touch, and the order always comes out right.
- It applies to everything with a model: the hero and their gear, the city's characters, monsters, horses, the cutscene extras. Details that used to vanish show again: belts, gold trims, crests on the chest, the eyes of wolves and rats, the mummies' bandages.
- The cuts are worked out once per pose and kept aside, so the game doesn't slow down. With the "Low" graphics preset everything stays as before.
- For developers: `isoSplit()` and the `ISOC` cache in `src/base/8_main0_attivita.js`; `node tools/prova_armeria.js` also checks that no part is left inside another and how fast drawing is.

---

## 8.19.0 — The armoury (December 2, 2026)

- **Twelve new weapons**, each with its own voxel model and its own moves: a chain of three strikes and a charged strike.
  - **Katana**: Iaido, Return Cut, Wind Blade (bleeding); charged: Lightning Step.
  - **Scimitar**: Crescent, Curved Backhand, Desert Spin; charged: Sand Vortex (slows).
  - **Morning star**: strikes that make enemies bleed and the Bonebreaker (stuns and breaks armor); charged: Rain of Spikes.
  - **Flail**: long-reaching Lash and Chain Backhand, the Windmill all around; charged: Spinning Chain.
  - **Halberd**: Pole Thrust, Pole Slash, the wide Halberd Reap; charged: Overhead Strike, with a leap.
  - **Greatsword**: two-handed slashes and the Giant's Blow (stuns); charged: Steel Wheel.
  - **Rapier**: now a weapon of its own, with Thrust, Double Thrust and Deadly Lunge; charged: Flèche, a dash forward.
  - **Double axe**: Double Cut, Axe Whirl; charged: Berserker Leap.
  - **War hammer**: the heaviest, with the Shieldbreaker; charged: Shockwave (long stun).
  - **Rune staff**: rune bolts, the Rune Chain over three enemies; charged: Rune Circle.
  - **Dragon lance**: Dragon's Bite, Claw, Dragon's Tail; charged: Fire Breath.
  - **Glaive**: long slashes and the Hook, which pulls the enemy towards you; charged: Reaper (drains life).
- **The faction armors and helmets**: Aldoria's Guard (tabard and barbute), the Merchants' Guild (coat and feathered hat), the Arcane College (gown and pointed hat), the Temple (surcoat and great helm), the Fields (vest and straw hat), the Harbour Brotherhood (coat and tricorne), the Cult of the Eye (robe and hood) and the Black Legion (hauberk and horned helm). They have the faction's colours; the rarity shows in the gem. Hats show the hair underneath.
- **Six new shields**: tower, round, spiked, heraldic, dragon and crystal.
- They drop as loot like every other item, with their own backpack icons and their own models on the ground. Same style as the classic models: a few big blocks.
- For developers: `src/base/78b_armeria.js` (models, names, icons) and `src/combattimento/8zzzzzzb_mosse.js` (moves); `node tools/prova_armeria.js` tests it all. Chimeras keep the classic types.

---

## 8.18.3 — The Gazette sign (December 2, 2026)

- The Gazette sign now sits on the edge of the roof, above the door, on two posts: before it was halfway up the wall and the building partly covered it.

---

## 8.18.2 — The Aldoria Gazette office (December 2, 2026)

- **The Gazette office.** The empty building at the bottom left of the city (by the walls on the river) is now the newspaper's office, with its sign above the door. Inside: desks, the printing press, stacks of paper, the archives and Tito, the editor.
- **Fifteen old issues of the Gazette**, scattered around the office, tell the history of Aldoria from the first issue (Year 312 of the Crown): the mill, the lighthouse, the Library, the constellation of the Eye, Tolomino and his disappearance, the legend of the Founders, the bell without a bell-ringer, Aldric's coronation, the official version of the night of fire, the Lich King, those who return from the Void, the black candles and the vanished carts. Each has a newspaper-style picture. Read them all: 1000 gold. They can be reread from the Journal (K).
- **The true ending's Gazette** has a photo of Aldric in his cell.
- Developer panel: the "📖 Act I" tab has "The Gazette office".

---

## 8.18.1 — Malakar returns to the story (December 2, 2026)

- **The shard cutscenes play in every game.** A cutscene seen once never played again, in any game: starting the Story over, the memories of Aldric and Malakar were gone. Now in the Story every game has its own list.
- **Aldric explains why he hunts his brother**: he believes Malakar gave in to the darkness and shattered the Crown to take its power. You can ask the King (and the Moreau) about Malakar.
- **Malakar warns the hero**: three new cutscenes, at the end of chapters 2, 4 and 6 (at the Temple, in the Peaks, at the harbour).
- **Act I dialogues look like the rest of the game**: portrait, name, typewriter, one page at a time with "Continue". The legend questions are in the character's "Questions" list, and the character speaks the answer.
- **The Palace of Tolomino is a real building**: from outside a large ruined palace with a caved-in roof and boarded windows; inside dull colours, wrecked machines, rubble, cobwebs, scattered papers and the dead portal. The exit leads back to Old Aldoria (it used to lead to town).
- The arrival cutscene no longer shows two Chamberlains.

---

## 8.18.0 — Act I · The Voices of Aldoria (December 2, 2026)

**The Story starts over.** Story games from before 8.18 can no longer be continued: opening one starts a new game, with a notice. The Crown splinters, Tomorrow and your Studio worlds are kept.

- **Seven chapters before the Lich King.** After the oath the Story is no longer "go and fetch six splinters": each dungeon opens when you finish the chapter before it, with the people of the city. The Southern Road (Chamberlain Orsino and Captain Marcus, vanishing carts, goblins paid with Aldorian coins) → The Bells of the Night (Priestess Lia, the cemetery vigil, the Moreau, Old Ada) → The Stars of Khem (Astronomer Tolomeo, Archivist Oreste and the "reordered" registers, the astrolabe) → Those Who Return from the Void (Veteran Bruno and his son Livio, Ilva) → The Thinking Metal (Ettore, Borin, the cogwheel that moves by itself and the name of Tolomino) → The Ballad of the Founders (Viola, Anselmo's darkened lighthouse, Admiral Corvo) → The Reforged Crown (the Chamberlain wants the splinters; Aldric's last story).
- **The three legends.** Aldric, the Moreau, Ada, Oreste, Tolomeo and Bruno answer new questions: the Chamberlain's cult of the Eye ("street rumours"), the Void ("nonsense, right?") and the war of the Founders, who built the Crown.
- **The Cult of the Eye is watching you.** In every chapter a hooded figure watches you from afar and vanishes, or leaves something behind: a black candle with a note, torn pages, black wax on the lighthouse.
- **The Palace of Tolomino**, in Old Aldoria: the inventor of Eldorian technology. Six secrets tell of his machines, the portal and how the cult found a way to change history, with a man who has no name.
- **The secret phase.** In the battle against the Abomination, at phase 4, the Chamberlain and five cult members come in. When the cult falls the Abomination devours Orsino alive and, after the heart, rises again with his face: the Chamberlain of the Eye. Only Orsino's robe remains.
- **The true ending rewritten and the Aldoria Gazette.** Aldric is arrested alone; the Chamberlain is nowhere to be found. After the arrest you read the newspaper's front page: the charges against the King and the other news of the city. It can be read again from the Journal (K).
- **Developer panel:** the "📖 Act I" tab to pick and finish steps, open and close dungeons, trigger the apparitions, go to the palace, start from the secret phase and read the Gazette. The labels of the seventh heart and the truth are fixed.
- For developers: `docs/STORIA.md` is the story timeline; `node tools/prova_atto1.js` tests all of Act I.

---

## 8.17.2 — Voxelia on itch.io, updated by itself (December 2, 2026)

- **Every new version reaches the itch.io page by itself** ([voxeliagame.itch.io/voxelia](https://voxeliagame.itch.io/voxelia)): a GitHub workflow uploads the browser version and the desktop client for Windows and Linux with itch.io's own tool (butler), only when something changed, marked with the version number.
- **Multiplayer in the itch.io browser version.** On itch.io the game runs on an itch.io address, so it used to look for the multiplayer server there. The itch.io version now knows the address of the online server and plays with everyone else (same rooms as the website and the desktop client). The game served by your own server still connects to that server, as before.

---

## 8.17.1 — The left stick always works (December 1, 2026)

- **Fixed: the left stick could stay dead for the whole game.** The browser only shows a controller after its first input, and the game took the very first position of each stick as its resting position. If you woke the controller by pushing the left stick (very common with the Nintendo Switch Pro Controller), the game thought "pushed all the way" was the stick at rest, and the stick did nothing until you reloaded the page. It happened with every kind of controller; pressing a button first worked. Now the sticks of standard controllers always rest at the centre, and on generic controllers only the extra axes (triggers read as axes) learn their resting position, correcting themselves if they were wrong.
- **Two controllers at once** (for example the virtual controller Steam adds next to the real one): pressing a button always switches to that controller, and moving a stick switches to it when the other one is still. Before, the stick of the second controller could be ignored.
- **Test the sticks** in Settings → Controls → Controller: two circles show where each stick is and turn gold when the hero would move, with the raw values of every axis underneath, to check a controller at a glance.

---

## 8.17.0 — Play with a controller, and your own keys (December 1, 2026)

- **Any controller works.** Xbox, PlayStation, Nintendo Switch Pro and generic ones, over USB or Bluetooth, even those without a standard layout (their buttons are numbered and the D-pad can be a "hat"). Plug it in and press a button: a notice tells you it's connected.
- **Playing.** The left stick moves the hero in the direction you push it on screen (in 3D too, following the camera); the right stick turns the camera in 3D and zooms in 2D. A/✕ strikes (held down: the charged strike), B/○ dodges, X/□ interacts, Y/△ lunges, the shoulder buttons and triggers are the four skills, the D-pad gives the potion, the quick menu, the backpack and the quests, View/Create the map, Menu/Options the pause, L3 the horse and R3 the 3D view. Fishing, the ship, digging and duels work by holding the button, as with the keyboard. You feel a vibration when you're hit.
- **Menus with the controller.** In the main menu, windows, dialogues, settings, the map and the pause a gold frame shows the chosen button: move it with the stick or the D-pad, A presses it, B goes back, the right stick scrolls. Sliders and drop-down lists change with left and right. The frame only sees the window on top, and disappears as soon as you move the mouse. The "quick menu" puts the frame on the action wheel, to open every window without a mouse.
- **Every button can be changed.** Settings → Controls → Controller lists every action with its button, with the right symbols for your controller (A/B/X/Y, ✕/○/□/△ or B/A/Y/X, or numbers). Press "Change" and then the button: if another action had it, the two swap. The buttons light up there when you press them, an easy way to try them. Also: symbols by hand, stick dead zone, camera speed, inverted camera, swapped sticks, vibration on or off, and resetting the controller. Each kind of controller keeps its own buttons.
- **Your own keyboard keys.** Settings → Controls → Keyboard does the same for the keyboard: every action (moving, combat, the world, the windows) with its key, "Change" and then the key, swaps when a key is taken, changed keys in gold and "Reset the keyboard". The wheel key is in the same list now. Esc always pauses and closes. Chat, the Studio editor and menus still get the real keys.
- The controls list in the main menu mentions the controller, and the README has the controller table.

---

## 8.16.1 — VR: smoother over long sessions (December 1, 2026)

- **Fewer dropped frames in the headset.** The HTML interface (HUD, windows, menus) is "photographed" several times a second to show it on the panels in VR, and every photo carried the page's whole style sheet: over 2,000 rules, about 239 kB, almost all for closed windows and icons not on screen. Now each photo only carries the rules that can apply to what's on screen (about 20 kB): the photo costs a third less to prepare, a lot less to redraw, and the windows look exactly the same, pixel for pixel.
- **Less garbage, fewer pauses.** In the simulated headset, over a 15-minute session through 15 zones, the memory used by the page swung up to 209 MB and back (every swing is a pause to clean up); now it stays under 90 MB.
- **Things that grew without limit.** The colours of the 3D world were remembered forever (from about 350 to over 1,200 in 15 minutes, and they kept growing); the pieces of world you walked past stayed in the graphics card's memory until you changed zone. Now both are limited: far-away pieces are freed and rebuilt when you come back.
- **Less work per frame in first person.** The game's flat canvas, which isn't shown in first person, was still uploaded to the graphics card at every frame; the floating names and health bars were redrawn 15 times a second even when nothing changed; characters behind you were prepared even though you can't see them; the interface under your gaze (health, coins, clock) is now refreshed 5 times a second instead of up to 11. Windows you open still refresh as quickly as before.
- **Result.** Same 7-minute route in the simulated headset: frames over 11 ms (the ones the Quest 3 risks dropping at 72 Hz) from 4.5–6.6% to about 2%, and the slowest 5% of frames from 11–12 ms to under 9 ms. The interface under your gaze takes 20% fewer photos.
- Nothing changes outside VR.
## 8.16.0 — Performance data with Glitchless (December 1, 2026)

- **The game can now tell us how it runs for you.** Played from a website (the server, itch.io), Voxelia sends anonymous performance data to [Glitchless](https://www.glitchless.gg), a monitoring service for games: how smoothly it runs (frame times, stutters and what was on screen when they happened), errors, and what happens in play, so we can see where the game stutters, what breaks and which dungeons are too hard.
- **What it sends, in the game's own words.** The mode, difficulty and view (2D, 3D or VR), the language and graphics preset, the zone you're in, each dungeon as a run (started, finished, failed or left, with the floors reached), defeats with a short cause, bosses beaten, enemies defeated (counted, not one by one), story steps and hero levels. In multiplayer: the ping measured by the server and dropped connections; the room code is hashed before it leaves.
- **What it never sends.** No player ID, no position on the map, no hero names, chat or personal data. The device is described roughly: browser, system, screen size and a rough GPU tier. Opened as a file from your computer, the game sends nothing at all.
- **You can turn it off.** Settings → Performance → "Share anonymous performance data". Off stops everything at once, and it stays off on your next visits too.
- For developers: the code is in `src/telemetria/` (the Glitchless web SDK 0.9.0, MIT licence, is included in the game file, so nothing is downloaded from elsewhere). `?nogd=1` in the address turns it off completely, `?gldev=1` shows the Glitchless overlay (`` ` `` key) and the WebMCP tools for coding agents. Automated tests are marked as synthetic and stay out of the player numbers.

---

## 8.15.7 — A new icon: the hero with the sword raised (November 27, 2026)

- **The game has a new icon.** The yellow and green cube in the browser tab is gone: in its place there's the hero with the default look (brown hair, blue tunic) raising the starting sword to the sky, with a burst of light at the tip, on a night-blue background with a gold frame. It's drawn with the game's own hero model, the same one you see when you play.
- **Everywhere.** The browser tab, the icon you get when you add the game to your phone's home screen, and the admin panel's tab. The full-size picture is in `docs/icona.png`.

---

## 8.15.6 — Maintenance: Tomorrow's contracts and names in English (November 26, 2026)

- **The contract board in English.** In the Open World and in Tomorrow, titles, steps, directions, relics, trophies and patrons stayed half in Italian ("Elimina Morva Sette Cicatrici · Meadows of Erethas (Goblin Arciere delle Ceneri, Campione: evocatore) · 2 regioni a sud-est"). Now it reads "Eliminate Morva Seven Scars · Meadows of Erethas (Goblin Archer of Ashes, Champion: summoner) · 2 regions to the south-east", and likewise "Bounty on…", "Recover the Codex of the First King · Crypt of Veyogor · floor 2", "Banner of Kroll Brokenfang", "The Keeper Guido". Out of 800 test contracts, nothing is left in Italian.
- **Tomorrow's names in English.** The regions' monsters ("Bandito delle Rovine" → "Bandit of the Ruins"), their leaders ("Re dei Goblin Itherax" → "Goblin King Itherax"), the dungeons ("Grotte di Aurolith" → "Caves of Aurolith") and the villagers ("Fabbro Bruno" → "Bruno the Smith", "Mercante ambulante Dino" → "Dino the Traveling Merchant") stayed in Italian, above their heads and in the texts.
- **Chimera items in English.** The names born from Borin's fusion ("Pugnale-falce della Chimera") now read "Dagger-scythe of the Chimera"; one epithet ("dell'Innesto") had no translation either.
- **Commissions in Italian.** The commission text said "il artiglio", "il amuleto" and "il zanna": now "l'artiglio", "l'amuleto" and "la zanna". Contracts already taken stay as they are.
- **Admin panel.** In English the world time read "Day 1, ore 08:10": now "Day 1, at 08:10".
- In Italian nothing else changes.

## 8.15.5 — Maintenance: the world events in English (November 25, 2026)

- **World events in the quarters.** In English, when a dragon, a meteor or a rare merchant came to East Aldoria or North Aldoria, the notice and the sign at the top of the screen stayed half in Italian ("☄ A meteor fell on Aldoria Est · Fields and Crafts · 11:01", "🐉 A dragon attacks Aldoria Nord · Quartiere Nobile · 11:01"): the quarter's name contains a "·" and was split in two. Now they read "☄ A meteor fell on East Aldoria · Fields and Trades · 11:01" and "North Aldoria · Noble Quarter".
- **Fields and Trades.** A few messages (the server's, the admin panel's and a treasure hint) called the quarter "Fields and Crafts": now it's always "Fields and Trades", as on the map.
- In Italian nothing changes.

## 8.15.4 — Maintenance: the Voxeliaverse's creatures and chests (November 24, 2026)

- **Creatures and chests out of reach in the realities.** In realities with canyons and spires, a creature or a chest sometimes appeared in a hollow closed off by rocks: the chest couldn't be opened and the creature couldn't be hit (out of 400 realities tried, 38 creatures and 10 chests). Now they appear only where you can walk to from the center of the island. The realities' shape, their names and saved realities don't change, and there are as many creatures as before.
- **For developers.** "Test all zones" in the developer panel always reported Aldoria East's Fields (cows and sheep "not reachable"): the large pasture is closed on purpose. Now grazing animals don't count, as already in the check the game makes when it builds the zones.

## 8.15.3 — Maintenance: the notes and inscriptions in English (November 21, 2026)

- **The Eye's doors.** In English, the stone door under Old Aldoria and the door of the Eye in the castle crypt stayed in Italian ("Una lastra di pietra nera, liscia come vetro…", "Sotto, incise in lettere antiche:", "«La verità sarà nei tuoi occhi, a tempo debito.»"). These texts go to a new line in the middle, and the English sentences ending with ” weren't split like the Italian ones ending with », so the lines couldn't be found. Now the sentences are split after ” too, and the lines that stop on a colon have their own translation.
- **The signed notes.** The castle's secret notes signed under the text ("«…» — M.", "— Il Ciambellano") showed the last sentence in Italian ("…Evacuate the quarter, I beg you. Se non mi ascolterai, la spezzerò io stesso.”") and the Chamberlain's signature untranslated. Now quote and signature are translated line by line.
- **The texts with a part that changes at the end** (the seventh heart of the Crown, the Crown Reunited ending) are now also split sentence by sentence, and a sentence quoted between «» is found without the quote marks too: the Council's minutes ("«Il Consiglio approva all'unanimità…»") are now all in English.
- **The Eldorian grammar and the cell wall.** The lines "«turmsi» — il re", "«lahig» — nasconde", "«uoi» — ciò che sta sotto" now read "“turmsi” — the king", "“lahig” — hides", "“uoi” — what lies beneath".
- **Voxelia Studio's example world.** The Flowermead sign's last lines ("Al Municipio: la Sindaca Ortensia.", "(Si raccomanda di non dare da mangiare agli slime.)") are now in English.
- In Italian nothing changes.

## 8.15.2 — Maintenance: the dungeon cycle, the notices in English and the developer panel (November 20, 2026)

- **"Cycle NaN".** The message "Dungeon complete! Next time you enter it will be reborn, stronger (cycle …)" appears about three seconds after the boss falls: if by then you were already in another zone (after Malakar, or in Act II, where the story takes you to the castle) it read "cycle NaN". Now the number is taken when the boss falls.
- **The notices with a symbol, in English.** With cutscene effects turned off, the notices whose title starts with a symbol kept the title in Italian ("🌙 Una notte pericolosa — With the Kingdom Threat…", and so "🏠 La tua casa", "🥚 Un uovo misterioso", "⛏ La miniera" and the others). Now title and text are both in English.
- **Tomorrow's regions in English.** The names of the regions read half in Italian ("Boschi di Thalagor", "Prati di Orgor"): now "Woods of Thalagor", "Meadows of Orgor", "Dunes of…", "Peaks of…", "Ash wastes of…".
- **The 3D view.** The descriptions for screen readers of the two buttons that turn the camera stayed in Italian: now "Turn the camera left/right".
- **For developers.** After playing Tomorrow, the developer panel of a Story game also listed the Tomorrow regions already visited (more than 200): they can't be loaded without a Tomorrow hero, so teleporting there and "Test all zones" ended in an error ("Cannot read properties of undefined (reading 'ch')"). Now they're listed only in Tomorrow. `tools/prova.js` now also fails when a zone of the test throws an error, not only when it writes one in the console.
- In Italian only the first and the last points change.

## 8.15.1 — Maintenance: the Crown's gems, the field battle and the Essences in English (November 19, 2026)

- **The Crown's gems.** With cutscene effects turned off, the notice of a splinter found came out half in Italian ("Rubino della Corona — Splinters gathered: 1/6…"): "Ruby/Diamond/Emerald/Amethyst/Topaz of the Crown" and the whole sentence were missing. Now it reads "Ruby of the Crown — Splinters gathered: 1/6 · see them in the Crown Album".
- **The gem buttons in the menu.** The tooltip over the Emerald, the Amethyst, the Diamond and the seventh gem stayed in Italian ("Ametista: Parco giochi", "Senza colore: Dietro la Corona"): now "Amethyst: Playground", "Colorless: Behind the Crown" and so on.
- **Ryan's field battle.** The tooltip over the troop buttons ("Arcieri: Tirano da lontano…"), the white flag ("Abbandona la battaglia") and the "rifornimenti" label stayed in Italian although names and descriptions were translated.
- **The Essences.** The tooltip over each Essence in the backpack ("Essenza di fuoco") now reads "Fire essence", for all nine elements.
- **For developers.** In `tools/prova.js` the Kingdom Threat step sometimes failed by chance ("mosse nuove mancanti"): an enemy's charge starts only 55% of the time, and in the test's 50 seconds there could be a single chance. Now during the test the wait between charges is reset until a charge has been seen (14 runs out of 14 passed; before, 3 out of 6 failed). The game doesn't change.
- In Italian nothing changes.

## 8.15 — The Voxeliaverse in the normal game (November 17, 2026)

- **The room behind the Crown is a zone of the game.** You enter it as before from the menu's Crown (the seventh gem) or right after the seventh fragment's cutscene, but now it's a room like those of Aldoria: the isometric view (or the game's 3D view), the Story hero moving with a click or the keyboard. Inside there are the fireplace with the armchair and the rug, the library up to the ceiling with the ladder and the glowing books, the round window with the stars, the seventh fragment on its pedestal, the table with the open book (a note from Vael), the candles and the door that takes you back to the menu.
- **The realities are zones of the game.** Each reality is an island floating in the sky, generated from its number as before, in the game's graphics: scattered hills, rock terraces, craters full of liquid, very tall spires or canyons with ridges; trees, crystals, giant mushrooms, corals or boulders in the reality's colors; the still sea, the sky by day, at sunset, at night or with a sun of another color. You fight with the game's combat (action or classic), with your weapons, potions and the map.
- **The creatures** still have completely random names and their reality's colors: the leaping ball, the charging beast, the giant, the eye that shoots from afar; the guardian is a real boss, with its bar and its ground slam. They grow with the hero's level and the reality's danger.
- **The mystery stays the same.** Three obelisks with a beam of light, each guarded by its creatures; once the three signs are read the guardian wakes, and behind it is the Heart (gold for the hero). After the guardian the reality can be saved and found again as it was; the purple door asks before you leave without saving. If you die in a reality you wake in the room, without losing anything. Paths from the center to the door and the signs (with bridges over the liquid) mean you can always reach everything.
- **The separate 3D engine is gone** (`src/voxeliaverse/8zzzzv_motore.js`): the realities' gravity no longer exists (in the isometric view you don't jump). Realities already saved in the library remain, with the same name.
- **For developers.** `8zzzzw_stanza.js` and `8zzzzx_realta.js` rewritten for the game's engine (zones `vx2stanza` and `vxr:<seed>`). The Voxeliaverse step of `tools/prova.js` enters from the Crown, tests the room and the library, checks that in one reality per land shape the signs and the Heart can be reached, then reads the signs, defeats the guardian, saves, takes the Heart, goes back, dies and forgets.

## 8.14 — Cutscenes in the classic style, the prologue remade and the test game (November 17, 2026)

- **The drawn-scene filter is gone.** Cutscenes no longer go through the pixel-art picture with the white text box and the "blips": they play full screen, in the game's voxel graphics, with the cinema bars and the text below. The option in the settings is gone.
- **The color washes are gone.** No more sepia on memories or purple halo on visions: a scene's light is that of its place and time.
- **The prologue shot again from scratch.** Eleven new scenes and a new text, all in the game's real places and with its characters: Aldoria's square in the morning, the First King and the Crown of Voxel in the throne room, the two brothers as children, Malakar at night before the Crown, the flight from the old quarter on the night of the fog, the six splinters crossing the sky above the castle and falling in the woods, in the sands of Khem and among the ice, the walled-up gate, and the hero arriving in the city by the southern road. The music is still the prologue's three tracks.
- **No references to other games.** Removed the two Voxelia Dimension cutscenes (the mode has been gone since 8.4) and the title phrase that quoted another game.
- **🧪 Test game in the developer panel.** A new tab, the first one: choose the difficulty, level, gold, potions, story phase, shards already found, the legendary weapon, invincibility, the combat (action or classic) and the starting zone, and start. Three ready-made starts: "New hero", "Mid story", "End of the game". It's a separate game: it isn't saved and doesn't touch the real save. With the test running, from the same tab you can heal the hero, change zone, start again with the same choices or close it.
- **For developers.** Removed `src/sistemi/8zzs_disegnate.js`; the new file is `src/storia/8zzzzzs_filmati814.js`. The other story cutscenes still have their previous scenes (without the filter and the washes): they will be shot again in the following updates.

## 8.13 — More reactive combat: it moves, you can feel it, and enemies warn you (November 16, 2026)

Action combat responds at once, you can see it move and feel when a blow connects; and enemies no longer strike without warning. Weapons, moves and damage are the same as before.

- **Presses are never lost.** Before, pressing during the first third of a move didn't count: anyone pressing quickly felt the game wasn't responding. Now a press at any point books the next move.
- **The blow lands earlier.** At about a third of the move instead of halfway (with the sword after 0.12 seconds instead of 0.17); heavy weapons stay a bit slower.
- **The tail of the move is skipped.** Once the blow has landed, if you've already pressed the next move starts at once; if you move, you walk. With the sword, hits in 1.6 seconds go from 5 to 6.
- **The perfect strike needs the right moment.** The +30% comes if you press after the blow has landed; mashing no longer gives it (before, it came almost by itself).
- **The roll starts as soon as you press Shift**, not when you release it; keep holding it and you run as before.
- **The lunge.** With every blow the hero takes a real, smooth step forward (before it was a jump of a few pixels), longer on the third blow; he stops in front of the enemy instead of passing through it.
- **You can feel the blow.** When it connects the game freezes for a few hundredths of a second (longer on the third blow and strong blows), the enemy turns white and slides back (before it jumped), sparks fly the way of the blow and the view gives a small jolt; the roll and the lunge raise dust.
- **The third blow of the chain makes normal enemies stagger** for a moment (bosses don't).
- **Always facing the enemy.** In combat the hero looks at the enemy he's fighting even while walking sideways or backwards: the one locked with Tab; otherwise the last one he hit or the one attacking him (even from behind); otherwise the nearest one on him. While striking he looks where the blow goes, while rolling or running he looks where he's going.
- **Enemies warn before striking.** Before, an enemy did damage the very instant it decided to strike, and dodging was pure luck. Now it stops, a red "!" appears above it and a red circle on the ground fills up in half a second (a bit less for bosses): when it's full it strikes. If you've left the circle it misses, if you're rolling you dodge it. The rhythm of its attacks stays the same, and an enemy that staggers loses the attack it was preparing.
- **Perfect dodge and counterattack.** If the roll starts at the very last moment (less than three tenths of a second before the blow) time slows down for a moment and your next blow is a counterattack with twice the strength.
- It all applies to action combat; anyone who chose classic combat in the settings finds it as it was. The effects (freeze, slow motion, jolt) follow the cinematic effects option.
- **For developers.** The new file `src/combattimento/8zzzzzr_reattivo.js`; in `src/base/5_game.js` a nearby enemy's blow goes through `rxWind()`. `tools/prova.js` has a new step that tests the chain, the roll, facing the enemy, the warning, the perfect dodge and the counterattack.

## 8.12.3 — Maintenance: Master Dino, the smith's goods and other texts in English (November 16, 2026)

- **Master Dino's techniques.** In his window the description of the four techniques (Dragon Palm, Tornado Kick, Shadow Step, Tiger Breath) stayed in Italian, in capitals, even though the translation was there: the line is shown between «», and the language engine couldn't find it with the quotes. Now a line between «» whose text has a translation is shown in English between “ ”.
- **Borin's daily goods.** The sets in the smith's window ("Spada del Grifone", "Elmo dell'Orso (epico)"…) had Italian names: now they're "Griffin Sword", "Bear Helmet (epic)" and so on, for all nine sets and the four pieces, also in the backpack once bought.
- **The Crafts Workshop hints.** The tooltip over each ingredient ("Wheat: Aldoria's Fields (east), or at the Market stall") stayed in Italian although both parts were translated.
- **Smaller texts:** the Dog's and the Penguin's descriptions in the Pet Shop ("Trova monete e, a volte, an item"), "From days passed (0 giorni)" in the Kingdom Threat window, and the labels of the Crown's gem buttons for screen readers ("Previous gem", "Next gem").
- In Italian nothing changes.

---

## 8.12.2 — Maintenance: item names and characters in English (November 15, 2026)

- **Weapons and armor found in the world have English names.** Steel, Rune and Dragon gear (every rare, epic and legendary item found at random) kept its Italian name in English: "Pugnale delle Rune", "Cotta di maglia d'Acciaio". Now it's "Rune Dagger", "Steel Chainmail", "Dragon Sword", in the backpack, the shops and the messages ("Collected: Rune Dagger +2").
- **Upgraded items too.** A name followed by its upgrade or mastery ("Sword +2", "Troll's Club +1 ★3") stayed in Italian even for common items: now it's translated, with the number kept.
- **The comparison in the backpack.** The line "Compared to …" under an item, with the attack, defense and HP differences, and the tooltip of the backpack bar ("3 of 24 items") were in Italian.
- **Ten lines of dialogue** from characters of Aldoria (the Royal Guard, Gerald, the croupier, Stefano the Mad Horse, the archivist and others) had no translation and appeared in Italian.
- **Sentences with an optional ending.** Some texts with a part that is sometimes empty (for example "…and retire them." in the companions window, or "Sold 7 items") stayed in Italian when that part was missing.

---

## 8.12.1 — Maintenance: the admin panel's Rooms tab and log (November 14, 2026)

- **No more "undefined" in the Rooms tab.** The admin panel didn't know the name of the Jade Temple (a dungeon since 7.48): in every room its cycle box was labelled "undefined", and a player inside it was shown as "tempio48@2" in the Players list. Now it says "Jade Temple" like the other dungeons.
- **The log and the floors in English.** With the panel in English, many log lines stayed in Italian or came out half and half ("Anna joined nella stanza prova"): logins, bans, kicks, mutes, announcements, worlds, leaderboard, rooms, plugins and server start. Now they're in English, and so are the dungeon floors in the Players list ("Forgotten Crypt · floor 2") and the cycle boxes' labels for screen readers. In Italian nothing changes.

---

## 8.12 — Voxelia in English, the last stage: Voxelia Studio, the server and the admin panel (November 13, 2026)

The English translation is complete: every part of the game now speaks English by default, and Italian stays one click away in Settings.

- **Voxelia Studio** (about 1,500 texts, in `src/lingua/9f_en_studio.js`): the editor and all its tools, terrains, walls, decorations and buildings, characters with their looks, moves and dialogue, enemies, items, doors, event zones and their actions, quests, variables, the music composer, cutscenes, the world check, the guide, the example world «The Valley of Flowermead», and the community worlds: browser, world pages, reviews, comments, favorites, reports, publishing with previews and video.
- **The server's messages** (about 1,000 texts, in `src/lingua/9g_en_server.js`): what the server and its plugins write to players (joins and leaves, trades, bans, publishing, parties, factions, houses, the flea market, the mayor, tournaments, the treasure hunt, bounties, fishing contests, teleport requests, mail and friends…) is translated when it reaches the game, so the server keeps working the same. System messages in the chat log are translated too; what players write stays as it is.
- **The admin panel** is in English, with a 🌐 button at the bottom right to switch to Italian (the choice stays in that browser). The plugin descriptions and their commands are translated too.
- **The English changelog** now ends with a list of every earlier version, from 1.0 to 8.5, with its title in English; the full notes of those versions stay in Italian in `CHANGELOG.it.md`.
- **Tooltips and hints** on drawing canvases and in text boxes are translated as well, and the "What's new" window has its title and Close button in English.

Still in Italian: the separate web pages of some plugins (the Roll of adventurers, the boss, tournament, speedrun and treasure pages…) and the server's console log, which only the server owner sees.

---

## 8.11 — Voxelia in English, stage 2: Tomorrow, the 3D view and the Voxeliaverse (November 13, 2026)

The third stage of the English translation. About 1,600 new texts, in `src/lingua/9e_en_tomorrow.js`:

- **Tomorrow**: the opening cutscene (the reset of the universe), the contracts with their clients, witnesses and targets, the factions and reputation, the world map, camps, shrines, teleport gems and Travel Stones, the battles for the cities.
- **Your kingdom**: conquest and banners, settlements and the ledger, buildings, the town editor (buildings, roads, walls, decorations, blocks), houses to furnish with their storage, the mine and the historical relics, the barracks and the army, happiness, jobs, taxes and protests, seasons and weather, caravans, player factions with roles and permissions, wars and sieges, the quest board.
- **Unique items**: names, affixes and powers, the stories of where they were forged, the heirlooms of Aldoria.
- **The 3D view and VR**: options, resolution and sharpening, the pause menu, the headset controls.
- **The Voxeliaverse** (8.9), which already spoke English on its own, now also follows the language engine.

Italian and Eldorian don't change. Still to come: Voxelia Studio, and then the server and the older changelog entries.

---

## 8.10 — Voxelia in English, stage 1: the game's systems and combat (November 13, 2026)

The second stage of the English translation (the first, in 8.7, covered menus, interface and Story Mode). About 1,400 new texts, in `src/lingua/9d_en_sistemi.js`:

- **Combat**: the moves of every weapon and their descriptions, charged hits, stamina, target lock, boss phases and weak points, the levers of the dungeons, curses, named legendary weapons and their special moves, elemental infusion, chimera items.
- **Companions and creatures**: taming and the stable, the Breeding Pens, crossbreeding and variants, the Menagerie (upgrade, customize, change shape, retirement, chimera eggs), pets, horses and horse races.
- **Crafts and pastimes**: the Crafts Workshop (cooking, alchemy, forging, tempering, smelting, the recipe book and experiments), the card table with its players, the Discovery Journal, world events (dragons, meteors, the rare merchant), digging and secret caves, the Crown Tower and its blessings, the weekly rankings, photo mode and the gallery, the house with its board and trophy shelf.
- **Everything else in the systems**: the music and the radio, previous versions, exporting and importing a hero, the overwrite warnings, the splash phrases under the title, and the developer panel.

Italian and Eldorian don't change. What's still in Italian (Tomorrow, Voxelia Studio, the drawn graphics, the server) comes with the next stages.

---

## 8.9.2 — Dialogue lines in the right language from the first letter (November 13, 2026)

- **The line is written straight in your language.** In English the dialogue window wrote the line letter by letter in Italian and turned it into English only at the end; in Eldorian every piece already written was translated on its own, so the words changed while the line was being written. Now the whole line is translated before the first letter, and the page's translator no longer touches it.
- **The cursor follows the letters.** The blinking cursor stood at the end of the part of the line not yet shown, often far to the right of the text (in Eldorian even more, because the hidden part was still the Italian one). Now it sits right after the last letter written.

---

## 8.9.1 — Dialogue lines without stray code (November 13, 2026)

- **The characters' lines no longer show `<span>`.** Since 8.8 every line in the dialogue window was written with the code around it: `«<span>The Library keeps the pages of Malakar's diary.</span>»`, and in Eldorian `«<ven>…</ven>»` (the Eldorian alphabet translated the code too). The window that writes the line letter by letter now takes the text alone, in Italian, English and Eldorian, for ordinary lines and for the answers to the questions.

---

## 8.9 — The seventh fragment and the Voxeliaverse (November 13, 2026)

The Heart of the Crown no longer ends with a battle: it ends with a door. Behind it there's a new game, made with a new 3D engine, and realities no one has ever counted.

- **💎 The Heart of the Crown, remade.** No more waves and no more boss fight against the Echo: the Echo is now your guide. The Heart is a golden square floating in the void, in a violet fog, with drifting cubes and stones and six walkways toward **six puzzle rooms**, one per splinter: the **Ruby** (fire: seven braziers, lighting one also changes its neighbors), the **Diamond** (truth: three rows of identical bridges, only one per row holds, and the Diamond shows them for a few seconds), the **Emerald** (time: a bridge that comes back in time and crumbles behind you), the **Amethyst** (building: three blocks to place over the void, only one path works), the **Topaz** (travel: six islands and twelve portals) and the **Sapphire** (memory: sequences of 4, 6 and 8 columns).
- **Hard, with help.** Falling into the void takes you back to the room's entrance; after three mistakes in the same room the Echo gives a hint. The puzzles are done once: what you solve stays solved.
- **The seventh fragment.** With the six rooms solved, the Founders' fragment, the one from the legends, opens in the middle: the cutscene "The world comes apart", 20,000 gold, the Reunited Crown and plenty of experience. And then the room behind the Crown.
- **The seventh gem.** On the menu's Crown a colorless gem appears, on the small point between the Diamond and the Ruby: turn the Crown there to enter the room.
- **🧊 A new 3D engine.** The room and the realities aren't the game's 3D view: they're a separate engine, with real voxels in three dimensions (you climb, jump, and there are floors above and below), corner shading, soft shadows from the sun or the moon, up to eight flickering lights, distance fog and glows. The hero is yours, with your gear, in third person: WASD to walk, Space to jump, the mouse to look around, E to use, and on phones a joystick with buttons.
- **The room behind the Crown.** A lit fireplace with the armchair and the rug, a library up to the ceiling with its ladder, a round window where you see the Crown turning among the stars, the seventh fragment on its pedestal and an open book with a note from Vael.
- **🌌 The realities.** Every reality is born from a number, and everything comes from that number: completely random names (the reality, its people, its founder, its creatures, its guardian), an island floating in the void (hills, terraces, craters, spires or canyons, with a still sea or without), trees, crystals, giant mushrooms, corals or boulders, the sky (day, sunset, night or a sun of another color), up to three moons and the gravity (in some you fall slowly, in others everything weighs more). Its nickname comes from what makes it strange: "the reality where you fall slowly", "of the three moons".
- **The fireplace and the library.** The fireplace takes you to an unknown reality, new on every journey and more dangerous; the library has glowing books, each one a reality with its name and its danger, and "Look for another book" always finds more.
- **The mystery.** Three beams of light are the three signs, each guarded by its creatures: once all three are read (they tell the story of that reality's people, and sometimes name Vael or a crown with seven points), the guardian wakes in the middle of the island. Defeat it and take the Heart of the reality: gold for your hero and the reality unveiled. At the top there's always the objective, with a compass and the distance.
- **⚔ Combat.** Click or J to strike with the sword (the hero turns toward the nearest enemy on its own), three hits in a row make the strong one; Shift, Q or right click to roll, and you can't be hit while rolling (hold Shift to run afterwards). Four kinds of creatures: the ball that leaps at you, the charging beast, the giant that crushes the ground, the flying eye that shoots; before they strike they glow or draw a red circle on the ground. The guardian has three attacks (the wide blow, the circles under your feet, the volley) and at half health it calls its kin. Health bars above enemies, hit numbers, green orbs that heal; fall into the void and you're brought back.
- **💾 Saving a reality.** When the guardian falls the game asks whether to save the reality (and asks again at the door if you leave without): it stays at the top of the library and when you go back you find it as you left it, with the signs read and the guardian defeated. Taking the Heart saves it on its own; from the library you can also forget it.
- **Act II fix (8.8):** the chains of the Buried didn't show, because they were drawn with the night lights, which indoor places don't have; now they show.
- **For developers.** New files: `src/corona/8zzzzu_cuore89.js` (the Heart and the seventh fragment) and the `src/voxeliaverse/` folder with `8zzzzv_motore.js` (the engine), `8zzzzw_stanza.js` (the room and the seventh gem) and `8zzzzx_realta.js` (the realities). `tools/prova.js` enters the Heart and checks the rooms, then opens the room behind the Crown and a reality: it strikes, dodges, reads the signs, defeats the guardian, saves the reality and goes back to it.

## 8.8 — Act II rewritten: The Buried City, and the six splinters of the Crown (November 13, 2026)

Act II is no longer "The Lost Constellation": it has been rewritten from scratch, with a new place, new bosses and a longer story, full of dialogue.

- **📜 The story.** After the true ending Aldoria shakes every night, always at the same hour, and the dry well of Old Aldoria caves in on a staircase. King Malakar sends you to his brother Aldric, the deposed King, in the prisons: he knows the Song of Kings, the lullaby handed down to the children of kings, which names a city no book remembers. Beneath the well lies **Eldora**, the city of scribes and builders that existed before Aldoria. There you meet **Oriana**, a cartographer from the Library who came down first, and **Vael**, the last scribe, a ghost who has been writing names on the dust for a thousand years. Vael tells the truth: the Eye hungered for names, and to seal it Aldric the First, then Prefect of the Guard, erased Eldora's names and buried the city with all its people, then built Aldoria on top and called himself the First King.
- **The three Keepers.** Bound to the seal and now awake, each at the bottom of their own dungeon (three floors, new creatures, their own style): **Brunilde, the Bell Founder** (the Bell Foundry: tolls in rings of circles, bronze automatons, armored at half health), **Ysolde, the Queen no one remembers** (the Hanging Gardens: roots under your feet, and twice she splits into mirror copies that vanish at the first hit), **Orsolo, the Keeper of Names** (the Archive of Names: erasures that chase you, and ink shades that protect him until you defeat them). They speak during the fight and, once freed, tell you who they were.
- **The Stone King.** With the three Keepers free the doors of the Buried Palace open. On the throne, Aldric the First speaks to you before the fight; then three phases: cave-ins, the stone crown (immune for a moment, with his guards), and in the last one the Buried of Eldora hold him with chains of light: he slows down and takes 40% more damage.
- **The ending.** A cutscene for the dawn of Eldora, then King Malakar: 18,000 gold, 9,000 experience, the Blade of Memory, the Crown of Eldora, the title "Keeper of Memory" and the **Sapphire**.
- **Dialogue.** Every step has its own scene, and King Malakar, Aldric, Oriana and Vael have new questions that open up as the story goes on (one appears only after you've read all the stones). Every Keeper and the Stone King have their own words before, during and after the fight.
- **Eldora** is a whole city: the square with the faceless statue and the braziers, the Foundry with fallen bells and anvils, the Gardens with moon pools, roots hanging from the stone sky and glowing mushrooms, the colonnaded Archive, the walled Palace, the houses, and Oriana's camp by the stairs. Underground it's always night: you see only the lights of the mushrooms, the braziers and the fire. To come and go there are the well stairs and the Kings' Passage, which leads straight to the castle prisons.
- **The twelve Memory Stones**, scattered around the city, tell Eldora's story in fragments; reading them all gives 3,000 gold, 1,500 experience and the title "Reader of Eldora".
- **💎 The six splinters of the Crown.** The Crown's splinters are now six: the **Sapphire** comes back, the gem broken since 8.4. "It broke when a city was forgotten": it becomes whole again when you finish Act II. On the menu Crown it shows whole from then on and leads to the Story; the Album and the Heart of the Crown count six (the Heart opens with all six).
- **The seventh.** Of a seventh light, colorless, the game speaks only in legends: in the Song of Kings, on an ancient stone in Eldora, in one of Vael's answers, and in a glimmer inside the Heart of the Crown. It doesn't appear anywhere else.
- **Who had played the old Act II** starts this new one from the beginning (an announcement says so); the title "Dawnbringer" stays.
- **Also:** in the questions to the characters, in English, the answers between « » were translated only halfway (the first and last sentences stayed in Italian); now they're translated in full, in the old questions too, and so are the lines the characters say when you approach them.
- **For developers.** Act II's text sits next to its English in `src/storia/8zzzzs_atto2.js` (`T88(italian, english)`), registered by `src/lingua/9c_en_atto2.js`. The developer panel tab "☠ Threat and Act II" has the new steps, the Keepers, the stones, the dungeons and the cutscenes; the Bosses tab has the four new bosses. The automatic test (`tools/prova.js`) plays the new Act II from start to finish, Keepers' phases included, and checks that every text has its English.

## 8.7.2 — The gates, fixed: nothing inside the walls, leaves that swing whole (November 13, 2026)

- **The gates no longer sink into the walls.** The two posts of every gate stood astride two tiles, half inside the towers of the walls; above the opening the walls drew a full stone lintel, and the leaves passed right through it; the decorations of the districts (the hedges of the Noble Quarter, the haystacks of the Fields, the planters of Thalassa, the ash of the Cinder Borough) stood on the line of the walls, inside the wall blocks. Now every gate is built on the tiles: the opening is made of whole tiles and the two pillars stand each in the middle of the wall tile next to the opening (in town, in place of the little towers). The walls draw nothing more in the pillars' tiles or above the opening: the lintel is the gate's own.
- **The pillars.** They take the color of the zone's walls (or of the gate, where the walls are trees or hedges), are one tile wide along the wall and a little thicker than the wall, and carry the crown of the district's gate on top (gold for the nobles, straw for the Fields, coal and embers for the Cinder Borough…).
- **The leaves swing on their hinges.** Before, every plank was a straight block moved along an arc: halfway open the leaf broke into a staircase of loose planks, and fully open it became a comb of planks set crosswise. Now the hinge is on the inner side of the pillar and the leaf is cut into many small pieces that follow its angle: halfway it stays one whole leaf, and open it's a thin leaf resting against the pillar at 90 degrees. Planks, bars, crossbars and iron straps stay in place on the leaf while it turns. In the classic view, the leaf that opens away from you is drawn behind the pillars and the one that comes toward you in front: you no longer see it pass over the pillar.
- **The decorations in front of the pillar.** Hedges, haystacks, planters and ash now stand in front of the pillar, on the district's side, on a free tile that becomes an obstacle (the hero no longer walks through a haystack); where that tile isn't free (a lamp, a house, a person) they're left out.
- **Everywhere.** The seven gates of Aldoria, the gates back to town from the Noble Quarter, the Fields, the Cinder Borough, the Port, the Forest, the Desert and the Peaks, Thalassa and the Emerald Jungle. The chains and padlock of the barred gate stay between the pillars, on the district's side.
- **Voxelia Studio.** The gate you place adapts to the passage you put it in: the opening is its tile plus the free tiles beside it (one per side at most, so 1, 2 or 3 tiles wide) and the pillars go in the tiles just outside, in place of the wall. It no longer sinks into the walls next to it the way the gates did when they were always three tiles wide.
- **For developers.** `gateGeo()` gives the pillars, the opening and the decoration tiles of a gate; `gateFit()` prepares them once per zone (when it loads). The automatic test (`tools/prova.js`) has a new step: in every zone, at five openings, no piece of a gate may end up inside a wall, a house or an object, the leaves never enter the pillars, and the tile in front of the opening stays reachable.

## 8.7.1 — Maintenance: page language, dates and numbers in English (November 12, 2026)

- **The page now says which language it's in.** It always declared itself Italian, even in English: screen readers read the English text with an Italian voice and the browser offered to "translate from Italian" a page that was already in English (and translating it would mix up the game's text). Now it follows the language chosen in Settings.
- **Dates, times and gold in the English format.** In English the dates were still written the Italian way, so "12/11/2026" on the Continue button read as December 11, and "43.210 gold" in the overwrite warning looked like 43 coins. Now in English they follow the browser's format (11/12/2026, 43,210); in Italian nothing changes. This applies to the menu, the overwrite warning, photos, the Album, the Crown, houses, factions, Voxelia Studio and the developer panel.

## 8.7 — Voxelia in English (November 12, 2026)

- **English is the default language.** Anyone opening the game for the first time finds it in English, and anyone who had it in Italian finds it in English once: you can switch back to Italian in Settings → General → Language, and from then on it stays the way you chose.
- **The translation comes in stages.** This first stage translates the menus, the settings, the interface (backpack, quests, journal, shops, windows, messages), Aldoria with its characters and their dialogue, Story Mode with its quests, cutscenes, the true ending and Thalassa, the Crown and the Album. Tomorrow, Voxelia Studio, combat, companions and the other parts come in the next stages: until then some text there stays in Italian.
- **Everything you see gets translated**: the text of windows and buttons, the tooltips that appear when you hover over things, field placeholders, the text drawn on the map (names above heads, signs), browser dialogs and the tab title. Even text the game puts together on the fly ("You defeated Frost Wolf!") is translated in full, names included.
- **What's new in your language.** In English the "What's new" window shows the English changelog (CHANGELOG.md); in Italian the complete changelog as always (now CHANGELOG.it.md).
- **The repository in English.** README.md, the list of previous versions (releases/LEGGIMI.md) and the changelog are in English; the Italian copies are README.it.md and CHANGELOG.it.md.
- **The Kingdom Threat and Act II (8.6) are translated too.**
- **For developers.** The game is still written in Italian: the new `src/lingua/` folder holds the language engine and the translations, one entry per Italian text exactly as it is in the code, with {0}, {1}… in place of the parts that change. The game's logic never sees the translation.

## 8.6 — The Kingdom Threat and the lost constellation (November 12, 2026)

Story Mode gets more demanding as you go on, and after the true ending there's a new chapter.

- **☠ The Kingdom Threat.** A level from 0 (Calm) to 10 (The Twilight), under the clock: tap it to read what each level does. It rises with the **story** (shards, Malakar, the true ending, the stars of Act II) and with the **days** spent with your hero (24 real minutes = one day, up to +4). It applies in the dungeons and open areas of the Story, not in town, interiors, Tomorrow, battles or the arena. On Easy difficulty it rises more slowly. When it goes up a level, an announcement says what changes.
- **Enemies learn new moves**, always telegraphed (dodge them with a roll):
  - from level 1 warriors raise their **guard** (a blue shield above their head: they parry almost everything, but two hits break the guard and leave them stunned with broken armor); archers and mages **back away** if you get close (they don't shoot while moving);
  - from 2 agile beasts **dodge** sideways from some of your hits;
  - from 3 the **charges** (a line of red circles, then the dash) and the **heavy blows** of big enemies (a red circle in front of them);
  - from 4 they attack more often; from 5 archers and mages fire **in a spread**; from 6 guard holds for three hits; from 7 **pack fury** (when an enemy falls, those nearby are enraged for five seconds);
  - at every level enemies have 2% more health and 1.5% more attack.
- **Champions have powers**, written above "★ Champion" (in the 3D view too) and in their name: **Shield** (a blue barrier to break first, recharges once), **Swift**, **Vampire** (near it you lose health and it regains it), **Explosive** (when it falls, get out of the red circle), **Summoner** (at half health it calls two reinforcements). One from level 1, two from 5, three from 9; in exchange they have a little less health and attack than a plain Champion. With the Threat a few more of them appear.
- **Tougher bosses**: the three phases from 7.44 remain, and the Threat adds the **Cross** (four lines of circles around the boss, from level 3, from the second phase), the **Ring** (circles all around you with a single gap, from 5, in the third phase) and the **Last Breath** (from 8: nearly defeated, the boss is immune for a moment and then unleashes Cross and explosion together).
- **🌙 Dangerous nights.** From level 2, at night, in the open areas (forest, desert, peaks, jungle, valley) more creatures come out of the dark, one or two at a time, more and more often.
- **⚔ Invasions.** From level 3, every two game days raiders attack a quarter of Aldoria (Harbor, East Fields or Noble Quarter). Under the clock you can see where and how much time is left (6 game hours). Three waves arrive in the quarter, the last with the Raider Captain (a Champion with powers). Repelled: gold, experience and a rare item. If time runs out the quarter is looted and for one day prices rise by 10%.
- **✦ Act II · The lost constellation**, after the true ending. The nights grow longer and three stars go out in the sky: the Lantern is missing from the charts, the constellation where Aldric the First imprisoned **Morvath, the Last Guardian**. King Malakar → Tolomeo the Astronomer → Stella on the Observatory dome, who opens the **Star Portal** to the **Twilight Valley**, a new area with dead trees, star crystals and rune-carved menhirs. There three new dungeons relight the three stars (you can see them shine again on the Valley's lanterns):
  - **The Well of Dead Stars** (level 18) and **Vesper, the Fallen Star**;
  - **The Eclipse Forge** (level 21) and **the Eclipse Colossus**;
  - **The Garden of the Upturned Moon** (level 24) and **Selene, the Moon Witch**;
  - with the three stars **Morvath's Keep** opens (level 24): at half health Morvath casts the **Eclipse** (the room goes dark and the shadows come).
  Eleven new creatures, four bosses with their unique item, three cutscenes. At the end: 15000 gold, the Dawnbringer's Blade, the Lantern Shield, the title **"Dawnbringer"**, and the Kingdom Threat drops by a level and a half. The chapter is followed in the quest list, with the "!" above whoever you need to find, and in the Chronicle.
- **Developer panel**: the **☠ Threat and Act II** tab (force the Threat, add days, spawn an enemy per role or a Champion with powers, night now, start/win/lose an invasion, every step of Act II, the new dungeons, the cutscenes); the four new bosses also in the 👑 Bosses tab.
- **Tests**: `tools/prova.js` tests the Threat (moves, Champions, bosses, nights, invasions) and Act II from start to finish. `tools/bilancia.js` also plays the new dungeons, and with `MINACCIA=5` it plays with the Threat fixed: the numbers were used to balance moves, powers and creatures.

---

## Earlier versions, in brief

Every version from 1.0 to 8.5, newest first, with its title in English. The full notes for each one are in Italian in [CHANGELOG.it.md](CHANGELOG.it.md); [releases/LEGGIMI.md](releases/LEGGIMI.md) has a one-line English summary of every published build.

- **8.5** — The developer panel tests everything (November 10, 2026)
- **8.4** — Story and Tomorrow at the center (November 10, 2026)
- **8.3.2** — Maintenance: campfires no longer block passages (November 10, 2026)
- **8.3.1** — Maintenance: Tomorrow's Champions and the price line (November 6, 2026)
- **8.3** — Difficulty that grows with you (November 5, 2026)
- **8.2** — Aldoria 3026: beyond the sky (November 5, 2026)
- **8.1** — Order, tests and balance (November 5, 2026)
- **8.0** — The Crown Reunited (November 5, 2026)
- **7.57.1** — Maintenance: Aldoria 3026 quests no longer close by themselves (November 5, 2026)
- **7.57** — Aldoria 3026, the Chronogate and modes that unlock (November 5, 2026)
- **7.56** — Aldoria 2026: the modern city in the Sapphire (November 5, 2026)
- **7.55** — The Menagerie, elements, chimeras and dungeons as another dimension; the Sapphire has shattered (November 5, 2026)
- **7.54.2** — Animals and companions no longer get in the way (November 5, 2026)
- **7.54.1** — The menu fits the window, labels no longer cover windows, the horse faces where you face (November 5, 2026)
- **7.54** — Companions online, in trades and with variants; the Tower out of the way; the hero no longer walks by itself (November 4, 2026)
- **7.53** — General optimization: the game arrives compressed, less dead code, tidier sources, a check before publishing (November 4, 2026)
- **7.52.2** — The left arrow works like the right one (November 4, 2026)
- **7.52.1** — Nightmare heroes keep permanent death (November 4, 2026)
- **7.52** — Exporting and importing the hero (November 4, 2026)
- **7.51** — Thalassa and the jungle remade, glowing signs, running dust, diving and the ship removed, many bugs fixed (November 4, 2026)
- **7.50.1** — Maintenance: the lighthouse tablet, the shipyard counter, loose earth within reach (November 3, 2026)
- **7.50** — Two confirmations before deleting a game (October 30, 2026)
- **7.49.2** — Maintenance: really one meal at a time, the jester explained properly (October 30, 2026)
- **7.49.1** — Maintenance: the Tower without dead ends, the complete list of versions (October 29, 2026)
- **7.49** — The finishing touches: character cards, new models, the real Tower, the Crafts Workshop, a richer Thalassa, livelier animals (October 29, 2026)
- **7.48** — Story and study: choices that change the story, the quest board, the kingdom beyond the sea, the weekly rankings (October 29, 2026)
- **7.47** — Life: crafts, the house, photo mode, animals, cards, crossbreeding (October 29, 2026)
- **7.46** — The world: horses, your ship and the islands, timed events, the discovery journal, diving (October 29, 2026)
- **7.45** — Tomorrow: faction wars, caravans, citizens, weather and seasons, blocks (October 28, 2026)
- **7.44.1** — Maintenance: you leave the Tower in front of the door (October 28, 2026)
- **7.44** — Combat and dungeons: bosses in phases, levers, curses, named weapons, the Tower and the shovel (October 28, 2026)
- **7.43** — Previous versions, to replay (October 28, 2026)
- **7.42.3** — The developer panel, on servers, only for admins (October 28, 2026)
- **7.42.2** — Zero stamina really leaves you out of breath (October 28, 2026)
- **7.42.1** — Clicking a distant enemy makes the hero walk (October 28, 2026)
- **7.42** — The Voxel Crown, drawn scenes and the 3D view fixed (October 27, 2026)
- **7.41.1** — Maintenance: you leave the dungeon next to the entrance (October 27, 2026)
- **7.41** — Everyone sees the same enemies, the city in order and the walls on the border (October 26, 2026)
- **7.40** — The developer panel does everything (October 25, 2026)
- **7.39** — Player factions: building together (October 25, 2026)
- **7.38** — The portal after the boss, music of your choice, detailed maps and the Breeding Pens (October 25, 2026)
- **7.37.1** — Maintenance of the town, the army and your house (October 24, 2026)
- **7.37** — Smoother, and the graphics the way you want (October 23, 2026)
- **7.36** — The Travel Stone (October 23, 2026)
- **7.35** — Wood and the growing city (October 23, 2026)
- **7.34** — Your cities (October 23, 2026)
- **7.33** — Your house and the town walls (October 23, 2026)
- **7.32** — Action combat (October 23, 2026)
- **7.31** — The mines (October 23, 2026)
- **7.30** — The barracks and the army (October 23, 2026)
- **7.29** — The editor with every material (October 23, 2026)
- **7.28** — Running the town (October 23, 2026)
- **7.27.1** — Virtual reality keeps up with the new combat (October 23, 2026)
- **7.27** — The voxel-style 3D view (October 23, 2026)
- **7.26** — The town editor (October 23, 2026)
- **7.25** — The new prologue (October 23, 2026)
- **7.24** — Villages and cities built with sense (October 23, 2026)
- **7.23** — The reset of the universe (October 23, 2026)
- **7.22** — Wars (October 22, 2026)
- **7.21** — Your kingdom (October 22, 2026)
- **7.20** — Taming monsters (October 22, 2026)
- **7.19.1** — The passage between regions (October 22, 2026)
- **7.19** — Weapon moves (October 22, 2026)
- **7.18** — A single world (October 22, 2026)
- **7.17.1** — Tomorrow maintenance (October 22, 2026)
- **7.17** — Tomorrow comes alive (October 22, 2026)
- **7.16** — Tomorrow (October 22, 2026)
- **7.15** — The 3D view (October 22, 2026)
- **7.14** — The Open World and Aldoria's new music (October 22, 2026)
- **7.13.3** — Maintenance: the example plugin's command (October 21, 2026)
- **7.13.2** — Outlines in place and straight axes in VR (October 21, 2026)
- **7.13.1** — Doors can also be crossed in the headset (October 21, 2026)
- **7.13** — Voxelia in virtual reality: Meta Quest 3 (October 20, 2026)
- **7.12.1** — Gatherables in view again (October 20, 2026)
- **7.12** — Bigger biomes, the real Colosseum, the area map and the memory of Old Aldoria (October 15, 2026)
- **7.11.1** — Clickable links in chat (October 14, 2026)
- **7.11** — A harder kingdom, the five-phase Abomination and every cutscene remade (October 14, 2026)
- **7.10** — Real weapons in hand, a tune for every building and a bug hunt (October 13, 2026)
- **7.9.4** — Ryan's battles: you can leave again (October 12, 2026)
- **7.9.3** — Touch controls adapted to every device (October 11, 2026)
- **7.9.2** — Joystick aligned to the finger (October 11, 2026)
- **7.9.1** — Customizable touch controls (October 11, 2026)
- **7.9** — Controls for phones and tablets (October 11, 2026)
- **7.8.2** — Longer server messages (October 10, 2026)
- **7.8.1** — Portal after the boss, answers in dialogue and a single icon for everything (October 10, 2026)
- **7.8** — Voxel icons everywhere and Voxelia-style Community worlds (October 10, 2026)
- **7.7** — Community worlds, story scenes and developer mode (October 9, 2026)
- **7.6** — A more professional Voxelia Studio (October 9, 2026)
- **7.5** — Voxelia Studio (October 9, 2026)
- **7.4.1** — Guidelines in the HUD (October 9, 2026)
- **7.4** — Lighter graphics (October 9, 2026)
- **7.3.2** — Whole characters and the crypt unlocked (October 9, 2026)
- **7.3.1** — Big bug check (October 9, 2026)
- **7.3** — Unique characters, the Filly and the battlefields (October 9, 2026)
- **7.2** — Animations, new enemies and a tougher kingdom (October 8, 2026)
- **7.1** — The true ending (October 8, 2026)
- **7.0** — The living city, the castle's secrets and new music (October 8, 2026)
- **6.10** — New map, zoom and dark theme (October 8, 2026)
- **6.9** — Settings split by category (October 8, 2026)
- **6.8.1** — The cog stops (October 8, 2026)
- **6.8** — Touch-ups to the action wheel (October 8, 2026)
- **6.7** — Server plugins (October 8, 2026)
- **6.6** — Old Aldoria (October 8, 2026)
- **6.5** — The map of Aldoria, dreams and languages (October 8, 2026)
- **6.4** — Storm, hold and martial arts (October 8, 2026)
- **6.3** — Voxelia Dimension (October 7, 2026)
- **6.2** — Weapons that grow, bosses with powers, dungeons with campfires (October 7, 2026)
- **6.1** — Gates that open and the seaweed well (October 7, 2026)
- **6.0** — Unique dungeons, naval battles and the prologue (October 7, 2026)
- **5.3** — Server plugins (October 8, 2026)
- **5.2** — A bigger Aldoria, a hero who turns, unique furniture (October 7, 2026)
- **5.1** — Every building can be explored, the Harbor remade (October 7, 2026)
- **5.0** — The quarters of Aldoria (October 7, 2026)
- **4.7.2** — New start menu (October 7, 2026)
- **4.7.1** — FPS limit and V-Sync (October 7, 2026)
- **4.7** — Day and night, clock, compass, new icons, scenes, hero appearance and custom HUD (October 7, 2026)
- **4.6** — New backpack, WASD, cursor, sky and Ultra graphics (October 7, 2026)
- **4.5** — Dodge, lunge, casino and daily prices (October 7, 2026)
- **4.4** — Admin panel (October 7, 2026)
- **4.3** — Player list and ping (October 7, 2026)
- **4.2** — Player profiles (October 7, 2026)
- **4.1** — Chat log (October 7, 2026)
- **4.0** — Arena, dungeons, city and story (October 7, 2026)
- **3.0** — A server to play from different Wi-Fi networks
- **2.1** — Multiplayer fix
- **2.0** — Multiplayer and animated menu
- **1.0** — First version

