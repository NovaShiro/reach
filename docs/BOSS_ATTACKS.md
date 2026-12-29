# The big attacks still to be made (plans, not yet built)

BOSS BIG-ATTACK DESIGNS (nothing changed; read-only)

## Check these first
- `echoes` and `perfects` are not ids. Each is five fighters (`echo_*`, `perfect_*`) with no `_big` skill. I give each group one shared design.
- Severin has no `severin_big`. The big attack is `severin_4` "Sentence Passed": below 50% HP, 110% to all, 50% Defence Down.
- `kael_foe`, `azrael_foe`, `vaelthar_foe`, `toma_foe` and `dragonfather` now play hero ultimates (`Legends.AS` in `/home/user/bellwarden/src/battle/legends.gd`), so each needs its own entry.
- Most others already have a coded version (`src/battle/bosses.gd`, `later.gd`) that these would replace. The Judge's is a giant disembodied hammer.
- Varr's line says "last arrow", but his weapon is a spear or harpoon.
- `cast.js` flags Severin `fem:1`, while the text says "his".
- Every big skill below is one hit on all enemies unless noted.
- Not verified: rig support for the King's extra arms, the Seer's eyelids, the Failed's stitches and the Schism's neck reach. I looked at no renders.

## What the game director liked and did not (read this first)

- Severin, version 1 (three slow steps, one cut): "a bit basic".
- Severin, version 2 (his ten broken swords fly over and cut with him): "worse". Too many things about him, and he himself did little.
- Severin, version 3 (drags the axe, charges, rising cut, overhead chop, the ground splits): approved. In the game.
- That worked because he is an armoured executioner with a huge axe. It is NOT a recipe for the others. In the game director's words: "It depends on the weapon and what they look like, everything needs to match who and what they are individually."
- So for each boss, start from the picture: what is he, what does he carry, how would that thing really hurt somebody? A lantern does not fight like an axe, and a beast does not fight like a judge.

## First five

**severin, Severin**
Idea: one cut at throat height from a blade that is never lowered.
Why: his oath says he will not lower his blade, and this is a sentence, carried out with regret.
- 0–1.2s: visor down. Halberd raised level at shoulder height, both hands; elbows high. The broken swords on his back stay still.
- 1.2–3.0: three slow, exact steps to the front row. The blade does not dip at all. A thin red line of light on its edge.
- 3.0–3.6: he stops and holds. He looks at Seraphine, if present; the blade waits.
- 3.6–4.0: hips and shoulders turn once. One flat cut; a hairline crosses the whole team.
- 4.0–5.5: he steps backwards to his place, facing them, blade still level.
Team: chins lift away from the edge; on the cut all jerk back half a step, guards split (Defence Down).
Rhythm/direction: measured steps, one cut; front, level.
Unlike: restraint; no wind-up, no leap, never turns his back.

**warden, The Lamp Carrier**
Idea: they follow him, and he shuts the lamp where the road ends.
Why: a guide who kept leading people after there was nowhere left.
- 0–1.0s: he lifts the lantern beside his face and opens its little door. A narrow strip of warm light runs along the ground to the team's feet.
- 1.0–1.8: he turns his back and looks over his shoulder once.
- 1.8–3.8: he walks away, slow even steps, lamp held out ahead. The strip shortens behind him.
- 3.8–4.1: he stops. His free hand snaps the door shut.
- 4.1–5.5: the road under them goes black and they drop as if off a kerb in the dark. He turns, opens the lamp a crack and walks back.
Team: each takes two stiff, unwilling steps after him, heads fixed on the lamp; falls to one knee; rises slowly (Slow).
Rhythm/direction: slow footfalls, one snap; from underfoot.
Unlike: the boss moves away and the victims come to him.

