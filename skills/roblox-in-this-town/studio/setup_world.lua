-- Run in EDIT once on a NEW Baseplate place (open_place with the "Baseplate" template id from list_place templates).
-- Needs ServerStorage.GMLib (studio/GMLib.lua). Creates settings, lighting (final, brighter night), folders,
-- Pine-Street-style street (road, sidewalks, lamps, power wires), 10 houses + yards, moon, clock tower.
-- Adapt names/numbers/colors per story. Hero house = south x=0 ("House5_Max"), across = north x=0.
local function req(n, from) local c = from[n]:Clone(); c.Parent = from; local r = require(c); c:Destroy(); return r end
local L = req("GMLib", game.ServerStorage)
local P = L.P
local Lighting = game:GetService("Lighting")
-- !! critical settings
workspace.StreamingEnabled = false          -- otherwise far parts (clock tower) are not loaded in Play
game.Players.CharacterAutoLoads = false     -- no player avatar in the recordings
for _,c in workspace:GetChildren() do if (c:IsA("BasePart") and c.Name ~= "Terrain") or c:IsA("SpawnLocation") then c:Destroy() end end
for _,c in Lighting:GetChildren() do c:Destroy() end
-- night look (values approved after "the night is too dark" feedback)
Lighting.ClockTime = 0.5; Lighting.Brightness = 0.9; Lighting.ExposureCompensation = 0.35
Lighting.Ambient = Color3.fromRGB(72,76,118); Lighting.OutdoorAmbient = Color3.fromRGB(98,108,168)
Lighting.EnvironmentDiffuseScale = 0.3; Lighting.EnvironmentSpecularScale = 0.3; Lighting.GlobalShadows = true
local sky = Instance.new("Sky"); sky.CelestialBodiesShown = false; sky.StarCount = 3000; sky.Parent = Lighting   -- hide Roblox's own moon
local atm = Instance.new("Atmosphere"); atm.Density = 0.32; atm.Offset = 0.1; atm.Color = Color3.fromRGB(70,90,160); atm.Decay = Color3.fromRGB(40,40,90); atm.Glare = 0; atm.Haze = 1.2; atm.Parent = Lighting
local bloom = Instance.new("BloomEffect"); bloom.Intensity = 0.35; bloom.Size = 24; bloom.Threshold = 1.9; bloom.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect"); cc.Saturation = 0.15; cc.Contrast = 0.05; cc.Parent = Lighting
local root = workspace:FindFirstChild("GoodnightMoon"); if root then root:Destroy() end
root = Instance.new("Folder"); root.Name = "GoodnightMoon"; root.Parent = workspace
for _,n in {"Street","Houses","Props","Characters","Sky","Cameras","Interiors"} do local f = Instance.new("Folder"); f.Name = n; f.Parent = root end
local street = root.Street
P{Name="Grass", Size=Vector3.new(800,2,600), Position=Vector3.new(0,-1,0), Color=Color3.fromRGB(58,120,60), Material=Enum.Material.Grass, Parent=street}
P{Name="Road", Size=Vector3.new(420,0.4,24), Position=Vector3.new(0,0.2,0), Color=Color3.fromRGB(45,45,52), Material=Enum.Material.Asphalt, Parent=street}
for x=-200,200,16 do P{Name="Line", Size=Vector3.new(7,0.05,0.6), Position=Vector3.new(x,0.42,0), Color=Color3.fromRGB(240,220,120), Parent=street} end
for _,s in {-1,1} do
  P{Name="Curb", Size=Vector3.new(420,0.8,0.8), Position=Vector3.new(0,0.4,s*12.4), Color=Color3.fromRGB(170,170,175), Material=Enum.Material.Concrete, Parent=street}
  P{Name="Sidewalk", Size=Vector3.new(420,0.6,6), Position=Vector3.new(0,0.3,s*15.8), Color=Color3.fromRGB(190,185,180), Material=Enum.Material.Concrete, Parent=street}
