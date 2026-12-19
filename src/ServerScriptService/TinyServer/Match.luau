local RS=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local Rules=require(RS:WaitForChild("Rules"))
local Arena=require(script.Parent:WaitForChild("Arena"))
local D=require(script.Parent:WaitForChild("Discovery"))
local C=require(RS.Collection)
local M={}
local v=Vector3.new
local up=v(0,1,0)
local zero=v(0,0,0)
local function flat(x) return v(x.X,0,x.Z) end
local function unit(x) return x.Magnitude>.001 and x.Unit or v(0,0,-1) end
local function valid(p)
 return typeof(p)=="Vector3" and math.abs(p.X)<1e6 and math.abs(p.Y)<1e6 and math.abs(p.Z)<1e6
end
local function floorAt(r,p,from)
 local z=r.arena.center
 local hit=workspace:Raycast(v(p.X,z.Y+(from or 60),p.Z),v(0,-130,0),r.params)
 return v(p.X,(hit and hit.Position.Y or z.Y)+3,p.Z)
end
local function freeSpawn(r,p)
 local a=floorAt(r,p)
 if a.Y<r.arena.center.Y+5 then return a+up*.28 end
 for i=1,16 do
  local b=floorAt(r,p+v(14*math.sin(i*2.4),0,14*math.cos(i*2.4)))
  if b.Y<r.arena.center.Y+5 then return b+up*.28 end
 end
 return a+up*.28
end
local function getRig(pl)
 local ch=pl and pl.Character
 if not ch then return end
 local hr=ch:FindFirstChild("HumanoidRootPart")
 local hum=ch:FindFirstChildOfClass("Humanoid")
 if hr and hum and hum.Health>0 then return hr,hum end
end
local function send(r,kind,data)
 for p in pairs(r.members) do r.remote:FireClient(p,kind,data) end
end
local function teleport(f)
 local root,hum=getRig(f.player)
 if not root then return false end
 root.Anchored=true
 root.AssemblyLinearVelocity=zero
 root.CFrame=CFrame.lookAt(f.p,f.p+f.look)
 hum.WalkSpeed=22 hum.UseJumpPower=true hum.JumpPower=53
 hum.AutoRotate=true hum.MaxHealth=Rules.Health hum.Health=Rules.Health
 f.root=root f.hum=hum
 return true
end
local function scatter(r)
 local center=r.arena.center
 local home=center+v(0,0,Rules.Errands[r.world].z)
 r.big=home r.goods={} r.available={}
 for i=1,12 do
  local a=(i-1)*math.pi/6+.18
  local best
  for j=0,6 do
   local theta=a+j*.085
   local pos=home+v(math.sin(theta),0,math.cos(theta))*((i%2==0 and 38 or 62)-j*3)
   local q=floorAt(r,pos,72)
   if q.Y<center.Y+4.5 and q.Y>=center.Y+2 then
    local ok=true
    for _,p in r.goods do if (p-q).Magnitude<12 then ok=false break end end
    if ok then best=q break end
   end
  end
  if best then table.insert(r.goods,best) table.insert(r.available,0) end
 end
end
local function passive(r,f,now)
 if not f.player or now<(f.lastSkill or 0)+1.4 then return end
 f.lastSkill=now
 r.remote:FireClient(f.player,"talent",f.id)
