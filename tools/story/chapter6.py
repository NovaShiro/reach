"""Chapter 6, The Drowned Kingdom. Pressure, dark, and a voice that is pleased to see you."""
NAME = "The Drowned Kingdom"; LV = (63, 72); TUNE = {}
MAPS = [("The Storm Coast", "stormcoast"), ("The Coral City", "coralcity"), ("The Trench", "trench"), ("The Prison Beneath the Sea", "abyssgate")]
ST = [
 ["Where Did the Sea Go", "eel eel shell", {"pre": """
  T: I've never seen the sea. Where is it?
  -: The beach runs down, and down, past stranded ships and flapping fish, to a dark line on the horizon.
  K: It's usually closer."""}],
 ["Ships Standing on Sand", "hauler eel eel", {"pre": """
  D: Forty ships. No crews.
  R: They are not dead. They went to look at where the water was, and it called them, and they were so pleased."""}],
 ["The Harbour Bell", "shell shell singer", {"pre": """
  A: Somebody's ringing for high tide. There's no tide!
  U: Perhaps they are asking it to come home."""}],
 ["Fishwives' Advice", "eel eel lure singer", {"pre": """
  -: "Sea goes out like that when it takes a breath," says an old woman, packing her nets. "My mother's mother saw it. You've until it breathes out." She looks at Toma. "It'll be you it's holding its breath for.\""""}],
 ["Drowned Company", "hauler! singer eel", {"tip": "The Drowned slow you down and hold you in place, and then they hit harder. Someone who removes harmful effects helps a great deal."}],
 ["Walking on the Sea Floor", "shell shell eel eel", {"pre": """
  S: Every step we take out here is a step we must run back.
  Y: We will not run back. Do not ask me how I know. I am enjoying knowing something."""}],
 ["Songs in the Wreck", "singer singer hauler hauler"],
 ["The Herald", "eel eel hauler lure", {"pre": """
  -: A herald in blue mail rises out of a tide pool. "The Queen of Abyssia greets the one who carries the light," she says, "and begs him, on her knees, to go away."
  T: Why?
  -: "Because it asks for you by name.\""""}],
 ["Cloud Like a Wall", "shell hauler hauler singer eel"],
 ["The Harbour-Eater", "swallower* singer", {"pre": """
  D: The horizon is moving.
  K: That's not the horizon.
  -: It has three harbours in its belly already, and there is one left.
  T: There are still people in that town! Hold it here!""", "post": """
  -: The great jaws close on nothing, and it slides back, and the sea comes in behind it, all of it, with a sigh.
  -: "Take my hand," says the herald, "and breathe out. Trust me. Now breathe in."
  T: ...I'm breathing water. I'm BREATHING WATER!
  K: Yes, all right."""}],

 ["Palace Lights", "shell shell singer", {"pre": """
  -: Towers of coral, streets of pearl, and lamps with small patient fish in them. Soldiers stand at every corner, and all of them look down, never up.
  A: What's holding all this up?
  -: "Habit," says the herald."""}],
 ["The Queen Receives", "eel eel lure singer", {"pre": """
  -: The Queen of Abyssia has not slept for a month. "There is a prison under my palace," she says. "It is older than the sea. The sea was put there to keep it shut. There were seven seals."
  S: And now?
  -: "One," says the Queen."""}],
 ["Pearl Market", "hauler hauler shell singer"],
 ["The First Broken Seal", "shell shell eel lure", {"pre": """
  H: It was not forced. Look at the edges. It opened like an eye.
  Y: When?
  H: There is a tide clock beside it. The night Greyhaven burned.
  T: That's when I died."""}],
 ["The Second to the Sixth", "shell! shell singer eel", {"pre": """
  H: Hallowmere. Aurelion. The Hart. The Crater. Every time you woke up a little more, one of these went.
  T: So it's me. I'm doing this.
  V: No, little flame. We are. I am so sorry. I did not know that it could hear me too."""}],
 ["Current Against Us", "eel eel eel hauler singer"],
 ["The Guards Who Hum", "singer singer hauler shell", {"pre": """
  D: The guards at the lower gate are humming. All of them. The same tune.
  R: That is the seventh seal's tune. It is trying to teach them how to open it."""}],
 ["A Vote to Hand Him Over", "shell shell hauler lure eel", {"pre": """
  -: The council has voted. Nine for giving Toma to the thing below, and nine against. They ask the Queen.
  T: If I went down there alone. Would it stop?
  S: No. That is not on the table, and if you put it there again I will take the table away."""}],
 ["Doors That Hold", "hauler hauler eel eel lure"],
 ["The Queen's Champion", "champion* eel", {"pre": """
  B: I am Tethis. I have kept this gate for three hundred years, and I lost six seals in one autumn. I will not lose the last because a boy was curious.
  T: I'm not here to open it.
  B: Nobody ever is. Raise your blade. If you cannot get past me, you cannot live through what is behind me, and it will be kinder to find that out here.""", "post": """
  B: ...Good. Good. You are strong. I was so hoping you would be.
  B: Go down through the trench. Do not follow any light. It has learned to use lights. And if you hear a voice you love, count its breaths. It forgets to breathe."""}],

 ["Past the Last Lamp", "lure eel eel", {"pre": """
  T: I can't see my hand.
  U: Everyone call your name, one after another. Again. We will do that all the way down."""}],
 ["Counting Names", "lure lure hauler", {"pre": """
  -: "Toma." "Seraphine." "Daigo." "Akane." "Shiori." "Rin." "Kael." "Draeven." "Elyndra." "Suzune." "Hana."
  U: Who is Hana?
  -: Nobody answers. Somewhere to the left, somebody giggles."""}],
 ["Bones of the First Whale", "shell hauler singer lure"],
 ["The Weight of Water", "shell shell eel eel singer", {"pre": """
  W: I hate this. I'm a fire thing. I'm a fire thing at the bottom of the sea.
  K: On the bright side, no hunters.
  W: ...That's actually true."""}],
 ["It Has Learned Our Voices", "lure! singer hauler eel", {"pre": """
  -: "Toma, help me!" cries Seraphine, from below.
  S: I am standing next to you.
  T: I know. You said "help me". That's how I knew."""}],
 ["Lights in a Row", "lure lure lure eel"],
 ["The Voice From Greyhaven", "singer singer hauler shell", {"pre": """
  -: "So, after all this time," says the dark, "one of you finally survived."
  T: That's... that's what you said to me. When I died.
  V: I never said that.
  T: You did. I heard you laugh.
  V: Toma. I was asleep. I have never laughed in my life. I thought that was you."""}],
 ["Deeper Than Deep", "eel eel shell shell lure"],
 ["Who Was It, Then", "hauler hauler singer lure lure", {"pre": """
  T: Something was with me when I died. It talked to me. It sent me back.
  Y: It did not send you back. You did that. It only noticed.
  K: And it's been waiting for you to come down and say hello."""}],
 ["The Lantern of the Deep", "deeplantern* eel eel", {"pre": """
  -: A light, warm and yellow, like a window in Greyhaven. A figure stands in front of it. "You must be frozen," says Suzune's voice. "Come in, love. Come in."
  U: (quietly) I would never let the soup boil like that.
  T: Everybody shut your eyes. On three.""", "post": """
  -: The window goes out. Below it are steps, cut for feet much larger than theirs.
  V: I know this place. I do not want to go down there. Is that being afraid?
  T: Yes. That's what that is.
  V: How do you do anything?
  T: You do it anyway, with your hand in somebody else's."""}],

 ["Steps for Giants", "shell shell hauler", {"pre": """
  H: The writing on these walls is not a language. It is one word, over and over, by many different hands. "Stay. Stay. Stay.\""""}],
 ["The Empty Cells", "eel eel hauler lure", {"pre": """
  S: A prison with a thousand cells, and one prisoner?
  H: These were for the guards. They locked themselves in, so that they could not be talked into it."""}],
 ["Chains as Thick as Towers", "shell shell singer hauler"],
 ["Something Hums Along", "singer singer lure eel eel"],
 ["The Seventh Seal", "hauler! shell singer lure", {"pre": """
  -: The last seal is a plain round door. It has a handprint in the middle. The handprint is exactly the size of Toma's.
  T: I'm not touching it.
  -: The door says, very gently: "You don't have to.\""""}],
 ["Cracks", "eel eel hauler hauler singer"],
 ["The Queen's Last Order", "shell shell shell singer", {"pre": """
  champion: The Queen orders every living soul up to the surface. The city is lost. I have come down to stand here.
  D: There is room beside me.
  champion: ...It has been a long time since anyone offered me that."""}],
 ["Pressure", "lure lure hauler eel eel"],
 ["The Door Opens Inward", "shell hauler singer lure eel", {"pre": """
  V: It is one of us.
  T: One of who?
  V: I do not know what the word is. When you broke a loaf, as a child, there were always crumbs. It is a crumb, Toma. And so am I."""}],
 ["The Prisoner", "prisoner*", {"pre": """
  B: Toma Hibiki. Of Greyhaven. You like barley bread, and you are afraid of being a burden. I have been so looking forward to this.
  T: What are you?
  B: I was here first. We all were. Then somebody drew a line and said, this is you, and that is me. It hurt. It still hurts. Doesn't it hurt?
  B: You have the piece that started it. Give me your hand. It will be so quiet.""", "post": """
  B: You are all... so separate. How do you bear it?
  -: It smiles at him with great love, and comes apart, like a sandbank when the tide turns. What was inside does not die. It goes up, through the water, through the sky.
  Y: It is out. It was only a small one. Now the rest will know that the door can be opened.
  champion: The sea is rising. Hold on to me!
  -: They come up into grey daylight, on a shore none of them has ever seen. The sand is glass. There are swords standing in it, as far as the eye can see.
  -: And a man is waiting there. He has left no footprints.""", "tip": "It heals itself a little every turn. Stop its healing with Wither or strike hard and fast."}],
]