**kael_foe, Kael**
Idea: he remembers one death, and it happens to them.
Why: he remembers dying but not who killed him; the name and face were cut out.
- 0–1.0s: sword stays sheathed. He lowers his hands and closes his eyes. The smile goes.
- 1.0–2.4: his shadow lengthens along the ground and forks, one branch behind each of them.
- 2.4–3.4: from each branch a flat, faceless silhouette stands up behind that person, drawing the shape of Kael's own blade. No sound.
- 3.4–3.8: all thrust together. Kael flinches at the same instant, hand to his side.
- 3.8–5.0: silhouettes fold down, shadow returns. He stays bent a moment, then straightens without looking at them.
Team: they glance down, turn their heads too late, arch at the thrust, then clutch the same side he does (Bleed).
Rhythm/direction: long silence, one blow; from behind, out of their shadows.
Unlike: he never attacks; he is visibly hurt by his own memory.

**judge, The Judge of the Dead**
Idea: the verdict comes down as slowly as his hammer, and they sink with it.
Why: the matter is sealed; he presses the seal on them.
- 0–1.0s: both hands raise the hammer straight over his head, horns and beard still.
- 1.0–3.6: he lowers it in front of him, arms straight, without a pause. Its height is their height: a dull teal weight-line above their heads descends in step.
- 3.6–4.0: an inch from the floor, he holds.
- 4.0–4.3: the head touches. One dry knock. A round seal is printed in the ground under the team, cracking it.
- 4.3–5.5: he leans on the haft, lifts the hammer once from the seal and stands upright.
Team: shoulders drop, then knees, then hands on the floor; some push back up and are pressed down again. A few stay down (Stun).
Rhythm/direction: one unbroken descent; from above.
Unlike: no swing at all; the slowness is the attack.

**pageeater, The Page Eater**
Idea: it reads them, then turns the page.
Why: it runs a finger under a line, enjoying a word, and what it reads stops existing.
- 0–0.8s: it bends its long neck low over the ground, as over a book.
- 0.8–3.0: one claw touches the floor beside the first hero and draws a line under all of them, unhurried, head following. Under the line the ground is now pale paper.
- 3.0–3.6: as the claw passes, each loses colour to flat ink. It pauses on the last, savouring.
- 3.6–4.2: it pinches the paper's far corner and turns it over in one flick, wrapping their feet and legs, never faces.
- 4.2–5.5: the page slaps flat and empty; ink runs along the claw into the split belly. They are left standing, pale.
Team: look down at the line, try to step off it, stagger as the ground flips; colour stays dim (Hollow).
Rhythm/direction: smooth drag, one flick; sideways along the ground.
Unlike: fine, small movement from a huge body.

## The rest

**goldcaptain, Captain Aldric**
Idea: he moves them on, the way a guard clears a crowd.
Why: he has never drawn in anger; keeping the peace is all he knows.
- 0–1.0s: salute.
- 1.0–1.6: halberd turned crosswise, both hands, like a barrier.
- 1.6–4.0: four drill steps forward, each shoving the line back.
- 4.0–4.6: both arms punch straight out.
- 4.6–5.8: about-face, march back to his door.
Team: heels skid, they bump together, are thrown back, guards open (Defence Down).
Rhythm/direction: strict march count; pushed from the front.
Unlike: the blade never touches anyone.

**failed, Number Forty-One**
Idea: the half taken to heaven tries to leave, and the stitches go.
Why: raised halfway; the other half noticed.
- 0–1.0s: one knuckle knocks the floor once. Tiny.
- 1.0–2.8: the wing side strains up and back; the other hand claws the ground. The gold seam stretches.
- 2.8–3.8: stitches snap, faster and faster.
- 3.8–4.3: the last one goes; glass splinters fly out low from the open seam.
- 4.3–5.5: both arms pull the halves together.
Team: flinch at each snap, shield faces at the burst, keep a pale cut-glass glint (Marked).
Rhythm/direction: one knock, accelerating snaps; outward burst.
Unlike: it hurts itself to do it.

