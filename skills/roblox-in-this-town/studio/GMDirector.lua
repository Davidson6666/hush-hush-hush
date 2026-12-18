-- GMDirector (ModuleScript in ReplicatedStorage). Camera, moon/eye, lights, houses, cast, recording loop.
-- Reference implementation from "Goodnight Moon". Generic parts: camera (with 90-degree ROLL for vertical video),
-- key light, spawn/pose/face, saveCF/restorers, reset, flash markers, run(). Story-specific parts (rename for a new
-- story): root folder name, moon/eye, MaxRoom/House5_Max helpers, EdnaWall, clock tower, lamps.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Rig = require(RS.GMRig)
local Cast = require(RS.GMCast)
local D = {Rig = Rig, Cast = Cast}
local A = math.rad
D.A = A
local root = workspace:WaitForChild("GoodnightMoon")   -- <- the set folder of the current project
D.root = root
local cam = workspace.CurrentCamera
local ROLL = CFrame.Angles(0,0,math.rad(90))  -- camera rolled 90 deg; split.py un-rotates with transpose=2
function D.clamp(x,a,b) return math.max(a, math.min(b,x)) end
function D.ease(x) x = D.clamp(x,0,1) return x*x*(3-2*x) end
function D.lerp(a,b,t) return a + (b-a)*t end
function D.u(t, t0, t1) return D.clamp((t - t0)/(t1 - t0), 0, 1) end
function D.eu(t, t0, t1) return D.ease(D.u(t,t0,t1)) end
local keyPart, keyLight
-- fov = FINAL horizontal field of view of the vertical video
function D.cam(pos, look, fov, roll)
  cam.CameraType = Enum.CameraType.Scriptable
  cam.FieldOfView = fov or 50
  local cf = CFrame.lookAt(pos, look) * CFrame.Angles(0,0,A(roll or 0))
  cam.CFrame = cf * ROLL
  D.camCF = cf
  if keyPart then keyPart.Position = (cf * D.keyOff).Position end
end
function D.camLerp(t, a, b)
  local e = D.ease(t)
  D.cam(a[1]:Lerp(b[1], e), a[2]:Lerp(b[2], e), D.lerp(a[3] or 50, b[3] or 50, e), D.lerp(a[4] or 0, b[4] or 0, e))
end
function D.rnd(a) return (math.random()-0.5)*2*a end
function D.shakeV(a) return Vector3.new(D.rnd(a), D.rnd(a), D.rnd(a)) end
D.keyOff = CFrame.new(0, 1, 2)
-- key light that follows the camera (lights faces). Brightness is scaled down: 1.0 here ~ 0.45 real.
function D.key(brightness, range, color, off)
  keyLight.Brightness = (brightness or 0) * 0.45; keyLight.Range = range or 14; keyLight.Color = color or Color3.fromRGB(255,235,215)
  D.keyOff = off or CFrame.new(0, 1, 2)
end
local castFolder, propFolder
function D.spawn(key, cf, name) return Cast.make(key, castFolder, cf, name) end
function D.pose(c, ps, cf) Rig.pose(c, ps, cf) end
function D.face(c, e) if c:GetAttribute("Face") ~= e then Rig.face(c, e) end end
function D.dog(cf) return Rig.dog("Dog", castFolder, cf) end
D.dogPose = Rig.dogPose
function D.part(t)
  local p = Instance.new(t.Class or "Part"); p.Anchored = true; p.CanCollide = false
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  for k,v in t do if k ~= "Class" and k ~= "Parent" and k ~= "CF" then p[k] = v end end
  if t.CF then p.CFrame = t.CF end
  p.Parent = t.Parent or propFolder
  return p
end
function D.text(part, face, text, color, font, bg)
  local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(200, 200 * part.Size.Y / math.max(part.Size.X, 0.01)); sg.LightInfluence = 0.3; sg.Parent = part
  local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1,1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
  t.Text = text; t.TextScaled = true; t.Font = font or Enum.Font.FredokaOne; t.TextColor3 = color or Color3.new(1,1,1); t.Parent = sg
  return t
