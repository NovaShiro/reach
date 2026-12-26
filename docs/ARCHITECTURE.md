# How the code is organised
- `data/*.json`: fighters, skills, enemies, stages and story. Add content here without touching code.
- `src/core/combat/`: all combat rules, no graphics. Produces a list of events. See `COMBAT.md`.
- `src/battle/`: plays those events on screen (`battle.gd`), fighters (`unit_view.gd`), effects (`fx.gd` sprites, `vfx.gd` drawn glow effects and `shaders/`). Each fighter's own skill look is chosen by `sig` in `data/skills.json` and drawn by `_signature` / `_prelude`; it never affects rules. Effects must never hide the fight: attacks on several targets lower `Fx.gain`. `tests/film.sh` films any move frame by frame.
- `src/autoload/`: `Db` data, `Save` slots, `Game` progress, `Sound`, `Nav` screens and back button.
- `src/ui/`: one file per screen, `ui.gd` holds the shared look.

Combat rules: see `COMBAT.md`. Story, elite, dungeon, survival and training all use the same engine; a "run" is one or more fights with carried health.

Saves: JSON with version and checksum, written to a temporary file and swapped in; the previous save is kept as a backup and used if the main file is damaged.