end
local lamps = Instance.new("Folder"); lamps.Name = "Lamps"; lamps.Parent = street
local i = 0
for x=-175,175,35 do for _,s in {-1,1} do
  i += 1
  local m = Instance.new("Model"); m.Name = "Lamp"..i; m.Parent = lamps
  P{Name="Pole", Size=Vector3.new(0.6,14,0.6), Position=Vector3.new(x,7,s*13.6), Color=Color3.fromRGB(40,42,50), Material=Enum.Material.Metal, Parent=m}
  P{Name="Arm", Size=Vector3.new(0.4,0.4,3), Position=Vector3.new(x,13.8,s*12.3), Color=Color3.fromRGB(40,42,50), Material=Enum.Material.Metal, Parent=m}
  local bulb = P{Name="Bulb", Size=Vector3.new(1.4,0.6,1.4), Position=Vector3.new(x,13.4,s*11), Color=Color3.fromRGB(255,214,140), Material=Enum.Material.Neon, Parent=m}
  local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Bottom; l.Angle = 110; l.Range = 26; l.Brightness = 3; l.Color = Color3.fromRGB(255,200,130); l.Shadows = true; l.Parent = bulb
  m.PrimaryPart = m.Pole
end end
for x=-180,180,60 do
  P{Name="WirePole", Size=Vector3.new(0.8,20,0.8), Position=Vector3.new(x,10,19.5), Color=Color3.fromRGB(90,65,45), Material=Enum.Material.Wood, Parent=street}
  P{Name="WireBar", Size=Vector3.new(0.4,0.4,4), Position=Vector3.new(x,19,19.5), Color=Color3.fromRGB(90,65,45), Material=Enum.Material.Wood, Parent=street}
end
for _,dz in {-1.5,1.5} do P{Name="Wire", Size=Vector3.new(360,0.12,0.12), Position=Vector3.new(0,19.25,19.5+dz), Color=Color3.fromRGB(20,20,20), Parent=street} end
-- houses: north side z=+42 (front faces -Z), south side z=-42 (front faces +Z). Numbers: north even, south odd.
local pastel = {Color3.fromRGB(150,200,230), Color3.fromRGB(240,190,200), Color3.fromRGB(250,225,150), Color3.fromRGB(170,220,180), Color3.fromRGB(200,180,235),
  Color3.fromRGB(245,200,160), Color3.fromRGB(160,215,215), Color3.fromRGB(235,170,170), Color3.fromRGB(215,230,160), Color3.fromRGB(190,200,240)}
local roofs = {Color3.fromRGB(150,60,55), Color3.fromRGB(70,80,110), Color3.fromRGB(90,60,50), Color3.fromRGB(60,100,90)}
for k,x in {-100,-50,0,50,100} do
  local nN, nS = k*2, k*2-1
  local cfN = CFrame.new(x,0,42); local cfS = CFrame.new(x,0,-42)*CFrame.Angles(0,math.pi,0)
  L.house{name="House"..nN, number=nN, cf=cfN, color=pastel[nN], roof=roofs[(nN%4)+1], parent=root.Houses}
  L.house{name="House"..nS, number=nS, cf=cfS, color=pastel[nS], roof=roofs[(nS%4)+1], parent=root.Houses}
  L.yard(root.Props, cfN, nN); L.yard(root.Props, cfS, nS)
end
-- MOON (Neon ball). Eye: run build_eye.lua afterwards.
local moon = Instance.new("Model"); moon.Name = "Moon"; moon.Parent = root.Sky
local MC = Vector3.new(0,210,-430)
local body = P{Name="MoonBody", Shape=Enum.PartType.Ball, Size=Vector3.new(120,120,120), Position=MC, Color=Color3.fromRGB(255,246,215), Material=Enum.Material.Neon, CastShadow=false, Parent=moon}
for _,c in {{-20,18,10},{22,-10,8},{5,-28,6},{-30,-12,5},{28,26,6}} do
  local pos = MC + Vector3.new(c[1], c[2], math.sqrt(math.max(3600 - c[1]^2 - c[2]^2,1)) - 1.5)
  P{Name="Crater", Shape=Enum.PartType.Ball, Size=Vector3.new(c[3]*2,c[3]*2,4), CF=CFrame.lookAt(pos, pos + (pos-MC)), Color=Color3.fromRGB(225,215,185), Material=Enum.Material.Neon, CastShadow=false, Parent=moon}
