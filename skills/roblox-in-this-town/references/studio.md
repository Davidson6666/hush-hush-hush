# Studio: build, shots, recording

## Connection
- Tools: `mcp__remote-devices__Roblox_Studio__*` (load with ToolSearch, one call, e.g. query "+Roblox_Studio" max 30). Also device tools: `device_bash`, `device_stage_files`, `device_request_folder_access`.
- `list_roblox_studios` → studio_id. `list_place` → templates; `open_place` with the Baseplate template for a new project. The place stays unsaved (saving a new place opens a dialog on the PC — the user said no need to save). Ask the user to keep Studio open.
- `execute_luau` runs in **Edit** by default; after `start_stop_play(true)` pass the client datamodel to run there. `screen_capture` needs `datamodel_type: "Edit"` (not in the schema, but required). `video_capture` works only in Play (Client).
- Captures land on the PC in `C:\Users\<user>\AppData\Local\Roblox\tmp-capture-storage\mcp\<id>\*.mp4` (1312x784, 30 fps, **max ~30 s per recording**). Ask once for read-only access to that folder (device_request_folder_access, read_only) and the project folder (read/write). In device_bash they mount at `$HOME/mnt/<folder>`.
- device_bash cannot delete (rm → Operation not permitted). Write unique temp names, move junk into `_to_delete/`, zip with Python zipfile (ZIP_STORED for mp4).

## Build order (Edit)
1. `setup_world.lua` (needs GMLib in ServerStorage first — paste studio/GMLib.lua as a ModuleScript Source).
2. Story interiors/props (hero room with curtains + alarm clock, neighbor's wall of photos, special sets far away e.g. (3000,200,0)).
3. `build_eye.lua` (or another entity) on the Moon.
4. GMRig + GMCast in ReplicatedStorage, then `build_avatars.lua` → ReplicatedStorage.GMAvatars (27 baked templates).
5. GMDirector, GMBoot, GMShots1..5 in ReplicatedStorage.
Create ModuleScripts by setting `.Source` from execute_luau (long sources: split into chunks with string concatenation; keep each call < ~60 KB).

## Pitfalls (all of these cost a re-render once)
**World / lighting**
- `workspace.StreamingEnabled = false` or far parts (clock tower, moon set) don't exist in Play.
- `Players.CharacterAutoLoads = false` (no player avatar in shots).
- Night too dark on phones → Brightness 0.9, Exposure 0.35, Ambient (72,76,118), OutdoorAmbient (98,108,168); grade adds gamma 1.12. Bloom 0.35 / threshold 1.9; Neon clock face blows out → SmoothPlastic.
- Hide Roblox's built-in moon: `Sky.CelestialBodiesShown = false`.
**Houses**
- Full diamond gables filled the 2nd floor → thin GableEnd triangles only.
- `Glass` material hides SurfaceGui faces behind it → SmoothPlastic, Transparency 0.82. No mullion bars (they cut faces in half).
- Room lights: Brightness 1.0, Range 14 max, or interiors overexpose.
- Hiding a house must also hide anything that belongs to it (e.g. EdnaWall photos floated on an empty lot).
**Characters**
- R15 via `Players:CreateHumanoidModelFromDescription` — **Edit only**, so bake templates once (build_avatars.lua) and clone in Play.
- The default R15 head carries a white textured face + FaceControls → `Head.TextureID = ""`, destroy FaceControls and the face Decal, put the SurfaceGui face on a separate **FacePlate** part. Otherwise: white heads and a "face under the face".
- Glasses: draw them in the face GUI (rims as UIStroke frames). Accessory glasses float.
- Hair: `InsertService:LoadAsset(id)` official items only, recolor with TextureID "" + Color. Good: 63690008, 62724852, 4875445470, 20573078, 16630147, 451220849. Avoid 48474313.
- SurfaceGui faces LOD-out in Edit screenshots but show in Play — judge faces from Play recordings.
- Expressions: GMRig `E.*` table (neutral, smile, grin, serious, stare, bored, laugh, angry, confused, scared, scream, pant, sad, sleep, shout, whisper, eyeroll). A "shout" must be `scream` (open mouth + brows up) or it reads as happy.
- A character that must not be visible in part of a shot: spawn it at y = -300 and move it in when needed (the "static Max on the house landing" bug).
**Shapes**
- Cylinder/Ball parts take the MIN dimension → cannot make ellipses. Use Block + SpecialMesh Sphere.
- ViewportFrame "photos" rendered empty in captures → build real tiny 3D dioramas behind a frame.
**Cameras**
- Props block cameras (moving truck, lamp poles, trees). Check every shot on a contact sheet; move the camera or hide the prop for that shot with `D.saveCF(model)` + reposition (reset restores).
- Faces in windows: camera must be within ~8 studs and in front of the window, and the window must not be Glass.
- Small characters in a wide shot are unreadable on a phone: keep people ≥ 1/6 of frame height, add `D.key()` light on them.

## Shot API (GMDirector) — see studio/example_shots.lua
`S[id] = function(D) <setup> return {dur=, update=function(t, dt) ... end} end`
- `D.spawn(key, cf)` from GMAvatars; `D.pose(char, {la, ra, ll, rl, head, torso}, cf?)`; `D.face(char, expr)`; `D.wave(t)`.
- `D.cam(pos, lookAt, fov)` — sets the rolled camera (vertical framing). FOV = final horizontal FOV.
- `D.u(t,a,b)` linear 0..1, `D.eu` eased, `D.lerp`, `D.rnd`, `D.shakeV(amp)`.
- `D.moon{pos, toward, scale, open, pupil, look, tear, cracks}`, `D.light("night"|"red"|...)`, `D.key(brightness, range, color, offset)`.
- `D.win(houseX, side, windowIndex, scale?)` → CFrame of a person standing in a window.
- `D.hideHouse(name)`, `D.moveMaxHouse(cf)`, `D.clock(h, m, jitter)`, `D.saveCF(model)`, `D.part{...}` (auto-cleaned), `D.walk`, `D.curtain`, `D.dog`/`D.dogPose`, `D.text`, `D.flash`, `D.beam`, `D.lamps`, `D.camLerp` (read their headers in GMDirector.lua).
- update must be a pure function of t (called from -0.5 to dur+0.5). Everything spawned in setup is destroyed by `D.reset()`.

## Recording loop
1. `start_stop_play(true)`; in Client: `require(game.ReplicatedStorage.GMBoot)`.
2. Dry-run: `return _G.GMCheck("GMShots3", {31,32,33})` → must be "all ok".
3. Batch shots so Σ(dur + 1.2) ≤ ~23 s.
4. `video_capture` start → execute_luau `_G.GMRunAll({31,32,33}) return _G.GMWait(40)` → `video_capture` stop.
5. On the PC: `python3 scripts/split.py <capture.mp4> 31,32,33` → planos/planoNN.mp4 (cuts on the magenta flash, rotates to vertical). If the count of segments ≠ ids, re-record that batch.
6. `bash scripts/sheet.sh work/sheetA.png 31 32 33 ...` and LOOK at the sheet (Read the PNG). Check: faces visible, nobody blocked, nobody static where they shouldn't be, light readable, eye/entity framing.
7. Fix in the shot module (clone-require trick: modules are cached; GMRunAll requires fresh clones), re-record only broken ids.
8. `start_stop_play(false)` at the end.
