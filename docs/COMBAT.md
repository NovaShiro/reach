# Combat rules
Battles are fully automatic. The player decides who fights, where they stand, their equipment and their skill levels. These rules and numbers are our own design. They follow the genre's structure and are **not** claimed to match Bleach Online's hidden formulas.

## How a battle runs
The whole fight is worked out from a seed before the first frame and stored as a list of events. The screen only replays that list, so speed, skipping and animation settings cannot change the result. The same seed and teams always give the same battle.

1. At the start of each round, everyone alive is sorted by current Speed. The order is then fixed for that round.
2. Ties: higher unmodified Speed, then the side favoured that round (it alternates), then row, place, index.
3. On a turn: damage and healing over time, control check, choose an ability, choose targets, apply it, count effects down.
4. The fight ends on victory, defeat, a met objective (defeat the leader, survive N rounds), or a draw after 30 rounds. After round 14 all damage grows 10% per round.

## Rows
| Row | Standing here | Bonus if the fighter's class matches |
|---|---|---|
| Vanguard | 12% less damage taken | +12% health, +10% both defences |
| Assault | 12% more damage dealt | +8 critical chance, +15 critical damage |
| Support | 15% stronger healing and shields, +6 Resonance a turn | +8% Speed, +10 resistance |

Class and row are separate: anyone can stand anywhere. Ordinary attacks reach only the front-most row still standing. Piercing attacks reach any row. While someone stands in front, row-wide and team-wide attacks do 15% less to the rows behind.

## Damage
`Attack x skill x upgrade x 1.9 x Attack / (Attack + Defence)`, then multiplied by:
- tone: 1.3 if strong or the enemy lists it as a weakness, 0.8 if weak
- bonuses to damage dealt, and to damage taken (kept between 0.25 and 2.5)
- 1.4 if the target is broken, plus any skill bonus against an effect
- random 0.96 to 1.04, then critical damage if it is a critical hit

Attack and Defence are the physical or spiritual pair, depending on the skill. Defence always helps but each point helps less. Chance to hit is 95% + Accuracy - Evasion, kept between 60% and 100%.

Tones: Ember > Gale > Stone > Tide > Ember. Dawn and Dusk beat each other.

Resolve: elites and bosses have a second bar. Hits chip it. At zero they are stunned and take 40% more damage until they recover. Control effects land at 35% of the normal chance on elites and bosses.

## Targeting
Set per skill in `data/skills.json`. `pick`: nearest, weakest, lowest health %, strongest, fastest, support, rear, self, fallen. `shape`: one, row, lane, all, random, splash, multi. `pierce` ignores the front-row rule. Taunt redirects ordinary attacks.

## Choosing abilities
Each fighter has an ordered rule list (`ai` in the data). The first rule whose condition holds and whose ability is usable wins. Otherwise a basic attack. If even that is impossible, the fighter waits.

## Effects
A repeated effect refreshes its duration. Only stacking ones add up.

| Effect | Kind | What it does |
|---|---|---|
| Burn | debuff | Loses health each turn. |
| Bleed | debuff | Loses health each turn. Stacks up to 3. |
| Poison | debuff | Loses 3% of full health each turn and is healed 25% less. Stacks up to 2. |
| Stunned | control | Misses its next turn. |
| Frozen | control | Misses its next turn and has less defence. |
| Silenced | control | Can only use basic attacks. |
| Rooted | control | Cannot use attacks that need to move in close. |
| Slow | debuff | Speed down 30%. |
| Haste | buff | Speed up 30%. |
| Attack Up | buff | Both attacks up 25%. |
| Attack Down | debuff | Both attacks down 25%. |
| Defence Up | buff | Both defences up 40%. |
| Defence Down | debuff | Both defences down 35%. |
| Keen | buff | Critical chance up 20 points. |
| Marked | debuff | Takes 25% more damage. |
| Guard | buff | Takes 30% less damage. |
| Regeneration | buff | Recovers 6% of full health each turn. |
| Shield | buff | Absorbs damage before health is lost. |
| Taunt | buff | Enemies must aim normal attacks at this fighter. |
| Counter | buff | Strikes back when hit up close. |
| Steadfast | buff | Cannot be Stunned or Frozen. |
| Drawing Breath | buff | A devastating attack is coming! |

After being Stunned or Frozen, a fighter is Steadfast for a short time, so nobody can be locked forever.

## Team bonds
- **Bell and Ringer**: Toma +8% damage. Suzune +8% healing.
- **Gate and Shrine**: Daigo is healed 15% more. Suzune takes 10% less damage.
- **Forge and Blade**: Both gain 12% physical attack.
- **Quench**: Akane +15% damage to Frozen or Slowed enemies. Shiori +8% health.
- **The Last Page**: Both gain 8% Speed.
- **Lamp and Gate**: Rin +10 critical chance. Daigo +8% defences.
- **Three Rows Held**: Every row has a fighter: whole team +5% health and attack.

## Rank and stars
Score combines survivors, remaining health and speed of victory. S from 92, A from 80, B from 65, else C. Better ranks pay more coins and EXP. Battle Power is only a guide; it does not decide fights.

## Code
`src/core/combat/`, one file per job: `combat_manager` (flow), `combatant`, `character_stats`, `formation_manager`, `initiative_manager`, `targeting_manager`, `ability_manager`, `damage_calculator`, `status_effect_manager`, `passive_ability_manager`, `conditions` and `combat_ai`, `battle_result_manager`, `battle_log`. Rewards are in `src/autoload/game.gd`. The screen is `src/battle/battle.gd`.