end
moon.PrimaryPart = body; moon:SetAttribute("BaseCenter", MC)
-- CLOCK TOWER at the west end of the street, clock faces +X (SmoothPlastic face: Neon blows out with bloom)
local tw = Instance.new("Model"); tw.Name = "ClockTower"; tw.Parent = root.Props
local TX = -228
P{Name="Base", Size=Vector3.new(18,6,18), Position=Vector3.new(TX,3,0), Color=Color3.fromRGB(120,110,100), Material=Enum.Material.Cobblestone, Parent=tw}
P{Name="Body", Size=Vector3.new(14,56,14), Position=Vector3.new(TX,34,0), Color=Color3.fromRGB(170,120,90), Material=Enum.Material.Brick, Parent=tw}
P{Name="Top", Size=Vector3.new(16,2,16), Position=Vector3.new(TX,63,0), Color=Color3.fromRGB(110,100,95), Parent=tw}
local s = 16/math.sqrt(2)
P{Name="Spire", Size=Vector3.new(s,s,16), CF=CFrame.new(TX,64,0)*CFrame.Angles(0,0,math.rad(45)), Color=Color3.fromRGB(60,70,100), Material=Enum.Material.Slate, Parent=tw}
local cx, cy = TX+7.2, 50
P{Name="ClockFace", Shape=Enum.PartType.Cylinder, Size=Vector3.new(0.6,12,12), Position=Vector3.new(cx,cy,0), Color=Color3.fromRGB(250,240,210), Parent=tw}
P{Name="Rim", Shape=Enum.PartType.Cylinder, Size=Vector3.new(0.5,13.2,13.2), Position=Vector3.new(cx-0.2,cy,0), Color=Color3.fromRGB(60,50,40), Material=Enum.Material.Metal, Parent=tw}
for h=1,12 do
  local big = (h%3==0)
  P{Name="Tick", Size=Vector3.new(0.2, big and 1.6 or 0.9, big and 0.5 or 0.3), CF=CFrame.new(cx+0.35,cy,0)*CFrame.Angles(-math.rad(h*30),0,0)*CFrame.new(0,5,0), Color=Color3.fromRGB(30,30,30), Parent=tw}
end
P{Name="HourHand", Size=Vector3.new(0.25,3.6,0.6), Position=Vector3.new(cx+0.5,cy+1.6,0), Color=Color3.fromRGB(20,20,20), Parent=tw}
P{Name="MinuteHand", Size=Vector3.new(0.25,5.2,0.4), Position=Vector3.new(cx+0.6,cy+2.4,0), Color=Color3.fromRGB(20,20,20), Parent=tw}
P{Name="Hub", Shape=Enum.PartType.Cylinder, Size=Vector3.new(0.8,0.8,0.8), Position=Vector3.new(cx+0.7,cy,0), Color=Color3.fromRGB(20,20,20), Parent=tw}
local bl = P{Name="ClockLight", Size=Vector3.new(1,1,1), Position=Vector3.new(cx+4,cy,0), Transparency=1, CanCollide=false, Parent=tw}
local pl = Instance.new("PointLight"); pl.Range = 14; pl.Brightness = 2; pl.Color = Color3.fromRGB(255,230,180); pl.Parent = bl
tw:SetAttribute("Center", Vector3.new(cx,cy,0))
return "world ok"
-- Next: interiors for the story (hero room inside the hero house 2nd floor: floor top y=10.3, x[-11.7,11.7],
-- z[-50.7,-33.3] for the south x=0 house), props (vehicles, shop), build_eye.lua, GMRig/GMCast/build_avatars.lua,
-- GMDirector, GMBoot, then shots modules.