end
local function sneak(r,f,now)
 local near=(f.p-r.big).Magnitude<72
 local watching=Rules.watch(now-r.starts)
 if not near or not watching then f.still=nil end
 if not near or now<(f.shield or 0) then return end
 if watching then
  local cycle=math.floor((now-r.starts)/12)
  if f.caught==cycle then return end
  if not f.still then f.still=f.p f.freezeAt=now+(f.id==2 and .76 or .36) if f.id==2 then passive(r,f,now) end end
  if now<f.freezeAt then f.still=f.p return end
  if (f.p-f.still).Magnitude>2.7 and not workspace:Raycast(r.big+up*34,f.p-(r.big+up*34),r.params) then
   f.caught=cycle
   local drop=f.loot>0
   if drop and f.id==9 and not f.saved then f.saved=true passive(r,f,now) return end
   f.loot=math.max(0,f.loot-1)
   r.remote:FireClient(f.player,"route",{p=f.p,msg=drop and "Ketahuan! Satu barang jatuh" or "Ketahuan! Tunggu sampai aman"})
  end
  return
 end
 if f.lastGoods and (f.p-r.goods[f.lastGoods]).Magnitude>8 then f.lastGoods=nil end
 for i,pos in r.goods do
  if i~=f.lastGoods and now>=r.available[i] and (pos-f.p).Magnitude<(f.id==11 and 7.5 or 5.6) and not workspace:Raycast(f.p,pos-f.p,r.params) then
   if f.id==11 then passive(r,f,now) end
   f.lastGoods=i r.available[i]=now+19 f.loot+=1
   r.remote:FireClient(f.player,"route",{p=pos,msg=Rules.Errands[r.world].loot.."  +1"})
   break
  end
 end
end
function M.new(r,w,location,profiles,now)
 r.world=w r.arena=Arena.build(workspace,w,location)
 r.params=RaycastParams.new() r.params.RespectCanCollide=true r.params.FilterType=Enum.RaycastFilterType.Include r.params.FilterDescendantsInstances={r.arena.root}
 r.units={} r.byPlayer={} r.roster={} r.lastUpdate=now r.nextUpdate=now r.nextBrain=now
 scatter(r)
 D.plant(r) D.routes(r)
 local humanList={}
 for p in pairs(r.members) do table.insert(humanList,p) end
 local n=#humanList
 local total=r.kind=="friends" and n>1 and n or Rules.Limit
 r.duration=(n<4) and Rules.ShortLength or Rules.MatchLength
 r.starts=now+5 r.ends=r.starts+r.duration r.radius=255
 local offset=math.random(0,11)
 for i=1,total do
  local pl=humanList[i]
  local pos=r.arena.spawns[(math.floor((i-1)*12/total)+offset)%12+1]
  if not pl and i==n+1 and n==1 then pos=location+(r.units[1].p-location)*.69+v(9,0,4) end
  local p=freeSpawn(r,pos)
  local team=r.squad and math.floor((i-1)/3)+1 or nil
  local chosen=pl and pl:GetAttribute("Exhibit")
  local home=pl and (Rules.index(chosen,12) and math.ceil(chosen/3) or profiles[pl].world) or w
  local unitData={key=i,home=home,style=pl and C.look(profiles[pl],pl) or {},team=team,name=pl and pl.DisplayName or Rules.BotNames[i-n],user=pl and pl.UserId or 0,
   tier=pl and (pl:GetAttribute("TRTier") or 1) or 0,bot=not pl,fire=pl and 6 or (i-1)%6+1,accessory=pl and profiles[pl].accessory or 1,skin=pl and (Rules.index(chosen,12) and (chosen-1)%3+1 or profiles[pl].skins[home]) or math.random(1,3),fx=pl and profiles[pl].fx or 1}
  local f={key=i,team=team,name=unitData.name,player=pl,p=p,look=unit(flat(location-p)),hp=Rules.Health,lives=Rules.Lives,damage=0,loot=0,bag=Rules.inventory(),points=0,slide=0,boost=0,
   nextAI=r.starts+math.random(15,42)*.1,lastHit=-1,stuck=0,lock=0,botDir=1,validAt=now,lastPad=now}
  if pl then r.byPlayer[pl]=f teleport(f) end
  if pl and profiles[pl].level>1 then Rules.loot(f.bag,profiles[pl].level) end
  r.units[i]=f r.roster[i]=unitData
 end
 r.phase="pick" r.deadline=now+12
 for pl,f in pairs(r.byPlayer) do M.intro(r,pl,f) end
