-- GMLib (ModuleScript in ServerStorage, Edit-time builders). Fixed version: thin gable ends (a full diamond
-- gable filled the 2nd floor), window "glass" = SmoothPlastic 0.82 (Glass material HIDES SurfaceGui faces behind it),
-- no mullion (it cut faces in half).
local L = {}
function L.P(t)
  local cls = t.Class or "Part"
  local p = Instance.new(cls); p.Anchored = true
  if p:IsA("BasePart") then p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth end
  for k,v in t do if k ~= "Parent" and k ~= "Class" and k ~= "CF" then p[k] = v end end
  if t.CF then p.CFrame = t.CF end
  p.Parent = t.Parent
  return p
end
local P = L.P
-- wall in local XY plane (x -w/2..w/2, y 0..h) at base CFrame, thickness th, holes {x0,x1,y0,y1}
function L.wall(parent, base, w, h, th, holes, color, mat)
  local xs, ys = {-w/2, w/2}, {0, h}
  for _,ho in holes do table.insert(xs, ho[1]); table.insert(xs, ho[2]); table.insert(ys, ho[3]); table.insert(ys, ho[4]) end
  table.sort(xs); table.sort(ys)
  local function inHole(cx, cy)
    for _,ho in holes do if cx > ho[1] and cx < ho[2] and cy > ho[3] and cy < ho[4] then return true end end
    return false
  end
  for j = 1, #ys-1 do
    local y0, y1 = ys[j], ys[j+1]
    if y1 - y0 > 0.01 then
      local runStart = nil
      for i = 1, #xs-1 do
        local x0, x1 = xs[i], xs[i+1]
        local solid = (x1 - x0 > 0.001) and not inHole((x0+x1)/2, (y0+y1)/2)
        if solid and not runStart then runStart = x0 end
        if (not solid or i == #xs-1) and runStart then
          local xe = solid and x1 or x0
          if xe - runStart > 0.01 then
            P{Size = Vector3.new(xe-runStart, y1-y0, th), CF = base * CFrame.new((runStart+xe)/2, (y0+y1)/2, 0), Color = color, Material = mat or Enum.Material.SmoothPlastic, Parent = parent, Name = "Wall"}
          end
          runStart = nil
        end
      end
    end
  end
end
L.FLOOR = 9
-- 2-floor house 24x18, front faces local -Z, cf = ground center. Upper floor top y = 10.3, ceiling ~18.7.
-- Windows (local x): [-9,-4.5] and [4.5,9]; ground y 3.5..8, upper y 12.5..17 (world, base y=1). Glass1..4.
function L.house(opts)
  local W, D, F = 24, 18, L.FLOOR
  local cf = opts.cf
  local m = Instance.new("Model"); m.Name = opts.name; m.Parent = opts.parent
  local col = opts.color
  local trim = Color3.fromRGB(245,245,240)
  local win = {{-9,-4.5,2.5,7}, {4.5,9,2.5,7}, {-9,-4.5,F+2.5,F+7}, {4.5,9,F+2.5,F+7}}
  local holes = {{-2,2,0,7}}
  for _,w in win do table.insert(holes, w) end
  P{Name="Foundation", Size=Vector3.new(W+1,1,D+1), CF=cf*CFrame.new(0,0.5,0), Color=Color3.fromRGB(140,135,130), Material=Enum.Material.Concrete, Parent=m}
  local base = cf * CFrame.new(0,1,0)
  L.wall(m, base*CFrame.new(0,0,-D/2), W, 2*F, 0.6, holes, col)
  L.wall(m, base*CFrame.new(0,0,D/2), W, 2*F, 0.6, {}, col)
  L.wall(m, base*CFrame.new(-W/2,0,0)*CFrame.Angles(0,math.rad(90),0), D, 2*F, 0.6, {}, col)
  L.wall(m, base*CFrame.new(W/2,0,0)*CFrame.Angles(0,math.rad(90),0), D, 2*F, 0.6, {}, col)
  P{Name="Floor1", Size=Vector3.new(W-0.6,0.4,D-0.6), CF=base*CFrame.new(0,0.2,0), Color=Color3.fromRGB(150,105,70), Material=Enum.Material.WoodPlanks, Parent=m}
  P{Name="Floor2", Size=Vector3.new(W-0.6,0.6,D-0.6), CF=base*CFrame.new(0,F,0), Color=Color3.fromRGB(150,105,70), Material=Enum.Material.WoodPlanks, Parent=m}
  P{Name="Ceiling", Size=Vector3.new(W,0.6,D), CF=base*CFrame.new(0,2*F,0), Color=Color3.fromRGB(230,225,215), Parent=m}
  for fl=0,1 do
    P{Name="Wallpaper", Size=Vector3.new(W-1,F-0.6,0.2), CF=base*CFrame.new(0,fl*F+F/2,D/2-0.45), Color=opts.wallpaper or Color3.fromRGB(235,200,150), Parent=m}
    local lamp = P{Name="RoomLight"..fl, Size=Vector3.new(1,0.3,1), CF=base*CFrame.new(0,fl*F+F-0.6,0), Color=Color3.fromRGB(255,230,180), Material=Enum.Material.Neon, Parent=m}
    local pl = Instance.new("PointLight"); pl.Range=14; pl.Brightness=1.0; pl.Color=Color3.fromRGB(255,205,140); pl.Shadows=false; pl.Parent=lamp
  end
  for i,w in win do
    local cx, cy = (w[1]+w[2])/2, (w[3]+w[4])/2
    P{Name="Glass"..i, Size=Vector3.new(w[2]-w[1], w[4]-w[3], 0.15), CF=base*CFrame.new(cx,cy,-D/2+0.1), Color=Color3.fromRGB(255,235,190), Material=Enum.Material.SmoothPlastic, Transparency=0.82, CastShadow=false, Parent=m}
    P{Name="Sill", Size=Vector3.new(w[2]-w[1]+1, 0.4, 0.9), CF=base*CFrame.new(cx,w[3]-0.2,-D/2-0.35), Color=trim, Parent=m}
    P{Name="Lintel", Size=Vector3.new(w[2]-w[1]+1, 0.4, 0.7), CF=base*CFrame.new(cx,w[4]+0.2,-D/2-0.25), Color=trim, Parent=m}
  end
  P{Name="Door", Size=Vector3.new(4,7,0.3), CF=base*CFrame.new(0,3.5,-D/2+0.05), Color=opts.door or Color3.fromRGB(120,60,40), Material=Enum.Material.Wood, Parent=m}
  P{Name="Knob", Shape=Enum.PartType.Ball, Size=Vector3.new(0.4,0.4,0.4), CF=base*CFrame.new(1.4,3.4,-D/2-0.2), Color=Color3.fromRGB(230,190,80), Material=Enum.Material.Metal, Parent=m}
  P{Name="Step", Size=Vector3.new(6,0.5,3), CF=cf*CFrame.new(0,0.75,-D/2-1.5), Color=Color3.fromRGB(160,155,150), Material=Enum.Material.Concrete, Parent=m}
  -- roof: thin diamond gable ENDS (inside the side walls) + two 45-degree slabs
  local rb = base * CFrame.new(0, 2*F, 0)
  local s = D/math.sqrt(2)
  for _,sx in {-1,1} do
    P{Name="GableEnd", Size=Vector3.new(0.6, s, s), CF=rb*CFrame.Angles(math.rad(45),0,0)*CFrame.new(sx*(W/2-0.3),0,0), Color=col, Parent=m}
  end
  for _,sg in {-1,1} do
    local len = D/2*math.sqrt(2) + 1.6
    P{Name="Roof", Size=Vector3.new(W+2, 0.8, len), CF=rb*CFrame.new(0, D/4+0.35, sg*D/4)*CFrame.Angles(sg*math.rad(45),0,0)*CFrame.new(0,0,sg*0.4), Color=opts.roof or Color3.fromRGB(150,60,55), Material=Enum.Material.Slate, Parent=m}
  end
  P{Name="Chimney", Size=Vector3.new(2,6,2), CF=rb*CFrame.new(7,5,3), Color=Color3.fromRGB(140,70,55), Material=Enum.Material.Brick, Parent=m}
  local plate = P{Name="NumberPlate", Size=Vector3.new(2,1.4,0.2), CF=base*CFrame.new(3.4,5.6,-D/2-0.35), Color=Color3.fromRGB(30,40,70), Parent=m}
  local sg = Instance.new("SurfaceGui"); sg.Face=Enum.NormalId.Front; sg.CanvasSize=Vector2.new(100,70); sg.LightInfluence=0; sg.Parent=plate
  local t = Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text=tostring(opts.number); t.TextScaled=true; t.Font=Enum.Font.FredokaOne; t.TextColor3=Color3.fromRGB(255,235,170); t.Parent=sg
  m.PrimaryPart = m.Foundation
  m:SetAttribute("Number", opts.number)
  return m
end
-- yard items stay in the world when the house is hidden (mailbox with number, path, hedges)
function L.yard(parent, cf, number)
  local f = Instance.new("Model"); f.Name = "Yard"..number; f.Parent = parent
  P{Name="Path", Size=Vector3.new(4,0.3,14), CF=cf*CFrame.new(0,0.15,-17), Color=Color3.fromRGB(180,170,160), Material=Enum.Material.Concrete, Parent=f}
  P{Name="MailPost", Size=Vector3.new(0.4,3.6,0.4), CF=cf*CFrame.new(5,1.8,-21.5), Color=Color3.fromRGB(90,65,45), Material=Enum.Material.Wood, Parent=f}
  local box = P{Name="Mailbox", Size=Vector3.new(1.4,1.3,2.4), CF=cf*CFrame.new(5,4.1,-21.5), Color=Color3.fromRGB(60,70,90), Material=Enum.Material.Metal, Parent=f}
  for _,face in {Enum.NormalId.Left, Enum.NormalId.Right} do
    local sg = Instance.new("SurfaceGui"); sg.Face=face; sg.CanvasSize=Vector2.new(120,60); sg.LightInfluence=0.5; sg.Parent=box
    local t = Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text=tostring(number); t.TextScaled=true; t.Font=Enum.Font.FredokaOne; t.TextColor3=Color3.fromRGB(255,255,255); t.Parent=sg
  end
  for _,sx in {-1,1} do
    P{Name="Hedge", Size=Vector3.new(7,2.5,2.5), CF=cf*CFrame.new(sx*8.5,1.25,-11), Color=Color3.fromRGB(40,100,50), Material=Enum.Material.Grass, Parent=f}
  end
  return f
end
return L