end
D.propFolder = function() return propFolder end
-- MOON / EYE (see build_eye.lua). Kinds: normal / iris / pupil / pupilring / vein / lash ; Scars: crack / tear
-- D.moon{pos=, toward=, scale=, open=0..1, pupil=1 (slit) .. 1.75 (fully dilated), look=Vector2, tear=0..1, cracks=0..1, hidden=bool}
local moon = root.Sky.Moon
local MC = moon:GetAttribute("BaseCenter")
local baseCF = CFrame.new(MC)
local body = moon.MoonBody
local orig = {}
local eyeCenterRel = moon.Eye:GetAttribute("Center") - MC
for _,p in moon:GetDescendants() do
  if p:IsA("BasePart") then
    local isEye = p.Parent.Name == "Eye"
    local cf = isEye and p:GetAttribute("BaseCF") or p.CFrame
    local size = isEye and p:GetAttribute("BaseSize") or p.Size
    orig[p] = {rel = baseCF:ToObjectSpace(cf), size = size, eye = isEye, name = p.Name, kind = p:GetAttribute("Kind") or "normal",
      tr = p:GetAttribute("BaseTr") or 0, tear = p:GetAttribute("TearIdx")}
  end
end
local glow = moon.Eye.Iris:FindFirstChild("EyeGlow")
local MOONCOL, LIDCOL = Color3.fromRGB(255,246,215), Color3.fromRGB(150,100,92)
local CRATER, CRATERLID = Color3.fromRGB(225,215,185), Color3.fromRGB(115,70,65)
D.MC = MC
local SCH = 74
function D.moon(o)
  o = o or {}
  local pos = o.pos or MC
  local toward = o.toward or (pos + Vector3.new(0, -180, 470))
  local k = o.scale or 1
  local newCF = CFrame.lookAt(pos, toward) * CFrame.Angles(0, math.pi, 0)
  local open = math.clamp(o.open or 0, 0, 1)
  local dil = math.clamp(((o.pupil or 1) - 1) / 0.75, 0, 1)
  local look = o.look or Vector2.zero
  local cracks = o.cracks or (open > 0.5 and 1 or 0)
  local tear = o.tear or 0
  local lidH = SCH * open
  for p, d in orig do
    local rel = d.rel
    local size = d.size
    local tr = d.tr
    if d.eye then
      local rot = rel - rel.Position
      local off = rel.Position - eyeCenterRel
      local px, py = off.X, off.Y * open
      local kind = d.kind
      local sz = size
      if kind == "iris" or kind == "pupil" or kind == "pupilring" then
        px += look.X; py += look.Y * open
        local w, h = size.X, size.Y
        if kind == "pupil" then w = D.lerp(7, 34, dil); h = D.lerp(46, 36, dil) end
        if kind == "pupilring" then w = D.lerp(13, 38, dil); h = D.lerp(50, 40, dil) end
        if p.Name == "IrisStreak" then
          sz = size
          if math.abs(py) > lidH*0.45 then tr = 1 end
        else
          sz = Vector3.new(w, math.max(0.05, math.min(h, lidH*0.92)), size.Z)
          if p.Name == "Glint" and math.abs(py) > lidH*0.42 then tr = 1 end
        end
      elseif kind == "vein" or kind == "lash" then
        sz = size
        if (kind == "vein" and open < 0.7) or (kind == "lash" and open < 0.12) then tr = 1 end
      else
        sz = Vector3.new(size.X, math.max(0.05, size.Y * open), size.Z)
      end
      rel = CFrame.new(eyeCenterRel + Vector3.new(px, py, off.Z)) * rot
      p.Size = sz * k
      p.Transparency = (open < 0.03) and 1 or tr
    else
      p.Size = size * k
      if d.kind == "crack" then p.Transparency = 1 - cracks
      elseif d.kind == "tear" then p.Transparency = (d.tear <= tear * 8) and 0 or 1 end
    end
    p.CFrame = newCF * CFrame.new(rel.Position * k) * (rel - rel.Position)
  end
  local lid = o.lid or (open > 0.01 and 1 or 0)
  body.Color = MOONCOL:Lerp(LIDCOL, lid)
  body.Material = (lid > 0.5) and Enum.Material.SmoothPlastic or Enum.Material.Neon
  for _,c in moon:GetChildren() do if c.Name == "Crater" then c.Color = CRATER:Lerp(CRATERLID, lid); c.Material = body.Material end end
  if glow then glow.Enabled = open > 0.3; glow.Range = 60 * k; glow.Brightness = 3 end
  moon.Parent = (o.hidden and nil) or root.Sky