end
function M.intro(r,pl,f)
 if r.phase=="pick" then
  local item=r.roster[f.key]
  r.remote:FireClient(pl,"pick",{world=r.world,stop=r.deadline,home=item.home,fire=item.fire,skin=item.skin,accessory=item.accessory,origin=r.arena.center,pos=f.p,dir=f.look,locked=f.locked})
  return
 end
 r.remote:FireClient(pl,"round",{world=r.world,origin=r.arena.center,roster=r.roster,me=f.key,quick=r.kind=="quick",starts=r.starts,ends=r.ends,duration=r.duration,
  big=r.big,goods=r.goods,pads=r.arena.pads,gifts=r.arena.gifts,pos=f.p,dir=f.look})
end
-- Count remaining players at the instant of elimination, before anyone can requeue.
local function eliminated(r,f,now)
 f.hp=0 f.lives=0 f.respawn=nil
 f.seconds=math.clamp(math.floor(now-r.starts),0,r.duration)
 f.rank=1
 for _,other in ipairs(r.units) do
  if other.lives>0 then f.rank+=1 end
 end
end

-- Keep the existing time-limit tiebreaks. Exact ties go to the earlier roster entry.
local function ahead(r,a,b)
 if a.lives~=b.lives then return a.lives>b.lives end
 if a.hp~=b.hp then return a.hp>b.hp end
 if a.points~=b.points then return a.points>b.points end
 local center=r.arena.center
 local da,db=(a.p-center).Magnitude,(b.p-center).Magnitude
 if da~=db then return da<db end
 return a.key<b.key
end

local function revive(r,f,now)
 local center=r.arena.center
 local best,score=nil,-math.huge
 for i=1,10 do
  local a=(i+f.key*.43)*math.pi*.2
  local dest=freeSpawn(r,center+v(math.cos(a),0,math.sin(a))*math.min(126,r.radius*.62))
  local gap=200
  for _,o in r.units do
   if o.hp>0 then gap=math.min(gap,(dest-o.p).Magnitude) end
  end
  local value=gap-math.max(0,flat(dest-center).Magnitude-r.radius+3)*12-math.abs(dest.Y-center.Y-3)
  if value>score then score=value best=dest end
 end
 f.p=best f.look=unit(flat(center-best)) f.riding=false f.boost=0 f.slide=0 f.lock=0 f.stuck=0
 if f.player then
  if not teleport(f) then
   if now-f.respawn>4 then eliminated(r,f,now) end
   return
  end
  f.root.Anchored=false
 end
 f.shellUsed=false f.sprouted=false
 if f.id==10 then f.boost=now+3 passive(r,f,now) end
 f.side=nil f.peek=nil
 f.respawn=nil f.soaked=0 f.hp=Rules.Health f.shield=now+2 f.nextAI=now+1.1 f.bag.refill=0 f.bag.nextCast=now
 for j,id in f.bag.slots do if id>0 then f.bag.energy[j]=Rules.Spells[id].charges end end
end
local function tag(r,f,amount,actor,now)
 if actor and actor.team and f.team==actor.team then return end
 if f.hp<=0 or r.phase~="live" then return end
 if actor and now<(f.shield or 0) then return end
 if f.id==8 and actor and not f.shellUsed then
  f.shellUsed=true amount=math.max(1,amount-8) passive(r,f,now)
 end
 amount=math.min(amount,f.hp)
 if actor then actor.damage+=amount end
 f.hp=math.max(0,f.hp-amount)
 if f.id==12 and f.hp>0 and f.hp<=40 and not f.sprouted then
  f.sprouted=true f.boost=math.max(f.boost,now+3) passive(r,f,now)
 end
 f.lastHit=now
 if actor and actor.player then r.remote:FireClient(actor.player,"hit",{p=Rules.body(f.p,f.riding)+up*2.7,amount=amount,ko=f.hp<=0}) end
 if f.player then r.remote:FireClient(f.player,"ouch",f.hp) end
 if f.hp==0 then
  f.lives-=1
  if f.lives>0 then
   f.respawn=now+3 f.carry=nil f.riding=false
  else eliminated(r,f,now) end
  if actor then actor.points=actor.points+1 if actor.player then r.credit(actor.player,8) end end
  if f.root and f.root.Parent then
   f.root.Anchored=true if not f.respawn then f.root.CFrame=CFrame.new(0,8,Rules.LobbyZ+15) end
  end
  send(r,"pop",{remaining=f.lives,p=f.p,who=f.key,name=f.name,by=actor and actor.name or "Zona",source=actor and actor.key or 0})
 end
