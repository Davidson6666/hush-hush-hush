-- Run in EDIT. Builds the creepy MOON-EYE on Workspace.<Set>.Sky.Moon (moon = Neon ball, attribute BaseCenter).
-- Final design approved by the user ("bem assustador"): reptile slit pupil that dilates, sick yellow iris with dark
-- streaks, raw red rim, thick branching veins, eyelashes, cracks on the moon around the eye, blood tear.
-- Animated by D.moon{open=, pupil=, look=, tear=, cracks=} in GMDirector.
-- LESSONS: Cylinder/Ball shapes use the SMALLEST dimension -> no ellipses. Use Block + SpecialMesh(Sphere) for
-- ellipses. Flat parts face +Z here (moon front faces +Z before D.moon rotates it toward a target).
local SET = workspace.GoodnightMoon   -- <- set folder
local moon = SET.Sky.Moon
local MC = moon:GetAttribute("BaseCenter")
local R = moon.MoonBody.Size.X / 2      -- 60
for _,n in {"Eye", "Scars"} do if moon:FindFirstChild(n) then moon[n]:Destroy() end end
local eye = Instance.new("Model"); eye.Name = "Eye"; eye.Parent = moon
local scars = Instance.new("Folder"); scars.Name = "Scars"; scars.Parent = moon
local C = MC + Vector3.new(0, 0, R - 6)
eye:SetAttribute("Center", C)
local function base(p, kind, parent) p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p:SetAttribute("Kind", kind or "normal"); p.Parent = parent or eye; return p end
local function disc(name, w, h, dz, col, mat, kind, ox, oy)
  local p = Instance.new("Part"); p.Name = name
  p.Size = Vector3.new(w, h, 0.6); p.CFrame = CFrame.new(C + Vector3.new(ox or 0, oy or 0, dz)); p.Color = col; p.Material = mat or Enum.Material.Neon
  local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
  return base(p, kind)
end
local function seg(name, p1, p2, th, col, mat, kind, parent, normal)
  local mid = (p1 + p2)/2; local len = (p2 - p1).Magnitude
  local p = Instance.new("Part"); p.Name = name
  p.Size = Vector3.new(th, 0.25, len + th*0.6); p.CFrame = CFrame.lookAt(mid, p2, normal or Vector3.new(0,0,1))
  p.Color = col; p.Material = mat or Enum.Material.Neon
  return base(p, kind, parent)
end
-- layers (dz toward the viewer)
disc("Rim",       124, 84, 4.0,  Color3.fromRGB(60,0,6),    Enum.Material.SmoothPlastic)
disc("WetRim",    119, 79, 4.3,  Color3.fromRGB(140,15,20))
disc("Sclera",    113, 74, 4.6,  Color3.fromRGB(208,190,138))
local bs = disc("Bloodshot", 113, 74, 4.75, Color3.fromRGB(190,40,35)); bs.Transparency = 0.4; bs:SetAttribute("BaseTr", 0.4)
disc("SclCenter",  92, 60, 4.85, Color3.fromRGB(218,202,150))
disc("IrisRing",   57, 57, 5.4,  Color3.fromRGB(30,6,0),    Enum.Material.SmoothPlastic, "iris")
disc("Iris",       53, 53, 5.6,  Color3.fromRGB(185,120,10), nil, "iris")
disc("IrisInner",  30, 30, 5.8,  Color3.fromRGB(225,55,0),  nil, "iris")
disc("PupilRing",  13, 50, 6.1,  Color3.fromRGB(70,0,0),    Enum.Material.SmoothPlastic, "pupilring")
disc("Pupil",       7, 46, 6.4,  Color3.fromRGB(3,0,0),     Enum.Material.SmoothPlastic, "pupil")
disc("Glint",       7,  7, 7.0,  Color3.new(1,1,1), nil, "iris", -9, 10)
disc("Glint",       3,  3, 7.0,  Color3.new(1,1,1), nil, "iris", -14, 3)
local gl = Instance.new("PointLight"); gl.Name = "EyeGlow"; gl.Color = Color3.fromRGB(255,40,30); gl.Range = 60; gl.Brightness = 3; gl.Parent = eye.Iris
local r = Random.new(99)
for i = 0, 17 do
  local a = i/18*math.pi*2
  local p = seg("IrisStreak", C + Vector3.new(math.cos(a)*9, math.sin(a)*9, 6.0), C + Vector3.new(math.cos(a)*24, math.sin(a)*24, 6.0), 1.1, Color3.fromRGB(110,45,0), Enum.Material.SmoothPlastic, "iris")
  p.Size = Vector3.new(r:NextNumber(0.6,1.4), p.Size.Y, p.Size.Z*r:NextNumber(0.6,1.05))