end
local beam
function D.beam(from, to, width, alpha)
  if not beam then
    beam = D.part{Name="Beam", Shape=Enum.PartType.Cylinder, Color=Color3.fromRGB(255,30,30), Material=Enum.Material.Neon, CastShadow=false, Parent=root.Sky}
  end
  if not from then beam.Transparency = 1 return end
  local len = (to - from).Magnitude
  beam.Size = Vector3.new(len, width, width)
  beam.CFrame = CFrame.lookAt((from + to)/2, to) * CFrame.Angles(0, A(90), 0)
  beam.Transparency = alpha or 0.85
end
-- HOUSES (hide = take out of the world; interiors that belong to a hidden house must be hidden too!)
local houses = root.Houses
local houseOrig = {}
for _,h in houses:GetChildren() do houseOrig[h.Name] = h:GetPivot() end
local stash = {}
function D.house(name) return houses:FindFirstChild(name) or stash[name] end
function D.hideHouse(name)
  local h = houses:FindFirstChild(name); if h then stash[name] = h; h.Parent = nil end
  if name == "House6_Edna" then local w = root.Interiors.EdnaWall; D.saveCF(w); for _,p in w:GetDescendants() do if p:IsA("BasePart") then p.CFrame = p.CFrame + Vector3.new(0,-500,0) end end end
end
local maxRoom = root.Interiors.MaxRoom
local maxRoomOrig = {}
for _,p in maxRoom:GetChildren() do maxRoomOrig[p] = p.CFrame end
D.maxRoom = maxRoom
-- move the hero's house (and its furnished interior) together; returns transform T (use T * worldPos)
function D.moveMaxHouse(offset)
  local h = D.house("House5_Max")
  local base = houseOrig["House5_Max"]
  local pivot = CFrame.new(base.Position)
  local T = pivot * offset * pivot:Inverse()
  h:PivotTo(T * base)
  for p, cf in maxRoomOrig do p.CFrame = T * cf end
  return T
end
function D.curtain(closed)
  for i=1,2 do
    local c = maxRoom["Curtain"..i]
    local x = D.lerp(c:GetAttribute("OpenX"), c:GetAttribute("ClosedX"), closed)
    local cf = maxRoomOrig[c]
    c.CFrame = CFrame.new(x, cf.Position.Y, cf.Position.Z)
  end
end
local lamps = root.Street.Lamps
function D.lamps(fn)
  local i = 0
  for _,l in lamps:GetChildren() do
    i += 1
    local on = true
    if fn then on = fn(i, l) end
    l.Bulb.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
    l.Bulb.Color = on and Color3.fromRGB(255,214,140) or Color3.fromRGB(90,80,70)
    l.Bulb.SpotLight.Enabled = on
  end
