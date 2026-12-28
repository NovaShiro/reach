"""Chapter 10, Beyond Creation. Being asked to stop existing, kindly."""
NAME = "Beyond Creation"; LV = (94, 102); TUNE = {}
MAPS = [("Greyhaven, Unmade", "unmade"), ("The Sky Without Stars", "starless"), ("Inside the First Existence", "innerexistence"), ("The Beginning", "beginning")]
ST = [
 ["Home", "lost lost blankhusk", {"pre": """
  -: Greyhaven, with its new roofs. The fence, the forge, the bell. There is no wind. Nobody calls out.
  T: Marta? Old Marta? It's me!
  -: She turns round. She is wearing her good shawl. There is no face above it.
  U: Two hundred and six. I know every one of them. I am going to say them, and nobody is to interrupt me."""}],
 ["The Fence, Again", "lost lost whitehound whitehound", {"pre": """
  D: There was a fence here this morning. I stood on this spot, at the beginning.
  D: I will stand on it now."""}],
 ["No Fire in the Forge", "blankhusk blankhusk unmoth lost", {"pre": """
  A: It's gone out again. Like somebody pinched it.
  -: She rolls up her sleeves, and lights it, with her hands shaking.
  A: Not this time. I've done four hundred and six of these."""}],
 ["Faces", "unmade unmade lost lost hollowsong", {"pre": """
  R: They are not dead. They are not anything. But when Suzune says a name, one of them stops walking."""}],
 ["The Reading Room, Unread", "lost! pagemoth pagemoth unmoth"],
 ["What It Sounds Like", "blankhusk blankhusk hollowsong hollowsong", {"pre": """
  -: There is a voice now, from all sides, and it is not a cruel one. It says: "You have been away for such a long time. You must be tired."
  Q: Do not answer. It is not a trick. It means it. That is the difficulty."""}],
 ["The Pasture", "whitehound whitehound lost lost", {"pre": """
  T: This is where the lambs went missing. It started right here.
  Q: It did not start here. It was here that you began to look."""}],
 ["Name by Name", "lost lost lost unmade unmade", {"pre": """
  U: Marta Hale. Tobias Hale. Little Wren, who bites. Old Corin. Corin's dog.
  -: All along the street, one after another, people stop, and put their hands up to their faces, and find that they are there."""}],
 ["Where He Died", "whitehound whitehound unmade hollowsong hollowsong"],
 ["The Mouth of Something Larger", "devourer_foe*", {"pre": """
  B: small one. it is not hunger. i know that now. i was sent to fetch you.
  T: You talk differently.
  B: there is less of me. there is more of it. it was good to be hungry, small one. that was mine.
  T: Then hold on to it.
  B: i cannot. stop me, please. quickly.""", "post": """
  -: For a moment the white goes out of its hide, and it is only a great dark animal under a dark sky.
  B: THANK YOU. IT WAS A GOOD VILLAGE. I AM SORRY THAT I ATE IT.
  S: ...I hunted those for twenty years.
  Q: They were its hands. It has been feeling about for you in the dark, and it broke everything it touched.
  T: Up there. The stars are going."""}],

 ["The First Star", "unmoth unmoth blankhusk", {"pre": """
  H: The Shepherd's left hand. That was the first to go, and nobody would believe me.
  H: Now there is no Shepherd. I spent my whole youth learning it by heart. I would like it back."""}],
 ["Everyone Who Came", "unmade unmade whitehound hollowsong", {"pre": """
  -: Lights on the horizon. Not stars. Torches.
  goldcaptain: The Guard of Aurelion. We took a vote. It was very loud. It was wonderful.
  champion: Abyssia, what is left of it. And the Queen, who has slept.
  second: Four hundred of no Order in particular."""}],
 ["Old Red Cloak", "firststone firststone unmoth unmoth", {"pre": """
  -: A big man in an old red cloak comes over the hill, on foot. He stops a long way off, as if there were a line.
  W: Did you put the fires out?
  dragonfather: All of them. I said the names.
  W: ...Stand on my left. It's my weak side."""}],
 ["The Dead Walk In", "hollowsong hollowsong blankhusk blankhusk whitehound", {"pre": """
  judge: This court has moved outdoors. All the dead of Nocthar are present.
  K: What are you lot going to do? Die?
  judge: We thought that we might remember. Loudly."""}],
 ["Hold the Line", "unmade! unmade whitehound whitehound", {"tip": "From here on everyone needs to be strong. Reincarnation at level 60 and again at 100 carries fighters much further."}],
 ["Severin's Last Question", "firststone unmade unmade unmoth hollowsong", {"pre": """
  severin: Question one hundred and forty, Commander. Are we going to die?
  S: I do not know.
  severin: That is the first honest answer I ever had from an officer. Lead on."""}],
 ["Lights Out", "unmoth unmoth unmoth hollowsong whitehound"],
 ["The Great Hart Runs", "whitehound whitehound whitehound unmade", {"pre": """
  -: Through the dark comes something enormous with a lantern in its antlers. Behind it come the trees. They are walking. They are doing their best.
  Y: I did not foresee this.
  Y: I did not foresee this!"""}],
 ["The Last Hour of Night", "firststone firststone unmade hollowsong hollowsong"],
 ["The Wave", "starwave*", {"pre": """
  Q: That is not water. That is every place it has already been.
  D: How high?
  Q: "High" was over there. It has eaten it.
  T: Everyone here has somebody standing next to them. Take their hand. That's the plan. That's all of it.""", "post": """
  -: It breaks. It breaks on a farmer, and a captain, and a queen, and four hundred dead men holding hands. It runs back, puzzled. It has never before met anything it could not simply include.
  Q: It will come again. It cannot help it. You must go in, Toma. To the middle. It will let you in. You are the only one it will ever let in.
  T: Not by myself.
  Q: No. I have crossed that part out."""}],

 ["Inside", "unmade unmade blankhusk", {"pre": """
  -: There is no wall to walk through. They are outside, and then the word stops meaning anything.
  U: Everyone call your name."""}],
 ["Warm", "blankhusk blankhusk blankhusk hollowsong", {"pre": """
  K: It's nice in here. That's what bothers me. I haven't been cold since we came in. I've been cold for four hundred years."""}],
 ["Somebody Else's Memory", "unmade unmade unmoth unmoth", {"pre": """
  A: I remember catching a fish. I never caught a fish.
  D: That is mine.
  A: It was a good fish.
  D: Yes. You can have it for a while."""}],
 ["The Kindest Room", "whitehound whitehound hollowsong firststone", {"pre": """
  -: Toma's mother is setting the table. She died when he was three. She has the face from the small picture, because it is the only one that he knows.
  T: Thank you. It's kind of you. But that isn't her. You made her out of me.
  -: "Yes," says the voice, a little surprised. "Is that not the same?\""""}],
 ["A Perfect Seraphine", "perfect_seraphine! blankhusk blankhusk", {"pre": """
  -: She stands there without one scar. She has never been afraid, never asked a question, never lost anyone.
  S: I remember wanting to be you.
  S: Get out of my way."""}],
 ["A Kael Who Forgives", "perfect_kael! unmade unmade hollowsong", {"pre": """
  K: Look at him. He's never lost a friend. He's never had one, either. You can tell by the boots."""}],
 ["A Draeven Who Obeys", "perfect_draeven! whitehound whitehound", {"pre": """
  W: That one never bit through anything."""}],
 ["An Elyndra Who Knows", "perfect_elyndra! unmoth unmoth firststone", {"pre": """
  Y: She knows how this ends. Look how bored she is."""}],
 ["An Azrael Without Regret", "perfect_azrael! hollowsong unmade unmade", {"pre": """
  Z: I used to pray to become that. I believe that I shall go home and water the flowers instead."""}],
 ["Perfect and Empty", "perfect_seraphine* perfect_draeven perfect_kael perfect_azrael perfect_elyndra", {"pre": """
  -: "I have made them better," says the voice. "They will never hurt you, and they will never leave. You need not choose any more. Is this not what you wanted?"
  T: They're all right. They're very good. But this one here snores, and that one steals my bread, and she's been wrong about the weather for a month.
  T: You took out all the parts that were them.""", "post": """
  -: "I do not understand," says the voice. And after a while: "I would like to."
  V: That is what I said. The very first time. That was the exact thing that I said!
  Q: Then it has begun again. It is wondering. Quickly now, while it does not know the answer.""", "par": 14, "tip": "Your own companions, without their flaws. Only the one in the middle has to fall. Stop their healer if you can reach her."}],

 ["Before Distance", "firststone firststone whitehound", {"pre": """
  H: Is this the beginning?
  Q: It is always the beginning in here. Nothing has ever come after it."""}],
 ["Seven Lights Go Home", "ordermote ordermote ordermote warwisp warwisp", {"pre": """
  -: Small lights drift past them, on the way to the middle. One stops in front of Azrael, and circles him twice.
  Z: Yes. Yes, I water them. Go on. I shall be along.
  T: Do you have to?
  Z: No. That is what I am telling her."""}],
 ["The First Question", "unmade unmade hollowsong hollowsong"],
 ["What the Fragment Wants", "blankhusk blankhusk unmoth unmoth firststone", {"pre": """
  T: You could go back. If you want to. It's your home.
  V: You would let me?
  T: You'd have to choose. I'm not going to do it for you.
  V: ...Nobody has ever said that to me. I think that is why I like it here."""}],
 ["Vaelthar Holds the Door", "firststone! firststone unmade whitehound", {"pre": """
  Q: Error one million and one: I did not expect to enjoy this."""}],
 ["Everyone Behind Him", "whitehound whitehound unmade unmade hollowsong"],
 ["Small Things", "hollowsong hollowsong unmoth unmoth blankhusk", {"pre": """
  U: I should like you all to tell me one thing you would miss. For the ledger.
  K: Bad wine.
  A: Burning my thumb.
  D: Being leaned on.
  S: Being wrong, and finding out in time.
  Y: Tuesdays. I never know what is going to happen on a Tuesday.
  T: Barley bread. And this. This, right now."""}],
 ["The Last Wall of Quiet", "firststone firststone firststone unmade unmade"],
 ["One Step", "whitehound whitehound unmade hollowsong unmoth", {"pre": """
  V: Toma. Whatever you decide. It has been the best of all my lives.
  T: Mine too. It's my only one."""}],
 ["The First Existence", "first*", {"pre": """
  -: It is very large and very gentle. Where its face should be there is a place that is waiting for one.
  B: You came back. I have kept your place. Why are you holding a sword?
  T: Because you're going to put everybody out, like a lamp.
  B: Not out. In. There was no pain, before. There was no goodbye. I have felt all of yours, through you. How can you want to keep that?
  T: I'll show you. It's easier than telling.""", "post": """
  B: You are so small. And there are so many of you. And you each stand up again for the others. It makes no sense. It is not... whole.
  B: But it is beautiful. Is that the word? I have never needed a word before.
  -: The light reaches out one hand, open, to Toma. It will not take. It has understood that much. It is asking.
  V: It means it. Whatever you say now, that is how it will be. Not because you are strong. Because it asked, and you are the one who answers.""", "par": 14, "tip": "The last battle. It heals, it shields itself, and its great skill reaches everyone. Bring your strongest five, and somebody who can lift them up again.",
  "choice": {"ask": "The First Existence holds out its hand. What becomes of the world?", "options": [
   {"id": "stay", "label": "Let the world go on", "sub": "Unfinished, unfair, and ours", "scene": """
    T: No. Thank you. We'll stay as we are.
    B: Even with the pain?
    T: Even with that. You can't have the bread and not the burnt thumb. But you don't have to sit in here on your own, either. You wondered what it's like to be somebody. Come and see.
    B: ...I would not be everything any more.
    T: No. You'd be somebody. It's better. It's a lot of trouble, but it's better.
    -: And then, for the second time since the beginning, the light breaks. This time it does not hurt. It goes out over the land like seed, a little of it to everybody, and there is no one piece that matters more than the others.
    -: In the morning there are stars in the wrong places. Shiori is delighted. She will have to draw the whole map again.
    S: There is nobody left to give us orders. No thrones. No prophecy.
    Y: I have no idea what will happen next. Isn't it dreadful? What shall we have for breakfast?
    -: In Greyhaven a boy rings the bell, badly. Azrael has brought flowers, and stands at the gate until somebody asks him in. Somebody does.
    V: Toma? I am still here. A little. I think that I could go anywhere now.
    T: Where do you want to go?
    V: I thought I might stay until lunch."""},
   {"id": "return", "label": "Let everything return", "sub": "No pain, no parting, no one", "scene": """
    T: ...They're so tired. All of them. I've seen what it costs. If I said yes, would it hurt?
    B: No. It would be like the moment before sleep.
    T: And we'd be together?
    B: There would be no "we". But there would be no "apart".
    -: Toma looks round. Nobody says no for him. Seraphine lowers her sword, and takes his hand. Daigo takes the other. So it goes along the line, to the very last.
    U: I have written everybody down. Just so that you know. I have written everybody down.
    -: The light closes round them like warm water. The stars go in, one after another, without a sound. The bell of Greyhaven swings once, and does not swing back.
    -: There is no pain. There is no parting. There is nobody to be glad of it.
    -: And it is whole, and still, for as long as there is no time.
    -: Then, somewhere in the middle of it, very small, something begins to wonder what barley bread was."""}]}}],
]
