-- GMBoot (ModuleScript in ReplicatedStorage). After start_stop_play(true), run in CLIENT:
--   require(game.ReplicatedStorage.GMBoot)  -> defines _G.GMD, _G.GMRunAll(ids), _G.GMWait(sec), _G.GMCheck(mod, ids)
-- Recording loop per batch (keep each batch <= ~23 s of shots incl. 1.2 s overhead per shot; capture stops at 30 s):
--   video_capture(start) -> execute_luau('_G.GMRunAll({..}) return _G.GMWait(40)') -> video_capture(stop)
local rs = game:GetService("ReplicatedStorage")
local D = require(rs.GMDirector); D.init(); _G.GMD = D
local MODS = {"GMShots1","GMShots2","GMShots3","GMShots4","GMShots5"}
_G.GMRunAll = function(ids)
  local S = {}
  for _,n in MODS do
    if rs:FindFirstChild(n) then for k,v in require(rs[n]) do if type(k) == "number" then S[k] = v end end end
  end
  _G.GMDone = false; _G.GMResult = nil
  task.spawn(function()
    local ok, r = pcall(D.run, S, ids)
    _G.GMResult = tostring(ok) .. " " .. tostring(r); _G.GMDone = true
  end)
end
_G.GMRun = function(modName, ids)
  _G.GMDone = false; _G.GMResult = nil
  local S = require(rs[modName])
  task.spawn(function()
    local ok, r = pcall(D.run, S, ids)
    _G.GMResult = tostring(ok) .. " " .. tostring(r); _G.GMDone = true
  end)
end
_G.GMWait = function(sec) local t0 = os.clock(); while not _G.GMDone and os.clock() - t0 < sec do task.wait(0.25) end; return tostring(_G.GMResult) end
-- dry run: setup + update at a few times, catches errors before recording
_G.GMCheck = function(modName, ids)
  local S = require(rs[modName]); local out = {}
  for _,i in ids do
    local ok, err = pcall(function() D.reset(); local def = S[i](D); def.update(-0.5,0); def.update(0.5,0.03); def.update(def.dur,0.03) end)
    if not ok then table.insert(out, i..": "..tostring(err)) end
  end
  D.reset()
  return #out == 0 and "all ok" or table.concat(out, "\n")
end
return true
