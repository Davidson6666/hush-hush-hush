-- Run in EDIT (execute_luau, datamodel Edit) AFTER GMRig + GMCast exist in ReplicatedStorage.
-- Bakes one R15 avatar template per Cast key into ReplicatedStorage.GMAvatars:
--   * official R15 body (Players:CreateHumanoidModelFromDescription works in Edit, NOT on the client)
--   * official Roblox hair accessories via InsertService:LoadAsset (verified ids below; recolor = TextureID "" + Color)
--   * body colors (shirt on torso+upper arms, skin on lower arms/hands/head, pants on legs)
--   * extras (hats, apron, shawl...) as plain parts
--   * removes Humanoid, joints, constraints, scripts, decals, FaceControls; Head.TextureID = "" (!! the default
--     dynamic head has a WHITE texture with a face drawn on it -> white heads + "a face under the face")
--   * adds FacePlate (transparent part just in front of the head) to host the SurfaceGui face
--   * stores J_* joint positions (relative to feet) and per-part Seg/Off for Rig.poseR15
-- Fresh-require trick: in Edit, require() caches modules; clone them into a temp folder (see bottom notes).
local rs = game.ReplicatedStorage
local F = Instance.new("Folder"); F.Name = "TmpMods"; F.Parent = game.ServerStorage
rs.GMRig:Clone().Parent = F; rs.GMCast:Clone().Parent = F
local Cast = require(F.GMCast)
local IS = game:GetService("InsertService")
local cache = {}
local function hair(id)
  if not cache[id] then local a = IS:LoadAsset(id); cache[id] = a:GetChildren()[1]; cache[id].Parent = nil; a:Destroy() end
  return cache[id]:Clone()
