"""Chapter 7, The Fallen Divinity. The battlefield of the gods, and the one who said no."""
NAME = "The Fallen Divinity"; LV = (71, 80); TUNE = {}
MAPS = [("The Sea of Glass", "seaglass"), ("The Fallen Sky", "fallensky"), ("Temple of Destruction", "ruintemple"), ("Memory of the Schism", "schism")]
Z = "azrael"
ST = [
 ["A Man Without Footprints", "glassblade glassblade warwisp", {"pre": """
  Z: You should not have come this way.
  S: Who are you?
  Z: Nobody you would be glad to meet. This is where the Divinities fought. The sand melted. Walk where it is dull. Where it shines, it still cuts.
  -: He goes ahead. Behind him the glass is unmarked."""}],
 ["Swords in the Glass", "glassblade glassblade glasscairn", {"pre": """
  A: There must be a hundred thousand. And every one of them is better than anything I'll ever make.
  Z: Yes. It did not help."""}],
 ["The War Is Not Over", "fallenangel warwisp warwisp", {"pre": """
  T: They're still fighting! It's been a thousand years!
  Z: Nobody told them to stop. Those who could have are dead."""}],
 ["Reflections", "glassblade glassblade glasscairn warecho", {"pre": """
  R: When I look into the glass there are more of us than there should be.
  Z: Those are the ones who stood where you are standing. Nod to them. They like it."""}],
 ["The Broken Company", "fallenangel! glassblade warwisp", {"tip": "Fallen Angels cannot be silenced, but Burn and Poison work very well on them."}],
 ["He Does Not Eat", "glasscairn glasscairn warwisp warecho", {"pre": """
  K: Our guide doesn't sleep, doesn't eat, and has no pulse. I checked.
  T: You checked his pulse?
  K: He held out his arm for me. He was very polite about it. I don't like it."""}],
 ["Crater Lakes", "glassblade glassblade warwisp warwisp"],
 ["The Tax on Mercy", "fallenangel glassblade warecho warecho", {"pre": """
  -: An old soldier of light lies in the glass, broken, still trying to rise. He has been trying for nine hundred years. The stranger kneels, and puts one hand over his eyes. When he takes it away, the soldier is at rest.
  U: You did that very gently.
  Z: It is the only thing I was ever good at."""}],
 ["Footsteps Like Thunder", "glasscairn glasscairn glassblade warwisp warecho"],
 ["The Last Order", "colossus* warecho", {"pre": """
  Z: It was told to hold this ground until relieved. It was a good machine. Nobody ever came.
  D: What was the order, exactly?
  Z: "Let nothing pass until I return." The one who gave it was called Dawn, and she fell on the second day.
  D: Then I will relieve it. Properly.""", "post": """
  D: You are relieved. Good watch.
  -: The great engine lowers its shield, turns its head to the east, where the sun is, and does not move again.
  Z: ...I walked past it for a thousand years. It never once occurred to me to say that.
  T: What's your name?
  Z: Azrael.
  S: Stay behind me, Toma! That is Destruction! That is the one who broke the world!
  Z: That is what it says in your books. Come. I would like to show you the sky."""}],

 ["Heaven, Lying Down", "fallenangel fallenangel warwisp", {"pre": """
  -: Ahead of them a city lies on its side: gates, stairs and bell towers, all of it fallen from above, and all of it white.
  Z: They dropped that on me. It was a good throw."""}],
 ["Stairs Going Sideways", "glassblade glassblade fallenangel warecho", {"pre": """
  S: You killed two of the seven. Every child is taught that.
  Z: Yes.
  S: You do not deny it?
  Z: They asked me to. You are not taught that part."""}],
 ["Choir of the Fallen", "warecho warecho fallenangel fallenangel"],
 ["What the War Was About", "glassblade fallenangel warwisp warwisp", {"pre": """
  H: Then what was it about? Everyone says power.
  Z: It was about a door. Vaelthar found out what was behind it. He came home as white as paper. Four of us believed that the world had to be ended, before that thing could wake and end it worse. Three did not.
  H: And you were one of the four.
  Z: I am Destruction. Everybody assumed that I would be."""}],
 ["Azrael's Vote", "fallenangel! fallenangel warecho", {"pre": """
  T: You voted no.
  Z: I voted no. I know exactly what it means to end something. The others only had ideas about it."""}],
 ["Feathers", "fallenangel fallenangel glassblade warecho", {"pre": """
  -: He picks up a black feather from the white stones, looks at it, and puts it back exactly where it was.
  W: Yours?
  Z: They took the wings first. I had asked them to stop, you see. I had asked rather loudly."""}],
 ["The Broken Choir Loft", "warwisp warwisp warwisp fallenangel warecho"],
 ["Nobody Thanked Him", "glassblade glassblade fallenangel glasscairn", {"pre": """
  U: You tried to save everyone, and they threw you down here, and wrote that you were the monster. And you have been burying their dead for a thousand years.
  Z: Somebody had to be the monster. It was a comfort to people.
  U: Have you had anything hot to drink since then?
  Z: ...I beg your pardon?"""}],
 ["The Banner Still Stands", "fallenangel fallenangel fallenangel warwisp warecho"],
 ["The Angel Who Never Surrendered", "lastangel*", {"pre": """
  B: Azrael. Betrayer. I have held this gate against you for a thousand years.
  Z: I know. I come by every spring. I did not want to disturb you.
  B: Heaven will rise again!
  Z: Miriel. It is lying on its side. You are standing on it.""", "post": """
  B: Is there... truly nobody left?
  Z: There is a village boy. He walked into Aurelion and turned the light off. He relieved the engine. I think you would like him.
  B: Then I yield to the village boy. Not to you.
  Z: No. Not to me."""}],

 ["The Door Is Never Locked", "warwisp warwisp glassblade", {"pre": """
  -: The Temple of Destruction is small. There are flowers in it. Somebody has watered them.
  T: This isn't what I thought it'd look like.
  Z: People came here when they were very old, or very ill, and tired. I sat with them. That was all it was, before the war."""}],
 ["Names of the Willing", "warecho warecho glassblade glassblade"],
 ["The Second Chair", "fallenangel glasscairn warwisp warecho", {"pre": """
  H: Two chairs. Yours, and...
  Z: Vaelthar's. He was the eldest. He came every week, and complained about the others. I miss it. You may write that down, it is history."""}],
 ["Quiet Corridors", "glassblade glassblade warwisp warwisp warecho"],
 ["A Keeper of Ash", "glasscairn! warecho warwisp warwisp"],
 ["The Thing Behind the Door", "fallenangel fallenangel warecho warecho", {"pre": """
  Y: What did Vaelthar see?
  Z: I never asked him properly. I was angry. He said one thing. He said, "Azrael, we are not its children. We are its pieces."
  -: Under Toma's ribs, something goes quite still."""}],
 ["Kind Hands", "glassblade glassblade fallenangel warwisp", {"pre": """
  Z: Your light is a piece too, Toma. A strange one. The rest has begun to wake because it misses you.
  T: What happens if it gets me?
  Z: Then it is whole again. And there is nobody. No war, no pain, no bread, no boy. It would not even be cruel. It would simply be over."""}],
 ["The Offer, Unspoken", "fallenangel glasscairn glasscairn warecho warwisp"],
 ["One Way to Be Sure", "warecho warecho fallenangel glassblade glassblade", {"pre": """
  K: He's going to ask you something. I know that face. I wore it on the moor.
  T: I know what he's going to ask.
  K: And?
  T: And I let you ask, too."""}],
 ["Azrael, Who Was Destruction", "azrael_foe*", {"pre": """
  Z: If you die by any ordinary hand, the Fragment will wake somebody else, and it all begins again. If you die by mine, it ends. It would not hurt. I would sit with you.
  Z: I have thought for a thousand years about the war, and the only thing I could have done better was to be quicker. I do not want to be late again.
  T: No.
  Z: You understand what is at stake?
  T: Yes. No, thank you. You'll have to make me.
  Z: ...I was afraid that you would say that. And I was so hoping for it.""", "post": """
  Z: You held back.
  T: So did you.
  Z: I have ended kings. I have ended two of my own family. Nobody has ever said "no, thank you."
  Z: There is one more thing in this temple. I have never dared to open it. It is the war itself. It has not finished happening. If you want to know what we were all afraid of, it is in there."""}],

 ["The First Day", "fallenangel warwisp warwisp", {"pre": """
  -: The door opens on a clear morning, a thousand years ago. Seven people are standing on a hill, and they are shouting at one another.
  Z: There I am. I had forgotten that I used to wave my arms."""}],
 ["Four Said Yes", "glassblade glassblade warwisp warecho"],
 ["Three Said No", "fallenangel fallenangel warecho warwisp", {"pre": """
  Z: Dawn, and Mercy, and I. We thought that we would talk until evening, and then have supper.
  -: One of the seven raises his hand. The sky goes white."""}],
 ["The Second Day", "glasscairn glasscairn glassblade warwisp warwisp"],
 ["Order Falls", "fallenangel! fallenangel warecho warwisp", {"pre": """
  V: That is her. That is my friend.
  Z: She asked me to do it. She said, "I am going to hurt people, Azrael, I can feel it. I like it too much when they stand still."
  V: You wept.
  Z: I did."""}],
 ["Mercy Falls", "warecho warecho warecho fallenangel fallenangel"],
 ["The Seventh Light", "glassblade glassblade fallenangel fallenangel warwisp", {"pre": """
  H: One, two, three, four, five who fall. Azrael makes six. Where is Vaelthar?
  Z: They did not kill him. They could not agree on it. Look. They are leading him away.
  S: Leading him where?
  Z: I do not know. Someone has torn it out."""}],
 ["Behind the Seven", "glasscairn glasscairn warecho warecho warwisp", {"pre": """
  Y: Do not look at them. Look behind them. At the sky.
  T: It's just sky.
  Y: It is leaning forward."""}],
 ["The Last Evening", "fallenangel fallenangel fallenangel glassblade warecho"],
 ["Memory of the Schism", "schism* warwisp", {"pre": """
  Z: That is all of us. All seven, on the worst day of our lives, in one skin. It has been fighting itself in here ever since.
  T: How do we stop it?
  Z: I do not know. I only ever tried to forget it.
  T: Then let's try something else. Azrael. Come and stand with us.""", "post": """
  -: The seven lights go out one after another. The last one looks at Azrael for a moment, as people look at somebody across a supper table.
  Z: They were afraid. All of us were so afraid, and not one of us said so.
  S: I called you a monster.
  Z: You did. It was in your books.
  S: I would like to see the original books. I would like to ask the Authority some questions. In person.
  Z: Elysium. I have not been home for a thousand years. They will not be pleased. May I come?
  T: Do you want something hot to drink first?
  Z: ...Yes. I believe that I would.""", "join": "azrael", "tip": "All elements are in it at once, and it protects itself. Its Resolve bar is the way through: use what it is weak to."}],
]
