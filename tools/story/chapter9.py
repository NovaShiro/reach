"""Chapter 9, The First Betrayer. Colour, sound and distance stop working."""
NAME = "The First Betrayer"; LV = (87, 95); TUNE = {}
MAPS = [("The Edge of the Map", "mapedge"), ("The White Desert", "whitedesert"), ("The First Ruins", "firstruins"), ("Vaelthar's Prison", "firstprison")]
ST = [
 ["Where the Ink Ends", "blankhusk blankhusk whitehound", {"pre": """
  H: The road stops here. I do not mean that it is broken. It has not been drawn any further.
  T: Then we'll walk where it isn't."""}],
 ["Half a Tree", "blankhusk blankhusk unmoth", {"pre": """
  D: That tree has no other side.
  K: Don't look at it for too long. It might get ideas."""}],
 ["Grass Remembers Green", "whitehound whitehound unmoth", {"pre": """
  A: My coat's going grey. It was red this morning. It was RED.
  Y: Say what colour it is. Out loud. It helps.
  A: It's red! It's the reddest coat in the world, and I'm stood in it!"""}],
 ["Echo, Without a Voice", "blankhusk blankhusk hollowsong whitehound"],
 ["The Surveyor's Dog", "whitehound! whitehound blankhusk", {"tip": "Nothing out here can be marked or blinded. Simple strength counts."}],
 ["A Line in the Dust", "unmade unmade blankhusk hollowsong", {"pre": """
  -: Somebody has drawn a line on the ground with a stick, and written beside it: THIS FAR, I AM CERTAIN."""}],
 ["Maps of Nothing", "unmoth unmoth firststone blankhusk", {"pre": """
  H: Hundreds of maps, pegged down with stones. They are all of this one place. They are all different. They are all signed by the same hand, and the hand gets older."""}],
 ["The Sound Goes", "hollowsong hollowsong whitehound whitehound", {"pre": """
  -: For eleven steps nobody can hear anything. Seraphine puts her hand on Toma's shoulder, and Toma puts his on Daigo's, and so they go on, in a row, like children.
  U: ...and that is why I always carry string. Oh! There we are."""}],
 ["Almost a Horizon", "firststone firststone unmade unmoth hollowsong"],
 ["The Mapmaker Who Stayed", "mapmaker* unmade", {"pre": """
  B: Don't step there! I have not finished there.
  T: How long have you been out here?
  B: The Divinities sent me to draw their borders. All of them. And I came to the last one, and I looked over, and there was no other side. You cannot leave a map unfinished. It is not done.
  B: You have a light in you. If I rubbed you out, just the once, I could see what the paper looks like underneath.""", "post": """
  B: Oh. Oh dear. It is only more paper, isn't it.
  H: Your maps are the best I have ever seen.
  B: Are they? ...Take one. Take this one. It is blank, but it is very accurate."""}],

 ["Footprints", "blankhusk blankhusk whitehound whitehound", {"pre": """
  T: Somebody's been here before us. One person.
  K: Put your foot in it.
  -: It fits.
  T: I've never been here.
  K: No. Not with this face."""}],
 ["White on White", "unmade unmade unmoth unmoth"],
 ["The First Echo", "echo_gouen blankhusk blankhusk", {"pre": """
  -: A giant is sitting in the sand. His hands are cracked like old lava. He looks up, and he has Toma's way of looking up.
  V: That was the first one. He was a miner. He held up a mountain so that the others could get out. I was so small then. I did not know how to tell him that he could put it down."""}],
 ["Sea Without Water", "echo_reiha unmade unmade", {"pre": """
  -: A captain is standing at the rail of nothing at all, and calling out names. She has reached four hundred, and begins again.
  V: She walked into the sea to bring them back. She got nearly all of them.
  Y: "She walked into the sea and the sea"... it was on the page."""}],
 ["The Undefeated", "echo_bankoku! whitehound hollowsong", {"pre": """
  V: He won every battle, and he came here afterwards, to ask me what the last one was going to be for. I did not have an answer."""}],
 ["One Shot Left", "echo_amakaze blankhusk hollowsong whitehound", {"pre": """
  V: Her finger was on the trigger for eleven years. She was so tired. She never missed, Toma. She only sometimes wished that she had."""}],
 ["The Weaver's Knot", "echo_hoshimi unmoth unmade unmade", {"pre": """
  V: She could see the thread that ran from her to me. She had the scissors in her hand. And then she tied a knot in it, for the next one to find. That was you.
  T: I... I think I felt that. When I was dying. Like something held."""}],
 ["What We Carry", "unmade unmade firststone hollowsong", {"pre": """
  T: So they were all me?
  V: No. They were all themselves. I was only with them. I think that is the thing I have been trying to understand all this time.
  T: What thing?
  V: That it was different, every time."""}],
 ["Five Fires", "firststone firststone hollowsong whitehound whitehound", {"pre": """
  -: Five small fires burn on the white plain, and there is an empty space beside each of them. Suzune puts down a blanket at every one."""}],
 ["Those Who Came Before", "echo_bankoku* echo_gouen echo_reiha echo_amakaze echo_hoshimi", {"pre": """
  -: They stand up, all five. They are not angry. They look like people who have waited a long time at a crossroads, to see whether you know the way.
  T: You want to know if I'm strong enough.
  -: The one in the middle shakes his head, and points with his glaive. Not at Toma. At those standing behind him.
  T: Oh. You want to know whether I'm alone.""", "post": """
  -: One after another they lay a hand on his chest, where the light is. Then there are five long shadows on the sand, and nobody to cast them.
  V: They said good luck. The last one said, "Mind the step."
  T: What step?""", "par": 14, "tip": "Five earlier carriers, with their own great skills. Only the one with the glaive has to fall. He stands in the middle."}],

 ["The Step", "firststone firststone unmoth", {"pre": """
  -: There is a step. It leads up on to a floor, and the floor is older than the ground.
  A: Who built this? What tools? There's no marks. It's like it was... decided."""}],
 ["Rooms Without a Purpose", "unmade unmade hollowsong blankhusk", {"pre": """
  H: No kitchens. No beds. No doors. Whoever lived here did not eat, or sleep, or go anywhere.
  Z: Nobody lived here. This is what we made on the first morning, before we had thought of any of that. We were showing off."""}],
 ["The First Morning", "whitehound whitehound unmoth firststone", {"pre": """
  Z: I remember it. We opened our eyes, and there was somebody else there. I cannot tell you what that was like. Somebody else! We laughed until we fell over.
  T: And before that?
  Z: Before that there was no "we"."""}],
 ["Stones That Fit", "firststone firststone firststone hollowsong"],
 ["The Mason's Mark", "firststone! unmade unmade unmoth"],
 ["Eight Handprints", "unmade unmade hollowsong hollowsong", {"pre": """
  H: On this wall. Handprints, pressed into the stone. Seven large ones.
  T: And a little one.
  Z: ...I had forgotten. There was a little one. It would not stay with the rest of us. It kept going off to look at things."""}],
 ["Sleepwalkers", "whitehound whitehound whitehound unmoth unmoth"],
 ["They Built It Together", "firststone firststone unmade hollowsong", {"pre": """
  Z: And this is the wall that we built at the end. Four who had wanted to end the world, and three who had not. It was the only thing we ever did together after the war began. We walled up our brother.
  S: And you never came to see him?
  Z: I did not know where it was. I helped to build it, and I asked them to take the memory out of me. It was easier."""}],
 ["Knock", "blankhusk blankhusk unmade unmade hollowsong", {"pre": """
  -: From the other side of the wall comes a knock. It is quite polite.
  D: He has heard us.
  K: He's heard us since Greyhaven."""}],
 ["The Last Wall", "lastwall* hollowsong", {"pre": """
  D: It is a wall. I have been a wall. Let me speak to it.
  D: You have done your work. Nobody could have done it better. But there is a man behind you, and there are friends of his in front. You may let us through.
  -: The wall thinks about this. Then it lifts one enormous hand of stone.
  D: ...It says that it would like to be sure.""", "post": """
  D: It was only proud. I understand that.
  -: Behind the wall there is no dark dungeon. There is a small room with a chair and a table. On the table lie four thousand years of notes, in very neat piles."""}],

 ["The Corridor of Clocks", "unmade unmade unmoth", {"pre": """
  H: Clocks, all of them stopped. He was counting. He stopped at one million.
  Y: Days?
  H: Mistakes in his own reasoning. He numbered them."""}],
 ["Notes in the Margin", "unmoth unmoth firststone hollowsong", {"pre": """
  H: "Error 414: assumed that Azrael would understand. He did not. Error 415: did not tell him."
  -: Azrael reads the page twice, and folds it up, and puts it inside his coat."""}],
 ["Whoever Guards the Guard", "firststone firststone whitehound whitehound"],
 ["The Argument for the End", "unmade unmade blankhusk hollowsong", {"pre": """
  H: He proves it. Step by step. If the thing behind us wakes, everyone who has ever lived is undone. Not dead: never been. If the world is ended first, then at least it will have happened. It is... Toma, I cannot find the mistake.
  T: Would he be sad about it?
  H: What?
  T: In the notes. Is he sad about it?
  H: ...On every single page."""}],
 ["A Room for Visitors", "whitehound! hollowsong unmade unmade", {"pre": """
  -: There is a second chair. There has never been anyone in it. Somebody has dusted it."""}],
 ["The Shape of the Lock", "firststone firststone unmoth unmoth hollowsong"],
 ["Seven Were One", "unmade unmade unmade whitehound whitehound", {"pre": """
  V: I remember now. All of it. Would you like me to tell you, or shall he?
  T: Is it bad?
  V: I do not know. I am the wrong one to ask. I am what it is about."""}],
 ["The Last Lamp", "blankhusk blankhusk blankhusk hollowsong unmoth"],
 ["Come In, It's Open", "firststone firststone unmade unmade hollowsong", {"pre": """
  -: The last door is not locked. It never was. He is sitting with his back to it, and writing.
  Q: One moment. I should like to finish the sentence.
  Q: There. You will be Toma. You have taken your time. Do sit down, there is a chair."""}],
 ["Vaelthar", "vaelthar_foe*", {"pre": """
  B: I shall be brief. There was one thing, and it was everything. It was whole, and it was not unhappy, for there was nobody there to be unhappy. Then a small part of it began to wonder. "What is it like," it asked, "to be somebody else?"
  B: It could not be answered, so it broke. Seven pieces fell out, and that was us. And the one that had asked fell the farthest. That is what you have in your chest. You are not carrying it, Toma. You are how it wakes up.
  T: And now it wants to go home.
  B: No. Home wants it. And when it is whole again, there will never have been a you. So: I end the world today, cleanly, and it will have existed. Or you talk me out of it. I have waited four thousand years for a better argument.
  T: I haven't got an argument. I've got them.
  B: That, I am afraid, is error number nine.""", "post": """
  B: ...Why did you not strike? There. At the end. You had me.
  T: You had a chair for visitors.
  B: That is not a reason.
  T: I know.
  -: For a long time Vaelthar looks at his notes. Then he takes the pen, and crosses out the first line on the first page.
  B: I had assumed that it was a problem. I had never considered that it might be a choice.
  Z: Hello, brother.
  B: Azrael. You have got old. I am sorry. That is error four hundred and fifteen. I meant to say it first.
  -: The lamp goes out. So do all the others. It is not dark. It is nothing at all.
  B: It has woken. It is where you began, Toma. It is in Greyhaven.""", "join": "vaelthar", "tip": "He is patient, and heals. Hollow and Silence do not touch him the way they touch others. Hit hard, and protect whoever is weakest."}],
]