end
local function updatePeek(r,f,now)
 if f.riding or f.hp<=0 or now-f.slide<(r.world==2 and .733 or .526) then f.side=nil end
 if f.side then f.look=f.peekFacing end
 f.peek=f.side and Rules.peekOffset(f.p,f.look,f.side,r.params) or nil
end
local function exposed(f)
 return Rules.body(f.p,f.riding)+(f.peek or zero)*.56
end
local function cast(r,f,dir,now)
 if not Rules.cast(f.bag,now) then return end
 f.shield=0
 local id=f.bag.slots[f.bag.slot]
 local stats=Rules.Spells[id]
 local origin=Rules.eye(f.p,f.riding)+(f.peek or zero)
 local length=stats.reach
 local obstacle=workspace:Raycast(origin,dir*length,r.params)
 if obstacle then length=obstacle.Distance end
 local hit=nil
 for _,other in ipairs(r.units) do
  if other~=f and other.hp>0 and (not f.team or other.team~=f.team) then
   local delta=exposed(other)-origin
   local along=delta:Dot(dir)
   local radius=2.184
   local dst=(delta-dir*along).Magnitude
   if along>0 and dst<radius then
    local near=math.max(.05,along-math.sqrt(radius*radius-dst*dst))
    if near<length then hit=other length=near end
   end
  end
 end
 local seed
 if f.player then
  seed,length=D.find(r,origin,dir,length)
  if seed then hit=nil D.take(r,seed,f.player) end
 end
 local stop=origin+dir*length
 send(r,"trail",{id=f.key,a=origin,b=stop,kind=id,touch=hit~=nil or seed~=nil})
 if hit then tag(r,hit,f.player and stats.power or 11,f,now) end
end
function M.input(r,p,op,value,now)
 local f=r.byPlayer[p]
 if r.phase~="live" or not f or f.hp<=0 or not f.root or not f.root.Parent then return end
 if op=="cast" then
  local packet=type(value)=="table" and value or nil
  local dir=packet and packet.dir or value
  if not valid(dir) or math.abs(dir.Magnitude-1)>=.025 then return end
  if f.side then
   local facing=packet and packet.facing
   if valid(facing) and math.abs(flat(facing).Magnitude-1)<.025 and facing:Dot(flat(dir))>=0 then
    f.peekFacing=flat(facing).Unit
   else
    f.peekFacing=unit(flat(dir))
   end
   updatePeek(r,f,now)
   if f.peek and packet and type(packet.reach)=="number" and packet.reach>=0 and packet.reach<f.peek.Magnitude then
    f.peek=f.peek.Unit*packet.reach
   end
  end
  cast(r,f,dir.Unit,now)
 elseif op=="peek" then
  if value==0 then f.side=nil
  elseif type(value)=="table" and (value.side==-1 or value.side==1) and valid(value.facing) and math.abs(flat(value.facing).Magnitude-1)<.025 then
   f.side=value.side f.peekFacing=flat(value.facing).Unit
  else return end
  updatePeek(r,f,now)
 elseif op=="slot" then Rules.equip(f.bag,value)
 elseif op=="reload" then Rules.reload(f.bag,now)
 elseif op=="ride" and now>=(f.rideAt or 0) then
  f.riding=not f.riding f.rideAt=now+.55 updatePeek(r,f,now)
 elseif op=="slide" and not f.riding and now>f.slide+1.12 then f.slide=now updatePeek(r,f,now)
 end