**orderking, King Osric**
Idea: he puts everyone in their place.
Why: perfect order, nothing out of line.
- 0–1.0s: all six hands open, one aimed at each hero.
- 1.0–3.0: hand by hand, a small sideways flick slides that hero along the ground into an evenly spaced, ruler-straight row. Thin gold lines from fingers.
- 3.0–3.6: he inspects, and corrects one by an inch.
- 3.6–4.0: all hands close at once; the lines cinch.
- 4.0–5.0: hands fold.
Team: dragged stiffly upright, unable to bend; freeze (Stun).
Rhythm/direction: clicks, then unison; from the sides.
Unlike: he never moves from where he stands.

**rootgate, The Gatekeeper of Roots**
Idea: it shuts the forest behind them.
Why: it lets nothing out.
- 0–1.2s: arms spread wide, fingers hooked, as if on two heavy doors; root tips dive underground.
- 1.2–3.4: it hauls both arms forward with a creak; thick roots rise behind the team and arch over.
- 3.4–4.0: the roots meet in front of their shins; heads stay clear.
- 4.0–4.4: hands clasp like a latch; the roots cinch.
- 4.4–5.5: hands part, roots sink.
Team: look back, find no way out, get bound at legs (Rooted).
Rhythm/direction: long creak, one latch; from behind.
Unlike: a closing, not a blow.

**toma_foe, Toma, Many Years From Now**
Idea: he strolls through attacks he has already seen.
Why: he has done this day before and is tired.
- 0–0.8s: katana point drops to the ground.
- 0.8–3.4: he walks into them, dragging it; each swings, and he tilts just enough without looking. An ember line follows.
- 3.4–4.0: he stops beside young Toma and looks, longer than he should.
- 4.0–4.4: walks on and flicks the blade clean; the line flares knee to waist.
- 4.4–5.8: completes the loop behind them to his place.
Team: swing and miss, turn after him, catch fire (Burn).
Rhythm/direction: stroll, late flare; through them along the ground.
Unlike: their actions are part of his attack.

**seer, The Eater of Futures**
Idea: its eyes shut one by one, and each takes someone's tomorrow.
Why: it has watched everything; when it stops, there is nothing next.
- 0–1.0s: the coil holds upright; every eye opens on them.
- 1.0–3.4: eyes shut from tail to neck; with each pair, two thin dark lids close halfway over one hero, above and below.
- 3.4–4.2: only the top eyes remain. Stillness.
- 4.2–4.6: they shut; all lids meet at the waist.
- 4.6–5.8: eyes reopen.
Team: each movement slows as their lid closes, and stops (Slow). Faces stay visible until the last instant.
Rhythm/direction: blinks spacing out; lids from above and below.
Unlike: the body barely moves.

**hunter, Varr**
Idea: the saved spear misses on purpose and comes back on its chain.
Why: a patient trapper with one empty nail.
- 0–1.6s: spear up; he waits, only the fur and chain stirring, counting wind.
- 1.6–2.0: one long step and throw, between their heads.
- 2.0–2.8: it bites the ground far behind them. They are unhurt. He wraps the chain round his forearm.
- 2.8–4.2: one hard haul with his whole back; the taut chain and barbed head tear back through them.
- 4.2–5.2: he catches it.
Team: relief, a look back, then swept off their feet (Bleed).
Rhythm/direction: wait, miss, yank; from behind.
Unlike: the false safety.

**ashcommander, Commander Skarn**
Idea: he levers the ground up as if breaking a gate.
Why: a siege soldier who does the job thoroughly.
- 0–0.8s: axe raised.
- 0.8–1.2: buries the head in the stone before his feet.
- 1.2–3.2: hands slide to the haft's end; he leans back, pulling. Orange cracks creep to the team.
- 3.2–3.6: it gives; the slab under them jerks up on a tilt.
- 3.6–5.0: it drops and breaks; he wrenches the axe free and shoulders it.
Team: watch cracks arrive, lose footing, slide into each other (Defence Down).
Rhythm/direction: strike, long strain, sudden give; from below.
Unlike: the weapon is a crowbar.

