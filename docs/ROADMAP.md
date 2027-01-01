# Roadmap
- [x] Stage 1 Foundation: project, saves, navigation, art and sound pipeline, tests, signed APK
- [x] Stage 2 First playable: title, town, story, formation, battle, rewards, Chapter 1 (8 stages, 2 bosses)
- [x] Automatic combat system: rows, initiative, targeting, effects, passives, bonds, AI, log, ranks
- [ ] Stage 3 RPG systems: done: equipment and sets, enhancing, elite, dungeons, survival, training, Trial Tower, Arena, Hush Maze, festivals, shops, Gold and events, stars, Formation, spirit blades, companions, reincarnation. To do: outfits, titles, achievements
- [ ] Stage 4 World: done: all ten chapters, 400 stages, both endings. To do: changes after the first look
- [ ] Stage 5 Polish: more animation, tutorials, difficulty tuning, performance on real phones
- [ ] Stage 6 Delivery: store-ready AAB, store key, final checks

# Known issues and untested items
- Never run on a real phone or emulator yet: touch feel, speed, heat, notch margins and sound need checking there.
- 64-bit phones only.
- Balance is tuned by simulation, not by people playing. A healer is close to essential on the last boss.
- Elite battles are tested for working, not tuned for difficulty.
- Only the six heroes appear in town; the other 54 fighters do not.
- Names and health bars can overlap when fighters stand close together.
- AAB for Google Play is not set up.

## 0.3.0
New battle animation: 83-frame hero sheets, dashes, blade trails, afterimages, moving camera, auras, and one original signature style per fighter. Not yet tried on a real phone.

## 0.4.0
Ten LR gods with five skills, two passives and their own battlefield effect each. Shrine of Ten (one Prayer to start, one more per stage and dungeon cleared). Five ranks: R, SR, SSR, UR, LR. Saves from before 0.4.0 receive all ten gods once, for testing. Known: the gods are strong enough to make Chapter 1 easy; gods do not appear in town.

## 0.5.0
All 16 fighters' skills redone in parts: hit a row, help a row, set up or set off effects. Eight new effects, 16 teamwork passives, 12 new bonds, teamwork rating and "Works well with" advice, and a recommended team that weighs teamwork. Known: the measured advice is least reliable for two Support fighters judged on their own.

## 0.6.0
All 60 fighters playable. New kits for everyone: one basic attack, one big skill, one passive with any number of rules, several on one trigger. Trial Tower (100 floors), Survival reworked, Bellmark shop, level cap 60. Older saves: levels bought for removed skills are paid back in coins. Tuned by simulation only. Next: Arena and the new Formation screen.
The APK is about 409 MB, most of it battle animation.

## 0.7.0
Gold, earned only by playing, and an Events page: daily login, three Growth Funds, Boss of the Day, Daily Forge, Featured Week, Money Tree, Black Market, Frog Bank. Fighters R to UR are recruited with shards, LR only for 6,000 Gold; Prayers are gone and Bellmarks no longer buy fighters. Five stars per fighter. New Formation screen with dragging and one Vanguard. All events run on the phone's own clock, ignoring any date earlier than the latest seen; setting the clock forward cannot be detected offline. Prices and payouts are starting values, not yet tried over real weeks.

## 0.8.0
Every fighter redrawn in finer detail with new weapons and a darker palette, and every menu repainted as its own place. New: spirit blades (a tenth seat that strikes on its own), 24 companions, equipment sets with icons (equipment never changes how a fighter looks), reincarnation for Toma, UR and LR fighters, Arena (200 written teams), Hush Maze (a new garden on Mondays and Thursdays), six seasonal festivals. The Frog Bank is gone; anything left in it is returned with 30% on top.
Not tried on a real phone. The APK is built from a copy of the pictures sized for phone screens (tools/phone_copy.py); the full-size art stays in assets/. Files over 400 MB cannot be sent in chat: build with FULL=1 and use tools/publish.sh to put them on the Releases page (up to 2 GB). Prices, Arena strength and maze payouts are starting values. Festivals follow the phone's calendar.