end
local function botStep(r,f,now,dt,brain)
 if brain then
  local best=math.huge f.focus=nil
  for _,other in ipairs(r.units) do
   if other~=f and other.hp>0 and (not f.team or other.team~=f.team) then
    local dis=(other.p-f.p).Magnitude
    if dis<best then f.focus=other best=dis end
   end
  end
  local z=r.arena.center
  local target=f.focus
  local dist=flat(f.p-z).Magnitude
  local heading=unit(flat(z-f.p))
  if target and dist<r.radius*.83 then
   heading=unit(flat(target.p-f.p))
   f.look=heading
   if best<58 then heading=heading*math.clamp((best-21)/30,-.51,1)+heading:Cross(up)*math.sin(now*1.35+f.key)*.725 end
  else f.look=heading end
  if f.lock>now then heading=f.detour end
  f.step=unit(heading)
  if target and now>=f.nextAI and best<96 and f.bag.refill==0 then
   local delta=exposed(target)-Rules.eye(f.p,f.riding)
   local spread=target.player and 4.2 or 3.4
   local jitter=v(math.random()-.5,math.random()-.5,math.random()-.5)*spread*1.75
   if math.random()<.25 then jitter=jitter*.16 end
   cast(r,f,unit(delta+jitter),now)
   f.nextAI=now+.65+math.random()*.85
  end
 end
 local a=f.step or f.look
 local p=f.p+a*dt*(11.3+f.key%4)*(now<(f.soaked or 0) and .56 or 1)
 local home=r.arena.center
 local q=floorAt(r,p,math.min(51,f.p.Y-home.Y+4.8))
 local hard=workspace:Raycast(f.p+up*.65,a*2.05,r.params)
 if hard or q.Y-f.p.Y>4.6 or math.max(math.abs(p.X-home.X),math.abs(p.Z-home.Z))>180 then
  f.detour=a:Cross(up)*f.botDir
  if now>=f.lock then f.botDir=math.random(1,2)==1 and -1 or 1 end
  if f.lock<=now then f.lock=now+.8+math.random() end
  f.step=f.detour
  f.stuck=f.stuck+dt
  if f.stuck>1.44 then f.stuck=0 f.detour=unit(flat(home-f.p)+f.detour*60) f.lock=now+2 end
 else
  f.p=v(q.X,math.max(f.p.Y-dt*33,q.Y),q.Z)
  f.stuck=0
 end
end
-- A round-local scavenger dash during the quiet gaps between giant waves.
local function yolkDash(r,now)
 local t=now-r.starts
 local cycle=math.floor((t-24)/36)
 local start=cycle<0 and 3 or 24+cycle*36
 local finish=start+(cycle<0 and 8 or 12)
 if t<start or t>=finish or r.radius<32 then
  if r.dash then r.dash=nil send(r,"dashEnd",{}) end
  return
 end
 if r.dash then return end
 local points={}
 local center=r.arena.center
 local bound=math.min(178,Rules.zone(r.duration-finish,r.duration)-5)
 local function trail(origin,dir)
  local side=v(-dir.Z,0,dir.X)
  for j=1,3 do
   local target=origin+dir*(j*11+4)+side*(j==2 and 4 or 0)
   local delta=flat(target-center)
   if delta.Magnitude>bound then target=center+delta.Unit*bound end
   local hit=workspace:Raycast(target+up*6,-up*25,r.params)
   if not hit or hit.Normal.Y<.87 then continue end
   local pos=hit.Position+up*3
   local free=true
   for _,other in points do if (other-pos).Magnitude<8 then free=false break end end
   if free and not workspace:Raycast(pos-up*2.6,up*6,r.params) then table.insert(points,pos) end
  end
 end
 for _,f in r.units do
  if f.player and not f.departed and f.hp>0 then trail(f.p,unit(flat(center-f.p))) end
 end
 local phase=math.random()*math.pi*2
 for i=1,6 do
  if #points>=15 then break end
  local angle=phase+i*math.pi/3
  local dir=v(math.sin(angle),0,math.cos(angle))
  trail(center+dir*math.min(124,bound),-dir)
 end
 local dash={points=points,untilTime=r.starts+finish}
 r.dash=dash
 for _,f in r.units do f.streak=0 end
 send(r,"dashStart",dash)