**dragonfather, Vorgath**
Idea: he reaches for his son, burning, and cannot hold it in.
Why: he kept this fire from the one child he spared.
- 0–1.0s: weapon lowered; scales split with orange along arms and back.
- 1.0–3.0: he walks to the middle of them, one hand reaching.
- 3.0–3.8: stops short of Draeven, or the nearest, and pulls the hand to his chest.
- 3.8–4.4: arms fly open; one ring of fire rolls outward at waist height from his body. The child's head on his shoulder looks away.
- 4.4–5.8: smoking, he walks back.
Team: hesitate at the open hand, then brace and are thrown outward (Burn).
Rhythm/direction: slow approach, hesitation, release; from the middle outward.
Unlike: the attack is him losing control.

**champion, Tethis**
Idea: six quick thrusts and a seventh that does not give.
Why: six seals broke on his watch; not the seventh.
- 0–0.8s: feet set wide like a doorpost, trident level.
- 0.8–2.6: six jabs, quickening, each sending a thin spear of pressed water.
- 2.6–3.6: he draws back and holds; the water around him stands dead still.
- 3.6–4.2: full lunge; one great three-pronged surge at waist height.
- 4.2–5.2: recovers to guard.
Team: rocked jab by jab, relax in the pause, driven back and waterlogged (Slow).
Rhythm/direction: rapid six, held one; straight from the front.
Unlike: disciplined spear form.

**deeplantern, The Lantern of the Deep**
Idea: the light goes out and each hears a loved voice.
Why: it lures with a window and uses your voice.
- 0–1.0s: the glow in the bell dims to nothing.
- 1.0–3.0: tendrils reach over, and one hangs beside each hero's ear. A small warm window-glint at each tip.
- 3.0–4.0: tendrils curl as if speaking; faint ripples into the ear.
- 4.0–4.4: tips sting as the bell flashes once.
- 4.4–5.5: tendrils gather up.
Team: each turns a different way, smiling or reaching, then clutches ears, mouth moving with no sound (Silenced).
Rhythm/direction: hush, whisper, snap; from above.
Unlike: gentle and private, one per person.

**prisoner, The Prisoner**
Idea: it hugs all of them to its open chest.
Why: separateness hurts it; it wants them home.
- 0–1.0s: it waves. Then spreads both arms to the chains' limit.
- 1.0–3.2: it leans far forward; the huge hands come round behind the team.
- 3.2–4.2: arms draw in; the team slides toward the chest door, chains creaking.
- 4.2–4.8: it closes the hug, smiling; the light inside washes pale.
- 4.8–6.0: chains haul its arms open; they fall back.
Team: dig heels, hold each other, go slack and grey (Hollow).
Rhythm/direction: tender and unstoppable; closing round from the sides.
Unlike: it is loving.

**lastangel, The Angel Who Never Surrendered**
Idea: she leads the charge of a host that is no longer there.
Why: no one behind her, and she still obeys.
- 0–1.0s: raises the halberd high as a banner; looks back to rally.
- 1.0–1.5: broken wings beat once, and fail to lift her.
- 1.5–3.2: she runs, faster, blade dropping level; feathers come off.
- 3.2–3.8: one running cut through the whole line; she skids to a halt beyond.
- 3.8–5.8: turns, sees nobody followed, walks back slowly.
Team: brace, get bowled aside, keep a gold mark where the blade passed (Marked).
Rhythm/direction: accelerating sprint, then silence; head-on.
Unlike: speed, and failure afterwards.

