---
name: roblox-in-this-town
description: Make a complete "In This Town" Roblox horror short (vertical, under 3 min) from just a theme - writes the roteiro, records the ElevenLabs narration, builds and films the scene in Roblox Studio via MCP, edits and delivers a zipped MP4.
---

# In This Town — Roblox horror shorts, theme → finished video

The user (David, Brazilian, talks in Portuguese) runs a YouTube shorts channel with this series. He gives only a THEME; you deliver the whole video. Reply to him in Portuguese; narration and captions are in English.

**Reference video:** "Goodnight Moon (In This Town)" v3, approved as "sensacional". Its files live on his PC in `Downloads\3d-animator\projects\goodnight-moon\` (NOTES.md, tools/, planos/). When in doubt, copy what that project did.

## Working mode
- When he says "manda bala" / he'll be away: **no questions**, work until the video is done, then report. Take the most reasonable reading and note it in NOTES.md.
- Keep a task list (roteiro → voz → mundo → elenco → planos → gravação → revisão → edição → entrega).
- Deliver drafts as versions (v1, v2…), each zipped. Expect 1–2 rounds of feedback; fix only what he names, re-record only affected shots.

## Pipeline
1. **Roteiro** — read `references/roteiro.md`. From the theme, write the 5-act script (~36 lines, ~430 words, 66 shots of 2–3 s) and publish it as a Claude Doc (Docs type: create the doc skeleton first, then fill it). Don't wait for approval unless he's present and asked to review.
2. **Voz** — ElevenLabs `creative_generate_speech`, voice Andrew `zSiMZcCo0oBh047sunsX`, `eleven_v4`, 1 take per act → save to `projects/<slug>/voice/ato1..5.mp3` on the PC. Total must leave the video < 3:00.
3. **Studio** — read `references/studio.md`. Connect (Roblox_Studio tools via remote-devices), open a new Baseplate, run `studio/setup_world.lua`, story interiors, `studio/build_eye.lua` (or the story's entity), install GMRig/GMCast/GMDirector/GMBoot, bake avatars with `studio/build_avatars.lua`.
4. **Planos** — write GMShots1..5 (one module per act) following `studio/example_shots.lua` and the decupagem table.
5. **Gravação** — batches ≤ 23 s, magenta separators, `scripts/split.py`, contact sheets with `scripts/sheet.sh`; LOOK at every sheet, fix, re-record.
6. **Edição** — read `references/edit.md`. Adapt `scripts/timeline.py` (shot list + act offsets from silencedetect), `sound.py` (fx per shot), `captions.py`, `render.py` (grades), render, loudnorm -14 LUFS.
7. **Entrega** — `<Title> vN/` with `_final.mp4` + `_celular.mp4`, zipped (ZIP_STORED, testzip). Tell him the path on the PC. Update NOTES.md.

## What he liked (keep)
- Real Roblox look: R15 avatars with official hair, flat SurfaceGui faces with clear expressions.
- A readable night (not too dark), pastel houses, warm windows.
- A really scary climax entity: the moon eye with slit pupil that dilates, veins, raw rim, lashes, cracks, blood tear, twitching open, growl/squelch SFX. "Caprichar bem" in the climax — it carries the video.
- Fast cuts (~2.6 s), big bold captions with one colored keyword, original music box + synthesized SFX, scream line with a silent beat after it.

## Mistakes already made (never repeat)
| Problem he saw | Cause | Fix |
|---|---|---|
| Blocky non-Roblox people (v1) | custom part rigs | bake real R15 avatars (build_avatars.lua) |
| Night too dark | low ambient/exposure | lighting values in setup_world + gamma 1.12 in grade |
| Eye not scary enough | flat discs | build_eye.lua design |
| White heads | default head texture | Head.TextureID = "" |
| "Face under the face" | FaceControls + face decal still on the head | destroy them, face on FacePlate |
| Grandma's glasses wrong | accessory glasses | draw glasses in the face GUI |
| Static character visible where the house lands | char spawned in world during part A of a shot | spawn at y -300, move in for part B |
Also (caught before he saw them): StreamingEnabled, Glass hiding faces, mullions, gable diamonds, props blocking cameras, ViewportFrame photos empty, ellipses from Cylinder, module require cache, 30 s capture limit, rm not permitted, staging big files timing out. Details in references/studio.md and edit.md.

## Files
- `studio/` Luau: GMLib (house builder), GMRig (R15 + faces + poses), GMCast (cast colors/specs), build_avatars, GMDirector (shot helpers; story-specific bits marked), GMBoot (play-mode runner), setup_world, build_eye, example_shots.
- `scripts/` edit tools from Goodnight Moon (markers, split, sheet, timeline, sound, captions, render). Copy into the new project's `tools/` and adapt timeline/sound/render.
- `references/` roteiro.md, studio.md, edit.md.

Story-specific names in the code ("GoodnightMoon" root folder, Max/Edna, MaxRoom, EdnaWall, PupilWorld): rename per story with a find/replace, keep the structure.
