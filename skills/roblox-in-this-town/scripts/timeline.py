# Goodnight Moon: shot timeline (global seconds), captions, act per shot
ACT_OFF = {1: 0.0, 2: 30.33, 3: 59.15, 4: 109.88, 5: 157.51}
END = 157.51 + 12.51 + 0.8
# (shot, act, local start, caption, keyword)
S = [
 (1,1,0.0,"in this TOWN","TOWN"),(2,1,1.0,"goodnight to the MOON","MOON"),(3,1,3.3,"at exactly NINE","NINE"),
 (4,1,7.3,"the MAILMAN","MAILMAN"),(5,1,8.6,"the BAKER","BAKER"),(6,1,9.85,"even the DOGS","DOGS"),
 (7,1,11.6,"SIXTY years","SIXTY"),(8,1,15.5,"in the SHOWER","SHOWER"),(9,1,19.3,"parents WAKE YOU UP","WAKE YOU UP"),
 (10,1,22.6,"nobody asks WHY","WHY"),(11,1,24.7,"nobody FORGETS","FORGETS"),(12,1,26.6,"nobody ever SKIPS IT","SKIPS IT"),
 (13,2,0.0,"a new FAMILY","FAMILY"),(14,2,2.7,"a kid named MAX","MAX"),(15,2,4.5,"to their WINDOWS","WINDOWS"),
 (16,2,9.2,"goodnight, MOON","MOON"),(17,2,12.7,"you guys are INSANE","INSANE"),(18,2,16.1,"his MOM waved","MOM"),
 (19,2,17.9,"his DAD too","DAD"),(20,2,19.6,"shut his CURTAINS","CURTAINS"),(21,2,21.6,"stopped WAVING","WAVING"),
 (22,2,25.6,"at the SAME TIME","SAME TIME"),
 (23,3,0.0,"the sun never CAME UP","CAME UP"),(24,3,3.1,"streetlights FLICKERED","FLICKERED"),(25,3,4.85,"birds went SILENT","SILENT"),
 (26,3,6.8,"the moon was CLOSER","CLOSER"),(27,3,9.0,"house number FOUR","FOUR"),(28,3,12.75,"not BURNED","BURNED"),
 (29,3,15.3,"just GONE","GONE"),(30,3,18.5,"looked at MAX'S house","MAX'S"),(31,3,22.5,"Max refused AGAIN","AGAIN"),
 (32,3,25.2,"EDNA'S house was gone","EDNA'S"),(33,3,28.65,"NOTES under his door","NOTES"),(34,3,31.35,"HUNDREDS of them","HUNDREDS"),
 (35,3,34.7,"SAY IT","SAY IT"),(36,3,36.1,"the third NIGHT","NIGHT"),(37,3,38.75,"KNOCKING","KNOCKING"),
 (38,3,40.2,"the SECOND FLOOR","SECOND FLOOR"),(39,3,43.0,"the whole STREET","STREET"),(40,3,45.1,"smiling. knocking. TOGETHER.","TOGETHER."),
 (41,3,48.1,"curtains SHUT","SHUT"),
 (42,4,0.0,"opened its EYE","EYE"),(43,4,3.0,"it never WAS","WAS"),(44,4,6.0,"a RED LIGHT","RED LIGHT"),
 (45,4,8.2,"started to FLOAT","FLOAT"),(46,4,10.7,"CARS","CARS"),(47,4,11.6,"MAILBOXES","MAILBOXES"),
 (48,4,12.45,"the DOG","DOG"),(49,4,13.65,"grabbed the STREETLIGHTS","STREETLIGHTS"),(50,4,16.65,"out of the GROUND","GROUND"),
 (51,4,19.7,"with Max INSIDE","INSIDE"),(52,4,21.5,"toward the EYE","EYE"),(53,4,23.75,"inside the PUPIL","PUPIL"),
 (54,4,27.4,"Grandma EDNA'S house","EDNA'S"),(55,4,29.1,"every person who SKIPPED","SKIPPED"),(56,4,32.1,"as loud as he COULD","COULD"),
 (57,4,35.9,"GOODNIGHT!","GOODNIGHT!"),(58,4,38.4,"slowly... CLOSED","CLOSED"),(59,4,42.1,"everything FELL","FELL"),
 (60,4,43.7,"right where it HAD BEEN","HAD BEEN"),
 (61,5,0.0,"every night at NINE","NINE"),(62,5,1.9,"the FIRST one at the window","FIRST"),(63,5,4.2,"SMILING","SMILING"),
 (64,5,5.4,"a MOVING TRUCK","MOVING TRUCK"),(65,5,8.6,"thinks this is STUPID","STUPID"),(66,5,11.45,"BECAUSE...","BECAUSE..."),
]
def shots():
    out = []
    for i, (sid, act, ls, cap, kw) in enumerate(S):
        g = ACT_OFF[act] + ls
        out.append({"id": sid, "act": act, "start": g, "cap": cap, "kw": kw})
    for i in range(len(out)):
        out[i]["end"] = out[i+1]["start"] if i+1 < len(out) else END
    return out
if __name__ == "__main__":
    import json
    sh = shots()
    for s in sh: print(s["id"], round(s["start"],2), round(s["end"]-s["start"],2))
    print("END", END)