**azrael_foe, Azrael**
Idea: he sits down to be with them while they end.
Why: "It would not hurt. I would sit with you."
- 0–1.2s: walks close and kneels.
- 1.2–2.0: sits, sword laid flat across his knees.
- 2.0–4.0: two fingers rest on the blade; ash-grey spreads over the ground; their colour drains; sound falls away.
- 4.0–4.6: he closes his eyes; the grey reaches their chests.
- 4.6–6.0: he stands, stays looking a moment, returns.
Team: weapons sag, they sink to sitting facing him; then one shakes their head and all force themselves up, withered.
Rhythm/direction: total stillness; spreading from where he sits.
Unlike: the only attack made by resting.

**schism, Memory of the Schism**
Idea: four heads fight three, and the team is in between.
Why: the war never finished happening.
- 0–1.0s: the shared wound pulls; four necks lean one side, three the other.
- 1.0–2.0: four lunge round the left flank, biting across.
- 2.0–2.8: three answer from the right.
- 2.8–4.0: both sides draw back to their fullest.
- 4.0–5.5: all seven collide over the team; seven coloured cracks burst; necks drag back, tangled.
Team: ducking one way then the other, crushed at the collision (Defence Down).
Rhythm/direction: volley, reply, clash; both flanks.
Unlike: it is not really aiming at them.

**second, Ysolde**
Idea: her crystal half makes the cut her own hand tries to stop.
Why: she said yes once and half of her still says no.
- 0–0.8s: kisses the blade, takes it in the crystal hand.
- 0.8–2.6: her bare hand seizes that wrist; the arm drags her forward, heels scraping.
- 2.6–3.0: the grip slips.
- 3.0–3.5: one rising diagonal cut; blue crystal splinters run along the ground.
- 3.5–5.0: the bare hand takes the sword back; she cannot look at them.
Team: hesitate to strike her, take the cut late, weapons heavy (Attack Down).
Rhythm/direction: struggle, sudden release; rising from front-low.
Unlike: conflict inside one body.

**inquisitor, High Inquisitor Malachar**
Idea: he asks each one, gets silence, and burns the question.
Why: he asked until nobody was left to answer.
- 0–0.8s: staff planted; split face opens.
- 0.8–3.2: one extra hand points at each in turn and cups an ear; silence; the staff drops an ember that rolls to their feet. Each question comes quicker.
- 3.2–3.8: face shuts.
- 3.8–4.4: staff butt strikes once; a narrow flame stands up at each.
- 4.4–5.4: flames fold.
Team: stiffen when singled out, refuse with a head shake, burn (Burn).
Rhythm/direction: question, pause, quickening; from their feet.
Unlike: an interrogation.

**namekeeper, The Keeper of Erased Names**
Idea: she writes them on her own arm and wipes them off.
Why: she keeps names on herself and is ordered to destroy them.
- 0–1.0s: pushes up a sleeve; head bowed close.
- 1.0–3.0: a long finger writes quickly; as each name is finished, the same script appears across that hero.
- 3.0–3.6: she pauses, apologetic.
- 3.6–4.4: her palm wipes slowly down the arm; the script smears off and takes their colour.
- 4.4–5.4: pulls the sleeve down, holds the arm.
Team: stare at their own hands, look at one another as strangers (Hollow).
Rhythm/direction: scratching, one slow wipe; on their own bodies.
Unlike: she never faces them.

**authority, The Celestial Authority**
Idea: the law rolls over them like a great wheel.
Why: impersonal, full of eyes, stops for no one.
- 0–1.2s: the three wheels line up into one.
- 1.2–2.0: the great one tips out from behind it and touches the ground.
- 2.0–4.0: it rolls through the line at one speed, each eye looking at whoever it presses.
- 4.0–5.2: it rises at the far side and swings back behind the mask, which never turned.
Team: try to hold it off with raised arms, are rolled under, mouths shut (Silenced).
Rhythm/direction: steady grind; rolls across from the near flank.
Unlike: utterly even. The wheel stays visibly its own halo.