## 0.9.0
Music and sound effects played on recorded instruments. Every LR fighter has a big skill and a normal attack staged entirely their own (src/battle/legends.gd). Events, Recruit and Shop moved to the top left of the town under the currencies, and fold away; new tabs that have nothing to do with fighting go into TABS in src/ui/town.gd. All boxes and buttons are drawn (src/ui/frame.gd) instead of stretched pictures. Formation, Fighters and the battle results are painted places. Settings fits a phone screen. Painted backgrounds stay lined up with their buttons on tablets and notched phones.
Not tried on a real phone, and the sound was measured but never heard by its maker. UR fighters and below still share a set of big-skill stagings.

## 0.9.1
All ten LR big skills rebuilt so that no two start, travel or end alike: a growing sun and supernova, a whirlpool, a dragon ride, a meteor shower, a thunderstorm, healing hands and a petal river, a cage of swords, nine copies, stopped time with a black hole, and a star drawn between bells.
Not tried on a real phone. The other 50 fighters still share big-skill stagings.

## 0.10.0
Chapter 2, The Bell Under the Sea: ten stages in three new places, six new enemies with the Drowned Choir as the boss, its own painted map and story. Ryusen fights beside the team in 2-9 as a guest. A chart of all seven bells leads to each chapter; five are still to come and say so. Suzune's ledger (src/core/quests.gd, data/quests.json) holds 12 story goals, 6 errands with their own fights and talks, 10 lessons, 2 mastery goals, and goals for each day and week. A strip in the town and on the map always shows the next goal. EXP scrolls can be read to any fighter. When the team is too weak for a stage the map says where to get stronger. New games begin with 50,000 Gold.
Tuned by simulation: with the story goals and most errands a team stays level with the enemies; three levels below, the boss is won about one time in three. Not tried on a real phone.
0.9.2 was a one-off build for the owner of 0.9.1 that also put old saves aside once; that part is not in later versions.

## 0.10.1

- Info pages. Pressing the picture of a fighter, shards, companion, equipment or item opens a page with its picture, numbers, skills and what it is for. Works in the Black Market (cards, curtain and Point Shelf), the shop, the boss token shelf, the Daily Forge, Featured Week and the Festival stall. Where something is for sale the page has a Buy button; the rest of each card still buys as before.
- Enemies can be looked at before a fight: Boss of the Day, map stages, tower floors, errands, Daily Forge, Featured Week, Rivals in the arena and the enemy formation on the team page. The numbers are the ones they will have in that fight.
- Every enemy skill now has a description, written from its rules.
- An LR fighter bought in the market stays on the shelf marked as sold; before, another one took the place at once.
Not tried on a real phone.

## 0.10.2
The reincarnation aura is new: a few clean ribbons and shooting stars that circle each fighter up to the chest, sized to the body, in place of the large crackling lightning.
Not tried on a real phone.

## 0.11.0
Gouen, King of the First Forge: the eleventh LR fighter and the 61st in all. A heavy armoured boxer built in a new armour module (tools/models/forge.js) with his own fighting style (`forge` in poses.js), two reincarnated forms and cracked, glowing ground whose broken pieces rise around him. No weapon. Big skill Kingfall (src/battle/legends.gd): he charges, kicks the whole enemy team into the air, jumps after them and drives them into the ground with both fists. Two new teamwork pairs, with Hagane and with Akane.
The character renderer now frees each frame's geometry, so a fighter sheet needs 1.5 GB of memory instead of 6. In the phone copy the walkers of the town are stored at 3/4 size, still above what any phone shows.
Not tried on a real phone.

## 0.12.0
Toma has three looks: a plain travelling outfit, the bell knight's armour after the first reincarnation, and two swords with wings of fire after the second. His last form has greater skills: Black Ember Fangs (two ranged slashes of black fire, each at whoever has the lowest health) and Wheel of the Last Bell (a step back, one high leap of three turns wrapped in the black fire of both swords, and a blow on landing that strikes every enemy). A reincarnated fighter starts again at level 1; skills, stars and equipment stay, and what is found or joins goes by the highest level ever reached. Every weapon is redrawn. New Inventory page. Yorunagi's two skills are new. Forms that are not reached yet can be tried in a practice fight from the Reincarnation page. The camera only moves for big skills. Not yet tried on a real phone.

