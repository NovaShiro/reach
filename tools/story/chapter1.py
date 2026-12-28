#!/usr/bin/env python3
"""Writes chapter 1 into data/stages.json: 40 stages on four roads, their fights, scenes and tips."""
import json, os
ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "data")
H, E, C, B, K = "hushling", "emberling", "chanter", "blade", "cairn"
G, M, O, N = "gnawer", "moth", "oathguard", "cantor"
S, T, D, R, SH, A = "seraphine", "toma", "daigo", "rin", "shiori", "akane"
U, V, X = "suzune", "voice", "severin"
# level of each stage
LV = [1,2,3,4,6,7,8,9,10,11, 12,14,15,16,17,18,19,20,21,20, 22,23,24,25,26,26,27,28,28,26, 29,30,30,31,32,32,33,33,33,31]
ROADS = [
 ["road_1_1", "Greyhaven at Dusk", [[130,610],[290,540],[470,580],[640,510],[820,560],[1010,500],[1120,390],[930,340],[740,380],[560,310]]],
 ["road_1_2", "Greyhaven Burning", [[560,330],[400,410],[220,370],[140,500],[310,580],[500,520],[680,590],[860,500],[1010,580],[1120,440]]],
 ["road_1_3", "The High Pass", [[140,640],[330,600],[520,640],[700,580],[540,490],[350,450],[520,370],[720,420],[910,360],[1090,270]]],
 ["road_1_4", "The Star Shrine", [[130,560],[300,630],[490,590],[620,480],[450,410],[600,320],[800,380],[960,480],[1120,560],[1000,300]]]]
