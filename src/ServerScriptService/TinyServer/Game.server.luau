-- Server owns the queue, friends rooms, loadouts, tags, pickups and results.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local R=require(RS:WaitForChild("Rules"))
local Art=require(RS:WaitForChild("Art"))
local D=require(script.Parent:WaitForChild("Discovery"))
local Match=require(script.Parent:WaitForChild("Match"))
local function now() return workspace:GetServerTimeNow() end
local preview=workspace:FindFirstChild("TinyPreview")
if preview then preview:Destroy() end
workspace.Gravity=168
local Lighting=game:GetService("Lighting")
Lighting.ClockTime=16.2 Lighting.Brightness=2.42 Lighting.ExposureCompensation=-.056 Lighting.Ambient=Color3.fromRGB(137,119,156)
Lighting.OutdoorAmbient=Color3.fromRGB(158,152,186)
Lighting.FogStart=250 Lighting.FogEnd=560 Lighting.FogColor=Color3.fromRGB(255,242,206)
local fx=Instance.new("ColorCorrectionEffect") fx.Name="Peach" fx.Saturation=.042 fx.Contrast=.016 fx.Parent=Lighting
local bloom=Instance.new("BloomEffect") bloom.Intensity=.122 bloom.Size=23 bloom.Threshold=1.854 bloom.Parent=Lighting
Art.lobby(workspace,R.LobbyZ,false)
Art.market(workspace,R.LobbyZ)
local spawn=workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
spawn.Name="TinySpawn" spawn.Anchored=true spawn.Neutral=true spawn.Duration=0 spawn.Transparency=1
spawn.Size=Vector3.new(12,1,12) spawn.CFrame=CFrame.new(0,2,R.LobbyZ+18) spawn.Parent=workspace
local remote=Instance.new("RemoteEvent") remote.Name="Play"
local store=nil
if not Run:IsStudio() and game.GameId>0 then
 pcall(function() store=game:GetService("DataStoreService"):GetDataStore("TinyRoyale_Profiles_1") end)
end
local profiles,ready,rooms,inside,limiters,used,changed={},{},{},{},{},{},{}
-- Players on the results screen share only a rematch ticket, never an active arena.
local rematches={}
local function notify(p,t) remote:FireClient(p,"note",t) end
local Market=game:GetService("MarketplaceService")
local C=require(RS.Collection)
local Shop=require(script.Parent.RoyaleStore)
local lastSurprise=-math.huge
local function profile(p)
 local a=profiles[p]
 if not a then return end
 local title,index=R.tier(a.battleXP)
 p:SetAttribute("TRTier",index)
 local levels={}
 for i=1,12 do levels[i]=tostring((R.mastery(a,i))) end
 p:SetAttribute("TRMastery",table.concat(levels))
 p:SetAttribute("TRRank",title)
 remote:FireClient(p,"profile",a)
end
Shop.bind(profiles,ready,changed,inside,remote,profile,notify)
local function owns(p,key)
 if key=="VIP" and p:GetAttribute("TinyVIP")==true then return true end
 local ok,value=pcall(function()
  return Market:UserOwnsGamePassAsync(p.UserId,R.Passes[key])
 end)
 if key=="VIP" and not value and C.items[9].pass>0 then
  ok,value=pcall(Market.UserOwnsGamePassAsync,Market,p.UserId,C.items[9].pass)
 end
 if not profiles[p] then return false end
 if key=="VIP" and p:GetAttribute("TinyVIP")==true then return true end
 if ok then p:SetAttribute("Tiny"..key,value==true) end
 return ok and value==true
end
local function checkLook(p,a)
 if (a.accessory==5 or a.fx==5) and not owns(p,"VIP") then
  if a.accessory==5 then a.accessory=1 end
  if a.fx==5 then a.fx=1 end
  return false
 end
 return true
end
Market.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased)
 if not purchased or not profiles[p] then return end
 for key,item in pairs(R.Passes) do
  if id==item and owns(p,key) then
   notify(p,key=="VIP" and "VIP aktif! Buka editor avatar." or "Kejutan siap di Toko Mini!")
  end
 end
end)
local function surprise(p)
 local l=limiters[p]
 if l.checking or now()<(l.nextPrank or 0) then return end
 l.checking=true l.nextPrank=now()+2
 local permitted=owns(p,"Prank")
 l.checking=false
 if not profiles[p] then return end
 if not permitted then notify(p,"Butuh pass Kejutan Server") return end
 local remaining=90-(now()-lastSurprise)
 if remaining>0 then notify(p,"Kejutan siap dalam "..math.ceil(remaining).." detik") return end
 lastSurprise=now()
 for other,settings in pairs(profiles) do
  if settings.pranks and not inside[other] then remote:FireClient(other,"surprise",p.DisplayName) end
 end
 if not profiles[p].pranks then notify(p,"Kejutan terkirim!") end
