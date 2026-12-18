-- GMRig (ModuleScript in ReplicatedStorage). Characters + faces + dog.
-- R15 path: clones a baked template from ReplicatedStorage.GMAvatars (see build_avatars.lua).
-- Pose API: Rig.pose(model, {torso={p,y,r}, head={p,y,r}, la={pitch,raise}, ra={pitch,raise}, ll={pitch,raise}, rl={pitch,raise}, lift=n}, rootCF)
--   rootCF = feet on the ground, facing -Z (LookVector). pitch + = forward/up, raise + = outward (sideways). Degrees.
local Rig = {}
local function mk(parent, name, size, color, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = color; p.Anchored = true; p.CanCollide = false
  p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  if shape then p.Shape = shape end
  p.Parent = parent; return p
end
Rig.mk = mk
function Rig.build(d, parent, rootCF)
  local av = script.Parent:FindFirstChild("GMAvatars")
  local tmpl = av and av:FindFirstChild(d.key or d.name)
  if tmpl and not d.block then
    local m = tmpl:Clone(); m.Name = d.name
    local ts = tmpl:GetAttribute("TmplScale") or 1
    local k = (d.scale or ts) / ts
    if math.abs(k - 1) > 0.001 then m:ScaleTo(m:GetScale() * k) end
    m:SetAttribute("K", k); m:SetAttribute("RootCF", rootCF or CFrame.new()); m:SetAttribute("Skin", m.Head.Color); m:SetAttribute("Scale", (d.scale or 1))
    local sg = Instance.new("SurfaceGui"); sg.Name = "FaceGui"; sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(200,200); sg.LightInfluence = 0.35; sg.Brightness = 1.4; sg.Parent = m:FindFirstChild("FacePlate") or m.Head
    m.Parent = parent
    Rig.face(m, d.face or "neutral")
    Rig.pose(m, {})
    return m
  end
  return Rig.buildBlock(d, parent, rootCF)
end
-- fallback blocky rig (used only if no R15 template exists)
function Rig.buildBlock(d, parent, rootCF)
  local s = d.scale or 1
  local m = Instance.new("Model"); m.Name = d.name
  m:SetAttribute("Scale", s); m:SetAttribute("RootCF", rootCF or CFrame.new()); m:SetAttribute("Skin", d.skin)
  mk(m, "Torso", Vector3.new(2,2,1)*s, d.shirt)
  mk(m, "Head", Vector3.new(1.7,1.7,1.7)*s, d.skin)
  mk(m, "LArm", Vector3.new(1,2,1)*s, d.sleeve or d.shirt)
  mk(m, "RArm", Vector3.new(1,2,1)*s, d.sleeve or d.shirt)
  mk(m, "LLeg", Vector3.new(1,2,1)*s, d.pants)
  mk(m, "RLeg", Vector3.new(1,2,1)*s, d.pants)
  for _,side in {"L","R"} do
    local h = mk(m, side.."Hand", Vector3.new(0.95,0.6,0.95)*s, d.skin); h:SetAttribute("Bone", side.."Arm"); h:SetAttribute("Off", CFrame.new(0,-0.72*s,0))
    local sh = mk(m, side.."Shoe", Vector3.new(1.02,0.5,1.15)*s, d.shoes or Color3.fromRGB(40,40,45)); sh:SetAttribute("Bone", side.."Leg"); sh:SetAttribute("Off", CFrame.new(0,-0.76*s,-0.06*s))
  end
  for i,a in (d.acc or {}) do
    local p = mk(m, a.name or ("Acc"..i), a.size*s, a.color, a.mat, a.shape)
    local off = a.off or CFrame.new()
    p:SetAttribute("Bone", a.bone); p:SetAttribute("Off", (off - off.Position) + off.Position*s)
    if a.transparency then p.Transparency = a.transparency end
  end
  local sg = Instance.new("SurfaceGui"); sg.Name = "FaceGui"; sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(200,200); sg.LightInfluence = 0.35; sg.Brightness = 1.4; sg.Parent = m.Head
  m.PrimaryPart = m.Torso
  m.Parent = parent
  Rig.face(m, d.face or "neutral")
  Rig.pose(m, {})
  return m
end
local A = math.rad
function Rig.pose(m, ps, rootCF)
  if m:GetAttribute("R15") then return Rig.poseR15(m, ps, rootCF) end
  if rootCF then m:SetAttribute("RootCF", rootCF) end
  local root = m:GetAttribute("RootCF"); local s = m:GetAttribute("Scale")
  local t = ps.torso or {0,0,0}; local h = ps.head or {0,0,0}
  local hip = root * CFrame.new(0, 2*s + (ps.lift or 0), 0)
  local torso = hip * CFrame.Angles(A(t[1]),A(t[2]),A(t[3])) * CFrame.new(0, s, 0)
  local cfs = {}
  cfs.Torso = torso
  cfs.Head = torso * CFrame.new(0, s, 0) * CFrame.Angles(A(h[1]),A(h[2]),A(h[3])) * CFrame.new(0, 0.85*s, 0)
  for _,sd in {{"LArm",-1,ps.la},{"RArm",1,ps.ra}} do
    local a = sd[3] or {0,0}
    cfs[sd[1]] = torso * CFrame.new(sd[2]*1.5*s, 0.5*s, 0) * CFrame.Angles(A(a[1]), 0, sd[2]*A(a[2])) * CFrame.new(0, -0.5*s, 0)
  end
  for _,sd in {{"LLeg",-1,ps.ll},{"RLeg",1,ps.rl}} do
    local a = sd[3] or {0,0}
    cfs[sd[1]] = hip * CFrame.new(sd[2]*0.5*s, 0, 0) * CFrame.Angles(A(a[1]), 0, sd[2]*A(a[2])) * CFrame.new(0, -s, 0)
  end
  for name, cf in cfs do local p = m:FindFirstChild(name); if p then p.CFrame = cf end end
  for _,p in m:GetChildren() do
    if p:IsA("BasePart") then
      local b = p:GetAttribute("Bone")
      if b and cfs[b] then p.CFrame = cfs[b] * p:GetAttribute("Off") end
    end
  end
end
-- R15: every part carries Seg (joint name) + Off (CFrame relative to that joint at rest); joints J_* are model attributes.
function Rig.poseR15(m, ps, rootCF)
  if rootCF then m:SetAttribute("RootCF", rootCF) end
  local root = m:GetAttribute("RootCF") * CFrame.new(0, ps.lift or 0, 0)
  local k = m:GetAttribute("K") or 1
  local function J(n) return m:GetAttribute("J_" .. n) * k end
  local t = ps.torso or {0,0,0}; local h = ps.head or {0,0,0}
  local W = J("Waist")
  local torso = root * CFrame.new(W) * CFrame.Angles(A(t[1]),A(t[2]),A(t[3]))
  local F = {}
  F.Waist = torso
  F.Neck = torso * CFrame.new(J("Neck") - W) * CFrame.Angles(A(h[1]),A(h[2]),A(h[3]))
  local la, ra = ps.la or {0,0}, ps.ra or {0,0}
  F.LShoulder = torso * CFrame.new(J("LShoulder") - W) * CFrame.Angles(A(la[1]), 0, -A(la[2]))
  F.RShoulder = torso * CFrame.new(J("RShoulder") - W) * CFrame.Angles(A(ra[1]), 0, A(ra[2]))
  local ll, rl = ps.ll or {0,0}, ps.rl or {0,0}
  F.LHip = root * CFrame.new(J("LHip")) * CFrame.Angles(A(ll[1]), 0, -A(ll[2]))
  F.RHip = root * CFrame.new(J("RHip")) * CFrame.Angles(A(rl[1]), 0, A(rl[2]))
  for _,p in m:GetDescendants() do
    if p:IsA("BasePart") then
      local sg = p:GetAttribute("Seg")
      if sg then
        local off = p:GetAttribute("Off")
        if k ~= 1 then off = (off - off.Position) + off.Position * k end
        p.CFrame = F[sg] * off
      end
    end
  end
end
-- FACES (drawn with Frames in a 200x200 SurfaceGui on the FacePlate)
local function fr(parent, cx, cy, w, h, col, round, rot)
  local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.AnchorPoint = Vector2.new(0.5,0.5)
  f.Position = UDim2.fromOffset(cx, cy); f.Size = UDim2.fromOffset(w, h)
  if col then f.BackgroundColor3 = col else f.BackgroundTransparency = 1 end
  if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(round,0); c.Parent = f end
  f.Rotation = rot or 0
  f.Parent = parent; return f
end
local BLACK = Color3.fromRGB(20,15,15)
local WHITE = Color3.fromRGB(255,255,255)
local RED = Color3.fromRGB(190,40,50)
local function half(parent, cx, cy, w, h, col, which, stroke)
  local clip = fr(parent, cx, (which=="bottom") and (cy + h/4) or (cy - h/4), w + 8, h/2, nil)
  clip.ClipsDescendants = true
  local e = fr(clip, (w+8)/2, (which=="bottom") and 0 or h/2, w, h, col, 0.5)
  if stroke then local st = Instance.new("UIStroke"); st.Thickness = stroke; st.Color = BLACK; st.Parent = e end
  return e, clip
end
local function arc(parent, cx, cy, w, h, thick, which)
  local clip = fr(parent, cx, (which=="bottom") and (cy + h/4 + thick/2) or (cy - h/4 - thick/2), w + thick*2, h/2 + thick, nil)
  clip.ClipsDescendants = true
  local e = fr(clip, (w + thick*2)/2, (which=="bottom") and -thick/2 or (h/2 + thick*1.5), w, h, nil, 0.5)
  local st = Instance.new("UIStroke"); st.Thickness = thick; st.Color = BLACK; st.Parent = e
end
local function bigEye(p, cx, cy, w, h, pup)
  local e = fr(p, cx, cy, w, h, WHITE, 0.5); local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = BLACK; st.Parent = e
  fr(p, cx, cy, pup, pup, BLACK, 0.5)
end
local E = {}
E.neutral = function(p) fr(p,65,85,20,30,BLACK,0.5); fr(p,135,85,20,30,BLACK,0.5); arc(p,100,128,60,34,6,"bottom") end
E.smile = E.neutral
E.grin = function(p) -- the townsfolk smile: wide eyes, tiny pupils, huge toothy grin
  bigEye(p,62,78,46,46,9); bigEye(p,138,78,46,46,9)
  half(p,100,122,150,96,BLACK,"bottom")
  fr(p,100,130,128,16,WHITE,0.3)
  fr(p,100,158,60,10,RED,0.5)
end
E.serious = function(p) fr(p,65,85,18,18,BLACK,0.5); fr(p,135,85,18,18,BLACK,0.5); fr(p,65,62,34,7,BLACK,0.3); fr(p,135,62,34,7,BLACK,0.3); fr(p,100,145,56,7,BLACK,0.3) end
E.stare = function(p) bigEye(p,62,82,40,40,14); bigEye(p,138,82,40,40,14); fr(p,100,148,46,6,BLACK,0.3) end
E.bored = function(p, skin)
  fr(p,65,88,22,28,BLACK,0.5); fr(p,135,88,22,28,BLACK,0.5)
  fr(p,65,77,30,18,skin,0); fr(p,135,77,30,18,skin,0)
  fr(p,65,86,30,5,BLACK,0.3); fr(p,135,86,30,5,BLACK,0.3)
  fr(p,112,145,40,6,BLACK,0.3)
end
E.laugh = function(p) arc(p,65,88,36,28,7,"top"); arc(p,135,88,36,28,7,"top")
  half(p,100,118,96,90,BLACK,"bottom"); fr(p,100,152,44,14,RED,0.5) end
E.angry = function(p) fr(p,65,92,20,22,BLACK,0.5); fr(p,135,92,20,22,BLACK,0.5)
  fr(p,62,68,44,9,BLACK,0.3,22); fr(p,138,68,44,9,BLACK,0.3,-22); arc(p,100,155,56,34,7,"top") end
E.confused = function(p) fr(p,65,88,18,24,BLACK,0.5); fr(p,135,88,18,24,BLACK,0.5)
  fr(p,62,62,36,7,BLACK,0.3,-12); fr(p,138,70,36,7,BLACK,0.3,0); fr(p,104,146,44,7,BLACK,0.3,-10) end
E.scared = function(p) bigEye(p,62,84,44,52,10); bigEye(p,138,84,44,52,10)
  fr(p,62,50,36,7,BLACK,0.3,-15); fr(p,138,50,36,7,BLACK,0.3,15); fr(p,100,150,28,36,BLACK,0.5) end
E.scream = function(p) bigEye(p,62,76,42,50,10); bigEye(p,138,76,42,50,10)
  fr(p,62,44,36,7,BLACK,0.3,-18); fr(p,138,44,36,7,BLACK,0.3,18); fr(p,100,146,76,74,BLACK,0.5); fr(p,100,166,44,22,RED,0.5) end
E.pant = function(p) fr(p,65,85,22,30,BLACK,0.5); fr(p,135,85,22,30,BLACK,0.5); fr(p,62,60,34,7,BLACK,0.3,-10); fr(p,138,60,34,7,BLACK,0.3,10); fr(p,100,145,36,30,BLACK,0.5) end
E.sad = function(p) fr(p,65,90,18,24,BLACK,0.5); fr(p,135,90,18,24,BLACK,0.5)
  fr(p,62,66,36,7,BLACK,0.3,-18); fr(p,138,66,36,7,BLACK,0.3,18); arc(p,100,158,50,28,6,"top") end
E.sleep = function(p) arc(p,65,86,34,22,6,"bottom"); arc(p,135,86,34,22,6,"bottom"); fr(p,100,145,18,12,BLACK,0.5) end
E.shout = function(p) arc(p,65,88,36,28,7,"top"); arc(p,135,88,36,28,7,"top"); half(p,100,112,110,110,BLACK,"bottom"); fr(p,100,152,50,20,RED,0.5); fr(p,100,118,92,12,WHITE,0.3) end
E.whisper = function(p) bigEye(p,62,78,46,46,9); bigEye(p,138,78,46,46,9); fr(p,100,140,30,22,BLACK,0.5) end
E.eyeroll = function(p, skin)
  local function eye(cx) local e = fr(p,cx,86,40,40,WHITE,0.5); local st = Instance.new("UIStroke"); st.Thickness=4; st.Color=BLACK; st.Parent=e; fr(p,cx,72,14,12,BLACK,0.5); fr(p,cx,74,44,10,skin,0) end
  eye(65); eye(135); fr(p,110,146,40,6,BLACK,0.3,-6)
end
Rig.faces = E
function Rig.face(m, expr)
  local host = m:FindFirstChild("FacePlate") or m.Head
  local sg = host:FindFirstChild("FaceGui")
  sg:ClearAllChildren()
  local root = Instance.new("Frame"); root.BackgroundTransparency = 1; root.Size = UDim2.fromScale(1,1); root.Parent = sg
  local f = E[expr] or E.neutral
  f(root, m:GetAttribute("Skin"))
  if m:GetAttribute("Glasses") then -- glasses drawn on the face (a 3D bar looked wrong)
    for _,cx in {62, 138} do
      local g = fr(root, cx, 82, 58, 54, nil, 0.5); local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = Color3.fromRGB(60,40,30); st.Parent = g
    end
    fr(root, 100, 80, 22, 6, Color3.fromRGB(60,40,30), 0.3)
    fr(root, 26, 76, 16, 5, Color3.fromRGB(60,40,30), 0.3); fr(root, 174, 76, 16, 5, Color3.fromRGB(60,40,30), 0.3)
  end
  m:SetAttribute("Face", expr)
end
-- DOG (faces -Z)
function Rig.dog(name, parent, rootCF, col)
  local m = Instance.new("Model"); m.Name = name
  m:SetAttribute("RootCF", rootCF); m:SetAttribute("Dog", true)
  col = col or Color3.fromRGB(200,150,90)
  mk(m,"Body",Vector3.new(1.6,1.4,3),col)
  mk(m,"Head",Vector3.new(1.4,1.3,1.4),col)
  local sn = mk(m,"Snout",Vector3.new(0.8,0.6,0.7),Color3.fromRGB(235,210,170)); sn:SetAttribute("Bone","Head"); sn:SetAttribute("Off",CFrame.new(0,-0.25,-0.95))
  local no = mk(m,"Nose",Vector3.new(0.35,0.25,0.2),Color3.fromRGB(20,20,20)); no:SetAttribute("Bone","Head"); no:SetAttribute("Off",CFrame.new(0,-0.05,-1.32))
  for _,sx in {-1,1} do
    local e = mk(m,"Ear",Vector3.new(0.35,0.7,0.5),Color3.fromRGB(120,80,50)); e:SetAttribute("Bone","Head"); e:SetAttribute("Off",CFrame.new(sx*0.75,0.25,0.1)*CFrame.Angles(0,0,sx*A(-15)))
    local ey = mk(m,"DogEye",Vector3.new(0.22,0.3,0.1),Color3.fromRGB(15,15,15)); ey:SetAttribute("Bone","Head"); ey:SetAttribute("Off",CFrame.new(sx*0.35,0.2,-0.72))
  end
  for i,o in {{-0.5,-1.1},{0.5,-1.1},{-0.5,1.1},{0.5,1.1}} do
    local l = mk(m,"Leg"..i,Vector3.new(0.45,1.2,0.45),col); l:SetAttribute("LegOff", Vector3.new(o[1],0,o[2]))
  end
  mk(m,"Tail",Vector3.new(0.3,0.3,1.1),col)
  m.PrimaryPart = m.Body; m.Parent = parent
  Rig.dogPose(m, {})
  return m
end
function Rig.dogPose(m, ps, rootCF)
  if rootCF then m:SetAttribute("RootCF", rootCF) end
  local root = m:GetAttribute("RootCF")
  local body = root * CFrame.new(0, 1.9 + (ps.lift or 0), 0) * CFrame.Angles(A(ps.bodyPitch or 0), 0, A(ps.bodyRoll or 0))
  m.Body.CFrame = body
  local head = body * CFrame.new(0, 0.6, -1.7) * CFrame.Angles(A(ps.headPitch or 0), A(ps.headYaw or 0), 0)
  m.Head.CFrame = head
  local cfs = {Head = head, Body = body}
  for i=1,4 do
    local l = m["Leg"..i]; local o = l:GetAttribute("LegOff")
    local sw = (ps.legs and ps.legs[i]) or 0
    l.CFrame = body * CFrame.new(o.X, -0.6, o.Z) * CFrame.Angles(A(sw),0,0) * CFrame.new(0,-0.55,0)
  end
  m.Tail.CFrame = body * CFrame.new(0,0.5,1.6) * CFrame.Angles(A(35), A(ps.tail or 0), 0) * CFrame.new(0,0,0.4)
  for _,p in m:GetChildren() do local b = p:GetAttribute("Bone"); if b and cfs[b] then p.CFrame = cfs[b]*p:GetAttribute("Off") end end
end
return Rig