end
local function claimYolk(r,f,now)
 if not r.dash or f.hp<=0 then return end
 for i,pos in r.dash.points do
  if pos and (pos-f.p).Magnitude<(f.id==4 and 8 or 5.25) and not workspace:Raycast(f.p,pos-f.p,r.params) then
   r.dash.points[i]=false
   f.streak+=1
   if f.id==7 then f.healing=(f.healing or 0)+math.min(Rules.Health-f.hp,5) f.hp=math.min(Rules.Health,f.hp+5) end
   if f.id==4 or f.id==7 then passive(r,f,now) end
   local jackpot=f.streak%3==0
   f.boost=math.max(f.boost,now+(jackpot and 4 or 2))
   if jackpot then f.healing=(f.healing or 0)+math.min(Rules.Health-f.hp,24) f.hp=math.min(Rules.Health,f.hp+24) end
   send(r,"dashPick",{i=i,key=f.key,count=f.streak,p=pos})
   break
  end
 end
end
local function playerStep(r,f,now,dt)
 local hr,hum=getRig(f.player)
 if not hr or hr~=f.root then tag(r,f,Rules.Health,nil,now) return end
 local pos=Rules.center(hr,hum)
 local delta=pos-r.arena.center
 if not valid(pos) or math.abs(delta.X)>197 or math.abs(delta.Z)>197 or delta.Y < -8 or delta.Y>92 or (pos-f.p).Magnitude>math.max(20,dt*160+9) then
  hr.CFrame=CFrame.new(f.p+hr.Position-pos) hr.AssemblyLinearVelocity=zero
  return
 end
 f.p=pos f.look=unit(flat(hr.CFrame.LookVector))
 updatePeek(r,f,now)
 claimYolk(r,f,now)
 sneak(r,f,now)
 D.touch(r,f,now)
 if now-f.lastPad>1.24 then
  for _,pad in ipairs(r.arena.pads) do
   if math.abs(pos.Y-pad.at.Y)<5 and flat(pos-pad.at).Magnitude<6.32 then
    f.lastPad=now
    if pad.kind=="rush" then
     f.boost=math.max(f.boost,now+(f.id==5 and 3.95 or 2.45))
     if f.id==5 then passive(r,f,now) end
    elseif f.id==1 then f.boost=math.max(f.boost,now+2) passive(r,f,now) end
    r.remote:FireClient(f.player,"jumpPad",pad.kind) break
   end
  end
 end
 for i,g in ipairs(r.arena.gifts) do
  if now>=g.ready and (pos-g.at).Magnitude<5.25 then
   local taken=false
   if g.kind==4 then
    if f.hp<Rules.Health then f.healing=(f.healing or 0)+math.min(Rules.Health-f.hp,(f.id==3 and 64 or 48)) f.hp=math.min(Rules.Health,f.hp+(f.id==3 and 64 or 48)) taken=true if f.id==3 then passive(r,f,now) end end
   else taken=Rules.loot(f.bag,g.kind) end
   if taken then
    g.ready=now+19
    send(r,"pickup",{key=i,untilTime=g.ready,taker=f.key,kind=g.kind})
   end
  end
 end
end
function M.snapshot(r)
 local data={}
 local left=0 local most=0
 for i,f in ipairs(r.units) do
  if f.player and not f.departed then most=math.max(most,f.loot) end
  if f.lives>0 then left=left+1 end
  data[i]={f.p,f.look,f.hp,f.points,f.bag.slots[f.bag.slot],f.slide,f.riding==true,f.carry~=nil,f.bag.refill,f.lives,f.respawn or 0,f.shield or 0,f.peek}
 end
 for player,f in pairs(r.byPlayer) do
  if r.members[player] then
   r.remote:FireClient(player,"snap",{u=data,goods=r.available,soaked=f.soaked or 0,loot=f.loot,most=most,b=f.bag,left=left,radius=r.radius,boost=f.boost,rank=f.rank,seconds=f.seconds})
  end
 end