**mapmaker, The Mapmaker Who Stayed**
Idea: he rubs out the ground they stand on.
Why: they are on a part he hasn't finished.
- 0–1.0s: kneels; staff nib draws a border round their feet.
- 1.0–1.6: studies it with his one eye.
- 1.6–3.6: palm scrubs sideways three times; matching swathes of floor turn to blank paper.
- 3.6–4.3: blows the crumbs off; a pale gust crosses them.
- 4.3–5.5: redraws one line; ground returns.
Team: hop from vanishing patches, sink ankle-deep in blank, rub their eyes (Blinded).
Rhythm/direction: three strokes and a breath; sideways underfoot.
Unlike: a craftsman correcting work.

**echoes, the five Echoes** (`echo_*_3`, 75% to all)
Idea: each repeats, slowly and once, the last thing they did alive.
Why: they are still waiting at that moment.
- 0–1.2s: the echo goes grey and takes up that pose.
- 1.2–3.0: holds it: Gouen bearing a mountain on his back; Reiha at a rail, calling names; Bankoku facing everyone, glaive planted; Amakaze, finger on trigger; Hoshimi, thread and shears.
- 3.0–3.6: the release: Gouen sets it down; Reiha swings the anchor; Bankoku sweeps once; Amakaze fires; Hoshimi ties a knot, and it tugs.
- 3.6–4.8: looks to Toma, waiting.
Team: lean in to the held pose, take the release, stand again together.
Rhythm/direction: long hold, one release; from the front.
Unlike: memory, not aggression.

**lastwall, The Last Wall**
Idea: the wall falls on them.
Why: "no further": it puts all of itself in the way.
- 0–1.0s: draws up straight, arms to its sides; the belly gate shuts.
- 1.0–2.8: tips forward, barely at first; dust sifts.
- 2.8–3.4: falls fast and lands flat across the line, faces of the fallen heroes redrawn above the dust.
- 3.4–5.8: rebuilds course by course, sliding back upright in its place.
Team: look up, scatter too late, lie flat, climb out dazed (Stun).
Rhythm/direction: creeping, then crash; from above.
Unlike: whole-body collapse.

**vaelthar_foe, Vaelthar**
Idea: he closes his hand, a finger at a time, and the stars go out.
Why: he means to end it cleanly, before there were stars.
- 0–0.8s: stands composed, one open hand held out.
- 0.8–3.4: five fingers fold singly; with each, a band of sky stars and ground light vanishes.
- 3.4–4.2: fist shut; dim outlines only, no sound.
- 4.2–4.6: the thumb tightens; all of them are crushed inward.
- 4.6–6.0: he opens the hand; the world returns.
Team: huddle closer at every finger, then buckle, colourless (Hollow).
Rhythm/direction: five counts; darkness closing from the sky.
Unlike: courteous and tiny.

**starwave, The Wave That Eats the Stars**
Idea: the wave curls over them and closes behind.
Why: it includes everything it meets.
- 0–1.2s: the base draws back, dragging their feet toward it.
- 1.2–3.0: the crest climbs and rolls over their heads in one motion, hands trailing in the foam, down behind them.
- 3.0–4.0: inside the tunnel, dark; swallowed stars open one after another.
- 4.0–4.5: all brighten at once as the tunnel collapses.
- 4.5–6.0: it runs back.
Team: take each other's hands, squint, are flattened, rise still linked (Blinded).
Rhythm/direction: one long roll; over and from behind.
Unlike: they are inside the boss.

**perfects, the five Perfect companions** (`perfect_*_3`)
Idea: the correct cut, with no wind-up and no feeling.
Why: "you took out all the parts that were them."
- 0–1.5s: perfectly still; no idle breathing.
- 1.5–1.7: already in the finished cut. One white line.
- 1.7–3.0: the damage arrives late and silent.
- 3.0–3.2: back to rest instantly. In 10-30 all five pose identically in the same instant.
Team: flinch after the fact, mid-turn.
Rhythm/direction: one instant; straight ahead.
Unlike: no anticipation at all; this one is deliberately under 4s plus stillness.
Possible rule change: Perfect Kael's `_3` hits only the 2 weakest and Elyndra's is spiritual Slow. A truly joint move would need a new skill; visually, the others can mime.

