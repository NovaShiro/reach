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

Class and row are separate: anyone can stand anywhere, but your team has only one Vanguard place (three Assault, three Support). Ordinary attacks reach only the front-most row still standing. Piercing attacks reach any row. While someone stands in front, row-wide and team-wide attacks do 15% less to the rows behind.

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
| Burn | debuff | Loses health each turn. Stacks up to 2. |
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
| Bewildered | control | Lashes out at anyone nearby, friend or foe. |
| Hollow | debuff | Gains no Resonance, so cannot build towards an ultimate. |
| Withered | debuff | Cannot be healed. |
| Death Toll | debuff | When it runs out, the bell rings: heavy damage all at once. |
| Blazing Heart | buff | Deals 25% more damage. Cannot be stripped away. |
| Oathbound | buff | Takes 20% less damage and resists effects better. Cannot be stripped away. |
| Clear Mind | buff | Cannot be Stunned, Frozen, Silenced, Rooted or Bewildered. |
| Afterimage | buff | The next attack misses. |

| Blinded | debuff | Accuracy down 30. |
| Exposed | debuff | Evasion down 15. |
| Withering | debuff | Healing received is 30% weaker. |

A skill may set its own strength with `pct` (0.2 = 20%). The stronger effect stays when two meet.

After being Stunned or Frozen, a fighter is Steadfast for a short time, so nobody can be locked forever.

## A fighter's kit
Every fighter has one basic attack, one big skill (100 Resonance) and one passive. The higher the rarity, the more a kit does. The numbers for all 60 come from the plan agreed with the game director.

A passive holds any number of rules under `parts` in `data/passives.json`. Several rules may share a trigger: all of them happen, each rolls its own chance. Rules: `always` (stats and auras), `on_damaged`, `on_hit`, `on_inflict`, `on_kill`, `on_heal`, `on_ally_death`, `battle_start`, `intercept`, `immune`, `rise` (returns once from defeat).

## Skills in parts
One skill can do several things to different groups. Each part of a skill in `data/skills.json` may name its own group with `to`: `self`, `allies`, `others`, `row0` to `row2` (the ally Vanguard, Assault and Support rows), `foes`, `foe_row0` to `foe_row2`, `foe_random` (with `n`). `tones` narrows a group to those elements. `burst` sets off an effect that is already on the target, using it up. The style is modelled on Unlimited Ninja; the fighters and skills are our own.

After editing skills run `python3 tools/describe_skills.py`, which writes the descriptions from the rules.

## Teamwork
Fighters help each other in four ways: they help a row, their aura favours an element or row, they cause an effect another fighter profits from, or they answer when an ally causes it (`on_inflict`, once per action). `src/core/synergy.gd` reads this from the data to show "Works well with", rate a team and build the recommended one.

`tests/pairs.tscn` measures it by playing. Run it plain for pairs, or with `TEAMS=1` for whole teams. At 0.5.0 the 40 best matched teams did 42% better in battle than the 40 worst matched of the same roles, although their members were about 19% weaker alone. Not measured again for the 0.6.0 kits.

## Team bonds
- **Bell and Ringer**: Toma +8% damage. Suzune +8% healing.
- **Gate and Shrine**: Daigo is healed 15% more. Suzune takes 10% less damage.
- **Forge and Blade**: Both gain 12% physical attack.
- **Quench**: Akane +15% damage to Frozen or Slowed enemies. Shiori +8% health.
- **The Last Page**: Both gain 8% Speed.
- **Lamp and Gate**: Rin +10 critical chance. Daigo +8% defences.
- **Day and Night**: Asahiko +10% damage. Yorunagi +10 critical chance.
- **Storm over the River**: Ryusen +10% health. Ikazu gains 4 extra Resonance each turn.
- **Ashes and Lotus**: Homurei is healed 15% more. Senrei +10% healing.
- **Cast from One Forge**: Hagane +12% physical attack. Kanenari takes 10% less damage.
- **Sleep and Silence**: Both gain 12% spiritual attack.
- **Borrowed Flame**: Toma +10% damage. Homurei gains 4 extra Resonance each turn.
- **Two Sickle Moons**: Rin +10 critical chance. Yorunagi +8% damage.
- **Master Smiths**: Akane +10% defences. Hagane +20 critical damage.
- **Great Bell, Small Bell**: Suzune +10% healing. Kanenari gains 4 extra Resonance each turn.
- **Frozen River**: Shiori +15% damage to Frozen or Slowed enemies. Ryusen +8% defences.
- **Under One Roof**: Daigo is healed 15% more. Senrei takes 10% less damage.
- **One Voice**: Three fighters of the same tone: whole team +6% attack and +6 resistance.
- **Three Rows Held**: Every row has a fighter: whole team +5% health and attack.

## Trial Tower, Survival and Bellmarks
`data/tower.json` holds the 100 floors and their special rules (`twist`). A first clear pays 10 Bellmarks, a Keeper floor (every tenth) 50: 1,400 in all. The team is healed between floors.

Survival builds teams from the fighters themselves, rarer ones later. Health, Resonance and fallen fighters carry over; effects do not. Bellmarks are paid once a week at 3, 6, 10, 15, 20 and 25 wins.

Fighters who do not join through the story are recruited with shards (R 10, SR 25, SSR 60, UR 120), or 12,000 Gold for an LR. An Omni costs 20,000 Gold and only ever comes with the Black Market. Each star adds 6% health, attack and defence, up to five. Prices, events and the calendar live in `data/events.json` and `src/core/events.gd`.

Simulated win rates on Keeper floors at the Keeper's own level, no equipment: the story team wins most up to floor 80 and none of 90 and 100; a UR team 41% and 16%; an LR team 83% and 83%.

## Rank and stars
Score combines survivors, remaining health and speed of victory. S from 92, A from 80, B from 65, else C. Better ranks pay more coins and EXP. Battle Power is only a guide; it does not decide fights.

## Code
`src/core/combat/`, one file per job: `combat_manager` (flow), `combatant`, `character_stats`, `formation_manager`, `initiative_manager`, `targeting_manager`, `ability_manager`, `damage_calculator`, `status_effect_manager`, `passive_ability_manager`, `conditions` and `combat_ai`, `battle_result_manager`, `battle_log`. Rewards are in `src/autoload/game.gd`. The screen is `src/battle/battle.gd`.
