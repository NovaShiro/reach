"""Chapter 4, The Forgotten Oracle. A green place where someone knows everything, until she does not."""
NAME = "The Forgotten Oracle"; LV = (49, 57); TUNE = {}
MAPS = [("The Whispering Edge", "whisper"), ("The Canopy City", "canopy"), ("The Pool of Futures", "futures"), ("The Dead Grove", "deadgrove")]
_g = {"id": "elyndra", "lv": 50}
ST = [
 ["You Are Late", "greenwisp greenwisp thornhound", {"guest": _g, "pre": """
  Y: You were to arrive yesterday, at noon. It was to be raining.
  T: Sorry?
  Y: It did not rain. You did not arrive. I waited with an umbrella. I have never had to wait before. I did not know what to do with my hands.
  W: You're the Oracle. You told Aurelion where to dig.
  Y: Yes. I will answer for it. But not here, because in a moment... in a moment, I think, something will happen. I do not know what! Look out!"""}],
 ["Trees That Lean In", "greenwisp greenwisp mosscairn", {"guest": _g, "pre": """
  Y: The forest talks. It is mostly gossip. Today it says there is a boy with a hole in him, and in the hole there is a light.
  T: What does it say about you?
  Y: That I look tired. Trees are very direct."""}],
 ["The Answer to Draeven", "thornhound thornhound greenwisp", {"guest": _g, "pre": """
  Y: You wish to know why. I saw two roads. In one, Osric finds the light, and two hundred people suffer. In the other he does not, and there is a war, and four hundred thousand die. Your mother among them, at the age of nine.
  W: You could have told them both roads.
  Y: I left out the cellar. I told myself it would only frighten them. That is what I will answer for."""}],
 ["Moss Over Everything", "mosscairn mosscairn greenwisp silentone", {"guest": _g}],
 ["The Wrong Hound", "thornhound! greenwisp greenwisp", {"guest": _g, "pre": """
  Y: It will jump left.
  -: It jumps right.
  Y: ...How do you live like this? Every day? With things just happening?
  K: Badly. You get used to it.""", "tip": "Thornhounds are tougher while they are healthy. Bring them below half and they fall quickly."}],
 ["Mushroom Lanterns", "dreammoth greenwisp greenwisp", {"guest": _g}],
 ["The Path Changes Its Mind", "thornhound thornhound mosscairn", {"guest": _g, "pre": """
  D: We passed this tree before.
  Y: No. The tree passed us. It is moving away from something in the middle of the wood. They all are. One finger's width a day.
  D: Trees do not run.
  Y: They are doing their best."""}],
 ["Quiet Birds", "greenwisp greenwisp dreammoth silentone", {"guest": _g}],
 ["A Voice in the Bark", "thornhound mosscairn silentone greenwisp", {"guest": _g, "pre": """
  V: I have been here. Before the forest. This was all water, and it was so quiet.
  T: Who are you, really?
  V: I am not trying to be mysterious. I do not know. I only know that you woke me, and that I am glad."""}],
 ["The Gatekeeper of Roots", "rootgate* mosscairn", {"guest": _g, "pre": """
  Y: He has kept this gate since the first acorn. He will ask your business. Say "to listen", and he will let you pass.
  T: To listen!
  -: The gate looks at Toma for a long time. Slowly, both its hands close.
  Y: That is not what happens. That is not what ever happens!""", "post": """
  Y: He was afraid of you. He held on to the ground so hard that it tore.
  T: I just want to know what I've got in me.
  Y: So do I. I came to this road to find out who you think you are. I had seen every tomorrow there is, down to the last one. Then you died in Greyhaven, and got up again, and it all went dark.
  Y: I am coming with you. That is not a prophecy. I have simply decided it. What an odd feeling.""", "join": "elyndra"}],

 ["City in the Leaves", "greenwisp greenwisp silentone", {"pre": """
  -: Rope bridges, round houses, ten thousand lanterns. The people here greet Elyndra with their hands over their hearts, and do not meet her eyes.
  T: They're scared of you.
  Y: Everybody here knows that I know how they die. It makes for short conversations."""}],
 ["The Tree That Raised Kings", "mosscairn thornhound thornhound", {"pre": """
  H: Every tree here has a soul. They can be asked things. It is like a library which can say no.
  A: This one isn't saying anything.
  Y: Ask again.
  A: I've been knocking for ten minutes."""}],
 ["A Funeral With No Body", "silentone silentone greenwisp greenwisp", {"pre": """
  -: They bury an acorn. The singer opens her mouth, and stands there, and closes it again.
  R: The song has gone. It did not die. I would have heard it die. It is only... not anywhere."""}],
 ["Low Bridges", "thornhound thornhound greenwisp dreammoth"],
 ["The Oldest Silence", "mosscairn! silentone greenwisp greenwisp", {"pre": """
  Y: Seventy-one souls stopped answering this month. I told the elders it was winter coming.
  S: You lied to them?
  Y: I had never been unable to answer before. I did not know there was a way to say it.
  T: "I don't know."
  Y: ...It is rather short, isn't it."""}],
 ["Children's Questions", "greenwisp greenwisp dreammoth silentone", {"pre": """
  -: A small girl pulls at Elyndra's sleeve. "Will I be a carpenter?"
  Y: I do not know.
  -: The girl thinks about this. Then she grins with her whole face, and runs off to find a hammer."""}],
 ["The Lantern Keeper", "dreammoth dreammoth thornhound mosscairn"],
 ["Something Large, Calling", "thornhound thornhound thornhound silentone", {"pre": """
  D: That sound. Every hour, the same.
  Y: The Great Hart. It carries the forest's memory in its antlers. It is calling to the tree souls, by name, one after another.
  D: And?
  Y: And waiting, and then going on to the next name."""}],
 ["Falling Leaves, in Spring", "greenwisp greenwisp silentone silentone mosscairn"],
 ["The Great Hart", "guardian* silentone", {"pre": """
  Y: Old friend. It is me. Stop. You will hurt yourself.
  -: It turns its huge head. There is nothing in its eyes but the calling.
  Y: It does not know me. I sat on its back when I was four.
  W: Then we stop it kindly. I know how that goes. I'll take the front.""", "post": """
  -: The Hart lies down. In its antlers one small light is still burning.
  Y: One soul left. It says... it says the others did not leave. Something is drinking them, from below, where the roots of all the trees meet.
  Y: There is a pool on the way there. I used to look into it for the days that were hard to see. I would like you to look, Toma. I am rather afraid to go alone."""}],

 ["Steps Into Still Water", "dreammoth greenwisp greenwisp", {"pre": """
  Y: The pool shows what may be. Not what will. People always forget to ask me which.
  K: Does it do refunds?"""}],
 ["Daigo's Future", "mosscairn mosscairn thornhound", {"pre": """
  -: In the water, an old man sits in front of a fence, in the sun. Children climb over him as if he were part of it.
  D: That will do."""}],
 ["Akane's Future", "greenwisp greenwisp thornhound dreammoth", {"pre": """
  A: I'm fat! Look at that! I've got three apprentices and I'm fat and I'm shouting!
  T: You look happy.
  A: I look magnificent."""}],
 ["Seraphine's Future", "thornhound silentone greenwisp greenwisp", {"pre": """
  S: I see an empty chair, and a hall, and my sword on the table. I see myself choosing not to pick it up.
  T: Is that good?
  S: I do not know. She looks as if she slept well."""}],
 ["What Kael Saw", "dreammoth! dreammoth thornhound", {"pre": """
  T: What did you see?
  K: Nothing. A face.
  T: Whose?
  K: Yours. Turning around because I'd called your name. It's fine. Leave it."""}],
 ["Draeven Will Not Look", "thornhound thornhound mosscairn silentone", {"pre": """
  W: No.
  Y: You are the first person who ever refused.
  W: My people had a seer. He told us we'd live forever. So nobody kept watch."""}],
 ["Always the Same Day", "dreammoth dreammoth greenwisp greenwisp silentone", {"pre": """
  Y: Now look further. All of you, together.
  S: It is the same in each of them. A morning. People looking up.
  Y: And after it?
  S: There is nothing after it.
  Y: Every future I can find ends on one day. I have looked at eleven thousand. I hoped that yours would be different."""}],
 ["Ripples", "mosscairn thornhound thornhound dreammoth"],
 ["The Figure on the Far Side", "thornhound silentone greenwisp dreammoth mosscairn", {"pre": """
  T: There's someone standing over there. On the water.
  Y: That is not possible. The pool shows pictures. It does not...
  T: He's got my sword."""}],
 ["Toma, Many Years From Now", "toma_foe*", {"pre": """
  B: I wondered when we'd get here. I remember it being warmer.
  T: You're me.
  B: I'm what's left. I won, you know. Every fight. I got strong enough for all of it. And I stood there on that morning with everything I had, and it looked at me, and I was only a bigger candle.
  T: Where are the others?
  B: Don't ask me that. Pick up your sword. If I can stop you here, maybe you never get to that day.""", "post": """
  B: Ha. You didn't do that by yourself.
  T: No. I never do.
  B: ...I'd forgotten. How could I forget that? I sent them away, so that they'd be safe. I thought that was what strong people did.
  B: Don't do that. That's all. That's the whole prophecy.
  -: The water closes. There is only one Toma in it now.""", "tip": "He burns whoever strikes him, and hits hardest those who are already hurt. Water fighters do well."}],

 ["Where the Birds Stop", "silentone silentone thornhound", {"pre": """
  Y: From here on I cannot see one step ahead. I would like somebody to hold my hand. I am six hundred years old and I am asking.
  U: Come here."""}],
 ["Grey Wood", "mosscairn mosscairn dreammoth silentone"],
 ["The Roots of Everything", "dreammoth dreammoth thornhound thornhound", {"pre": """
  H: These rings. A tree grows one ring a year. This stump has... I have been counting for an hour.
  H: Here is the Schism, a black line, a thousand years back. And here, long, long before it, is a ring made of light.
  T: What does that mean?
  H: That something fell into this wood when it was young. Before the war. Before the seven had temples."""}],
 ["Hollow Trunks", "silentone silentone mosscairn greenwisp greenwisp"],
 ["The Last Singer", "silentone! dreammoth thornhound greenwisp"],
 ["The Same Light", "thornhound thornhound dreammoth silentone", {"pre": """
  Y: Put your hand on it, Toma.
  -: The ring of light in the dead wood grows warm. So does something under his ribs. They beat together, like two people walking.
  Y: It is the same. The Fragment was here. It fell before the Divinities had names. They did not make it.
  S: The Order teaches that the seven made everything.
  Y: Then somebody has taught the Order something that is not true."""}],
 ["Eyes Between the Trees", "dreammoth dreammoth dreammoth mosscairn thornhound"],
 ["The Song, Swallowed", "silentone silentone thornhound thornhound greenwisp", {"pre": """
  R: I hear them now. The seventy-one. They are all in one place. They are inside something, and it is humming their songs to itself."""}],
 ["The Edge of What Is Known", "mosscairn mosscairn dreammoth dreammoth silentone", {"pre": """
  Y: It eats futures. That is why I went blind. Not because of you, Toma. It had been sitting under my own forest, and eating from my plate.
  K: Feeling better?
  Y: Much. I am furious. I have never had the time for it before."""}],
 ["The Eater of Futures", "seer* silentone", {"pre": """
  -: It has more eyes than there are ways to be looked at. All of them are fond of Elyndra.
  Y: You know every step I will take.
  Y: But you have been eating my tomorrows for a year, and you are full of things I was sure of. I am not sure of anything now. Tell me what I will do next. Go on.
  -: The eyes blink, one after another. For the first time, it leans back.""", "post": """
  -: Seventy-one songs go up through the dead branches, and somewhere above the first bird answers.
  Y: I can see again. A little. Smoke. A country of ash. Draeven, you are standing in it, and somebody is calling you by a name I do not know.
  W: What name?
  Y: "Little ember."
  W: ...Nobody alive calls me that.
  T: Then we'd better find out who does.""", "tip": "Every trick it has is slow. Speed, and fighters who strike the whole field, leave it no time."}],
]