BG = ["greyhaven", "greyhaven_fire", "pass", "starshrine"]
# name, foes, extras
ST = [
 # ---- Greyhaven at dusk
 ["Missing Lambs", [[H,0,1],[H,0,2]], dict(
  pre=[[U,"That is nine lambs since the new moon, Toma. I write them down each morning, and each morning there are fewer to write."],
       [T,"Wolves?"],[U,"Wolves leave something behind."],[T,"There's something in the pasture right now. Stay close to me."]],
  tip="Battles play by themselves. Your choices before the fight decide them: who goes, where they stand, and how strong they are.")],
 ["The Broken Fence", [[H,0,0],[H,0,2]], dict(join=D,
  pre=[[D,"Stop there. Nobody goes past this fence after dark."],[T,"Daigo, it's me. And there isn't any fence."],[D,"There was one at noon. I am standing where it stood."]],
  post=[[D,"It bit through oak. I have guarded this village for twenty years and I do not know what that was."],[D,"I am coming with you. Somebody has to be the fence."]],
  tip="Normal attacks only reach the front-most row. Daigo belongs in the Vanguard, where he protects everyone behind him.")],
 ["Lights in the Barley", [[M,1,0],[M,1,2],[H,0,1]], dict(tip="Lightmoths blind whoever they touch, and a blinded fighter misses often. Fell them early.")],
 ["The Reading Room", [[G,0,1],[M,2,0],[H,0,2]], dict(join=SH,
  pre=[[SH,"Do shut the door. Something has been eating my candlelight."],[T,"You mean the candles."],[SH,"I mean the light. The candles are still here. Look."],
       [SH,"And look up while you are at it. The Shepherd is missing its left hand. That star was there when I was a girl."]],
  post=[[SH,"Lambs, candles, stars. Somebody is hungry, and the plate keeps getting bigger. I will take notes. Lead on."]],
  tip="Gnawers rush down a whole line at once. Try not to stand three fighters behind one another.")],
 ["Something Bigger", [[G,0,1,"elite"],[H,0,0],[H,0,2]], dict(elite=True,
  tip="Elites have a yellow Resolve bar. Attacks they are weak to empty it faster. At zero they lose a turn and take 40% more damage.")],
 ["The Cold Forge", [[M,1,1],[G,0,0],[G,0,2]], dict(join=A,
  pre=[[A,"My forge went out. It has burned since my grandmother's day, and it went out like somebody pinched it."],[T,"Akane, get back inside!"],[A,"Not a chance. I want a word with whatever did that."]],
  post=[[A,"Give me that sword, Toma. The notch in it is a disgrace. There. Now it is only ugly."]])],
 ["Under the Old Pines", [[H,0,0],[G,0,1],[H,0,2],[M,2,1]], dict(tip="A Lightmoth in the Support row is hard to reach. Shiori's frost can.")],
 ["The Hillside Graves", [[K,0,1],[M,1,0],[M,1,2]], dict(join=R,
  pre=[[R,"Quiet, please. They are frightened."],[D,"Who is?"],[R,"The dead. They keep telling me the same thing. It has been here before."],[T,"What has?"],[R,"They will not say its name. They only say how the sky looked."]],
  post=[[R,"No moon, no stars, and something breathing. I would like to walk with you tonight, if nobody minds."]])],
 ["Blood at the Gate", [[G,0,0],[G,0,2],[H,0,1],[M,2,1]], dict(
  pre=[[D,"There is somebody on the road. Running. No. Falling."]],
  post=[[S,"Is this... a village? No. No, no. I led it to a village."],[U,"You are bleeding. Lie still. What is your name?"],[S,"Seraphine. Listen to me. Take everyone you love and go. Now. Before the stars are gone."],
        [T,"The stars? What are you..."],[SH,"Toma. Look up."]])],
 ["The Great Devourer", [["devourer",1,1,"boss"]], dict(boss=True, music="boss", par=9, objective={"type":"fate","rounds":3,"use":"devourer_big"},
  pre=[[S,"Do not fight it. Nobody has ever fought one that size and lived. Run!"],[T,"My whole village is behind me."],[S,"Then you will die here."],[T,"Then I'll be slow about it."]],
  post=[[None,"It is over in a breath. The last thing Toma sees is Greyhaven, very small, and on fire."],[None,"Then nothing. Then, in the nothing, somebody laughs. Softly, as if they had forgotten how."],
        [V,"So... after all this time, one of you finally survived."]],
  tip="This battle cannot be won. Stand as long as you can, and see what happens.")],
 # ---- Greyhaven burning
 ["Still Breathing", [[E,0,0],[E,0,2]], dict(join=S,
  pre=[[S,"You were dead. I held your wrist and I counted to three hundred. You were dead."],[T,"I feel fine. Where did it go?"],[S,"It stopped. It had you in its jaws, and it looked at you, and it left. They do not leave."],[T,"Later. People are screaming."]],
  post=[[S,"I have commanded armies, and none of them ever ran toward the fire. My sword is yours until this village is safe."]],
  tip="Seraphine fights in the Vanguard. Her skill strikes every enemy and shields your whole team.")],
 ["Mill Street", [[E,0,1],[E,1,0],[E,1,2]], dict(tip="Emberlings burn whoever strikes them down. Water fighters put them out fastest.")],
 ["The Burning Loft", [[G,0,0],[G,0,2],[E,1,1]], dict(pre=[[U,"There were two hundred and six names in my ledger this morning. I have found a hundred and forty. Keep looking."]])],
 ["The Long Barn", [[H,0,0],[H,0,1],[H,0,2],[E,2,1]], dict()],
 ["What Wears Armour", [[B,0,1,"elite"],[H,0,0],[E,1,2]], dict(elite=True,
  pre=[[D,"That is Old Genzo's armour. He was buried in it. Thirty years ago."],[S,"It is not him. When they eat a soul they keep the shape. It is the cruellest thing about them."]],
  tip="Ashen Blades leap past your Vanguard to strike the Support row.")],
 ["The Well", [[E,0,0],[B,1,1],[E,0,2]], dict(
  pre=[[R,"There are children down there. Living ones. They are singing so they will not hear us."],[T,"Then we fight quietly."]],
  post=[[U,"Seven. Seven more. That makes a hundred and ninety-one."]])],
 ["Names on a Cart", [[C,2,1],[H,0,0],[B,0,2]], dict(tip="A Chanter in the back keeps healing its side. End it quickly.")],
 ["The Ash Choir", [[C,2,0],[C,2,2],[E,1,1],[G,0,1]], dict()],
 ["Below the Tower", [[B,0,0],[B,0,2],[E,1,0],[E,1,2],[C,2,1]], dict(
  pre=[[A,"Everybody is through the north gate except us. Why is the bell tower... Toma, why is the bell tower getting up?"]],
  tip="Every enemy row is filled. Fighters who reach past the front, like Rin and Shiori, can take out the Chanter.")],
 ["The Bell That Walks", [["belfry",1,1,"boss"]], dict(boss=True, music="boss", par=11, objective={"type":"leader"},
  pre=[[S,"It has made itself a shell. They do that when they mean to stay."],[D,"It is wearing our bell."],[T,"I always wanted a turn at ringing that thing. Come on. Let's take it off."]],
  post=[[U,"Two hundred and six. All of them. Everyone is on the road."],[D,"And the village?"],[U,"A village is a list of names, Daigo. We have the list."],
        [S,"There is a place beyond the high pass where they cannot follow easily. I will take you there. You should know who else will be following."]],
  tip="When the bell swings back, a huge attack follows. Break its Resolve or interrupt it.")],
 # ---- the high pass
 ["The Last Fence Post", [[K,0,1],[H,0,0],[H,0,2]], dict(
  pre=[[T,"You said someone else would follow. Who?"],[S,"The Celestial Order. They keep the peace of the world. I was one of their commanders."],[T,"Was?"],
       [S,"They told me to burn a city that had done nothing. I asked them why. Nobody had ever asked before."]])],
 ["Wind in the Pass", [[K,0,0],[M,1,1],[K,0,2]], dict(tip="Cairns are slow and very hard to cut. Skills that ignore steel do better.")],
 ["White Banners", [[O,0,0],[O,0,2]], dict(
  pre=[[S,"Stop. Lances, four hundred paces. That is my old company."],[O,"Commander. By the Throne's word, you will come back with us."],[S,"I taught you to stand like that, Ansel. Lower your lance."],[O,"I cannot, Commander."]],
  tip="Oathguards protect one another: while one draws your attacks, the rest strike freely.")],
 ["Moving Stones", [[K,0,1],[B,1,0],[B,1,2]], dict()],
 ["The Rope Bridge", [[O,0,1,"elite"],[N,2,1],[O,0,0]], dict(elite=True, tip="The Cantor heals and silences. Reach into the back row and she will do neither.")],
 ["One Fire, Six Blankets", [[M,1,0],[M,1,2],[G,0,1],[G,0,0]], dict(
  pre=[[SH,"The Order says the Devourers come from below. I have read all their books. They never say below what."],[S,"I asked that as well. It was the second thing I should not have asked."],
       [T,"When I was... gone. Someone spoke to me."],[S,"What did they say?"],[T,"That I survived. As if they'd been waiting for somebody to."]])],
 ["The Morning Prayer", [[N,2,0],[N,2,2],[O,0,1],[O,0,0]], dict(tip="Two Cantors heal each other. Pick one and stay on her.")],
 ["Two Shields", [[O,0,0],[O,0,1],[O,0,2],[N,2,1]], dict()],
 ["Nobody Behind Us", [[O,0,0],[K,0,1],[O,0,2],[N,2,0],[N,2,2]], dict(
  pre=[[D,"The old people are over the top. The children too. If we hold this ledge, nobody has to run any more tonight."],[A,"Hold the ledge, he says. As if it were a hobby."]])],
 ["The Hunter", [["severin",0,1,"boss"],[O,1,0],[O,1,2]], dict(boss=True, music="boss", par=11, objective={"type":"leader"},
  pre=[[X,"Seraphine. You look tired."],[S,"Severin. They sent you?"],[X,"I asked for it. Anyone else would have brought you back in pieces."],
       [T,"She isn't going anywhere."],[X,"And this is...?"],[X,"...What is that in your chest, boy? Why do I want to kneel?"]],
  post=[[X,"Go. I will say the pass was empty."],[S,"They will know you lied."],[X,"Then I will have asked my first question, Commander. Go!"]],
  tip="Only Severin has to fall. Below half health he passes sentence on your whole team.")],
 # ---- the star shrine
 ["A Road Nobody Built", [[M,1,0],[K,0,1],[M,1,2]], dict(
  pre=[[SH,"This paving is older than Greyhaven. Older than any kingdom I have read about, and I have read about all of them."],[T,"I know this road."],[SH,"You have never been here."],[T,"No. I haven't."]])],
 ["Glass Reeds", [[M,0,0],[M,0,2],[C,2,1],[K,0,1]], dict()],
 ["The Stones Remember", [[K,0,0],[K,0,2],[C,2,1]], dict(
  pre=[[R,"There are no dead here. Not one. I have never been anywhere so empty."],[R,"No. Not empty. Waiting."]])],
 ["Old Voices", [[C,2,0],[C,2,2],[B,0,0],[B,0,2]], dict()],
 ["The Doorkeeper", [[K,0,1,"elite"],[C,2,0],[M,1,2]], dict(elite=True,
  post=[[A,"It was guarding the door. Good work, whoever built it. No hinges. No handle either."],[T,"I'll try pushing. ...Ow. I've cut my hand."],[SH,"Toma. Take your hand away from the door. Slowly. It is opening."]],
  tip="The Doorkeeper shrugs off steel. Spiritual attacks and its weaknesses open it up.")],
 ["Star-Eaters", [[M,1,0],[M,1,1],[M,1,2],[G,0,1]], dict(tip="Three Lightmoths at once. An attack that takes a whole row does the work of three.")],
 ["Seven Figures", [[B,0,0],[K,0,1],[B,0,2],[C,2,1]], dict(
  post=[[SH,"Seven figures, carved in one stone. They are not gods from any temple. They are holding the sky up."],[S,"I know them. Every child of the Order does. The Seven Sovereigns, who made the world."],
        [T,"Then why is there a space at the end?"]])],
 ["Room for an Eighth", [[G,0,0],[G,0,2],[M,1,1],[C,2,0],[C,2,2]], dict(
  pre=[[S,"There were only ever seven."],[SH,"Somebody took a chisel to it. Look at the edges. They did not leave the space empty. They emptied it."],[V,"They always were thorough."],[T,"Did anyone else hear that?"]])],
 ["It Has Followed Us", [[G,0,0],[G,0,1],[G,0,2],[M,2,0],[M,2,2]], dict(
  pre=[[D,"The stars over the pass just went out."],[S,"All of them?"],[D,"All of them."]],
  post=[[T,"Everybody behind the pillars. It isn't here for Greyhaven. It never was."],[S,"Toma, it killed you."],[T,"I know. I'd like to talk to it about that."]])],
 ["The Origin Fragment", [["devourer",1,1,"boss"]], dict(boss=True, music="boss", par=12, objective={"type":"leader"},
  pre=[["devourer","SMALL ONE. YOU WERE EMPTY. NOW YOU ARE NOT."],[T,"You burned my home."],["devourer","I WAS HUNGRY. I AM ALWAYS HUNGRY. GIVE IT BACK, AND I WILL SLEEP."],[S,"Hold the line! This time nobody stands alone!"]],
  post=[["devourer","SO IT IS TRUE. IT CHOSE. THE FIRST LIGHT. THE ORIGIN... FRAGMENT..."],[T,"The what? What did you put in me?"],[V,"Not I, little flame. It was yours before the world had names."],
        [S,"An Origin Fragment. The Order has a law about those. Whoever carries one must die."],[T,"I tried that already."],
        [SH,"If you want answers, there is a city where even the dead are asked questions. Nocthar. Under the fog."],[T,"Then that's the road. Tomorrow. Tonight, Greyhaven sleeps under all its stars."]],
  tip="The same beast, and this time you can win. When it draws breath, a huge attack follows: break its Resolve or interrupt it.")],
]
SHARD = {13:"mayu",16:"minato",18:"minato",22:"mayu",24:"minato",26:"mayu",28:"shiho",32:"shiho",34:"minato",36:"mayu",38:"shiho",39:"minato"}

def build():
    out = []
    for i, (name, foes, o) in enumerate(ST):
        n = i + 1
        d = {"id": "1-%d" % n, "name": name, "bg": BG[i // 10], "lv": LV[i], "music": o.pop("music", "battle"), "foes": foes, "par": o.pop("par", 9)}
        d.update(o)
        if n % 10 == 0: d["gold"] = 300
        if n in SHARD: d["shard"] = SHARD[n]
        for k in ("pre", "post"):
            if k in d: d[k] = [[w or "", t] for w, t in d[k]]
        out.append(d)
    assert len(out) == 40
    return {"id": 1, "name": "The Awakening", "roads": [{"map": "places/" + a, "name": b, "spots": c} for a, b, c in ROADS], "stages": out}

if __name__ == "__main__":
    p = os.path.join(ROOT, "stages.json")
    json.dump({"chapters": [build()]}, open(p, "w"), ensure_ascii=False, indent=1)