end
local function credit(p,value,item)
 local a=profiles[p]
 if not ready[p] or not a then return false end
 if item then
  if #a.book>=500 then notify(p,"Album penuh") return false end
  table.insert(a.book,item)
 end
 a.coins=math.min(100000000,a.coins+value)
 if a.auto then while D.upgrade(a) do notify(p,"Gear naik ke Lv "..a.level) end end
 changed[p]=true
 remote:FireClient(p,"earned",{coins=a.coins,level=a.level,item=item,value=value})
 return true
end
local function awardXP(p,n)
 local a=profiles[p]
 local before=a.battleXP
 a.battleXP=math.min(2000000000,before+n)
 a.seasonXP=math.min(2000000000,a.seasonXP+n+15)
 changed[p]=true
 profile(p)
 return before
end
local function save(p)
 if ready[p]=="guest" or not store or not changed[p] or not profiles[p] or not ready[p] then return end
 local payload=R.profile(profiles[p])
 local free={}
 for i,item in C.items do if item.coins and payload.owned[tostring(i)] then free[tostring(i)]=true end end
 payload.owned=free payload.walletReady=nil payload.clubDay=nil payload.gems=nil
 local rev=payload.rev
 local ok=pcall(function()
  store:UpdateAsync("p"..p.UserId,function(old)
   if R.profile(old).rev~=rev then warn("Tiny Royale stale profile") return nil end
   payload.rev=rev+1
   payload.wins=math.max(R.profile(old).wins,payload.wins)
   return payload,{p.UserId}
  end)
 end)
 if not ok then warn("Tiny Royale: gagal menyimpan profil") end
end
-- Private inventory, replicated public display and daily claims.
local Street={}
local slots={}
local floor=Art.model(workspace,"KampungMini")
floor.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
local width=math.max(152,(Players.MaxPlayers+3)*22)
local center=CFrame.new(0,0,R.StreetZ)
local function barrier(c,x,y,z)
 local p=Art.box(floor,c,x,y,z,0,true,"Collision")
 p.Transparency=1 p.CastShadow=false p.CanTouch=false
 return p
end
local hubBase=CFrame.new(R.Plaza)
-- Club terrace above the clock house, outside every arena.
do
 local q=Art.model(floor,"Royale Club")
 local cf,rot=CFrame.new,CFrame.Angles
 local o=cf(C.lounge)
 local gold,plum=0xFFB837,0x402B60
 Art.disc(q,o*cf(0,-.85,0),16,1.7,plum,true)
 Art.disc(q,o*cf(0,-1.72,0),16.3,.4,gold)
 for j=1,4 do Art.disc(q,o*cf(0,-1.92-j*.48,0),15.2-j*3.1,.51,j%2==1 and plum or gold) end
 Art.disc(q,o,12,.1,0x865477)
 Art.disc(q,o*cf(0,.061,0),11,.09,0x77294F)
 for j=0,19 do
  local a=o*rot(0,j*math.pi/10,0)*cf(0,0,15.1)
  Art.disc(q,a*cf(0,1.5,0),.22,3,gold,true)
  Art.box(q,a*cf(0,3,0),4.82,.32,.45,gold,true)
  if j%4==0 then
   Art.disc(q,a*cf(0,6,0),.34,12,plum,true)
   Art.ball(q,a*cf(0,10,0),1.74,2.27,1.74,0xFFD873).Material=Enum.Material.Neon
  end
 end
 Art.disc(q,o*cf(0,12,0),16.4,.47,gold)
 Art.ball(q,o*cf(0,12,0),32,6,32,plum)
 Art.sign(q,o*cf(0,7,-14),18,3.5,"ROYALE CLUB",plum,gold)
 for _,side in {-1,1} do
  local t=o*cf(side*8,0,-4)*rot(0,-side*.85,0)
  Art.box(q,t*cf(0,.82,0),7,1.7,3.56,0xBE4786,true)
  Art.box(q,t*cf(0,2,-1.8),7,3.2,.83,plum,true)
  for j=-1,1 do
   local seat=Instance.new("Seat") seat.Size=Vector3.new(2,.4,2) seat.Anchored=true
   seat.CFrame=t*cf(2.3*j,1.68,0)*rot(0,math.pi,0) seat.Color=Art.color(0xED84B6) seat.Parent=q
  end
 end
 Art.disc(q,o*cf(0,1.25,-4),.68,2.5,gold,true)
 Art.disc(q,o*cf(0,2.44,-4),3,.31,plum,true)
 for i=-1,1 do Art.disc(q,o*cf(1.1*i,3,-4),.36,.84,0xFFF2CD) end
end
local function baseDisc(c,r,h)
 local a=Art.disc(floor,c,r,h,0,true)
 a.Transparency=1 a.CastShadow=false a.CanTouch=false
