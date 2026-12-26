# Roadmap
- [x] Stage 1 Foundation: project, saves, navigation, art and sound pipeline, tests, signed APK
- [x] Stage 2 First playable: title, town, story, formation, battle, rewards, Chapter 1 (8 stages, 2 bosses)
- [x] Automatic combat system: rows, initiative, targeting, effects, passives, bonds, AI, log, ranks
- [ ] Stage 3 RPG systems: done: equipment, enhancing, elite, dungeons, survival, training. To do: awakening forms, ascension, recruitment, quests, achievements
- [ ] Stage 4 World: chapters 2-6, new locations, enemies, bosses and fighters
- [ ] Stage 5 Polish: more animation, tutorials, difficulty tuning, performance on real phones
- [ ] Stage 6 Delivery: store-ready AAB, store key, final checks

# Known issues and untested items
- Never run on a real phone or emulator yet: touch feel, speed, heat, notch margins and sound need checking there.
- 64-bit phones only.
- Balance is tuned by simulation, not by people playing. A healer is close to essential on the last boss.
- Elite battles are tested for working, not tuned for difficulty.
- Only the six heroes appear in town; no other townspeople yet.
- Names and health bars can overlap when fighters stand close together.
- AAB for Google Play is not set up.

## 0.3.0
New battle animation: 83-frame hero sheets, dashes, blade trails, afterimages, moving camera, auras, and one original signature style per fighter. Not yet tried on a real phone.

## 0.4.0
Ten LR gods with five skills, two passives and their own battlefield effect each. Shrine of Ten (one Prayer to start, one more per stage and dungeon cleared). Five ranks: R, SR, SSR, UR, LR. Saves from before 0.4.0 receive all ten gods once, for testing. Known: the gods are strong enough to make Chapter 1 easy; 39 further fighters are modelled (tools/models/roster.json) but not in the game; gods do not appear in town.

## 0.5.0
All 16 fighters' skills redone in parts: hit a row, help a row, set up or set off effects. Eight new effects, 16 teamwork passives, 12 new bonds, teamwork rating and "Works well with" advice, and a recommended team that weighs teamwork. Known: the measured advice is least reliable for two Support fighters judged on their own.