end
local c3 = Color3.fromRGB
-- verified official Roblox hair accessories (load in Edit):
local PAL, KATE, BSP, SIDE, FAB, LAV = 63690008, 62724852, 4875445470, 20573078, 16630147, 451220849
-- (Pal Hair, Kate Hair, BlackShortPartedHair, Sideswept Bangs Brown, Ultra-Fabulous Hair, Lavender Updo)
local A = math.rad
-- extras: {segmentPart ("Head"/"UpperTorso"), name, size, offset from that part's center, color, material, shape}
local spec = {
  Max = {hair = {PAL}},
  Mom = {hair = {KATE}},
  Dad = {hair = {BSP}},
  Edna = {hair = {LAV, c3(240,240,240)}, glasses = true, extras = {
    {"UpperTorso", "Shawl", Vector3.new(2.15,0.8,1.25), CFrame.new(0,0.5,0), c3(200,80,90), Enum.Material.Fabric}}},
  Mailman = {extras = {
    {"Head", "Cap", Vector3.new(1.28,0.42,1.28), CFrame.new(0,0.58,0.02), c3(40,60,140)},
    {"Head", "Brim", Vector3.new(1.05,0.1,0.62), CFrame.new(0,0.42,-0.85), c3(40,60,140)},
    {"UpperTorso", "Bag", Vector3.new(0.4,1.0,1.1), CFrame.new(1.2,-0.4,0), c3(120,80,40)}}},
  Baker = {extras = {
    {"Head", "ChefHat", Vector3.new(1.3,1.25,1.25), CFrame.new(0,1.05,0)*CFrame.Angles(0,0,A(90)), c3(255,255,255), nil, Enum.PartType.Cylinder},
    {"Head", "HatBand", Vector3.new(1.25,0.3,1.25), CFrame.new(0,0.6,0), c3(250,250,250)},
    {"UpperTorso", "Apron", Vector3.new(1.6,2.1,0.08), CFrame.new(0,-0.5,-0.54), c3(255,255,255)},
    {"Head", "Mustache", Vector3.new(0.62,0.14,0.08), CFrame.new(0,-0.18,-0.6), c3(60,40,30)}}},
  ShowerGuy = {extras = {
    {"Head", "ShowerCap", Vector3.new(1.5,0.8,1.5), CFrame.new(0,0.48,0.02), c3(150,210,240), nil, Enum.PartType.Ball},
    {"UpperTorso", "Towel", Vector3.new(2.05,0.5,1.1), CFrame.new(0,0.65,0), c3(240,140,170), Enum.Material.Fabric}}},
  Kid = {hair = {PAL, c3(30,25,20)}},
  PajamaMom = {hair = {KATE, c3(30,25,20)}},
  PajamaDad = {hair = {BSP}},
  Girl = {hair = {FAB, c3(30,20,35)}, extras = {
    {"Head", "PhonesBand", Vector3.new(1.45,0.18,0.3), CFrame.new(0,0.68,0), c3(30,30,30)},
    {"Head", "PhoneL", Vector3.new(0.3,0.55,0.55), CFrame.new(-0.68,0.05,0), c3(240,80,140)},
    {"Head", "PhoneR", Vector3.new(0.3,0.55,0.55), CFrame.new(0.68,0.05,0), c3(240,80,140)}}},
}
local hairs = {PAL, KATE, BSP, SIDE, FAB, LAV}
local hcols = {nil, c3(40,30,25), c3(200,160,80), c3(230,230,230), c3(150,60,30), c3(20,20,20), nil}
for i = 1, 16 do
  local r = Random.new(i*7+3)
  if i % 5 == 0 then spec["N"..i] = {} else spec["N"..i] = {hair = {hairs[r:NextInteger(1,#hairs)], hcols[r:NextInteger(1,#hcols)]}} end
end
local folder = rs:FindFirstChild("GMAvatars") or Instance.new("Folder"); folder.Name = "GMAvatars"; folder.Parent = rs
folder:ClearAllChildren()
for key, def in Cast.defs do
  local sp = spec[key] or {}
  local s = def.scale or 1
  local m = game.Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
  m.Name = key; m.Parent = workspace; m:PivotTo(CFrame.new(0, 300, 0))
  if sp.hair then
    local acc = hair(sp.hair[1]); m.Humanoid:AddAccessory(acc)
    if sp.hair[2] then local h = acc.Handle; if h:IsA("MeshPart") then h.TextureID = "" end; local sm = h:FindFirstChildOfClass("SpecialMesh"); if sm then sm.TextureId = "" end; h.Color = sp.hair[2] end
  end
  if s ~= 1 then m:ScaleTo(s) end
  task.wait()
  local skin, shirt, pants, shoes = def.skin, def.shirt, def.pants, def.shoes or c3(40,40,45)
  for _,p in m:GetChildren() do
    if p:IsA("BasePart") then
      local n = p.Name
      if n == "UpperTorso" then p.Color = shirt
      elseif n == "LowerTorso" then p.Color = pants
      elseif n:find("UpperArm") then p.Color = def.sleeve or shirt
      elseif n:find("LowerArm") then p.Color = def.sleeve or skin
      elseif n:find("Hand") or n == "Head" then p.Color = skin
      elseif n:find("Leg") then p.Color = pants
      elseif n:find("Foot") then p.Color = shoes end
    end
  end
  m.Head.TextureID = ""
  local feetY = math.min(m.LeftFoot.Position.Y - m.LeftFoot.Size.Y/2, m.RightFoot.Position.Y - m.RightFoot.Size.Y/2)
  local R0 = CFrame.new(m.LowerTorso.Position.X, feetY, m.LowerTorso.Position.Z)
  local J = {}
  local function jpos(partName, motorName) local mo = m[partName]:FindFirstChild(motorName); return R0:PointToObjectSpace(mo.Part0.CFrame * mo.C0.Position) end
  J.Neck = jpos("Head", "Neck"); J.Waist = jpos("LowerTorso", "Root")
  J.LShoulder = jpos("LeftUpperArm", "LeftShoulder"); J.RShoulder = jpos("RightUpperArm", "RightShoulder")
  J.LHip = jpos("LeftUpperLeg", "LeftHip"); J.RHip = jpos("RightUpperLeg", "RightHip")
  local segOf = {Head="Neck", UpperTorso="Waist", LowerTorso="Waist", LeftUpperArm="LShoulder", LeftLowerArm="LShoulder", LeftHand="LShoulder",
    RightUpperArm="RShoulder", RightLowerArm="RShoulder", RightHand="RShoulder", LeftUpperLeg="LHip", LeftLowerLeg="LHip", LeftFoot="LHip",
    RightUpperLeg="RHip", RightLowerLeg="RHip", RightFoot="RHip"}
  for _,e in (sp.extras or {}) do
    local p = Instance.new("Part"); p.Name = e[2]; p.Size = e[3]*s; p.Color = e[5]; p.Material = e[6] or Enum.Material.SmoothPlastic
    if e[7] then p.Shape = e[7] end
    p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
    local off = e[4]; off = (off - off.Position) + off.Position*s
    p.CFrame = m[e[1]].CFrame * off; p.Parent = m; segOf[p.Name] = segOf[e[1]]
  end
  -- invisible "Torso" alias so shot code can use c.Torso.CFrame (props held in hands etc.)
  local ta = Instance.new("Part"); ta.Name = "Torso"; ta.Size = Vector3.new(0.2,0.2,0.2); ta.Transparency = 1; ta.CFrame = m.UpperTorso.CFrame; ta.Parent = m; segOf.Torso = "Waist"
  -- FacePlate: hosts the SurfaceGui face slightly in front of the rounded head
  local h = m.Head
  local fp = Instance.new("Part"); fp.Name = "FacePlate"; fp.Transparency = 1; fp.CastShadow = false
  fp.Size = Vector3.new(h.Size.X*0.98, h.Size.Y*0.98, 0.05); fp.CFrame = h.CFrame * CFrame.new(0, 0.02*h.Size.Y, -(h.Size.Z/2 + 0.035)); fp.Parent = m; segOf.FacePlate = "Neck"
  for _,p in m:GetDescendants() do
    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
      local seg = segOf[p.Name] or "Neck"   -- accessory Handles -> head
      p:SetAttribute("Seg", seg)
      p:SetAttribute("Off", CFrame.new(-J[seg]) * R0:ToObjectSpace(p.CFrame))
      p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
    end
  end
  for _,d in m:GetDescendants() do
    if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("Script") or d:IsA("LocalScript") or d:IsA("BodyColors")
      or d:IsA("Decal") or d:IsA("FaceControls") or d:IsA("WrapLayer") or d:IsA("WrapTarget") then d:Destroy() end
  end
  m.HumanoidRootPart:Destroy(); m.Humanoid:Destroy()
  for n, v in J do m:SetAttribute("J_" .. n, v) end
  m:SetAttribute("R15", true); m:SetAttribute("TmplScale", s)
  if sp.glasses then m:SetAttribute("Glasses", true) end
  m.PrimaryPart = m.UpperTorso
  m.Parent = folder
end
F:Destroy()
return "avatars: " .. #folder:GetChildren()
-- NOTES
-- * To build static characters in Edit (photos on a wall, people inside the pupil), clone GMRig+GMCast+GMAvatars into
--   a temp Folder and require from there (fresh modules), then Cast.make(...) + Rig.pose(...).
-- * Rig.build uses template scale; asking another scale (d.scale) rescales the clone with ScaleTo and attribute K.