end
baseDisc(hubBase*CFrame.new(0,-1,0),94,2)
baseDisc(hubBase*CFrame.new(0,1.32,0),11,2.64)
baseDisc(hubBase*CFrame.new(0,5,0),4.6,10)
for _,i in {-1,1} do
 for _,angle in {1.4,1.8} do baseDisc(hubBase*CFrame.Angles(0,angle*i,0)*CFrame.new(0,6,58),1.35,12) end
end
for i=1,48 do
 local rim=hubBase*CFrame.Angles(0,i*math.pi/24,0)*CFrame.new(0,8,90.5)
 if i<21 or i>27 then barrier(rim,12.2,18,1) end
end
barrier(center*CFrame.new(0,-1,14),width*2,2,58)
for _,side in {-1,1} do
 barrier(center*CFrame.new(side*(width+40)*.5,9,43),width-40,18,1)
 barrier(center*CFrame.new(side*40,8,47),1,18,12)
 barrier(center*CFrame.new(side*width,12,14),1,25,58)
 barrier(center*CFrame.new(42*side,5,-1),35,10,12)
end
barrier(center*CFrame.new(0,9,-15),width*2,19,1)
barrier(center*CFrame.new(0,-1,51),80,2,18)
barrier(hubBase*CFrame.new(0,10,-67),33,20,19)
barrier(center*CFrame.new(0,6,-6),37,12,10)
for _,frame in R.GateFrames do
 barrier(frame*CFrame.new(0,10,-9),32,20,14)
 barrier(frame*CFrame.new(11,2.22,5),7.7,4.44,5.45)
 baseDisc(frame*CFrame.new(-10,2.63,6.6),2.44,5.26)
end
for _,step in R.Steps do
 baseDisc(CFrame.new(R.Plaza+step-Vector3.yAxis*step.Y*.5),4.15,step.Y)
end
baseDisc(CFrame.new(R.Stage+Vector3.yAxis*1.25),8.8,2.5)
barrier(CFrame.new(R.Kiosk+Vector3.new(-1,3,0)),5,6,12)
barrier(CFrame.new(R.Podium+Vector3.new(1,3,0)),5,6,12)
for i=-1,1,2 do
 local tablePos=center*CFrame.new(i*12,0,10)
 Art.disc(floor,tablePos*CFrame.new(0,2,0),4.5,4,0,true).Transparency=1
 for j=0,3 do
  local a=j*math.pi*.5
  local point=tablePos*Vector3.new(6.5*math.cos(a),2.21,6.5*math.sin(a))
  local seat=Instance.new("Seat")
  seat.Name="KursiKedai" seat.Anchored=true seat.Size=Vector3.new(3.4,.55,3.4)
  seat.Transparency=1 seat.CFrame=CFrame.lookAt(point,tablePos*Vector3.new(0,2.21,0))
  seat.Parent=floor
  local prompt=Instance.new("ProximityPrompt")
  prompt.ActionText="Duduk" prompt.ObjectText="Kedai Mini" prompt.MaxActivationDistance=6
  prompt.RequiresLineOfSight=false prompt.Parent=seat
  seat:GetPropertyChangedSignal("Occupant"):Connect(function() prompt.Enabled=not seat.Occupant end)
  prompt.Triggered:Connect(function(p)
   local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
   if h and not h.Sit and not seat.Occupant and p:GetAttribute("TRSocial") and (p.Character:GetPivot().Position-point).Magnitude<8 then seat:Sit(h) end
  end)
 end
end
function Street.refresh(p)
 local a=profiles[p] local h=a.house
 p:SetAttribute("TRRoom",table.concat(h.selected,"")..":"..table.concat(h.layout,","))
 local id=p:GetAttribute("Exhibit")
 p:SetAttribute("TRMini",id and math.ceil(id/3)*100+((id-1)%3+1)*10+a.accessory or a.world*100+a.skins[a.world]*10+a.accessory)
end
local shells={}
function Street.assign(p)
 if p:GetAttribute("TRSlot") then return end
 local j=1 while slots[j] do j+=1 end
 local house=Art.model(floor,"House"..j) shells[j]=house
 local o=CFrame.new(R.roomPoint(j)-Vector3.new(0,3,0))
 for _,i in {-1,1} do
  Art.box(house,o*CFrame.new(19.5*i,7,0),1,14,27,0,true).Transparency=1
  Art.box(house,o*CFrame.new(11.85*i,7,13),16.3,14,1,0,true).Transparency=1
 end
 Art.box(house,o*CFrame.new(0,7,-13.5),40,14,1,0,true).Transparency=1
 slots[j]=p p:SetAttribute("TRSlot",j) Street.refresh(p)
end
function Street.remove(p)
 local i=p:GetAttribute("TRSlot")
 if i then slots[i]=nil if shells[i] then shells[i]:Destroy() shells[i]=nil end end
end
local function daily(p,j)
 local h=profiles[p].house
 local today=math.floor(os.time()/86400)
 if h.day~=today then h.day=today h.daily={0,0,0} changed[p]=true end
 if j and h.daily[j]==0 then h.daily[j]=1 changed[p]=true end
 return h