end
-- veins: start at the rim, wander inward, branch once
local rx, ry = 55, 36
local rv = Random.new(31)
local function vseg(p1, p2, th) seg("Vein", C + p1, C + p2, th, Color3.fromRGB(140,0,10), Enum.Material.Neon, "vein") end
for i = 1, 28 do
  local a = (i/28)*math.pi*2 + rv:NextNumber(-0.1, 0.1)
  local px, py = math.cos(a)*rx*0.97, math.sin(a)*ry*0.97
  local th, len = rv:NextNumber(1.8, 2.8), rv:NextNumber(18, 30)
  local ang = math.atan2(-py, -px) + rv:NextNumber(-0.35, 0.35)
  local n = 6
  for s = 1, n do
    ang += rv:NextNumber(-0.28, 0.28)
    local step = len/n
    local nx, ny = px + math.cos(ang)*step, py + math.sin(ang)*step*0.75
    vseg(Vector3.new(px, py, 5.0), Vector3.new(nx, ny, 5.0), th*(1 - s/n*0.65))
    if s == 3 and rv:NextNumber() < 0.8 then
      local b = ang + (rv:NextNumber() < 0.5 and -0.9 or 0.9)
      local bx, by = nx, ny
      for k = 1, 3 do
        local qx, qy = bx + math.cos(b)*step*0.8, by + math.sin(b)*step*0.6
        vseg(Vector3.new(bx, by, 5.03), Vector3.new(qx, qy, 5.03), th*0.45*(1 - k*0.2))
        bx, by = qx, qy; b += rv:NextNumber(-0.3, 0.3)
      end
    end
    px, py = nx, ny
    if (px/rx)^2 + (py/ry)^2 < (30/55)^2 then break end
  end
end
-- lashes
for i = 0, 15 do
  local a = math.rad(18 + i*(144/15))
  local bx, by = math.cos(a)*rx*1.04, math.sin(a)*ry*1.04
  local dir = Vector3.new(math.cos(a), math.sin(a)*1.6, 0).Unit
  seg("Lash", C + Vector3.new(bx, by, 4.2), C + Vector3.new(bx, by, 4.2) + dir*(9 + 5*math.sin(math.rad(i*12))), 1.6, Color3.fromRGB(15,5,5), Enum.Material.SmoothPlastic, "lash")
end
for i = 0, 9 do
  local a = math.rad(200 + i*14)
  local bx, by = math.cos(a)*rx*1.04, math.sin(a)*ry*1.04
  local dir = Vector3.new(math.cos(a), math.sin(a)*1.4, 0).Unit
  seg("Lash", C + Vector3.new(bx, by, 4.2), C + Vector3.new(bx, by, 4.2) + dir*5, 1.2, Color3.fromRGB(15,5,5), Enum.Material.SmoothPlastic, "lash")
end
-- cracks on the moon around the eye (top/bottom; the eye covers the sides)
local function onSphere(x, y) local z = math.sqrt(math.max(R*R - x*x - y*y, 1)); return MC + Vector3.new(x, y, z + 0.2), Vector3.new(x, y, z).Unit end
local rc = Random.new(77)
for i = 1, 22 do
  local top = i % 2 == 0
  local dir = math.rad(top and rc:NextNumber(25, 155) or rc:NextNumber(205, 335))
  local px, py = math.cos(dir)*58, math.sin(dir)*40
  for s = 1, 6 do
    dir += rc:NextNumber(-0.5, 0.5)
    local nx, ny = px + math.cos(dir)*4.5, py + math.sin(dir)*4.5
    if nx*nx + ny*ny > 56*56 then break end
    local p1, n1 = onSphere(px, py); local p2 = onSphere(nx, ny)
    local p = seg("Crack", p1, p2, math.max(0.4, 1.4 - s*0.18), Color3.fromRGB(35,8,8), Enum.Material.SmoothPlastic, "crack", scars, n1)
    p.Transparency = 1
    px, py = nx, ny
  end
end
-- blood tear (8 pieces, revealed by D.moon{tear=0..1})
local tx, ty = -16, -34
for s = 1, 7 do
  local nx, ny = tx - 0.6, ty - 3.2
  local p1, n1 = onSphere(tx, ty); local p2 = onSphere(nx, ny)
  local t = seg("Tear", p1, p2, 2.2 - s*0.12, Color3.fromRGB(160,0,10), Enum.Material.Neon, "tear", scars, n1)
  t:SetAttribute("TearIdx", s); t.Transparency = 1
  tx, ty = nx, ny
end
local drop = Instance.new("Part"); drop.Name = "Tear"; drop.Shape = Enum.PartType.Ball; drop.Size = Vector3.new(3,3,3)
drop.CFrame = CFrame.new((onSphere(tx, ty - 1))); drop.Color = Color3.fromRGB(160,0,10); drop.Material = Enum.Material.Neon
base(drop, "tear", scars); drop:SetAttribute("TearIdx", 8); drop.Transparency = 1
for _,p in eye:GetChildren() do p:SetAttribute("BaseCF", p.CFrame); p:SetAttribute("BaseSize", p.Size); p.Transparency = 1 end
return "eye parts: " .. #eye:GetChildren()
