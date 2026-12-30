# Two of us on the bosses

Latest state: branch `gouen-sample`. Released: `main`, 0.18.7. Nothing here has been tried on a real phone.

## What the director wants (learnt the hard way)
- A boss's attack comes from who they are and the weapon they hold. Ask: how would this person really fight, and why? No gimmicks, no "comedy skits", no recipe shared by two bosses.
- It must also have a boss's weight. Plain realistic swings were sent back; Captain Aldric passed once the fire in him ran into the axe, the floor broke and the last sweep opened the ground.
- Every number on screen comes from a blow one can see. Damage lands when the weapon does.
- Banned: charge, crouch, fire from the mouth. Floating, hopping, wobbling, spinning on the spot, random stomping, rings on the ground, anything covering a face, cutscenes hiding the fight.
- The team guards in a way that fits the attack, falls and gets up cleanly.
- Human bosses are big, readable and made of ONE material style. Carved lumpy bone beside smooth painted armour looks like two games (Ysolde was sent back for it). Never carve over a painted face. Never carve bare skin beside painted skin (Number Forty-One was sent back for it): give them painted clothes.
- Dark palette, nothing that pops. Hair and eye colour stay the same in every form.
- Show a picture or a video first. Nothing is switched on without the director's yes.

## Who does what
| | Claude in `gouen-sample` | Sonnet in `sonnet-bosses` |
|---|---|---|
| Now | Number Forty-One: look and attack. Then King Osric. | **Attacks of chapter 5**: Vorgath (`dragonfather`), then Skarn and Varr (`ashcommander`, `hunter`) |
| Next | Attacks of chapter 4 (`rootgate`, `seer`). **Looks** of the human bosses still made of lumpy bone: Ash Commander and Hunter first, so they are ready for their attacks, then Champion, Inquisitor, Namekeeper, Mapmaker, Last Angel | Attacks only, no looks (the director's choice) |
| Always | Merges, tests, releases, version numbers | Looks at each picture and video of the other's before the director sees it, and says what is wrong with it |

Approved and finished, leave alone: Severin, the Warden, Kael, the Judge, the Page Eater, the Harvester, Captain Aldric, Devourer, Belfry, Colossus, Swallower, Forge Dragon, Guardian.
Not to be touched: `keys/`, the package id, `src/core` rules, `main`, tags and releases.

## How a human boss is made
- Clothes and hair: `foe('id', {...})` in `tools/models/later.js`. Carved pieces: `def id()` in `tools/sculpt/human.py`, worn over the figure.
- `python3 tools/sculpt/human.py ID .0125` for a quick look (under a minute), without the number for the final one. `.sculpt` files are not in git: carve what you need.
- `bash tools/models/bundle.sh`, then `Z=1000 node tools/look.mjs OUT.png 1 ID`. Add `ID@attack:9`, `ID@guard:3`, `ID@fall:9` for poses.
- Smooth parts: `tex=0` and a plain taper. `horn_` and `tex=1..5` give the lumpy look. Good examples: `goldcaptain`, `second`, `failed`.
- Arms tear at shoulder and elbow unless carved apart: see the end of `failed`.
- Battle pictures: `node tools/build_assets.mjs chars ID sheet,face,guard,fall`, then `bash tools/import.sh 1 ID`. One at a time.
- Tests: `bash tests/t.sh`, alone, about 50 s.

## How an attack is made
- Carved beasts (`rootgate`, `seer`): poses by the second in `tools/models/big.js` (`BIG.id`), length in `BIGS` in `poses.js`; look at one moment with `node tools/sculpt/look.mjs ID OUT.png at:1.2`. Good examples: `pageeater`, `guardian`, `harvester`. Legs need `th_ sh_ ft_` joints in the carving.
- Human bosses: `OWN.id` in `tools/models/poses.js`, and the id in both lists on line 14 of `tools/build_assets.mjs`. Good example: `goldcaptain`.
- What happens in battle: `src/battle/bodies.gd` (`peace` is Captain Aldric), called from `legends.gd` (`ALL`, `play`, and `WAITING` until approved; `WAITING=1` shows it).
- Several hits: `"hits": n, "beam": true` in `data/skills.json`, `b.tick(i)` for the early ones, the last lands when the function returns. After every `await`, `if b.skipping: return`.
- Check: skipping at several moments, one enemy only, one of them dying halfway (`tests/ui_bot.gd`, `film`).

## So we do not trip over each other
- Sonnet commits only to `sonnet-bosses`, one boss per commit, and touches only that boss's line in `later.js`, its `def` in `human.py` and its files in `assets/units`. New attack code goes in a file of its own.
- `data/sheets.json` is shared: rebuilt on merge, so say which ids changed.