end
function Street.finish(p)
 daily(p,3) profile(p)
end
local function stand(p)
 local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if hum and hum.SeatPart then
  local weld=hum.SeatPart:FindFirstChild("SeatWeld")
  if weld and weld.Part1 and weld.Part1:IsDescendantOf(p.Character) then weld:Destroy() end
  hum.Sit=false
  return true
 end
 return false
end
local function travel(p,slot)
 local seated=stand(p)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root then return false end
 local dest=if slot==-3 then C.lounge+Vector3.new(0,3.5,4) elseif slot==0 then R.Plaza+Vector3.new(0,3.4,35) elseif slot<0 then Vector3.new(slot==-1 and 42 or -42,3.4,R.StreetZ+17) else R.roomPoint(slot)+Vector3.new(0,.4,26)
 root.Anchored=true root.AssemblyLinearVelocity=Vector3.zero
 root.CFrame=CFrame.new(dest)
 local hum=p.Character:FindFirstChildOfClass("Humanoid")
 if hum then hum.WalkSpeed=18 hum.JumpPower=46 hum.AutoRotate=true end
 root.Anchored=false
 if seated then
  if root:CanSetNetworkOwnership() then root:SetNetworkOwner(nil) end
  task.delay(.14,function()
   if p.Character and root.Parent==p.Character and p:GetAttribute("TRSocial") and not root.Anchored and root:CanSetNetworkOwnership() then
    if (root.Position-dest).Magnitude>12 then root.CFrame=CFrame.new(dest) root.AssemblyLinearVelocity=Vector3.zero end
    root:SetNetworkOwnershipAuto()
   end
  end)
 end
 return true