end
local tower = root.Props.ClockTower
local cc = tower:GetAttribute("Center")
-- clock face looks +X; clockwise as seen = rotation about X by negative angle
function D.clock(h, mnt, jitter)
  local ha = ((h % 12) + mnt/60) * 30
  local ma = mnt * 6 + (jitter or 0)
  tower.HourHand.CFrame = CFrame.new(cc + Vector3.new(0.5,0,0)) * CFrame.Angles(-A(ha),0,0) * CFrame.new(0,1.6,0)
  tower.MinuteHand.CFrame = CFrame.new(cc + Vector3.new(0.6,0,0)) * CFrame.Angles(-A(ma),0,0) * CFrame.new(0,2.4,0)
end
D.clockCenter = cc
-- LIGHTING presets: night (from Edit values) / dark / red / pupil / morning
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local ccx = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local L0 = {ClockTime=Lighting.ClockTime, Brightness=Lighting.Brightness, Ambient=Lighting.Ambient, OutdoorAmbient=Lighting.OutdoorAmbient, Exposure=Lighting.ExposureCompensation,
  AtmColor=atm.Color, AtmDecay=atm.Decay, AtmDensity=atm.Density, Haze=atm.Haze, Sat=ccx.Saturation, Tint=ccx.TintColor, Con=ccx.Contrast, Bri=ccx.Brightness}
function D.light(mode)
  Lighting.ClockTime = L0.ClockTime; Lighting.Brightness = L0.Brightness; Lighting.Ambient = L0.Ambient; Lighting.OutdoorAmbient = L0.OutdoorAmbient; Lighting.ExposureCompensation = L0.Exposure
  atm.Color = L0.AtmColor; atm.Decay = L0.AtmDecay; atm.Density = L0.AtmDensity; atm.Haze = L0.Haze
  ccx.Saturation = L0.Sat; ccx.TintColor = L0.Tint; ccx.Contrast = L0.Con; ccx.Brightness = L0.Bri
  if mode == "dark" then
    Lighting.OutdoorAmbient = Color3.fromRGB(78,84,140); Lighting.Brightness = 0.65; atm.Color = Color3.fromRGB(45,55,125); ccx.Saturation = -0.1; ccx.TintColor = Color3.fromRGB(205,210,255)
  elseif mode == "red" then
    Lighting.Ambient = Color3.fromRGB(110,25,25); Lighting.OutdoorAmbient = Color3.fromRGB(170,45,45); atm.Color = Color3.fromRGB(150,25,30); atm.Decay = Color3.fromRGB(90,0,0); atm.Density = 0.38
    ccx.TintColor = Color3.fromRGB(255,200,200); ccx.Contrast = 0.15
  elseif mode == "pupil" then
    Lighting.Ambient = Color3.fromRGB(90,20,25); Lighting.OutdoorAmbient = Color3.fromRGB(120,30,35); atm.Color = Color3.fromRGB(70,5,10); atm.Decay = Color3.fromRGB(40,0,0); atm.Density = 0.42; atm.Haze = 0
  elseif mode == "morning" then
    Lighting.ClockTime = 9.5; Lighting.Brightness = 2.2; Lighting.Ambient = Color3.fromRGB(110,110,120); Lighting.OutdoorAmbient = Color3.fromRGB(140,140,150)
    atm.Color = Color3.fromRGB(200,220,255); atm.Decay = Color3.fromRGB(110,130,170); atm.Density = 0.25; atm.Haze = 0.5; Lighting.ExposureCompensation = 0
  end
end
-- MARKER: full-screen magenta flash between shots (split.py cuts on it)
local markerFrame
local function ensureGui()
  local pg = game.Players.LocalPlayer:WaitForChild("PlayerGui")
  local sg = pg:FindFirstChild("GMMarker")
  if not sg then
    sg = Instance.new("ScreenGui"); sg.Name = "GMMarker"; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.DisplayOrder = 100; sg.Parent = pg
    local f = Instance.new("Frame"); f.Name = "F"; f.Size = UDim2.fromScale(1,1); f.BackgroundColor3 = Color3.fromRGB(255,0,255); f.BorderSizePixel = 0; f.Visible = false; f.Parent = sg
  end
  markerFrame = sg.F
