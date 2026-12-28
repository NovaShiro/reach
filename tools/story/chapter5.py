"""Chapter 5, The Last Dragonblood. Ash, iron, and a family matter. Draeven's chapter."""
NAME = "The Last Dragonblood"; LV = (56, 64); TUNE = {}
MAPS = [("The Ash Plains", "ashplain"), ("Fortress of Bones", "bonefort"), ("The War Foundries", "foundry"), ("The Last Crater", "crater")]
ST = [
 ["It Snows Ash", "ashsoldier ashsoldier forgehound", {"pre": """
  W: When I was small this was all grass. You could see the wind coming from a day away.
  T: What did they burn?
  W: Us."""}],
 ["Bones With Flags On", "ashsoldier ashsoldier warpriest", {"pre": """
  S: The Ashen Empire puts its flags on dragon bones. They call it a victory ground.
  W: That one was called Sarn. She taught swimming."""}],
 ["Tracks of the Hunt", "dragonhunter forgehound forgehound", {"pre": """
  D: Fresh tracks. Twelve men and dogs. They walk in a line. They are looking for something.
  W: For me. News travels. The last one got away."""}],
 ["Dry River", "slagcairn ashsoldier ashsoldier warpriest"],
 ["The Ear Collector", "dragonhunter! forgehound ashsoldier", {"tip": "Hunters aim their chains at your fastest fighter. Let somebody slow and sturdy draw the attack."}],
 ["A Name in the Ash", "forgehound forgehound ashsoldier warpriest", {"pre": """
  -: Somebody has drawn in the ash with one claw, and the wind has not taken it yet. A small flame in a circle.
  W: That's a nursery sign. "Little ember, come home." You draw it outside the cave, so the hatchlings can find the door.
  Y: How old is the drawing?
  W: This morning."""}],
 ["Sleeping in Armour", "ashsoldier ashsoldier dragonhunter warpriest"],
 ["The Truth About the Peace", "slagcairn slagcairn ashsoldier warpriest", {"pre": """
  W: You want to know how it ended? We had a peace treaty. We gave a feast. We came down out of the high caves, all of us, with the children. And they were waiting at every single door.
  S: Every door? How did they know?
  W: Eleven years in a cell, and that's the only thing I ever thought about."""}],
 ["Smoke on Four Sides", "forgehound forgehound ashsoldier ashsoldier dragonhunter"],
 ["The Hunter of the Last Dragon", "hunter* ashsoldier", {"pre": """
  B: There he is. Four hundred and six of you I have on my wall, and one empty nail.
  W: Varr. You got old.
  B: I got patient. Do you know what they pay me? Nothing, any more. I just can't stand an unfinished set.""", "post": """
  W: Who told you where the doors were?
  B: (laughing) You don't know? You really don't? It came in a letter. Lovely handwriting. A map, with every cave marked, and how many slept in each.
  B: Ask at the fortress. We kept it. You keep a thing like that.
  -: Draeven stands there a while. Then he takes one nail out of the old man's belt and throws it into the ash."""}],

 ["A Gate Made of Ribs", "ashsoldier ashsoldier warpriest", {"pre": """
  A: They built the whole fortress out of... Draeven, you don't have to come in here.
  W: I know every one of these. I'm not going to walk around them. I'm going to walk through and say hello."""}],
 ["The Armoury", "slagcairn ashsoldier dragonhunter warpriest", {"pre": """
  A: These swords are warm. I don't mean from the forge. I mean warm like a hand.
  A: I don't want to touch them. I've never not wanted to touch a sword."""}],
 ["Drums on the Wall", "ashsoldier ashsoldier ashsoldier warpriest"],
 ["Kael Reads the Guard Roster", "dragonhunter dragonhunter forgehound", {"pre": """
  K: Good news: half of them are drunk. Bad news: it's the half that can't shoot anyway."""}],
 ["The Kennelmaster", "forgehound! forgehound forgehound warpriest"],
 ["The Mess Hall", "ashsoldier ashsoldier slagcairn dragonhunter", {"pre": """
  -: A young soldier drops his spoon and puts up his hands. He is perhaps sixteen.
  -: "They said the dragons ate children," he says.
  W: They said you did. Go home. Take the back stairs, there's a big man there who'll give you soup."""}],
 ["What the Priests Burn", "warpriest warpriest ashsoldier ashsoldier"],
 ["The Letter", "dragonhunter ashsoldier ashsoldier warpriest forgehound", {"pre": """
  H: Here. It is framed. They framed it.
  H: Forty-one caves. How many in each. Which of them are sick, and cannot fly. "Come on the night of the feast. They will not be armed." There is no name, only a sign at the bottom. A small flame in a circle.
  W: Give me that.
  W: ...I know this hand. It taught me my letters."""}],
 ["Every Hiding Place", "slagcairn slagcairn dragonhunter dragonhunter warpriest", {"pre": """
  T: Draeven. Talk to us.
  W: He used to do the little tail on the G like that. He said it was the only vanity he allowed himself.
  T: Who did?
  W: Keep walking."""}],
 ["The Commander of the Fortress", "ashcommander* warpriest", {"pre": """
  B: I was there that night. I am not proud of it, and I am not sorry. I had orders, and they had wings.
  W: Who brought the letter?
  B: He brought it himself. A big man in an old red cloak. He put it on the table and said, "Do it quickly." And then he wept like a child, and then he asked for work.
  B: He runs the foundries now.""", "post": """
  -: Skarn sits down against his own wall, and looks at his shield as if somebody else had left it there.
  B: He never took any pay. I always thought that was strange.
  W: Which way are the foundries?"""}],

 ["The River Runs Orange", "forgehound forgehound slagcairn", {"pre": """
  H: The furnaces have no coal. There is no coal in this whole country, I looked it up. What do they burn?
  A: Listen to them. They're not roaring. They're beating."""}],
 ["Hearts", "slagcairn ashsoldier warpriest warpriest", {"pre": """
  A: There's one in every furnace. A dragon's heart. Still going. It never went out, so they never let it stop.
  -: Akane, who has never in her life left a fire alone, takes a bucket of sand, and puts it out, and says something to it that nobody else can hear.
  A: One down. How many furnaces?
  H: Four hundred and six."""}],
 ["Shift Change", "ashsoldier ashsoldier dragonhunter forgehound"],
 ["The Pipes", "slagcairn slagcairn forgehound warpriest", {"pre": """
  H: I have seen these pipes before. This joint. This valve. They are the same as in Aurelion.
  S: The Empire and the Kingdom have been at war for thirty years.
  H: Then somebody sold the same drawings to both. And look at the stamp. A white wing.
  S: ...That is the Order's stamp. That is my Order's stamp."""}],
 ["Overseer of the Bellows", "slagcairn! warpriest forgehound forgehound"],
 ["Seraphine's Seal", "dragonhunter ashsoldier ashsoldier warpriest", {"pre": """
  S: I guarded a wagon once. Eleven years ago, my first command. We were told it was medicine, for the south. I was so careful with it. I walked beside it in the rain.
  T: You didn't know.
  S: No. That is what the Captain of Aurelion said as well."""}],
 ["Sparks", "forgehound forgehound forgehound ashsoldier warpriest"],
 ["The Red Cloak", "dragonhunter dragonhunter ashsoldier slagcairn", {"pre": """
  -: High up on the iron bridge stands a tall man in an old red cloak. He looks down at Draeven for the length of one breath.
  W: Wait! WAIT!
  -: The man turns away and pulls a lever, and the whole hall begins to move."""}],
 ["Chains Go Taut", "slagcairn slagcairn ashsoldier ashsoldier warpriest"],
 ["The Forged Dragon", "forgedragon* warpriest", {"pre": """
  A: They built one. They cut them up, and then they missed them, and they built one.
  W: There's only one heart in there. It's too big for a grown one. That's a queen's.
  W: Hello, Grandmother. I'm sorry that it's so loud.""", "post": """
  -: The iron falls off piece by piece. The heart goes on alone for a moment, slow and huge and easy. Then it stops, because it may.
  W: He put her in there. He took his own mother, and he put her in there.
  V: He was guarding something with her. I can feel what it was. There is a hole under this country, and something has been turning over in its sleep.
  T: Where does the red cloak live?
  W: In the crater. Where we were born. Where else would he go?"""}],

 ["Down Into the Crater", "forgehound forgehound slagcairn", {"pre": """
  W: You don't have to come. It's a family thing.
  D: Yes.
  W: Yes what?
  D: It is a family thing. So we are coming."""}],
 ["Nursery Caves", "ashsoldier ashsoldier warpriest forgehound", {"pre": """
  -: The caves are swept. There are forty small beds, and every one of them is made.
  W: He makes the beds. He's been making the beds."""}],
 ["Old Songs on the Wall", "slagcairn warpriest warpriest dragonhunter"],
 ["The Imperial Rear Guard", "dragonhunter dragonhunter ashsoldier ashsoldier"],
 ["The Bell for Supper", "forgehound! forgehound slagcairn warpriest", {"pre": """
  -: Somewhere below a bell is rung, three times, the way one calls children in.
  W: Nobody's rung that in eleven years.
  Y: He has rung it every evening for eleven years. It is only that nobody was here to hear."""}],
 ["Something Breathes Under the Floor", "slagcairn slagcairn slagcairn warpriest", {"pre": """
  Y: Under the crater there is a door, and behind the door something is asleep. The fire above keeps it warm, and so it sleeps. If the fire should go out...
  H: Four hundred and six hearts. That is what they were for."""}],
 ["Embers Don't Lie", "ashsoldier ashsoldier dragonhunter dragonhunter warpriest"],
 ["Little Ember", "forgehound forgehound slagcairn dragonhunter", {"pre": """
  -: "Little ember," says a voice in the dark. "You have grown so tall. You are standing like your mother. Turn round and go home."
  W: This is home.
  -: "No," says the voice. "I made sure of that.\""""}],
 ["The Last Steps", "slagcairn slagcairn ashsoldier warpriest warpriest"],
 ["Draeven's Father", "dragonfather*", {"pre": """
  W: Forty-one caves, Father.
  B: I know how many. I count them at night. There is a thing below us that would have eaten the world, and the only bed it will lie in is made of dragon fire. All of it. I was shown. I asked if my own would be enough. I asked that first, boy.
  T: Who showed you?
  B: People with white wings, and very sad faces. And I gave them everybody. Everybody but one. I told them forty hatchlings. There were forty-one.
  W: You should have told us.
  B: You would have fought.
  W: YES!""", "post": """
  B: ...You fight like all of them at once.
  W: Was it true? What's under the floor?
  B: It is true. And it has been awake since the autumn. All that, and it only slept for eleven years. I gave them eleven years.
  W: Get up. No. I'm not forgiving you. I don't think I'm ever going to. But you'll put the fires out, properly, one by one, and you'll say their names. All of them. I'll check.
  B: And the thing below?
  Y: It has a brother, under the sea. That one has seven locks, and six of them are broken.
  T: Then we're going to the sea.""", "tip": "When he is wounded he breathes fire over everyone. Bring healing, and water fighters."}],
]
