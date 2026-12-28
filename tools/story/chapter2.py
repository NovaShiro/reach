"""Chapter 2, The Hollow Blade. A ghost story: nobody screams, people are simply gone."""
NAME = "The Hollow Blade"; LV = (32, 42); TUNE = {}
MAPS = [("The Fog Moor", "moor"), ("The Set Tables", "settlement"), ("City of Remembering Dead", "deadcity"), ("Hall of Records", "records")]
ST = [
 ["The Road Under the Fog", "foghusk foghusk moth", {"pre": """
  H: Nocthar. The sun has not come up here in nine hundred years. They say the dead moved in because nobody else wanted the rooms.
  T: And they'll know what an Origin Fragment is?
  H: The dead remember everything. It is the living who are careless with paper.
  R: Stay close. There are people walking beside us.
  T: I don't see anyone.
  R: No. That is what is wrong with them."""}],
 ["Two Pedlars", "foghusk foghusk lost", {"pre": """
  -: Two pedlars sit by a cold fire and argue about a village.
  S: Which village?
  -: "Hallowmere," says the first. "Good beds there. I slept in one last spring." "There is no such place," says the second. "I've sold on this road for thirty years."
  H: It is not on my map either.
  -: "It was on mine," says the first pedlar. He turns his map over, and then he turns it back."""}],
 ["Milestone With No Name", "restless foghusk foghusk pagemoth"],
 ["Somebody Else's Lantern", "lost lost mourner", {"pre": """
  D: Light, ahead. It moves when we move.
  T: Somebody who knows the way?
  D: Somebody who knows ours."""}],
 ["What the Fog Kept", "foghusk! lost lost", {"tip": "The Faceless are hard to hit while they are healthy. Fighters with high accuracy, or attacks that hit everyone, wear them down."}],
 ["Boots by the Roadside", "restless restless mourner", {"pre": """
  A: Boots. A pair. Standing up, laces tied.
  A: Now who ties their laces and then leaves without the boots?
  R: No one left. The boots are where the walking stopped."""}],
 ["The Moor Counts Us", "foghusk foghusk pagemoth pagemoth"],
 ["Hallowmere, Two Miles", "restless lost lost mourner", {"pre": """
  T: A signpost! "Hallowmere, two miles." So it's real.
  U: Toma. I wrote down everyone who set out this morning. I have a line here with no name on it.
  T: You forgot to finish it.
  U: I do not forget. There is a line, and it is my writing, and I do not know whose it is."""}],
 ["The Light Turns Back", "foghusk foghusk lost pagemoth mourner"],
 ["The Lamp Carrier", "warden* lost lost", {"pre": """
  B: Travellers. You are late, and the beds are cold. Follow my light.
  S: Who are you?
  B: I bring people to Hallowmere. I have brought so many. I never see them come back, so they must like it there.
  T: What does it look like, this Hallowmere?
  B: ...I do not remember. Follow my light.""", "post": """
  -: The lamp goes out. Behind it, where there was only fog, there is a street.
  R: He was a guide once. He kept doing it after there was nowhere left to guide them.
  T: Then let's see where they all went.""", "tip": "When the lamp grows bright, a huge attack follows. Break his Resolve or interrupt him."}],

 ["Tables Laid for Supper", "lost foghusk foghusk pagemoth", {"pre": """
  A: The soup's still warm. Bread's cut. There's a cradle, and it's rocking.
  D: No blood. No broken doors.
  S: I have seen what Devourers leave. They leave holes. This is as if somebody had simply stopped the sentence."""}],
 ["The Schoolroom", "pagemoth pagemoth lost lost", {"pre": """
  H: The children were copying letters. Look, here is a boy's page. "My name is".
  T: My name is what?
  H: That is where it stops. On every single page."""}],
 ["Someone on the Roof", "restless restless foghusk lost", {"pre": """
  D: We are being followed.
  T: The dead?
  D: The dead do not step around the loose tiles."""}],
 ["The Well", "foghusk foghusk foghusk mourner"],
 ["The Mayor's Chair", "restless! mourner lost lost", {"pre": """
  U: The town ledger. Four hundred pages, all ruled, all numbered. All empty.
  U: Do you know how long it takes to rule four hundred pages? Nobody does that for a town with nobody in it."""}],
 ["A Cat, Unharmed", "lost lost pagemoth pagemoth", {"pre": """
  -: A grey cat sits on a windowsill and waits to be fed.
  R: She remembers them. She says the big ones went first, and then the small ones, and nobody was even upset.
  R: She says one man came afterwards, and sat with her, and was sad. He smells of rain and steel. He is behind you."""}],
 ["Footsteps, Politely", "restless restless lost mourner"],
 ["The Last Lit Window", "foghusk foghusk lost pagemoth mourner", {"pre": """
  S: Whoever you are, you have had six chances to put a knife in us.
  -: "Seven," says somebody in the dark. "You missed the one at the well.\""""}],
 ["No Names on the Graves", "restless restless lost lost mourner", {"pre": """
  T: Even the headstones are blank.
  R: The dead under them cannot tell me who they are. They are so embarrassed, Toma. They keep apologising."""}],
 ["The Hollow Blade", "kael_foe*", {"pre": """
  B: That thing in your chest. I felt it from across the moor. I had a drink in my hand, and I dropped it. That was a good drink.
  T: You know what it is?
  B: I know what it did to the last one who carried it. So here is what happens now. I try to kill you, quite hard. If you die, I was right and you'll thank me later.
  T: And if I don't?
  B: Then I'll have to buy another drink.""", "post": """
  B: Enough! Enough. Blade down. See? Down.
  B: He moved like you. Not at first. At first he was only a frightened boy with too much light in him.
  S: Who?
  B: I don't know. That's the trouble. I knew him well enough to grieve for him, and somebody has cut out his name and his face, and left me the grief.
  B: Kael. Dead since the reign of someone forgotten. You're going to the city, to ask the old ones. So am I. I'd rather have you in front of me than behind.""", "join": "kael", "tip": "He goes for whoever is weakest, wherever they stand. Keep your team healthy, and do not let him sheathe his blade in peace."}],

 ["The Gate of Quiet", "mourner restless restless", {"pre": """
  K: Rules of the city. Do not run. Do not whistle. If somebody asks how you died, make something up, they like a story.
  T: I did die, actually.
  K: Then you'll be popular."""}],
 ["Candle Street", "mourner mourner restless restless", {"pre": """
  H: They have a library. Kael, they have a library, with the authors in it!
  K: Bring money. Dead authors are worse than living ones."""}],
 ["The Tea House of Regrets", "lost lost restless mourner", {"pre": """
  T: We're looking for someone who carried an Origin Fragment. A long time ago.
  -: Every cup in the tea house is put down at the same moment.
  K: Good. Nobody run."""}],
 ["Whispers in the Colonnade", "pagemoth pagemoth mourner restless restless"],
 ["The Duellist of the Bridge", "restless! restless lost mourner", {"pre": """
  -: A dead man on the bridge asks every visitor for one good duel. He has been winning for two centuries, and is tired of it.
  T: Don't hold back, then.
  -: "Oh," he says. "Oh, thank you.\""""}],
 ["The Widow's Account", "mourner mourner lost lost", {"pre": """
  -: "There was a girl," the widow says. "Three hundred years ago, or four. She had light under her skin, and she was kind to my son. Everyone loved her."
  T: What was her name?
  -: "That is what I am telling you," says the widow. "There was a girl.\""""}],
 ["Moths in the Archive Stair", "pagemoth pagemoth pagemoth restless"],
 ["Kael's Grave", "restless restless foghusk mourner", {"pre": """
  T: Kael, this one has your name on it.
  K: Nice stone. I come by now and then to pull the weeds.
  T: Who killed you?
  K: Someone I turned my back on. I only ever did that with one person. You see why I'd like the name."""}],
 ["Summoned to Court", "mourner restless restless lost lost"],
 ["The Judge of the Dead", "judge* restless restless", {"pre": """
  B: This court has heard that the living ask after the carriers. That matter is sealed. It was sealed by request.
  K: Whose request?
  B: The question is out of order. The dead are at peace because they do not know what they have lost. I will not have it told.
  T: They aren't at peace. They're putting down their cups.""", "post": """
  B: ...The court is... overruled.
  B: Three carriers passed through this city. A boy. A girl. A soldier. Each came to ask what you ask. After each one, a place went missing, and all who had ever known them forgot.
  S: Because of the Fragment?
  B: Because of what looks for it. Go down to the Hall of Records, if you must. The page is there. It should not be. Something down there eats them."""}],

 ["Down Among the Books", "pagemoth pagemoth lost", {"pre": """
  H: Every birth and death since the first king. Every town that ever paid tax. Every town that ever existed, then.
  K: Look at the shelves.
  H: There are gaps. No. There are far more gaps than books."""}],
 ["Paper Snow", "pagemoth pagemoth pagemoth mourner"],
 ["The Clerk Without a Mouth", "lost lost lost mourner", {"pre": """
  -: A clerk without a face holds up a sheet of paper. It says: PLEASE BE QUIET. IT IS READING."""}],
 ["Shelf by Shelf", "restless restless pagemoth pagemoth", {"pre": """
  H: Hallowmere! Here it is. "Founded in the eleventh year. Sixty hearths. Known for its pears."
  T: Shiori, the ink.
  H: It is... no! No, no. Stop that. Give it back!
  -: The words lift off the page like small flies, and go down into the dark all in one direction."""}],
 ["Something Turned a Page", "lost! pagemoth pagemoth foghusk foghusk"],
 ["Index of Carriers", "restless restless lost mourner pagemoth", {"pre": """
  H: Read quickly. All of you, a line each, out loud, before it goes.
  S: "The boy was called"... it is gone.
  D: "She walked into the sea and the sea"... gone.
  K: "The soldier trusted one friend, a swordsman, who"...
  T: Kael?
  K: ...Gone. It's gone. Keep walking."""}],
 ["The Reading Lamp Goes Out", "foghusk foghusk foghusk pagemoth mourner"],
 ["The Page That Knows You", "lost lost restless restless mourner", {"pre": """
  T: This one's new. The ink's still wet.
  T: "The fourth was a farmer's boy from a village called Greyhaven, which"...
  U: Which what, Toma?
  T: That's all there is. So far."""}],
 ["The Oldest Shelf", "pagemoth pagemoth lost lost restless", {"pre": """
  R: There is nobody down here. Not one dead person. They will not come this far.
  R: Something is chewing."""}],
 ["The Page Eater", "pageeater* lost lost", {"pre": """
  K: So that's you. You're what sat down in the middle of my life and had a meal.
  -: It does not look up. It runs one long finger under a line, slowly, like someone enjoying a word.
  T: That's the page with Greyhaven on it.
  T: No. Not again. Not even on paper.""", "post": """
  -: The pages come down like snow. For a moment every one of them can be read.
  H: "The Fragment has been carried before. Each time it was found, a place was taken out of the world, so that nobody would remember to look for it again." And here is the seal at the bottom.
  S: That is not a devil's mark. That is a royal seal. Aurelion.
  K: The Kingdom of Dawn. White walls, free bread, no crime. I've always wondered what a place like that is hiding.
  V: They took something from a friend of mine, once. I did not know I could still be angry.
  T: ...I think we're going to Aurelion.""", "tip": "Hollow stops your fighters from gaining Resonance. Win quickly, or bring someone who can remove it."}],
]
