# Roteiro: from a theme to a full script

The user gives only a THEME (e.g. "a town where nobody can say goodbye", "a town where the mailman delivers letters from tomorrow"). You write the whole roteiro without asking questions, publish it as a Claude Doc (Docs type) and go on. Narration is in ENGLISH (US audience, monetization). The doc around it (notes, tables) is in Portuguese, the user's language.

## Format of the series "In This Town"
Vertical short, 1080x1920, **2:45–2:55 total (must stay under 3:00)**. Roblox R15 characters in a pastel suburban street at night, a male narrator (calm, slightly ominous storyteller). A strange RULE that everybody in town follows, a newcomer who breaks it, consequences that escalate, a supernatural climax, and a loop ending.

### Five acts (one ElevenLabs take per act)
| Act | Length | Content |
|---|---|---|
| 1 HOOK + RULE | ~30 s | First line = the rule as a hook ("In this town, at nine o'clock, everybody says goodnight to the moon."). Show the ritual: families, neighbors, the clock. End on "Everybody. Every night." + a hint of what happens if you don't. |
| 2 NEWCOMER | ~29 s | A new family/kid moves in (moving truck). Kid is bored/rebellious, laughs at the rule, the first night they skip it. Small wrong detail at the end of the act. |
| 3 CONSEQUENCES | ~50 s | Escalating strangeness over several nights: one funny-creepy beat, then a neighbor's warning (old lady with a backstory: photos of people who disappeared), then things getting worse (sounds, objects moving, the town silent and staring). |
| 4 CLIMAX | ~48 s | The supernatural entity shows itself (moon opens a giant eye). The kid finally does the ritual but it's too late / or barely in time. One big scream line ("GOODNIGHT!") with a beat of silence after it. Visual peak: the house lifting, the pupil world with the lost people. |
| 5 LOOP ENDING | ~13 s | Calm again. Twist: the kid is now the one teaching the rule to a NEW newcomer, or the camera reveals they're in the photos. Last line returns to the first: "Because in this town..." → cut to black on the rule. |

### Numbers that worked
- ~36 narration lines, **~430 words / ~2,400 characters** → ~2:46 of speech with Andrew at default speed.
- Lines short (5–14 words). One idea per line. Present tense. Second person allowed in the hook ("You don't skip it.").
- Use ellipses and line breaks for pauses; ALL CAPS only for the one scream line.
- **66 shots of 2–3 s** (never more than ~4.5 s on one shot; a cut every ~2.6 s holds retention).
- First 1.5 s: motion + the rule on screen. No title card, no logo.

### Writing rules
- Original story only. No real people, no brand IP, no existing creepypasta characters.
- Kid-safe horror: creepy, unsettling, no gore, no deaths shown. Disappearances are fine.
- One comic beat in act 3 (gum bubble, dog reaction, grandma's eye-roll) makes the horror land harder.
- The rule must be visual and doable by Roblox characters (waving, a word, closing curtains, a gesture, a time on a clock).
- Every narration line must map to something you can BUILD in Studio with parts + R15 rigs (no liquids, no crowds > ~15, no complex physics).
- Recurring cast fits the baked templates: hero kid (Max-like), mom, dad, little sister, old neighbor lady (Edna-like with glasses), dog, neighbors N1..N16. Rename freely; reuse the avatar spec.

## Doc structure (Claude Doc, Docs type)
1. Title: `<Story name> (In This Town)` + date + byline.
2. **Logline** (1–2 sentences, PT) and the RULE in one line (EN).
3. **Narração** by act: `ATO 1 — GANCHO (0:00–0:30)` followed by the English lines, one per paragraph. This exact text goes to ElevenLabs.
4. **Elenco** table: Nome | papel | visual (pele, cabelo/ID, roupa) | expressões que usa.
5. **Cenários** list: street, interiors needed, special sets (e.g. pupil world).
6. **Decupagem** table, one row per shot:
   `# | tempo | legenda (KEYWORD em maiúsculas) | o que aparece | câmera | expressão | som`
   - legenda: 2–6 words taken from the narration, the KEYWORD is the one colored word.
   - câmera: wide / medium / close / over-shoulder / POV / push-in / orbit / shake; give a direction.
   - som: music-box state + SFX names that exist in sound.py (bell, chime, tick, knocks, whoosh, boom, pop, plim, boop, brake, howl, wind, creak, paper, buzz, alarm, heartbeat, hum, slam, whispers, steps, truck_door, scratch, engine, growl, squelch).
7. **Notas de produção**: grade per act (act 1–2 warm night, act 3 cold blue, act 4 red, act 5 back to warm), the scream line with +1 s silence and echo, title for YouTube + 3 hashtags.

## Narration recording
ElevenLabs `creative_generate_speech`, voice **Andrew** (`zSiMZcCo0oBh047sunsX`), model `eleven_v4`, generations_count 1, ONE file per act (voice/ato1.mp3 … ato5.mp3). Check total duration: sum must be ≤ ~2:50; if longer, cut lines and regenerate only that act. Speech needs no cost confirmation.
