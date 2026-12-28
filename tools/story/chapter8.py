"""Chapter 8, Seven Empty Thrones. White, gold and lies. Seraphine's chapter."""
NAME = "Seven Empty Thrones"; LV = (79, 88); TUNE = {}
MAPS = [("The Cloud Gate", "cloudgate"), ("The Floating City", "elysium"), ("The Sealed Library", "sealedlibrary"), ("Hall of Seven Thrones", "sevenhall")]
ST = [
 ["The Long Stair Up", "highguard highguard highcantor", {"pre": """
  S: Nine thousand steps. Recruits climb them barefoot. At the top somebody gives you water, and you would die for them.
  K: That's how you get people to die for you? Water?
  S: And nine thousand steps."""}],
 ["Wanted, One Commander", "highguard highguard confessor", {"pre": """
  -: Her face is on every gatepost. TRAITOR, it says. It is quite a good likeness.
  A: They've given you a nicer nose.
  S: I was proud of that nose. That is my own."""}],
 ["They Salute First", "highguard highguard highguard highcantor", {"pre": """
  -: The young guards see who is coming, and salute before they can stop themselves. Then they remember, and draw their swords, with wet eyes.
  S: At ease. I am sorry. Guard up. Higher, Tomas. Good."""}],
 ["Wind on the Bridge", "confessor confessor sentencer highguard"],
 ["The Captain of the Lower Gate", "sentencer! highguard highcantor", {"tip": "High Cantors heal the whole line. Fighters who reach the back row decide these battles."}],
 ["Azrael Covers His Face", "highguard highguard confessor highcantor", {"pre": """
  Z: I would rather not be seen. The last time I stood here they rang all the bells, and then they threw me off.
  W: Which edge?
  Z: That one.
  W: Want me to spit off it?
  Z: ...Would you?"""}],
 ["Morning Drill", "sentencer sentencer highguard highcantor"],
 ["Severin's Report", "highguard sentencer confessor confessor", {"pre": """
  severin: I have asked eleven questions since we met, Commander. They have taken my rank for three of them.
  S: Severin! You should not be here.
  severin: I said that the pass was empty. Now I will say that the stair is empty. I am becoming very bad at counting. Go on up."""}],
 ["Bells for an Intruder", "highguard highguard sentencer highcantor confessor"],
 ["Ysolde", "second*", {"pre": """
  B: You kept the braid.
  S: You kept my cloak.
  B: Somebody had to. You walked out one night with no word, and in the morning they gave me your men, your room and your orders. I signed your warrant, Seraphine. I made them spell your name right.
  S: I wanted to keep you out of it.
  B: You wanted. You never asked me!""", "post": """
  S: I should have asked you.
  B: Yes.
  S: They ordered me to burn a village, Ysolde. Children. I asked why, and they told me that the question was a sin.
  B: ...They gave that order to me too. In the spring. I carried it out.
  -: Nobody says anything for some time.
  B: Go up. Find out why. Please. I have to know what it was for."""}],

 ["A City That Floats", "highguard highguard confessor", {"pre": """
  T: It's beautiful.
  S: Yes. That was the first thing I ever forgave it for."""}],
 ["Everyone Whispers", "highcantor highcantor confessor highguard", {"pre": """
  U: Nobody speaks above a whisper here.
  Z: They think that the Divinities are sleeping, up there in the hall. They have been trying not to wake them for a thousand years."""}],
 ["The House of Questions", "confessor confessor highguard highguard", {"pre": """
  H: A whole building for questions! How lovely.
  S: Not that kind, Shiori."""}],
 ["Rooftops at Noon", "sentencer sentencer sentencer highcantor"],
 ["The Listening Walls", "confessor! confessor highguard highcantor"],
 ["The Price of Water", "highguard highguard sentencer confessor", {"pre": """
  -: The old man who gives water to the recruits sees Seraphine, and his hands begin to shake. "They told me you had died well," he says.
  S: Not yet.
  -: He fills the cup right to the brim."""}],
 ["Processional", "highcantor highcantor highguard highguard"],
 ["What They Did With Question Twelve", "confessor confessor sentencer highguard", {"pre": """
  -: Severin sits in a white room, on a white chair. They have asked him to stop asking.
  severin: Twelve was: "Has anyone here ever seen a Divinity?"
  S: And?
  severin: They all went very quiet, Commander. I think that they had each believed it was only them."""}],
 ["Smoke Over the Archive", "sentencer sentencer highguard confessor highcantor"],
 ["The High Inquisitor", "inquisitor* highguard", {"pre": """
  B: Seraphine. The perfect soldier. I wrote your training myself, do you know that? I have been asking myself where I went wrong.
  S: Page one. You taught me to protect the weak. You ought to have left that out.
  B: Kneel, and I will see to it that the Fragment is removed cleanly. The boy will hardly notice.
  D: He would notice.""", "post": """
  B: You do not know what you are doing. If people know that they are alone, they will tear each other apart!
  W: I've heard that one before. From a king.
  S: Give me the key to the library, Malachar.
  B: It is only paper!
  S: Then you will not miss it."""}],

 ["Seven Locks, One Key", "pagemoth confessor highguard", {"pre": """
  H: I have dreamt of this room since I was six.
  H: ...They have painted the windows black."""}],
 ["The Original Books", "pagemoth pagemoth highcantor confessor", {"pre": """
  S: Read me the history of the Schism. The real one.
  H: "Destruction begged them to stop until his voice was gone."
  -: Azrael takes a great interest in a shelf on the far side of the room."""}],
 ["Dust Made of Names", "lost lost pagemoth confessor", {"pre": """
  K: There's my name. In a list. "Friends of the third carrier: to be removed."
  K: They didn't kill me because of anything I'd done. They were tidying up."""}],
 ["Restricted Shelf", "confessor confessor highguard sentencer"],
 ["The Censor", "sentencer! pagemoth pagemoth highcantor"],
 ["The Third Carrier", "lost lost confessor highguard highcantor", {"pre": """
  H: The third carrier. Soldier. "Turned on his friend when the light took hold of him. Wept. Was removed by us. The friend rose from the grave, which is inconvenient."
  K: He killed me. And then he was sorry.
  T: Is there a name?
  K: ...Aren. His name was Aren. He snored. Oh, you idiot. You could have just told me."""}],
 ["Books That Bite", "pagemoth pagemoth pagemoth lost lost"],
 ["The Order She Refused", "highguard highguard confessor highcantor", {"pre": """
  H: Seraphine, here is yours. "The settlement of Ashby. One of its elders has kept a song from before the Schism. It has a verse about an eighth light. All who could have learned the song are to be removed. Send the Commander. She does not ask."
  S: A song. It was for a song.
  S: How does it go?
  H: They did not write it down. That was the point."""}],
 ["Every Village on the List", "sentencer sentencer confessor pagemoth highcantor"],
 ["The Keeper of Erased Names", "namekeeper* lost", {"pre": """
  B: I was told to burn them. Every name, as it came in. I burned the first one, and I could not sleep. So I have written them all down again, on the inside of my sleeves, on the walls, on me. I am quite full.
  T: Then you've saved them.
  B: I am also under orders to kill whoever finds out. I am so very obedient. It is a dreadful fault. Please win.""", "post": """
  B: Thank you. That was very well done.
  B: Ashby is on my left arm. The song, too. All four verses. It is about somebody who left home because they wished to find out what it was like to miss it.
  V: ...I know that song.
  B: And the page about the eldest is under the floor. They did not kill him. They could not. He is alive, and he is where no map goes.
  Z: Vaelthar is alive?"""}],

 ["The Doors Are Too Tall", "highguard highguard highguard", {"pre": """
  S: I stood guard in front of these doors for six years. I was never once allowed to turn around."""}],
 ["Procession of Wheels", "ordermote ordermote ordermote highcantor"],
 ["The Last Faithful", "highguard highguard sentencer highcantor", {"pre": """
  -: Ysolde stands at the top of the steps. Behind her stand four hundred of the Order, without their helmets.
  second: They wish to see it too. They will not fight you. The ones ahead still will.
  S: Thank you.
  second: Do not thank me. Turn around this time, and look."""}],
 ["Six Years of Listening", "confessor confessor sentencer sentencer highguard"],
 ["Honour Guard", "highguard! highguard sentencer sentencer highcantor"],
 ["Azrael's Old Seat", "confessor highcantor highguard sentencer", {"pre": """
  Z: Mine was the seventh, by the window. There was a draught. I complained about it for three hundred years.
  U: And after?
  Z: After, I would have given anything for a draught."""}],
 ["Light Without a Lamp", "ordermote ordermote ordermote highguard highcantor"],
 ["Whoever Sits Highest", "sentencer sentencer confessor confessor highguard", {"pre": """
  H: If the thrones are empty, then who has been giving the orders?
  Z: Prayers. A thousand years of prayers went into this room, and there was nobody here to receive them. Something has grown out of them.
  T: So it isn't lying?
  Z: No. It truly believes that it is what they asked for."""}],
 ["The Turn of the Key", "highguard highguard sentencer confessor highcantor"],
 ["The Celestial Authority", "authority*", {"pre": """
  -: Seven thrones. Seven cobwebs. In front of them, in the air, hang wheels, and wings, and a white mask with nothing behind it.
  B: WE ARE THE WILL OF THE SEVEN.
  S: The seven are dead. Five of them are in the glass. One of them is standing next to me. He takes two sugars.
  B: THE FAITHFUL MUST NOT KNOW. THE FAITHFUL WOULD BE ALONE.
  S: I was alone in front of that door for six years. I would have managed the truth.""", "post": """
  -: The wheels come down one after another, as lightly as hoops. The doors stand open. Four hundred soldiers look at seven empty chairs.
  second: What do we do now?
  S: I do not know. What would you like to do?
  second: ...Nobody has ever asked us that.
  -: Far away, beyond the last cloud, a light goes on, in a place where there is no place.
  B: HE HEARS YOU. THE ELDEST. HE HAS BEEN SO PATIENT.
  Z: Vaelthar.
  T: Where is he?
  H: There is one map in here with a hole in it. It is not damaged. It has been drawn that way.""", "tip": "It shields and heals itself. Bring someone who strips helpful effects, or enough strength to break its Resolve."}],
]
