-- Example shots module (patterns from "Goodnight Moon"). Put real ones in GMShots1..5 (one per act).
-- Each S[id](D) does its SETUP (spawn cast, props, hide houses, lights) and returns {dur, update(t, dt)}.
-- t goes from -0.5 to dur+0.5. Everything must be a pure function of t (no accumulating state).
local S = {}
local V = Vector3.new
local CF = CFrame.new
local PI = math.pi
-- 1) family waving in the windows of a house, moon above, slow push-in (hook shot: motion in the 1st frame)
S[1] = function(D)
  local hx = 50
  local fam = {D.spawn("N1", D.win(hx,"S",3)), D.spawn("N2", D.win(hx,"S",4)), D.spawn("N3", D.win(hx,"S",1)), D.spawn("N4", D.win(hx,"S",2))}
  D.moon({pos = V(hx, 300, -380), toward = V(hx, 5, 10), scale = 1.4})
  D.key(1.2, 40, nil, CF(0, 2, -10))
  return {dur = 1.6, update = function(t)
    local u = D.u(t, 0, 1.6)
    D.cam(V(hx, 5, 8 - 6*u), V(hx, 24, -60), 58)
    for _,c in fam do D.pose(c, {ra = D.wave(t), head = {12,0,0}}) end
  end}
end
-- 2) clock strikes nine (hands animate, small jitter when they lock)
S[2] = function(D)
  D.moon({pos = V(-650, 140, -80), toward = V(-200, 40, 0), scale = 1.3})
  local c = D.clockCenter
  return {dur = 4.0, update = function(t)
    local lockAt = 1.4
    local mins = (t < lockAt) and D.lerp(8*60+58, 9*60, D.eu(t, 0, lockAt)) or 9*60
    D.clock(math.floor(mins/60), mins % 60, (t >= lockAt and t < lockAt + 0.15) and 4*math.sin(t*90) or 0)
    local u = D.u(t, 0, 4.0)
    D.cam(c + V(30 - 6*u, -7 + u, 7), c + V(0, 1.5, 0), 40)
  end}
end
-- 3) close-up with an expression change + prop attached to the head (gum bubble)
S[3] = function(D)
  local max = D.spawn("Max", CF(8, 0.4, -12) * CFrame.Angles(0, PI, 0))
  D.face(max, "bored")
  local b = D.part{Name="Bubble", Shape=Enum.PartType.Ball, Color=Color3.fromRGB(255,120,190), Size=V(0.1,0.1,0.1)}
  D.key(1.6, 14, nil, CF(0, 1, -1))
  return {dur = 2.1, update = function(t)
    D.pose(max, {head = {-4, 0, 4}})
    local s = max:GetAttribute("Scale")
    local r = (t < 1.45) and D.lerp(0.1, 0.95*s, D.eu(t, 0.2, 1.35)) or 0
    b.Size = V(r, r, r); b.Transparency = (r <= 0.1) and 1 or 0.1
    b.CFrame = max.Head.CFrame * CF(0, -0.42*s, -0.85*s - r*0.4)
    D.cam(V(8, 4.65, -8.0 - 0.4*D.u(t,0,2.1)), V(8, 4.45, -12), 32)
  end}
end
-- 4) everyone freezes at the same time (synchronised creepiness) - wide, static
S[4] = function(D)
  local people = {}
  for i,cf in {D.win(-50,"N",3,1.3), D.win(0,"N",3,1.3), D.win(50,"N",1,1.3), CF(-14,0.6,22), CF(12,0.6,22.5)} do people[i] = D.spawn("N"..i, cf) end
  return {dur = 4.2, update = function(t)
    for _,c in people do
      if t < 1.3 then D.pose(c, {ra = D.wave(t), head = {14,0,0}}); D.face(c, "grin")
      else D.pose(c, {ra = {10,150}, head = {D.lerp(14, 0, D.eu(t, 1.3, 1.6)),0,0}}); D.face(c, "serious") end
    end
    D.cam(V(24, 8.5, -22), V(-2, 11.5, 33), 64)
  end}
end
-- 5) the eye opens (twitching), darts around, then stares at the camera
S[5] = function(D)
  D.light("night")
  local EYE, TOWARD, K = V(0, 210, 470), V(0, 5, 0), 1.8
  return {dur = 3.1, update = function(t)
    local o = D.eu(t, 0.3, 2.3)
    if t > 0.3 and t < 2.3 then o = math.clamp(o + math.noise(t*9, 1.3)*0.12, 0, 1) end
    local lk = (t < 2.0) and Vector2.new(math.noise(t*2.5, 2)*16, math.noise(t*2.5, 7)*6) or Vector2.new(0, -3)
    D.moon({pos = EYE, toward = TOWARD, scale = K, open = o, pupil = (t > 2.1) and 1.25 or 1, look = lk})
    if o > 0.55 then D.light("red") end
    D.cam(V(7, 2.4, -8) + ((t > 0.3 and t < 2.4) and D.shakeV(0.08) or V()), V(0, 128, 300), 54)
  end}
end
-- 6) the hero's house lifts off (house + furnished interior move together), debris falls
S[6] = function(D)
  D.light("red")
  return {dur = 3.1, update = function(t)
    local lift = D.eu(t, 0.4, 2.9) * 5.5
    D.moveMaxHouse(CF(D.rnd(0.08), lift, 0))
    D.cam(V(-14, 1.4, -20.5) + D.shakeV(0.08), V(0, 4.5, -38), 56)
  end}
end
-- 7) objects that live in the world (glass, cars) -> D.saveCF(model) BEFORE changing them, reset restores them
S[7] = function(D)
  local car = D.root.Props.Car1
  D.saveCF(car)
  local base = car:GetPivot()
  return {dur = 1.0, update = function(t)
    local tt = t + 0.5
    car:PivotTo(base * CF(0, 1.5*tt + 2.2*tt*tt, 0) * CFrame.Angles(0.5*tt, 0.3*tt, 0.7*tt))
    D.cam(V(-56, 4.5, -6), V(-70, 6.5, 8.5), 52)
  end}
end
-- 8) a character must NOT be visible during the first part of a 2-part shot: spawn it far away, move it in later
S[8] = function(D)
  local max = D.spawn("Max", CF(2, -300, -40))
  return {dur = 3.4, update = function(t)
    if t < 1.7 then
      D.moveMaxHouse(CF(0, math.max(0, 30 - 30*((t + 0.5)/1.1)^2), 0))
      D.cam(V(-27, 7.5, -4), V(0, 10, -40), 58)
    else
      D.pose(max, {ll = {90, 8}, rl = {90, 8}}, CF(2, 9.03, -40) * CFrame.Angles(0, PI, 0))
      D.face(max, "pant")
      D.cam(V(2.6, 13.3, -36.4), V(2, 12.4, -40), 44)
    end
  end}
end
return S
