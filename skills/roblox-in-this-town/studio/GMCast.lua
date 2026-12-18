-- GMCast (ModuleScript in ReplicatedStorage). Character definitions (colors) + make().
-- The look (hair, hats, extras) is baked into ReplicatedStorage.GMAvatars by build_avatars.lua.
-- Adapt the list per story: one entry per speaking character + N1..N16 generic neighbors.
local Rig = require(script.Parent.GMRig)
local C = {}
local c3 = Color3.fromRGB
C.defs = {
  Max       = {name="Max", scale=0.85, skin=c3(240,200,160), shirt=c3(60,160,80), pants=c3(60,80,140), shoes=c3(230,230,230), face="bored"},
  Mom       = {name="Mom", skin=c3(240,200,160), shirt=c3(200,120,140), pants=c3(70,70,90), face="grin"},
  Dad       = {name="Dad", skin=c3(240,200,160), shirt=c3(120,140,170), pants=c3(90,80,70), face="grin"},
  Edna      = {name="Edna", skin=c3(245,215,190), shirt=c3(150,110,170), sleeve=c3(150,110,170), pants=c3(110,90,130), face="grin"},
  Mailman   = {name="Mailman", skin=c3(200,150,110), shirt=c3(60,90,170), pants=c3(40,55,110), face="grin"},
  Baker     = {name="Baker", skin=c3(235,190,150), shirt=c3(245,245,245), pants=c3(60,60,70), face="grin"},
  ShowerGuy = {name="ShowerGuy", skin=c3(225,175,135), shirt=c3(225,175,135), sleeve=c3(225,175,135), pants=c3(240,140,170), face="shout"},
  Kid       = {name="Kid", scale=0.75, skin=c3(200,150,110), shirt=c3(150,200,250), pants=c3(150,200,250), face="sleep"},
  PajamaMom = {name="PajamaMom", skin=c3(200,150,110), shirt=c3(250,200,220), pants=c3(250,200,220), face="grin"},
  PajamaDad = {name="PajamaDad", skin=c3(200,150,110), shirt=c3(180,220,190), pants=c3(180,220,190), face="grin"},
  Girl      = {name="Girl", scale=0.85, skin=c3(230,190,155), shirt=c3(130,70,200), pants=c3(40,40,60), shoes=c3(240,240,240), face="bored"},
}
local skins = {c3(240,200,160), c3(200,150,110), c3(150,100,70), c3(245,215,190), c3(225,175,135), c3(110,75,55)}
local shirts = {c3(220,80,80), c3(80,140,220), c3(240,200,80), c3(120,200,120), c3(200,120,220), c3(250,150,70), c3(90,200,200), c3(240,240,240), c3(60,60,70), c3(230,120,160), c3(150,110,80), c3(100,100,200)}
local pants = {c3(50,60,100), c3(70,70,80), c3(110,90,70), c3(40,40,45), c3(90,110,140)}
for i=1,16 do
  local r = Random.new(i*13+5)
  C.defs["N"..i] = {name="N"..i, skin=skins[r:NextInteger(1,#skins)], shirt=shirts[((i-1)%#shirts)+1], pants=pants[r:NextInteger(1,#pants)], face="grin"}
end
function C.make(key, parent, rootCF, nameOverride)
  local d = table.clone(C.defs[key]); d.key = key; if nameOverride then d.name = nameOverride end
  return Rig.build(d, parent, rootCF)
end
return C