end
function D.flash(sec)
  markerFrame.Visible = true
  local t0 = os.clock()
  while os.clock() - t0 < sec do RunService.RenderStepped:Wait() end
  markerFrame.Visible = false
end
function D.reset()
  if castFolder then castFolder:Destroy() end
  if propFolder then propFolder:Destroy() end
  castFolder = Instance.new("Folder"); castFolder.Name = "ShotCast"; castFolder.Parent = workspace
  propFolder = Instance.new("Folder"); propFolder.Name = "ShotProps"; propFolder.Parent = workspace
  for n, h in stash do h.Parent = houses end
  stash = {}
  D.moveMaxHouse(CFrame.new())
  for n, cf in houseOrig do local h = houses:FindFirstChild(n); if h then h:PivotTo(cf) end end
  D.curtain(0)
  D.light("night")
  D.lamps(nil)
  D.clock(8, 55)
  D.moon({})
  D.beam(nil)
  D.key(0)
  for _,o in D.restorers or {} do o() end
  D.restorers = {}
end
-- call BEFORE changing anything that lives in the world (house glass, cars, lamps...). Restored on next reset.
function D.saveCF(model)
  local saved = {}
  for _,p in model:GetDescendants() do if p:IsA("BasePart") then saved[p] = {p.CFrame, p.Transparency} end end
  table.insert(D.restorers, function() for p, s in saved do p.CFrame = s[1]; p.Transparency = s[2] end end)
end
function D.init(edit)
  if not edit then ensureGui() end
  cam.CameraType = Enum.CameraType.Scriptable
  keyPart = Instance.new("Part"); keyPart.Name = "KeyLight"; keyPart.Anchored = true; keyPart.CanCollide = false; keyPart.Transparency = 1; keyPart.Size = Vector3.new(0.2,0.2,0.2); keyPart.Parent = workspace
  keyLight = Instance.new("PointLight"); keyLight.Shadows = false; keyLight.Parent = keyPart
  D.restorers = {}
  D.reset()
end
-- shot builder: S[id] = function(D) ...setup... return {dur = seconds, update = function(t, dt) ... end} end
-- run(): per shot reset -> setup -> update(-0.5) -> magenta flash -> plays from t=-0.5 to dur+0.5 (0.5 s handles)
function D.run(shots, ids, opts)
  local log = {}
  for _,id in ids do
    D.reset()
    local def = shots[id](D)
    def.update(-0.5, 0)
    RunService.RenderStepped:Wait(); RunService.RenderStepped:Wait()
    D.flash(0.2)
    local t0 = os.clock()
    local last = t0
    while true do
      local now = os.clock()
      local t = now - t0 - 0.5
      if t > def.dur + 0.5 then break end
      def.update(t, now - last)
      last = now
      RunService.RenderStepped:Wait()
    end
    table.insert(log, id .. ":" .. string.format("%.2f", def.dur))
  end
  D.reset()
  D.flash(0.2)
  return table.concat(log, ",")
end
-- window helpers for the standard 2-floor house (front wall at |z| = 33.1; N side faces -Z, S side faces +Z)
-- idx: 1 ground-left, 2 ground-right, 3 upper-left, 4 upper-right (left/right in house-local x)
function D.win(hx, side, idx, depth)
  depth = depth or 1.9
  local lx = (idx == 1 or idx == 3) and -6.75 or 6.75
  local y = (idx <= 2) and 1.4 or 10.3
  if side == "N" then return CFrame.new(hx + lx, y, 33.1 + depth) end
  return CFrame.new(hx - lx, y, -33.1 - depth) * CFrame.Angles(0, math.pi, 0)
end
function D.wave(t, ph, amp) return {10, 150 + (amp or 18) * math.sin(t * 9 + (ph or 0))} end
function D.walk(t, sp) local a = math.sin(t * (sp or 8)) * 28 return {a, 0}, {-a, 0}, {-a*0.8, 0}, {a*0.8, 0} end
return D