end
function M.step(r,now)
 local dt=math.clamp(now-r.lastUpdate,.001,.16)
 r.lastUpdate=now
 if r.phase=="pick" then
  if now<r.deadline then
   for _,o in pairs(r.byPlayer) do if not o.locked then return false end end
  end
  for _,f in r.units do
   local unit=r.roster[f.key]
   f.id=(unit.home-1)*3+unit.skin
   local levels=f.player and f.player:GetAttribute("TRMastery") or ""
   unit.mastery=tonumber(levels:sub(f.id,f.id)) or 1
  end
  r.phase="ready" r.starts=now+3 r.ends=r.starts+r.duration
  for pl,f in pairs(r.byPlayer) do M.intro(r,pl,f) end
  return false
 end
 if r.phase=="ready" then
  if now>=r.starts then
   r.phase="live" r.hurtAt=now+1
   for _,f in ipairs(r.units) do
    if f.player and f.hp>0 then
     if teleport(f) then f.root.Anchored=false else eliminated(r,f,now) end
    end
   end
  end
 else
  local brain=now>=r.nextBrain
  if brain then r.nextBrain=now+.215 end
  local age,source,radius,cycle=Rules.surge(now-r.starts,r.world,r.big)
  r.radius=Rules.zone(r.ends-now,r.duration)
  yolkDash(r,now)
  for _,f in ipairs(r.units) do
   if f.respawn and now>=f.respawn then revive(r,f,now) end
   if f.hp>0 then
    Rules.charge(f.bag,now)
    if f.player then playerStep(r,f,now,dt) else botStep(r,f,now,dt,brain) end
    if age>=0 and age<7 and f.surgeCycle~=cycle and f.hp>0 then
     local distance=flat(f.p-source).Magnitude
     if distance<=radius+3 then
      f.surgeCycle=cycle
      if distance>=radius-6 and f.p.Y-source.Y<5.35 and now>=(f.shield or 0) then
       f.soaked=now+(f.id==6 and .65 or 1.65)
       if f.id==6 then passive(r,f,now) end
      end
     end
    end
    if now>=r.hurtAt and flat(f.p-r.arena.center).Magnitude>r.radius then
     tag(r,f,r.ends-now<25 and 26 or 9,nil,now)
    end
   end
  end
  if now>=r.hurtAt then r.hurtAt=now+1 end
  local alive=0
  local remaining={}
  for _,f in ipairs(r.units) do
   local team=f.team or f.key
   if f.lives>0 and not remaining[team] then alive+=1 remaining[team]=true end
  end
  if alive<=1 or now>=r.ends then
   local finalists={}
   for _,f in ipairs(r.units) do
    if f.lives>0 then table.insert(finalists,f) end
   end
   table.sort(finalists,function(a,b) return ahead(r,a,b) end)
   for rank,f in ipairs(finalists) do
    f.rank=rank
    f.seconds=math.clamp(math.floor(now-r.starts),0,r.duration)
   end
   if r.squad then
    local order={} local rank=0
    local sorted=table.clone(r.units)
    table.sort(sorted,function(a,b) if (a.lives>0)~=(b.lives>0) then return a.lives>0 end if a.rank~=b.rank then return a.rank<b.rank end return a.key<b.key end)
    for _,unit in sorted do
     if not order[unit.team] then rank+=1 order[unit.team]=rank end
     unit.teamRank=order[unit.team]
    end
   end
   local best=finalists[1]
   M.snapshot(r)
   return true,best
  end
 end
 if now>=r.nextUpdate then r.nextUpdate=now+.075 M.snapshot(r) end
 return false
end
function M.leave(r,p)
 local f=r.byPlayer[p]
 if not f then return end
 f.departed=true eliminated(r,f,workspace:GetServerTimeNow())
 r.byPlayer[p]=nil
end
return M
