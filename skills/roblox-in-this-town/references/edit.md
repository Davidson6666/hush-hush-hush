# Edit: alignment, sound, captions, render, delivery

Everything runs on the user's PC through `device_bash` (it has ffmpeg, python3 + numpy/scipy/PIL, Poppins-Bold at /usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf). Project layout:
```
projects/<slug>/
  voice/ato1..5.mp3   planos/planoNN.mp4   work/ (sheets)   tools/ (copy of scripts/)
  edit/ mix_raw.wav mix.wav caps/ seg/ <slug>.mp4
  NOTES.md  (what was done, decisions, bugs)
```
Copy `scripts/*` into `projects/<slug>/tools/`. They were written for "Goodnight Moon": timeline.py (shot list), sound.py (fx placement) and render.py (grade by id, output name) MUST be adapted per story; markers.py, split.py, sheet.sh, captions.py are generic.

## 1. Narration alignment (no ASR available — huggingface is blocked)
- Durations: `ffprobe` each ato. Act offsets = cumulative durations + small gaps (Goodnight Moon: 0, 30.33, 59.15, 109.88, 157.51; END 170.82).
- Line timing: `ffmpeg -i ato3.mp3 -af silencedetect=noise=-38dB:d=0.25 -f null -` → speech segments; map them in order to the roteiro lines (count matches if the text has one line per sentence).
- Each shot gets (act, local start) in timeline.py; shot end = next shot start. Caption = the narration words under that shot.
- Scream line: split the act audio at the line end and insert +1.0 s of silence; add an echo (aecho) on that line only. Keep the offsets of the following shots shifted.

## 2. Clip timing
- Clips are cut from 0.35 s into each plano (`-ss 0.35`) to skip the start of the run; an event at shot-time t lands at globalStart + t + 0.15. Use this to sync SFX to on-screen events.
- `tpad=stop_mode=clone` pads short takes; better to record dur ≥ shot length + 0.5.

## 3. Sound (sound.py)
- All synthesized (no copyright): music box (original melody), drones, and the SFX list. `fx(shot, t, name, gain)` places SFX by shot-time.
- Music box plays acts 1–2, detunes in 3, stops dead in 4 (drone + heartbeat), returns softly in 5.
- Ducking under narration, tanh soft clip, then two-pass loudnorm: `I=-14:TP=-1.5:LRA=11` → edit/mix.wav.
- Use `padd` to sum arrays of different lengths.

## 4. Captions (captions.py)
Poppins Bold 104 px (down to 70 to fit 2 lines), wrap 900 px, centered at y = 0.69·H, white with dark shadow, KEYWORD colored (cycle green/cyan/pink/red/yellow; act 4 uses COLS4). One PNG per shot.

## 5. Render (render.py)
- Per shot: grade (act 1 warm `eq gamma 1.12`, act 3 cold blue colorbalance, act 4 red colorchannelmixer, act 5 warm), vignette (stronger on climax close-ups), light film noise, caption overlay, exact frame count from round(start·30).
- `render.py <ids>` then `render.py final` → concat + mix.wav → edit/<slug>.mp4 (+faststart).
- Check 6–8 stills with `ffmpeg -ss T -i out.mp4 -frames:v 1` and look at them before delivering.

## 6. Delivery
- `<Title> vN/` folder in the project dir with `<slug>_vN_final.mp4` (crf 16, archive) and `<slug>_vN_celular.mp4` (crf 26, ~25 MB, easy to send to the phone).
- Zip with Python `zipfile` ZIP_STORED → `<Title> vN.zip`; verify with `testzip()`.
- Large files: don't stage them back to the cloud (times out); tell the user the path on their PC.
- Version every round (v1, v2, …) and keep planos_vN copies when re-recording.
- Append to NOTES.md what changed and why.
