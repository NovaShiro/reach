"""Chapter 3, Kingdom of False Peace. Everything is bright and polite, and that is what is wrong."""
NAME = "Kingdom of False Peace"; LV = (41, 50); TUNE = {}
MAPS = [("The Golden Fields", "fields"), ("The White City", "aurelion"), ("The Rooms Below", "labs"), ("The Hall of Order", "order")]
ST = [
 ["A Very Good Harvest", "fieldstone ordermote ordermote", {"pre": """
  T: Look at that. I've never seen wheat stand that straight.
  D: All the same height. To the finger.
  A: My grandmother always said: never trust a field with no weeds in it."""}],
 ["Free Bread", "ordermote ordermote dawnsinger", {"pre": """
  -: A farmer hands them a loaf each, and will not take a coin. "The King provides," he says. He says it again when nobody has asked.
  K: What happens to people who say otherwise?
  -: "Nobody says otherwise," says the farmer, very kindly."""}],
 ["The Weathercocks Turn", "fieldstone fieldstone ordermote ordermote"],
 ["An Empty Swing", "numbered ordermote ordermote dawnsinger", {"pre": """
  U: Eleven houses in this village. Eleven swings. I have counted no children.
  -: "Ours was gifted," says a woman at a gate. She is smiling. "They came for her in a white carriage. It's an honour. She writes every month."
  U: May I see the letters?
  -: They are all in the same handwriting."""}],
 ["Tax Collectors", "goldguard! goldguard ordermote", {"tip": "The Royal Guard covers itself while it fights. Attacks that ignore or lower defence get through."}],
 ["The White Carriage", "goldguard goldguard dawnsinger", {"pre": """
  T: Open the door.
  -: Inside sits a boy of about eight with a packed bag. He makes the straw on the floor float a little when he is nervous.
  S: Where are they taking you?
  -: "To be useful," says the boy."""}],
 ["Rows and Rows", "fieldstone fieldstone fieldstone ordermote"],
 ["Letters Home", "goldguard goldguard numbered ordermote", {"pre": """
  K: I followed the postman. The letters don't come from the capital. They come from a desk. One man, one desk, two hundred and twelve proud mothers.
  U: What happened to the children?
  K: He didn't know. He cried a bit. He said he tries to make them sound happy."""}],
 ["Scarecrow Weather", "fieldstone fieldstone ordermote ordermote dawnsinger"],
 ["The Harvest Guard", "harvester* fieldstone", {"pre": """
  D: That is not a scarecrow.
  -: It stands up out of the wheat, taller than a barn, and all its blades are clean.
  T: It's looking at the boy.
  S: It is looking at you. It harvests what is gifted. Shields!""", "post": """
  A: There's no man inside it. There's no engine either. It's hollow, and there's a light in there that nobody lit.
  V: I know that light. It was a friend's.
  -: Horns, from the city. Riders in white, with a banner of truce.
  K: They're not arresting us. They're inviting us to dinner. That's so much worse."""}],

 ["Guests of Honour", "goldguard goldguard", {"pre": """
  -: "The heroes of Greyhaven!" says a man with a silver staff. "The King weeps for your village. You will be his guests. You will want for nothing."
  S: And if we should want to leave?
  -: "Why would you want that?" he asks, and seems to mean it.""", "post": """
  D: There are nine guards outside our rooms.
  T: Maybe they're worried about us.
  D: They are facing in."""}],
 ["A City Without Locks", "goldguard ordermote ordermote dawnsinger", {"pre": """
  A: No locks. Not one. I asked a locksmith where he'd gone and learned such a useless trade.
  A: He said, "We don't need them. Nobody would dream of it." And then he looked behind him."""}],
 ["Morning Song", "dawnsinger dawnsinger goldguard goldguard", {"pre": """
  R: Every morning at seven they all sing. The whole street. It is very pretty.
  R: One of them was crying, and in tune."""}],
 ["The Tailor's Question", "numbered numbered goldguard ordermote"],
 ["Exercise in the Yard", "goldguard! goldguard goldguard", {"pre": """
  -: "A friendly bout," says the Captain of the Guard. "My men so seldom meet anyone who fights back."
  S: I commanded men like that. That was not a joke, Toma. Do not be friendly."""}],
 ["Things One Does Not Ask", "ordermote ordermote ordermote dawnsinger", {"pre": """
  H: I asked for a history of the kingdom. They gave me a lovely book. It begins forty years ago.
  T: What happened forty years ago?
  H: According to the book, everybody became happy."""}],
 ["The King's Table", "goldguard goldguard dawnsinger numbered", {"pre": """
  -: King Osric cuts his own meat and laughs at his own jokes. Behind his chair hangs a circle of light, and nobody else seems to see it.
  -: "Forty years without a murder," he says. "Without a theft. Without a raised voice. Tell me, boy, what would you pay for that?"
  T: That depends who's paying."""}],
 ["Kael Is Late for Supper", "goldguard goldguard ordermote ordermote", {"pre": """
  K: I counted the windows from outside and the rooms from inside. There's one more window than there ought to be.
  K: It's in the chapel. There's a door behind the angel. It's warm. There's a draught, and it smells like lightning and sickrooms.
  T: Show me."""}],
 ["Behind the Angel", "goldguard goldguard numbered numbered dawnsinger"],
 ["The Captain of the Guard", "goldcaptain* dawnsinger dawnsinger", {"pre": """
  B: That door is not for guests.
  T: Do you know what's behind it?
  B: I know that my daughter walks home alone at night and is not afraid. I know that I have never once been asked to draw this in anger. I have not asked what is behind it. I am asking you not to tell me.
  S: That is the cruellest thing I have heard in this city. Stand aside, Captain.
  B: I cannot. You see that I cannot.""", "post": """
  B: Is it... bad?
  T: Come and look.
  B: ...No. No. Go quickly. I will tell them you went the other way."""}],

 ["Four Hundred Steps", "ordermote ordermote ordermote", {"pre": """
  -: Under the white city there are white corridors. They are very clean. Somebody mops them.
  R: So many people down here. None of them are dead. I wish some of them were."""}],
 ["Glass", "numbered numbered ordermote dawnsinger", {"pre": """
  T: There are people in there. In the glass. They're asleep.
  H: They are not asleep. Look at the pipes. Something is being poured into them, and something else is being drawn out.
  H: This one has a label. "Forty. Gift: warms the hands of others. Yield: poor.\""""}],
 ["The Night Shift", "goldguard goldguard numbered dawnsinger"],
 ["Her Name Was Not Twelve", "numbered numbered numbered ordermote", {"pre": """
  U: I am writing them down. All of them. I do not care how long it takes.
  D: They only have numbers here.
  U: Then I will ask them."""}],
 ["The Overseer", "goldguard! dawnsinger numbered numbered", {"pre": """
  -: "You don't understand," says the man in the white coat. "It's a remnant of a god. It keeps the peace. But it wants to go out. It needs... fuel, to stay lit. Only the gifted ones burn long enough."
  A: Children. You're burning children to keep the lamps on.
  -: "Two hundred and twelve," he says, "for four million. Would you like to do the sum differently?\""""}],
 ["Three Broken Chains", "numbered numbered goldguard goldguard", {"pre": """
  -: At the end of the last corridor there is a door as thick as a wall. It has been dented from inside.
  W: You're not the one who brings the water.
  T: No. Who are you?
  W: There were four chains. I've done three. Go away, I'm working."""}],
 ["Alarm Bells, Softly", "ordermote ordermote ordermote numbered dawnsinger"],
 ["The Fourth Chain", "goldguard goldguard goldguard dawnsinger", {"pre": """
  A: Hold still. I've got a hammer.
  W: I've got teeth. It's been eleven years.
  A: Then we'll do half each.""", "post": """
  -: The fourth chain comes down like a tree.
  W: Draeven. Of Drakmor. What's left of it.
  S: A Dragonblood. They told us you were all dead.
  W: Who told you?
  S: ...The same people who told me a great many things."""}],
 ["Something in the Last Tank", "numbered numbered ordermote ordermote dawnsinger", {"pre": """
  W: Don't open that one. They poured all of it into her at once, to see what would happen. I used to hear her through the wall. We played a game. Knock once for yes.
  T: When did she stop?
  W: She didn't stop. She just doesn't know what the questions are any more."""}],
 ["Number Forty-One", "failed* ordermote ordermote", {"pre": """
  W: Mirel. Hey. Mirel. One knock for yes. Do you know me?
  -: One knock. Very small. Then the glass breaks, and it all comes out at once.
  W: I'm sorry. I'm sorry. I'll be quick.""", "post": """
  -: What is left of the light goes out of her gently, like someone putting down something heavy.
  W: One knock. You heard it. She knew me.
  T: I heard it.
  W: I am going upstairs to see their King. You can come, or you can be in the way.""", "join": "draeven", "tip": "She strikes everyone. Shields and team healing count for more here than strength."}],

 ["Up the King's Stair", "goldguard goldguard ordermote ordermote", {"pre": """
  S: Draeven, we do this properly. We get the people out first.
  W: And if the King runs?
  K: Kings don't run. They've never had to learn how."""}],
 ["The Hall of Quotas", "dawnsinger dawnsinger numbered goldguard"],
 ["Two Hundred and Eleven", "goldguard goldguard goldguard ordermote", {"pre": """
  U: Two hundred and eleven names. They all remembered, once somebody asked them properly.
  D: I will carry the ones who cannot walk.
  U: That is forty people, Daigo.
  D: Then I will come back forty times."""}],
 ["Clockwork Saints", "fieldstone fieldstone ordermote ordermote dawnsinger"],
 ["The King's Own", "goldguard! goldguard dawnsinger numbered numbered"],
 ["The Captain Again", "goldguard goldguard ordermote dawnsinger", {"pre": """
  goldcaptain: I looked.
  -: He has taken off the gold armour. He looks smaller, and older.
  goldcaptain: My daughter could make candles light when she laughed. She was sent away to a school. I was so proud.
  U: What is her name?
  goldcaptain: Linnet.
  U: ...She is on the third cart. She is asking for you. Run."""}],
 ["Everyone in His Place", "numbered numbered numbered goldguard goldguard"],
 ["The Light Behind the Throne", "ordermote ordermote ordermote ordermote dawnsinger", {"pre": """
  V: Do you see it? The circle. That was Order. She was the kindest of them. She liked it when things were fair.
  T: She's dead?
  V: She has been dead for a thousand years, and they have not let her lie down."""}],
 ["Four Million Reasons", "goldguard goldguard fieldstone dawnsinger numbered", {"pre": """
  T: What happens to the city if we put that light out?
  H: People will quarrel. They will steal. Some of them will be cruel to each other, and some will not. They will have to find out which.
  W: That's just called living."""}],
 ["Osric, King of Aurelion", "orderking* goldguard goldguard", {"pre": """
  B: You have seen the cellar. Everyone who builds a house has a cellar.
  T: There were children in it.
  B: And above it, four million who sleep. Before me there was war here every spring. I found a dead god in a hill, and I asked her for peace, and all she asked was a little warmth. Would you have said no?
  T: Yes.
  B: Then you would have been a very poor king.""", "post": """
  -: The circle of light turns once, slowly, and lets go of him. He is an old man in a large chair.
  B: It is so loud. Is it always so loud?
  S: Those are your people, asking questions.
  V: She says thank you. She says it is good to be able to stop.
  H: Osric did not find that light by himself. Look, the diggers were sent to him. "With the compliments of Elysium." But the letter is old, and there is another note under it. "She foresaw that you would be grateful."
  K: She?
  H: The Oracle of Sylvaris. She told them where to dig.
  W: Then I have a question for her."""}],
]