## 0.13.0
A new element, Omni, and four new fighters who join Gouen in it: Reiha, Captain of the Last Voyage; Bankoku, the glaive on his armoured horse; Amakaze, Who Shot Down Tomorrow; Hoshimi, Who Sews What Must Be. Omni counts as every element for bonuses and finds every weak point, and its fighters are stronger than the other LRs. Each has three looks and two skills with a choreography of its own in src/battle/legends.gd. New rule: Sewn Together shares a part of every hit between the enemies on the thread.
In the phone copy pictures are saved at slightly stronger compression (sheets 0.81, others 0.86) so that the file stays under the size that can be sent in a chat.
Not yet tried on a real phone.

## 0.14.0
The game is now The Last Divinity (called Bellwarden before; the package id and key are unchanged, so it installs over the old one). A new story in ten planned chapters replaces the old one: docs/STORY_PLAN.md. Chapter 1, The Awakening, is complete: 40 stages on four roads (Greyhaven at Dusk, Greyhaven Burning, The High Pass, The Star Shrine), each with its own battlefield, map and boss, written by tools/story/chapter1.py. Stage 1-10 cannot be won, and is not meant to be. New: Seraphine (SSR, joins at 1-11), the Great Devourer, Gnawers, Lightmoths, the Bell That Walks and the Order's Oathguards, Cantors and Severin. Their skills are staged in src/battle/awaken.gd. 300 Gold for each map's boss. Eleven story goals and six errands rewritten, biographies moved to the new lands.
Sword beasts now grow only in the Arena, win or lose: 5% of the way to the next beast per battle for the first four, 3% for beasts 5 to 8, 1% for the ninth.
Old saves keep fighters, levels, items, Gold and everything unlocked; only story progress starts again.
Not yet tried on a real phone.

## 0.18.9
- Omni is its own rank above LR: Gouen, Reiha, Bankoku, Amakaze and Hoshimi. Only the Black Market brings them, for 20,000 Gold, never discounted. An LR costs 12,000.
- New looks and new great attacks for the Namekeeper (his two cuts are a tear in the world: he levers it open and shuts it on them) and the Mapmaker (a staff fighter: two burning swings, then the floor bursts). Both approved by the director.

## 0.18.8
- The director said yes to all 22 remaining boss attacks (chapters 3 to 10); they are switched on, and so is Vorgath's. Every map boss now has its own great attack; the Echoes and the Perfects use the heroes' own.
- New looks: Skarn, Varr, Tethis, Malachar. Aldric, Number Forty-One and Osric redrawn.
- One proper streak of light for great blades (cut.gdshader) in place of flat white shapes.
- Skip no longer leaves anyone stuck in a hurt or casting pose.
- Every star has its own reason, shown before and after the battle: win, nobody falls, win within the stage's own round limit (measured with a team of the right level; the old limit of 9 was won by everybody).
- Stage 1-10 can be lost: hold out for 5 rounds. Falling before that is a defeat, gives no star and opens nothing. The Devourer hits 2.4 times as hard there.
- The rules test runs in four parts side by side and says so when one was cut off.

## 0.18.7
- New great attacks, each approved by the director on video: Severin, the Lamp Carrier, Kael, the Judge of the Dead, the Page Eater. No two alike: each comes from what that boss is and carries.
- The Page Eater has a true ribcage. Its attack is one page: torn out with the team on it, crushed, bitten, dashed on the ground, a third of the damage each time.
- Whoever dies where nobody sees them falls when they come out.

## 0.18.6
- New big attacks for the Forged Dragon, the Great Devourer and the Bell. The Dragon's breath now deals its damage over many hits.
- Fighters raise a guard before a blow lands: overhead against attacks from the sky, braced in front against attacks coming at them, down on one knee against attacks from the ground.
- Blocks have weight: sparks, a flash and the clang of steel, and heels dragged back over the ground.
- Big skills knock fighters down. They fall, lie there a moment and get up again. Attacks from the sky or the ground drop them where they stand; only attacks from straight ahead throw them back.

## 0.18.5
- The ball no longer shrinks and drops: it stays up in front of the Forged Dragon, and while it shrinks he stretches up to it, jaws wide open, and shuts them round it. After that there is no ball to be seen, only steam and smoke between his teeth.