end
function Street.handle(p,op,x)
 if op=="street" then
  Street.assign(p)
  if not travel(p,0) then notify(p,"Tunggu karaktermu siap") return end
  p:SetAttribute("TRSocial",true)
  daily(p,1) profile(p) remote:FireClient(p,"street") return
 end
 if not p:GetAttribute("TRSocial") then return end
 local a=profiles[p] local h=daily(p,1)
 if op=="visit" and (x==-1 or x==-2) then
  travel(p,x)
 elseif op=="visit" and (x==0 or R.index(x,Players.MaxPlayers)) and (x==0 or slots[x]) then
  travel(p,x)
 elseif op=="showcase" and (R.index(x,12) or (type(x)=="table" and R.index(x.id,12))) then
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if root and now()>=(limiters[p].wardrobe or 0) then
   limiters[p].wardrobe=now()+.28
   if type(x)=="table" then
    if R.index(x.hat,#R.Accessories) and (x.hat~=5 or p:GetAttribute("TinyVIP")) then a.accessory=x.hat end
    if R.index(x.fx,#R.Effects) and (x.fx~=5 or p:GetAttribute("TinyVIP")) then a.fx=x.fx end
    x=x.id
    a.world=math.ceil(x/3) a.skins[a.world]=(x-1)%3+1
    changed[p]=true
   end
   local w=math.ceil(x/3)
   p:SetAttribute("TRMini",100*w+10*((x-1)%3+1)+a.accessory)
   p:SetAttribute("Exhibit",x)
   Street.refresh(p) profile(p)
  end
 elseif op=="daily" then profile(p)
 elseif op=="wave" and now()>=(limiters[p].wave or 0) then
  limiters[p].wave=now()+2 p:SetAttribute("TRWave",now())
 elseif op=="claim" and R.index(x,#R.Daily) then
  if h.daily[x]~=1 then return end
  h.daily[x]=2 a.seasonXP+=15
  a.coins=math.min(100000000,a.coins+R.Daily[x][2])
  changed[p]=true profile(p) notify(p,"+"..R.Daily[x][2].." koin  •  +15 XP koleksi")
 elseif op=="decorate" then
  local move=type(x)=="table" and x or nil
  if move then x=move.id end
  if not R.index(x,#R.Decor*3) then return end
  local cat=math.ceil(x/3) local idx=(x-1)%3+1
  local cost=R.Decor[cat][idx+1][2]
  if not h.owned[x] then
   if a.coins<cost then notify(p,"Kurang "..(cost-a.coins).." koin") return end
   a.coins-=cost h.owned[x]=true
  end
  if move and R.Bounds[cat] and R.index(move.pos,9999) then
   local xx,zz=R.offset(cat,math.floor(move.pos/100)-50,move.pos%100-50)
   h.layout[cat]=(xx+50)*100+zz+50
  end
  h.selected[cat]=idx changed[p]=true Street.refresh(p) profile(p)
 end
end
function Street.watch()
 for _,p in slots do
  if p:GetAttribute("TRSocial") and ready[p] then
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local pos=root.Position
    if (pos-C.lounge).Magnitude<23 then
     if not p:GetAttribute("TinyVIP") or pos.Y<C.lounge.Y-2 then travel(p,0) end
    elseif pos.Y< -4 or root.Anchored or ((pos-R.Plaza).Magnitude>98 and (math.abs(pos.Z-R.StreetZ)>53 or math.abs(pos.X)>width)) then travel(p,0)
    else
     local h=daily(p,1)
     if h.daily[2]==0 then
      for k,q in slots do
       if p~=q and (pos-R.roomPoint(k)).Magnitude<12 then daily(p,2) profile(p) break end
      end
     end
    end
   end
  end
 end
end
local function hub(p)
 stand(p)
 p:SetAttribute("TRWaiting",false)
 p:SetAttribute('TRQueue',nil) p:SetAttribute('TRDeadline',nil)
 p:SetAttribute("TRSocial",false)
 local ch=p.Character
 local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if root then root.Anchored=true root.AssemblyLinearVelocity=Vector3.zero root.CFrame=CFrame.new(0,6,R.LobbyZ+18) end
end
local function hide(p,ch)
 local function invis(x)
  if x:IsA("BasePart") then
   x.Transparency=1 x.CastShadow=false
   if x.Parent and x.Parent:IsA("Accessory") then x.CanCollide=false end
  elseif x:IsA("Decal") then x.Transparency=1
  elseif x:IsA("ForceField") then x.Visible=false
  elseif x:IsA("Humanoid") then
   x.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None x.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
  end
 end
 ch.DescendantAdded:Connect(invis)
 for _,x in ipairs(ch:GetDescendants()) do invis(x) end
 local root=ch:WaitForChild("HumanoidRootPart",10)
 if not root or p.Character~=ch then return end
 local r=inside[p]
 if not p:GetAttribute('TRSocial') and (not r or not r.byPlayer or not r.byPlayer[p] or r.byPlayer[p].root~=root) then hub(p) end
end
local function welcome(p)
 if profiles[p] then return end
 profiles[p]=R.profile() limiters[p]={time=now(),credit=28,menu=0}
 task.spawn(function() owns(p,"VIP") owns(p,"Prank") end)
 p.CharacterAdded:Connect(function(ch) hide(p,ch) end)
 if p.Character then task.spawn(hide,p,p.Character) end
 if store then
  task.spawn(function()
   local ok,data=pcall(function() return store:GetAsync("p"..p.UserId) end)
   if not profiles[p] then return end
   if not ok then ready[p]="guest" Street.assign(p) profile(p) notify(p,"Mode tamu • Progres tidak disimpan") end
   if ok then
    local loaded=R.profile(data)
    if type(data)=="table" and data.introDone==nil then loaded.introDone=true end
    checkLook(p,loaded)
    if not profiles[p] then return end
    profiles[p]=loaded ready[p]=true Street.assign(p) Shop.enter(p)
    profile(p)
   end
  end)
 else ready[p]=Run:IsStudio() or "guest" if ready[p] then Street.assign(p) Shop.enter(p) end end
end
local function count(r)
 local n=0 for _ in pairs(r.members) do n=n+1 end return n
end
local function votes(r)
 local a={0,0,0,0}
 for p in pairs(r.members) do local i=r.votes[p] if i then a[i]=a[i]+1 end end
 return a
end
local function names(r)
 local list={}
 for p in r.members do table.insert(list,p.DisplayName) end
 table.sort(list) return list
end
local function roomUI(r)
 local n=count(r)
 local counts=votes(r)
 for p in pairs(r.members) do
  if r.kind=="quick" then p:SetAttribute("TRQueue","wait") p:SetAttribute("TRDeadline",r.deadline) end
  remote:FireClient(p,"room",{door=r.door,squad=r.squad,names=names(r),private=r.kind=="friends",code=r.kind=="friends" and r.code or "",size=n,
   host=p==r.host,world=r.world,vote=r.votes[p] or 0,counts=counts,deadline=r.deadline})
 end
end
local function seatRoom(r,p)
 if not r.hall then
  local occupied={}
  for _,a in rooms do if a.hall then occupied[a.hall]=true end end
  local j=1 while occupied[j] do j+=1 end
  r.hall=j r.door=Vector3.new((j-1)*180,0,-1250)
  r.floor=Art.model(workspace,"RuangTunggu")
  r.floor.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
  local origin=CFrame.new(r.door)
  Art.box(r.floor,origin*CFrame.new(0,-1,0),52,2,34,0xD09A6C,true)
  for i=-1,1,2 do Art.box(r.floor,origin*CFrame.new(i*16,2.5,-12),15.5,5,6,0,true).Transparency=1 end
  for _,i in {-1,1} do
   Art.box(r.floor,origin*CFrame.new(i*26,9,0),1,18,34,0xFBD48C,true).Transparency=1
   Art.box(r.floor,origin*CFrame.new(0,9,i*17),52,18,1,0xFBD48C,true).Transparency=1
  end
 end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root then return end
 local i=(p:GetAttribute("TRSlot") or 1)-1
 local point=r.door+Vector3.new(((i+3)%6-3)*5,3.4,4+math.floor(i%12/6)*5)
 root.Anchored=true root.AssemblyLinearVelocity=Vector3.zero root.CFrame=CFrame.new(point)*CFrame.Angles(0,math.pi,0)
 root.Anchored=false p:SetAttribute("TRWaiting",true)
end
local function clearHall(r)
 if r.floor then r.floor:Destroy() r.floor=nil r.hall=nil end
end
local function clean(r)
 clearHall(r)
 if r.arena then r.arena.root:Destroy() r.arena=nil end
 if r.slot then used[r.slot]=nil end
 rooms[r.code]=nil
end
local function leave(p)
 local r=inside[p]
 if not r then return end
 r.members[p]=nil r.votes[p]=nil inside[p]=nil
 if r.byPlayer then Match.leave(r,p) end
 if p==r.host then r.host=next(r.members) end
 hub(p)
 if count(r)==0 then clean(r) elseif r.phase=="wait" then roomUI(r) end
end
local function makeRoom(p,isPrivate,w)
 local id
 repeat id=tostring(math.random(1000,9999)) until not rooms[id]
 local r={members={},host=p,code=id,kind=isPrivate and "friends" or "quick",
  phase="wait",deadline=now()+R.VoteSeconds,world=w or 1,votes={},remote=remote}
 rooms[id]=r return r
end
local function join(p,r,gate)
 if not r or r.phase~="wait" or count(r)>=R.Limit then notify(p,"Ruang tidak tersedia di server ini") return end
 rematches[p]=nil
 hub(p)
 r.members[p]=true inside[p]=r r.votes[p]=gate seatRoom(r,p)
 if count(r)>=R.Limit and r.kind=="quick" then r.deadline=math.min(r.deadline,now()+3) end
 roomUI(r)
end
local function quick(p,gate,squad)
 squad=squad==true
 for _,r in pairs(rooms) do
  if r.kind=="quick" and r.phase=="wait" and r.squad==squad and count(r)<R.Limit then join(p,r,gate) return end
 end
 local room=makeRoom(p,false,1) room.squad=squad join(p,room,gate)
end
local function closeRoom(r,reason)
 for p in pairs(r.members) do
  inside[p]=nil hub(p) remote:FireClient(p,"home",true)
  if reason then notify(p,reason) end
 end
 clean(r)
end
local function begin(r)
 if r.phase~="wait" or count(r)==0 then return end
 local slot=1
 while used[slot] do slot=slot+1 end
 for p in r.members do
  p:SetAttribute("TRWaiting",false)
  if r.kind=="quick" then p:SetAttribute("TRQueue","battle") end
 end
 clearHall(r)
 r.phase="building" used[slot]=true r.slot=slot
 local w=r.kind=="friends" and r.world or R.vote(votes(r))
 local center=Vector3.new((slot-1)*980,0,0)
 r.credit=credit
 Match.new(r,w,center,profiles,now())
end
local function finish(r,win)
 local mvp
 local high=0 local champion="" local ties=0
 for pl,unit in r.byPlayer do
  if unit.loot>high then high=unit.loot champion=unit.name ties=1 elseif unit.loot==high then ties+=1 end
 end
 for _,o in r.units do
  if not o.departed and (not mvp or o.points>mvp.points or
   (o.points==mvp.points and (o.damage>mvp.damage or (o.damage==mvp.damage and o.rank<mvp.rank)))) then mvp=o end
 end
 r.phase="end"
 local ticket=r.kind=="friends" and {world=r.world} or nil
 for p,f in pairs(r.byPlayer) do
  if r.members[p] then
   local victory=win~=nil and (win==f or (r.squad and f.team==win.team)) or false
   if victory then profiles[p].wins+=1 end
   p:SetAttribute("ServerWins",(p:GetAttribute("ServerWins") or 0)+(victory and 1 or 0))
   p:SetAttribute("ServerKO",(p:GetAttribute("ServerKO") or 0)+f.points)
   p:SetAttribute("ServerLoot",(p:GetAttribute("ServerLoot") or 0)+f.loot)
   local id=(r.roster[f.key].home-1)*3+r.roster[f.key].skin
   local gained=R.gain(profiles[p],id,f.points,f.loot,victory)
   changed[p]=true
   Street.finish(p)
   local prize=high>0 and f.loot==high and R.Jackpot or 0
   local bonus=prize+10+(victory and 20 or 0)
   credit(p,bonus)
   local xp=(victory and 100 or 0)+math.min(60,f.points*5+f.loot*3+math.floor(f.damage/90))+math.min(15,math.floor(f.seconds/12))
   local before=awardXP(p,xp)
   hub(p)
   inside[p]=nil
   rematches[p]=ticket
   remote:FireClient(p,"result",{ownHome=r.roster[f.key].home,winnerHome=r.roster[win and win.key or f.key].home,mvpHome=mvp and r.roster[mvp.key].home,winnerLook=win and r.roster[win.key].style or {},squad=r.squad,winner=win and (r.squad and "Squad "..win.team or win.name) or "Seri",won=victory,
    battleXP=profiles[p].battleXP,oldXP=before,matchXP=xp,healing=f.healing or 0,bonus=bonus,xpGain=gained,winnerLevel=r.roster[win and win.key or f.key].mastery,world=r.world,skin=r.roster[win and win.key or f.key].skin,points=f.points,private=ticket~=nil,
    accessory=r.roster[win and win.key or f.key].accessory,fx=r.roster[win and win.key or f.key].fx,
    prize=prize,collector=champion,ties=ties,most=high,loot=f.loot,mvp=mvp and mvp.name,mvpSkin=mvp and r.roster[mvp.key].skin,mvpHat=mvp and r.roster[mvp.key].accessory,isMVP=mvp==f,career=profiles[p].wins,mvpKO=mvp and mvp.points,mvpDamage=mvp and mvp.damage,damage=f.damage,ownSkin=r.roster[f.key].skin,draw=not win,rank=f.teamRank or f.rank,total=r.squad and 4 or #r.roster,seconds=f.seconds})
  end
 end
 clean(r)
end
local function handle(p,op,x)
 local r=inside[p]
 if op~="hello" and not ready[p] then notify(p,"Menunggu data pemain") return end
 if not r and (op=="redeem" or op=="wear" or op=="clubGift" or op=="wallet" or op=="saveStyle" or op=="loadStyle") then
  local l=limiters[p] if (l.shop or 0)>now() then return end
  l.shop=now()+(op=="wallet" and 3 or .28)
  Shop.request(p,op,x) return
 end
 if not r and p:GetAttribute("TRSocial") then
  if op=="lounge" then
   if p:GetAttribute("TinyVIP") then travel(p,-3) end
   return
  end
  if op=="pass" then
   local a=profiles[p]
   if R.index(x,#R.Pass) and x==a.passClaim+1 and a.seasonXP>=100*x then
    a.passClaim=x credit(p,R.Pass[x]) profile(p) Shop.milestone(p)
   end
   return
  end

 end
 if not r and (op=="street" or op=="showcase" or op=="visit" or op=="daily" or op=="claim" or op=="decorate" or op=="wave") then
  Street.handle(p,op,x) return
 end
 if p:GetAttribute("TRSocial") then
  if op=="quick" then quick(p,nil,x=="squad")
  elseif op=="friends" then hub(p) remote:FireClient(p,"friends")
  elseif op=="leave" then hub(p) remote:FireClient(p,"home",true)
  elseif op=="hello" then profile(p) remote:FireClient(p,"street") end
  return
 end
 if op=="introDone" and not r then
  if not profiles[p].introDone then profiles[p].introDone=true changed[p]=true end
  return
 end
 if op=="upgrade" or op=="auto" then
  local f=r and r.byPlayer and r.byPlayer[p]
  if r and (not f or f.lives>0) then return end
  local a=profiles[p]
  if op=="auto" then a.auto=not a.auto
  elseif x~=a.level or not D.upgrade(a) then notify(p,"Koin kurang atau level maksimum") return end
  changed[p]=true profile(p) return
 end
 if op=="surprise" then surprise(p) return end
 if op=="hello" then
  if ready[p] then profile(p) end
  if not r then remote:FireClient(p,"home",false)
  elseif r.phase=="wait" then roomUI(r)
  elseif r.byPlayer and r.byPlayer[p] and r.phase~="end" then Match.intro(r,p,r.byPlayer[p]) end
  return
 end
 if op=="toStreet" and r and (r.phase=="wait" or r.phase=="pick" or (r.byPlayer and r.byPlayer[p] and r.byPlayer[p].lives==0)) then leave(p) Street.handle(p,"street") return end
 if op=="leave" then rematches[p]=nil leave(p) remote:FireClient(p,"home",true) return end
 if op=="quick" and r and r.phase=="live" and r.kind=="quick" then
  local f=r.byPlayer[p]
  if f and f.lives<=0 then leave(p) Street.handle(p,"street") end
  return
 end
 if not r then
  if op=="prefs" and type(x)=="table" then
   local l=limiters[p]
   l.revision=(l.revision or 0)+1
   local revision=l.revision
   local a=R.profile(x)
   local approved=checkLook(p,a)
   if not profiles[p] or l.revision~=revision then return end
   local prev=profiles[p]
   a.coins=prev.coins a.level=prev.level a.auto=prev.auto a.book=prev.book a.rev=prev.rev a.introDone=prev.introDone
   a.mastery=prev.mastery a.house=prev.house a.wins=prev.wins a.battleXP=prev.battleXP a.seasonXP=prev.seasonXP a.passClaim=prev.passClaim
   for _,key in {"wear","owned","presets","gems","clubDay","walletReady","seq"} do a[key]=prev[key] end
   profiles[p]=a changed[p]=true p:SetAttribute("Exhibit",(a.world-1)*3+a.skins[a.world]) Street.refresh(p)
   if not approved then profile(p) notify(p,"Akses VIP belum terverifikasi") end
  elseif op=="rematch" and rematches[p] then
   local ticket=rematches[p]
   local room=rooms[ticket.code]
   if not room or room.ticket~=ticket or room.phase~="wait" then
    room=makeRoom(p,true,ticket.world)
    room.ticket=ticket ticket.code=room.code
   end
   join(p,room)
  elseif op=="quick" then quick(p,nil,x=="squad")
  elseif op=="create" and R.index(x,4) then join(p,makeRoom(p,true,x))
  elseif op=="join" and type(x)=="string" and #x==4 then
   local room=rooms[x]
   if room and room.kind=="friends" then join(p,room) else notify(p,"Kode tidak ada. Pastikan server kalian sama.") end
  end
  return
 end
 if r.phase=="wait" then
  if op=="wave" then p:SetAttribute("TRWave",now())
  elseif op=="vote" and R.index(x,4) then
   if r.kind=="quick" then r.votes[p]=x roomUI(r)
   elseif p==r.host then r.world=x roomUI(r) end
  elseif op=="start" and r.host==p and r.kind=="friends" then begin(r) end
 elseif r.phase=="pick" and (op=="chooseSkin" or op=="previewSkin") and type(x)=="table" and R.index(x.skin,3) and (x.home==nil or R.index(x.home,4)) and R.index(x.fire,6) and now()<=r.deadline then
  local f=r.byPlayer[p]
  if f and not f.locked then
   local item=r.roster[f.key]
   item.home=x.home or r.world
   item.skin=x.skin item.fire=x.fire
   if R.index(x.hat,#R.Accessories) and (x.hat~=5 or p:GetAttribute("TinyVIP")) then item.accessory=x.hat end
   f.locked=op=="chooseSkin"
  end
 elseif r.phase=="live" then Match.input(r,p,op,x,now()) end
end
local function dispatch(p,op,x)
 if not profiles[p] or type(op)~="string" or #op>16 then return end
 local l=limiters[p] local tm=now()
 l.credit=math.min(30,l.credit+(tm-l.time)*19) l.time=tm
 if l.credit<1 then return end l.credit=l.credit-1
 if op=="create" or op=="quick" or op=="join" or op=="rematch" then
  if tm<l.menu then notify(p,"Tunggu sebentar") return end l.menu=tm+1.1
 end
 local ok,err=pcall(handle,p,op,x)
 if not ok then
  warn("Tiny Royale",err)
  local r=inside[p]
  if r and r.phase=="building" then closeRoom(r,"Arena gagal dimuat. Coba lagi.") end
 end
end
Players.PlayerAdded:Connect(welcome)
for _,p in ipairs(Players:GetPlayers()) do welcome(p) end
Players.PlayerRemoving:Connect(function(p)
 Street.remove(p) rematches[p]=nil leave(p) save(p)
 profiles[p]=nil limiters[p]=nil ready[p]=nil changed[p]=nil
end)
game:BindToClose(function()
 if not store then return end
 local pending=0
 for _,p in ipairs(Players:GetPlayers()) do pending=pending+1 task.spawn(function() save(p) pending=pending-1 end) end
 local startTime=now()
 while pending>0 and now()-startTime<23 do task.wait(.1) end
end)
local function cycle(r,tm)
 if r.phase=="wait" then
  if r.kind=="quick" and tm>=r.deadline then begin(r)
  elseif tm>=(r.hallCheck or 0) then
   r.hallCheck=tm+.4
   for p in r.members do
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root and (root.Anchored or (root.Position-r.door).Magnitude>40) then seatRoom(r,p) end
   end
  end
 elseif r.phase=="pick" or r.phase=="ready" or r.phase=="live" then
  local done,winner=Match.step(r,tm) if done then finish(r,winner) end
 end
end
local nextT,nextSocial=0,0
Run.Heartbeat:Connect(function()
 local tm=now() if tm<nextT then return end nextT=tm+.032
 if tm>=nextSocial then
  nextSocial=tm+.18 Street.watch()
  for _,p in slots do
   if p:GetAttribute("TRSocial") and not inside[p] then
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root then
     local pos=root.Position
     local delta=(pos-R.Plaza)*Vector3.new(1,0,1)
     if delta.Magnitude<80 then
      for j,frame in R.GateFrames do
       local rel=frame:PointToObjectSpace(pos)
       if math.abs(rel.X)<6 and rel.Z>=-2.7 and rel.Z<4.25 and rel.Y<13 then quick(p,j) break end
      end
     end
    end
   end
  end
 end
 for _,r in pairs(rooms) do
  local ok,err=pcall(cycle,r,tm)
  if not ok then warn("Tiny Royale",err) closeRoom(r,"Ronde dihentikan. Coba lagi.") end
 end
end)
remote.OnServerEvent:Connect(dispatch)
remote.Parent=RS