**first, The First Existence**
Idea: it touches the ground, and they begin to stop being separate.
Why: no pain, no goodbye, no edges.
- 0–1.4s: the tall body bends all the way down, split face close, gentle.
- 1.4–2.0: one fingertip meets the floor.
- 2.0–4.0: pale light spreads; their outlines soften and run toward one another and into the ground.
- 4.0–4.8: it tilts its head, asking. They pull themselves apart, and that tearing is the damage.
- 4.8–6.5: it straightens.
Team: blur, reach to find their own hands, grip weakly (Attack Down).
Rhythm/direction: silent, no impact; spreading along the ground.
Unlike: not a blow.

## Table
| id (chapter) | acting part | shape over time | rhythm | danger from |
|---|---|---|---|---|
|severin (1)|level halberd|walk in, turn, back out|steps, one cut|front, throat height|
|warden (2)|lamp and legs|walks away|footfalls, snap|underfoot|
|kael_foe (2)|closed eyes, own shadow|still, then flinch|silence, one blow|behind, their shadows|
|judge (2)|both arms, hammer|unbroken lowering|one slow descent|above|
|pageeater (2)|one claw|bent low, reaching|drag, flick|side, along ground|
|goldcaptain (3)|crosswise shaft|upright advance|march count|front push|
|failed (3)|gold seam|stretched apart, snaps back|accelerating snaps|outward burst|
|orderking (3)|six hands|rooted still|clicks, unison|both sides, sliding|
|rootgate (4)|arms as door pullers|wide to closed|creak, latch|behind|
|toma_foe (4)|trailing sword, head|loop walk|stroll, late flare|through them|
|seer (4)|eyes|motionless coil|slowing blinks|above and below|
|hunter (5)|throwing arm, back|step, then haul|wait, miss, yank|behind, returning|
|ashcommander (5)|haft as lever|bent, leaning back|long strain, give|below|
|dragonfather (5)|whole skin, arms|walk in, flung open|hesitate, release|centre outward|
|champion (6)|trident|braced lunges|six quick, one held|straight front|
|deeplantern (6)|tendrils|hanging, lowering|hush, whisper|above|
|prisoner (6)|giant arms|spread, lean, hug|tender, inexorable|closing from sides|
|lastangel (7)|legs, halberd|sprint, walk back|accelerate, silence|head-on|
|azrael_foe (7)|fingers on blade|sinks to sitting|total stillness|spreading from him|
|schism (7)|seven necks|splits, collides|volley, reply, clash|both flanks|
|second (8)|two quarrelling arms|clenched, bursts|struggle, release|front-low, rising|
|inquisitor (8)|pointing hand, staff|upright|quickening questions|their feet|
|namekeeper (8)|finger, palm, own arm|curled inward|scratch, wipe|their own bodies|
|authority (8)|great wheel|body still, wheel rolls|even grind|near flank across|
|mapmaker (9)|palm|kneeling|three strokes|sideways underfoot|
|echoes (9)|the tool of their last deed|held pose|long hold, release|front|
|lastwall (9)|whole body|topples, rebuilds|creep, crash|above|
|vaelthar_foe (9)|one hand|poised stillness|five counts|sky closing in|
|starwave (10)|crest|arches over|one long roll|over and behind|
|perfects (10)|identical arms|no visible change|instant|straight front|
|first (10)|fingertip|tall, bows low|no impact|along ground from front|

I checked by hand against the finished ones (devourer, belfry, colossus, harvester, swallower, guardian, forgedragon): no two rows match on all four, and within a chapter no pair shares two columns. The closest look-alikes are in different chapters: walking cuts (severin, toma_foe), closing traps (rootgate, starwave) and counted closings (seer, vaelthar). Build those far apart or vary them further.