## 0.18.4
- The Forged Dragon no longer stamps before it breathes. A spark catches on its nose and drifts away as it grows, so its face stays clear; as the ball shrinks it reaches up with its jaws wide and shuts them round it, tucks its head between its forelegs, then swings up and fires.

## 0.18.3
- The Forged Dragon's fire is slower throughout, and nothing is swallowed: the ball goes between its jaws, the teeth shut on it, it burns behind them, and it fires.
- The ball, the light and the beam now sit in the opening of its mouth instead of on its snout.
- The beam strikes six times, five of them while it burns. The damage is the same in all.

## 0.18.2
- The Forged Dragon does one thing, and does it with its whole body: it digs in its claws, breathes all the fire into one ball in four pulls, claps its wings shut on it, eats it, and fires it in two pushes. The flight and the claws are gone.
- The ball has a crust of molten plates; small ones wind their way in.

## 0.18.1
- The Great Hart's attack is new: it paws the ground, gallops in, heaves the line up on its antlers, kicks them out of the air, rears and calls, and the dead herd runs through.
- The Forged Dragon's attack is new: up through the roof, a burning pass across the hall, down on them, two rakes of its claws; then it gathers all the fire into one ball, eats it, and lets it go as a beam.
- Both are drawn up to sixty times a second where they are fast. The dragon's wing skin bends instead of tearing.
- Phone build: trails and breath now sit exactly on the weapon or mouth of the great bosses (they were a quarter off), and their pictures stay packed in memory.

## 0.18.0
- After a win the story map already has the next stage chosen, so Fight can be pressed at once. Elite does the same when the next stage is open to it. Formation after a win prepares the next stage too. Trials open again on the place you came from.
- Five bosses fight with their whole body, each in its own way (`tools/models/big.js`, `src/battle/bodies.gd`): the Colossus, the Harvest Guard, the Great Hart, the Forged Dragon, the Harbour-Eater. Creatures on four legs keep their feet on the ground.
- Asahiko's sword made anew (`tools/models/sunsword.js`), richer with each rebirth. His hair and eyes keep their colour through every form, and the flames around him are real flames.
Not yet tried on a real phone.

## 0.17.0
- Boss attacks remade. Each of the 21 bosses that shared one recipe has its own great blow, made of its own body or weapon (`src/battle/bosses.gd`).
- Everything thrown, dropped or pushed out of the ground is carved like the bosses (`tools/sculpt/props.py`, `tools/sculpt/props.mjs`): rocks, broken ground, weapons, bell, claws, jaws, roots, sea arms, bone, glass, gravestones.
- The ordinary skills of the bosses use a small piece of the same.
- Bosses move in 24 steps per attack instead of 10 to 16. `rate` in `sheets.json` keeps all timing as it was.
- The Page Eater's pages, the Authority's wheels and the clock of the Eater of Futures were flat drawings; they are carved now.
- What a boss throws in its ordinary skills is a real piece with a trail, not a plain light.
Not yet tried on a real phone.

## 0.16.0
Every boss of the map made anew (except Kael, Azrael and Vaelthar, who can join the player, and the two shadows of heroes).
- 18 creatures carved from nothing (`tools/sculpt`): each its own body, its own horror, its own way of moving.
- 14 people changed by what they took: carved skulls, horns, open ribs and extra hands worn over their own bodies. Severin and Ysolde keep their own faces in the story, because they come back to it.
- The Gnawer and the Lightmoth were carved anew to match.
- Great bosses keep their heads inside the picture on every screen shape; the names of bosses stand at their feet, clear of their faces; human bosses stand a head and more above the heroes.
Not yet tried on a real phone.

## 0.15.0
Chapters 2 to 10: 360 new stages on 36 battlefields and 36 roads, 36 map bosses, 99 enemies in all, 71 fighters. Kael, Draeven, Elyndra, Azrael and Vaelthar join during the story. The last battle ends in a choice, and both endings can be seen. Twelve new big skills made for one person or boss each; 21 other bosses use the shared skill pieces. Reincarnated fighters win back levels they already had four times faster. Balance of all ten chapters is measured by simulation only, not by people playing. Never tried on a real phone.
