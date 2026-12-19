local M=require(game.ServerScriptService.TinyServer.Match)
local R=require(game.ReplicatedStorage.Tiny.Rules)
local n=0
for arena=1,4 do
 for id=1,12 do
  local home,k=math.ceil(id/3),(id-1)%3+1
  local f={key=1,locked=true,player={GetAttribute=function() return "123451234512" end}}
  local unit={home=home,skin=k}
  local r={lastUpdate=0,phase="pick",deadline=1,world=arena,units={f},roster={unit},duration=250,byPlayer={}}
  M.step(r,2)
  assert(f.id==id and unit.mastery==((id-1)%5+1) and r.world==arena and r.phase=="ready")
  assert(R.Cast[id][1]==R.Worlds[home].names[k])
  n+=1
 end
end
return n
