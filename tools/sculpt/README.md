# Carved bosses
`python3 tools/sculpt/prisoner.py .0105` carves the creature (needs numpy, numba and scikit-image) and writes `tools/models/prisoner.sculpt` (large, not kept in git) and its bones.
`node tools/sculpt/look.mjs prisoner out.png idle:0,attack:7` looks at it. Then `tools/models/bundle.sh`, `WORKERS=1 node tools/build_assets.mjs chars prisoner` and `tools/import.sh 1 prisoner`.
`python3 tools/sculpt/human.py NAME` carves what a human boss has become: skull, horns, open ribs and extra hands, worn over the ordinary body (see `graft` in `later.js` and `sculpted.js`).
The Gnawer and the Lightmoth are carved at twice their size; `unit` in `cast.js` brings them back down.

`props.py NAME [h]` carves what the bosses fight with; `node tools/sculpt/props.mjs [NAME ...]` draws it. With `OUT=dir` it writes PNG files there. Pictures in the game are `assets/grand/b_NAME.webp` (rocks and crater without the `b_`).

A boss can have one long blow of its own: write its poses in `tools/models/big.js`, its length in `BIGS` (`poses.js`), and time the effects in `src/battle/bosses.gd` by the same seconds. Legs need the bones `hips`, `th_`, `sh_` and `ft_` (see `colossus.py`); feet then stay where the poses put them.
