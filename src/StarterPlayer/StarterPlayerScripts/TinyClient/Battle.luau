local C=require(game.ReplicatedStorage.Tiny.Collection)
local Giants=require(script.Parent:WaitForChild("Giants"))
local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local R=require(RS:WaitForChild("Rules"))
local A=require(RS:WaitForChild("Art"))
local U=require(script.Parent:WaitForChild("UI"))
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local player=game.Players.LocalPlayer
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local Y=v(0,1,0)
local zero=v(0,0,0)
local HUD=require(script.Parent:WaitForChild("PopHUD"))
local Toy=require(script.Parent:WaitForChild("PopArt"))
local Controls=require(script.Parent:WaitForChild("PopControls"))
local Actors=require(script.Parent:WaitForChild("Actors"))
local Ride=require(script.Parent:WaitForChild("Ride"))
local B={}
local first=false
local state
local function now() return workspace:GetServerTimeNow() end
local function alive() return state and not state.out and now()>=state.info.starts end
local function rig()
 local ch=player.Character
 if not ch then return end
 return ch:FindFirstChild("HumanoidRootPart"),ch:FindFirstChildOfClass("Humanoid")
end
local function effectPart(m,c,size,col,shape)
 local p=A.part(m,"Pop",c,size,col,false,shape,Enum.Material.Neon)
 p.CastShadow=false return p
end
local function fx(p,col,count)
 if not state then return end
 for i=1,count do
  local a=i*2.4
  local rad=(.112+.105*math.random())*(count>9 and 2.07 or 1)
  local q=effectPart(state.effects,cf(p),v(rad,state.info.world==1 and rad*2 or state.info.world==4 and rad*1.62 or rad,rad),i%3==1 and U.paper or col,"ball")
  local dest=p+v(math.cos(a),math.random()*1.63-.541,math.sin(a))*(1+math.random()*(count>9 and 4 or 1.15))
  U.tween(q,.313,{Position=dest,Transparency=1}) Debris:AddItem(q,.36)
 end
end
local function burst(p,col,count,size)
 if not state or U.reduce then return end
 local face=cf(p)*workspace.CurrentCamera.CFrame.Rotation
 for i=1,count do
  local a=i*math.pi*2/count+.372
  local q=face*rot(0,0,a)
  local r=size*(i%2==0 and 1 or .61)
  local ray=effectPart(state.effects,q*cf(0,.16*r,0),v(.097*r,.622*r,.098*r),i%2==0 and 0xFFF9CD or col,"ball")
  local life=.128+math.min(.14,.05*r)
  U.tween(ray,life,{CFrame=q*cf(0,r,0),Size=v(.036,.178,.036),Transparency=1})
  Debris:AddItem(ray,life+.04)
 end
end
local function beam(a,b,col,own,id)
 local dist=(b-a).Magnitude if dist<.12 then return end
 local axis=CFrame.lookAt(a,b)
 local length=math.min(dist,own and 8 or 4)
 local speed=math.clamp(dist/620,.049,.139)
 local head=effectPart(state.effects,axis,v(id==3 and .48 or .24,id==3 and .48 or .24,id==2 and .85 or .46),0xFFFADC,"ball")
 local tail=effectPart(state.effects,axis*cf(0,0,-length*.5),v(id==3 and .216 or .098,id==3 and .216 or .098,length),col,"ball")
 tail.Transparency=.18
 local tip=axis*cf(0,0,-dist)
 U.tween(head,speed,{CFrame=tip,Transparency=.65})
 U.tween(tail,speed+.035,{CFrame=tip*cf(0,0,length*.5),Transparency=1})
 Debris:AddItem(head,speed+.01) Debris:AddItem(tail,speed+.05)
 if own and not U.reduce then
  local line=effectPart(state.effects,axis*cf(0,0,-dist*.5),v(.053,.053,dist),col)
  line.Transparency=.4 U.tween(line,.103,{Transparency=1}) Debris:AddItem(line,.125)
 end
end
local function makeGift(s,i,g)
 local m=A.model(s.effects,"Drop"..i)
 local color=g.kind==4 and 0x69FFB0 or s.world.hues[g.kind]
 local root=A.box(m,cf(),.1,.1,.1,color) root.Transparency=1 m.PrimaryPart=root
 if g.kind==4 then
  local case=game.ReplicatedStorage.Tiny.KedaiShapes.Tile:Clone()
  case.Size=v(2.87,2.14,1.24) case.CFrame=cf() case.Color=A.color(0xFFF2CF)
  case.Anchored=true case.CanCollide=false case.CanTouch=false case.CanQuery=false case.UsePartColor=true case.Parent=m
  A.box(m,cf(0,1.36,0),1.31,.21,.44,0x205852)
  for _,i in {-1,1} do
   A.box(m,cf(i*.55,1.19,0),.21,.42,.44,0x205852)
   A.box(m,cf(0,0,.64*i),1.46,.49,.16,0xE73840)
   A.box(m,cf(0,0,.65*i),.48,1.44,.16,0xE73840)
   A.box(m,cf(i*1.08,0,0),.21,2.17,1.27,0x36BD96)
  end
 else
  local item=A.item(m,s.info.world,g.kind)
  item:ScaleTo(1.34) item:PivotTo(cf())
  A.disc(m,cf(0,-1.31,0),1.06,.31,0x202D47)
  A.disc(m,cf(0,-1.15,0),.94,.11,color)
 end
 for _,part in m:GetDescendants() do if part:IsA("BasePart") then part.CastShadow=false end end
 m:PivotTo(cf(g.at))
 s.gifts[i]=m
end
local function lookSetup(s)
 if s.equip then s.equip:Destroy() end
 s.held=s.bag.slots[s.bag.slot]
 s.equip=Toy.toy(s.effects,s.info.world,s.held,true)
 C.weapon(s.equip,s.hero.style.weapon)
 s.equip:ScaleTo(.515)
 Actors.equip(s.hero,s.held)
 s.seed=s.equip.LightSeed
 s.pearl=s.equip.Pearl
 s.swap=now()
end
local function moveUp(s,rate)
 local r=rig()
 if not r then return end
 local vel=r.AssemblyLinearVelocity
 r.AssemblyLinearVelocity=v(vel.X,rate,vel.Z)
 if not U.reduce then s.kick=.118 end
end
local function slide()
 if not alive() then return end
 local s=state local tm=now()
 if s.riding or tm<s.lastSlide+1.19 then return end
 local root,hum=rig()
 if not root or not hum or hum.FloorMaterial==Enum.Material.Air then return end
 local dir=hum.MoveDirection
 if dir.Magnitude<.1 then dir=workspace.CurrentCamera.CFrame.LookVector end
 dir=v(dir.X,0,dir.Z) if dir.Magnitude<.021 then return end
 s.lastSlide=tm s.slideDir=dir.Unit s.call("slide")
 U.sfx("slide")
end
local function slot(n)
 if not alive() then return end
 if R.equip(state.bag,n) then state.call("slot",n) lookSetup(state)
 else if n==2 and state.bag.slots[2]==0 then U.note("Lewati item bercahaya untuk mengisi slot 2") end end
end
local function change() if alive() then slot(3-state.bag.slot) end end
local function reload() if alive() then state.call("reload") end end
local function requestExit(s)
 if s.out or now()<(s.confirm or 0) then s.call("leave") return end
 s.confirm=now()+2.1
 U.note(s.mobile and "Ketuk lagi untuk keluar" or s.pad and "Tekan bawah lagi untuk keluar" or "Tekan M lagi untuk keluar")
end
local function kindle(s,p,id,ko)
 local slot=s.info.roster[id]
 local index=slot and slot.fire or 6
 local palette=U.flames[index]
 if (workspace.CurrentCamera.CFrame.Position-p).Magnitude>135 then return end
 local anchor=effectPart(s.effects,cf(p+Y*.6),v(.1,.1,.1),palette[1],"ball")
 anchor.Name="Api"..palette[4] anchor.Transparency=1 anchor.CanQuery=false
 local d=U.reduce and 1.9 or ko and 4.2 or 3.4
 local gui=U.node("BillboardGui",anchor,{Size=UDim2.fromScale(d,d),MaxDistance=140,LightInfluence=0,AlwaysOnTop=false})
 local art=U.flame(gui,index)
 local life=U.reduce and .39 or 1.06
 if not U.reduce then
  art.AnchorPoint=Vector2.new(.5,.5) art.Position=UDim2.fromScale(.5,.5)
  art.Size=UDim2.fromScale(.2,.2)
  U.tween(art,.24,{Size=UDim2.fromScale(1,1)},true)
  U.tween(anchor,life,{Position=p+Y*3.5})
  local glow=U.node("PointLight",anchor,{Range=7,Brightness=1.7,Color=A.color(palette[2])})
  U.tween(glow,life,{Brightness=0})
  for j=1,7 do
   local angle=j*2.4
   local dot=effectPart(s.effects,cf(p),v(.12,.31,.12),palette[j%3+1],"ball")
   U.tween(dot,.78,{Position=p+v(math.sin(angle)*2,1.5+j*.46,math.cos(angle)*2),Transparency=1})
   Debris:AddItem(dot,.81)
  end
  task.delay(.57,function() if art.Parent then U.tween(art,.46,{Size=UDim2.fromScale(.01,.01),Rotation=14}) end end)
 end
 Debris:AddItem(anchor,life)
end
local function hud(s)
 local a=U.content
 local actions={
  slot=slot,reload=reload,change=change,slide=slide,layout=HUD.layout,
  compact=function() if not s.out then U.compact=not U.compact HUD.layout(s) end end,
  view=function()
   if s.out then return end
   first=not first s.first=first U.sfx("camera",first)
  end,
  ride=function()
   if alive() then s.call("ride") end
  end,
  exit=function() requestExit(s) end,
  peek=function(side)
   if s.zoom and not s.riding and not s.waiting and not s.out then s.peek=s.peek==side and 0 or side end
  end,
  zoom=function() s.zoom=not s.zoom end,
 }
 HUD.mount(s,actions)
 Controls.start(s,actions)
end
local function mood(s)
 local light=game:GetService("Lighting")
 local palette=({
  {14.4,0xFFF6DE,0xFFF7B9,.14},{11.2,0xE7FBFF,0xAAEFFF,.09},
  {15.7,0xFFECDC,0xFFCC88,.105},{16.1,0xFFF1D9,0xFFDA75,.16}
 })[s.info.world]
 local old={ClockTime=light.ClockTime,Ambient=light.Ambient,OutdoorAmbient=light.OutdoorAmbient,GlobalShadows=light.GlobalShadows,FogColor=light.FogColor}
 local bloom=light:FindFirstChildOfClass("BloomEffect")
 local was=bloom and bloom.Enabled
 if bloom then bloom.Enabled=false end
 light.ClockTime=palette[1] light.GlobalShadows=true
 light.Ambient=A.color(0x999AB0) light.OutdoorAmbient=A.color(0xAFB5CC)
 local tone=Instance.new("ColorCorrectionEffect")
 tone.Contrast=.055 tone.Saturation=.035 tone.Brightness=.024 tone.TintColor=A.color(palette[2]) tone.Parent=light
 local glow=Instance.new("BloomEffect")
 glow.Intensity=.09 glow.Size=16 glow.Threshold=1.27 glow.Parent=light
 local air=Instance.new("Atmosphere")
 air.Density=palette[4] air.Haze=.48 air.Color=A.color(s.world.sky) air.Parent=light
 s.restore=function()
  for k,val in old do light[k]=val end
  tone:Destroy() glow:Destroy() air:Destroy()
  if bloom then bloom.Enabled=was end
 end
 if U.reduce then return end
 local source=effectPart(s.effects,cf(s.info.pos),v(62,.2,62),palette[3])
 source.Transparency=1 s.motes=source
 local e=Instance.new("ParticleEmitter")
 e.Texture="rbxasset://textures/particles/sparkles_main.dds"
 e.Color=ColorSequence.new(A.color(palette[3])) e.Rate=6 e.Lifetime=NumberRange.new(2,4)
 e.Speed=NumberRange.new(1,3) e.SpreadAngle=Vector2.new(38,38)
 e.Size=NumberSequence.new(.23) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.48,.42),NumberSequenceKeypoint.new(1,1)})
 e.Parent=source
end
function B.stop()
 if not state then return end
 if state.restore then state.restore() end
 U.scene(0)
 Controls.stop(state)
 Ride.stop(state)
 state.hero.group:Destroy()
 if state.edges then state.edges:Destroy() end
 if state.equip and not state.equip.Parent then state.equip:Destroy() end
 if state.giant then for _,m in state.giant.items do m:Destroy() end end
 state.effects:Destroy() state=nil
 player.CameraMode=Enum.CameraMode.Classic
 UIS.MouseIconEnabled=true UIS.MouseBehavior=Enum.MouseBehavior.Default
 local _,hum=rig()
 if hum then hum.CameraOffset=zero hum.WalkSpeed=16 end
end
function B.begin(info,call,onSpectate,pref)
 B.stop() U.clear() U.fade.Visible=false U.scene(info.world)
 local s={pref=pref,info=info,onSpectate=onSpectate,world=R.Worlds[info.world],call=call,people={},gifts={},bag=R.inventory(),effects=A.model(workspace,"LocalCandy"),
  fire=false,zoom=false,kick=0,lastSlide=-100,jumped=false,boost=0,markUntil=0,flash=0,status="",statusUntil=0,nextFire=0}
 mood(s)
 s.rim=Instance.new('Highlight') s.rim.DepthMode=Enum.HighlightDepthMode.Occluded s.rim.FillTransparency=.88 s.rim.OutlineTransparency=.25 s.rim.Enabled=false s.rim.Parent=s.effects
 state=s s.first=first s.arrival=true
 s.hero=Actors.make(s,info.me) s.hero.p=info.pos
 s.query=RaycastParams.new()
 s.query.FilterType=Enum.RaycastFilterType.Exclude
 s.query.FilterDescendantsInstances={player.Character,s.effects}
 s.query.RespectCanCollide=true
 for i=1,48 do
  local q=effectPart(s.effects,cf(),v(1,27,.35),0xFF658C)
  q.Transparency=.715 s[i]=q
 end
 for i,drop in ipairs(info.gifts) do makeGift(s,i,drop) end
 hud(s) lookSetup(s) Giants.new(s)
 player.CameraMode=Enum.CameraMode.LockFirstPerson
 UIS.MouseIconEnabled=false
 local cam=workspace.CurrentCamera
 local _,hum=rig()
 cam.CameraType=Enum.CameraType.Custom if hum then cam.CameraSubject=hum end
 cam.CFrame=CFrame.lookAt(info.pos+Y*1.24,info.pos+Y*1.24+info.dir)
 cam.FieldOfView=78
 game:GetService("Lighting").FogColor=A.color(s.world.sky)
end
local function placeZone(s,radius)
 if s.lastRad and math.abs(radius-s.lastRad)<.19 then return end s.lastRad=radius
 for i=1,48 do
  local a=i*math.pi/24 local q=s[i]
  q.Size=v(2*radius*math.tan(math.pi/48)+.055,37,.226)
  q.CFrame=cf(s.info.origin+Y*17.4)*rot(0,a,0)*cf(0,0,radius)
 end
end
function B.gear(pref)
 if state then state.pref=pref HUD.gear(state,pref) end
end
local function clearDash(s)
 if s.dash then s.dash.model:Destroy() s.dash=nil end
end
local function drawDash(s,tm)
 local e=s.dash
 if not e then return end
 if tm>=e.untilTime then clearDash(s) return end
 if tm<e.nextFrame then return end
 e.nextFrame=tm+1/25
 local here=s.hero.p
 local nearest=math.huge
 for i,pos in e.points do
  if not pos then continue end
  local dist=(pos-here).Magnitude
  nearest=math.min(nearest,dist)
  if dist>92 then
   if e.icons[i] then e.icons[i]:Destroy() e.icons[i]=nil end
   continue
  end
  local egg=e.icons[i]
  if not egg then
   egg=A.model(e.model,"Ceplok")
   e.icons[i]=egg
   local y=A.ball(egg,cf(),3.55,4.24,3.55,0xFFA31C)
   y.Material=Enum.Material.SmoothPlastic egg.PrimaryPart=y
   A.ball(egg,cf(-.61,1.26,1.09),.78,.42,.47,0xFFFAD5)
   A.ball(egg,cf(0,-1.12,0),4.62,1.48,4.62,0xFFF8D9)
   if dist<75 then A.face(egg,cf(0,.14,1.57),1.37) end
   A.sprout(egg,cf(0,1.91,0),.74)
   for _,part in egg:GetChildren() do if part:IsA("BasePart") then part.CastShadow=false part.CanQuery=false end end
  end
  local a=tm-e.born
  local rise=U.reduce and 0 or (math.max(0,1-a*2.4)^2*13+.34*math.sin(tm*4+i))
  local look=workspace.CurrentCamera.CFrame.Position-pos
  egg:PivotTo(cf(pos+Y*rise)*rot(0,math.atan2(look.X,look.Z),U.reduce and 0 or .13*math.sin(tm*3+i)))
 end
 e.distance=nearest
end
function B.message(kind,x)
 local s=state if not s then return end
 local tm=now()
 if kind=="talent" then
  s.skill=R.Cast[x][4] s.skillUntil=tm+1.35
  U.accent(x)
  if s.third then burst(s.hero.p+Y,R.Cast[x][6],7,2.2) end
 elseif kind=="dashStart" then
  clearDash(s)
  s.dash={model=A.model(s.effects,"Pesta Ceplok"),points=x.points,untilTime=x.untilTime,born=tm,nextFrame=0,icons={},count=0}
  if not s.out then U.cue(1.24,.21) end
 elseif kind=="dashEnd" then clearDash(s)
 elseif kind=="dashPick" then
  local e=s.dash
  if not e then return end
  e.points[x.i]=false
  if e.icons[x.i] then e.icons[x.i]:Destroy() e.icons[x.i]=nil end
  local win=x.count%3==0
  if (s.hero.p-x.p).Magnitude<86 then burst(x.p,U.gold,win and 15 or 8,win and 4.8 or 3) end
  if x.key==s.info.me then
   e.count=x.count
   U.cue(win and 1.86 or 1.1+x.count%3*.22,.29)
   s.status=win and "TRIPEL!   Turbo + pemulihan" or "Ceplok  "..x.count%3 .." / 3   •   Turbo!"
   s.statusUntil=tm+1.12
   if win then fx(x.p,U.gold,U.reduce and 1 or 13) end
  end
 elseif kind=="snap" then
  s.data=x s.bag=x.bag or x.b s.boost=x.boost
  HUD.score(s,x)
  local me=x.u[s.info.me]
  if not s.out then
   local waiting=me[3]<=0 and (me[11] or 0)>0
   s.shield=me[12] or 0
   if waiting and not s.waiting then
    Controls.clear(s)
    s.waiting=me[11] s.edges.Visible=false
    s.hero.group.Parent=nil s.equip.Parent=nil
    s.hud.Visible=false s.returnCard.Visible=true
   elseif s.waiting and not waiting then
    s.waiting=nil s.hud.Visible=true s.returnCard.Visible=false
    s.hero.group.Parent=s.third and s.effects or nil s.equip.Parent=s.effects
    s.nextFire=0 s.lastSlide=-100 s.lastLife=nil s.statusUntil=0
    s.arrival=true s.pace=nil s.kick=0 s.followDist=nil s.nearGift=nil U.sfx("ready")
   end
  end
  if me[3]<=0 and not s.waiting and not s.out then
   s.out=true s.edges.Visible=false
   Controls.stop(s) Ride.stop(s) s.hero.group:Destroy()
   s.equip:Destroy() s.equip=nil
   if s.onSpectate then s.onSpectate() end
   U.notice.Text=""
   HUD.spectator(s,x,me)
   player.CameraMode=Enum.CameraMode.Classic UIS.MouseIconEnabled=true UIS.MouseBehavior=Enum.MouseBehavior.Default
  end
  if not s.out then
   if s.held~=s.bag.slots[s.bag.slot] then lookSetup(s) end
   if (me[7]==true)~=(s.riding==true) then
    s.riding=me[7] U.sfx("ride")
    s.status=s.riding and Ride.names[s.info.world] or "Turun"
    s.statusUntil=tm+.87
   end
   s.hero.carry=me[8]
   HUD.snapshot(s,x,me)
  end
  placeZone(s,x.radius)
  for i,u in ipairs(x.u) do
   if i~=s.info.me then
    if u[3]<=0 then
     if s.people[i] then s.people[i].group:Destroy() s.people[i]=nil end
    else
     if not s.people[i] then kindle(s,u[1],i,false) end
     Actors.snap(s,i,u,tm)
    end
   end
  end
 elseif kind=="trail" then
  local own=x.id==s.info.me
  local src=x.a
  local who=own and s.hero or s.people[x.id]
  if own and s.equip then
   src=s.third and s.hero.hand.LightSeed.Position or s.zoom and (workspace.CurrentCamera.CFrame*cf(.18,-.28,-1.6)).Position or s.seed.Position
  elseif not own and who and who.hand then
   who.rig.pop=tm src=who.hand.LightSeed.Position
  end
  local color=s.world.hues[x.kind]
  if not own and math.min((src-s.hero.p).Magnitude,(x.b-s.hero.p).Magnitude)>135 then return end
  beam(src,x.b,color,own,x.kind)
  if x.touch then
   fx(x.b,color,U.reduce and 1 or 5)
   if own then burst(x.b,color,3+x.kind*2,.67+x.kind*.32) end
  elseif own and (x.b-x.a).Magnitude<R.Spells[x.kind].reach-.05 then
   fx(x.b,color,U.reduce and 1 or 3)
  end
 elseif kind=="hit" then
  s.chain=(tm-(s.struck or 0)<1.06 and s.chain+1 or 1)
  s.struck=tm s.finish=x.ko
  HUD.damage(s,x)
  if x.ko then s.hero.rig.joy=tm burst(x.p,U.gold,8,2.28) end
  s.mark.Text=x.ko and "KO!" or s.chain>=3 and ("×"..s.chain) or tostring(x.amount)
  s.mark.TextColor3=A.color(x.ko and U.gold or U.white)
  s.markUntil=tm+(x.ko and .65 or .29)
  if not U.reduce then
   s.mark.Position=UDim2.fromOffset(658,341)
   U.tween(s.mark,.235,{Position=UDim2.fromOffset(658,307)})
  end
  U.sfx(x.ko and "ko" or "hit",s.chain)
 elseif kind=="ouch" then s.flash=tm+.184 s.damageAt=tm s.hero.rig.hurt=tm U.sfx("hurt")
 elseif kind=="pop" then
  if x.who==s.info.me and x.source>0 then s.focus=x.source end
  local killer=s.info.roster[x.source]
  local style=killer and killer.style
  if style and (style.ko or style.weapon==3) and not U.reduce and (s.hero.p-x.p).Magnitude<85 then
   local color=style.ko and C.items[style.ko].tint or 0xF93820
   burst(x.p+Y*1.2,color,13,3.4)
   fx(x.p+Y,color,9)
   fx(x.p+Y,style.ko==6 and 0x78EDFF or 0xFFBE3D,5)
  end
  HUD.pop(s,x)
  kindle(s,x.p,x.who,true)
 elseif kind=="route" then
  s.status=x.msg s.statusUntil=tm+2.16 U.sfx("pickup")
  fx(x.p+Y*.77,s.info.world==2 and 0x65EFFF or U.mint,U.reduce and 2 or 13)
 elseif kind=="pickup" then
  local g=s.info.gifts[x.key] g.ready=x.untilTime
  if s.gifts[x.key] then s.gifts[x.key]:Destroy() s.gifts[x.key]=nil end
  if x.taker==s.info.me then s.status=x.kind==4 and "+ HP" or s.world.items[x.kind].."  ·  Slot 2" s.statusUntil=tm+1.442 U.sfx("pickup") end
 elseif kind=="jumpPad" then
  if x=="lift" then moveUp(s,94) else s.boost=tm+2.45 end
  s.status=x=="lift" and "Lompat tinggi!" or "Laju +"
  s.statusUntil=tm+1 U.sfx("jump")
 end
end
local function spectate(s,dt)
 local n=#s.info.roster
 local idx=s.focus or 1
 for _=1,n do
  local a=s.people[idx]
  if a then
   s.focus=idx
   local cam=workspace.CurrentCamera
   cam.CameraType=Enum.CameraType.Scriptable
   local aim=a.p+Y*1.2
   local wanted=-a.dir*10+Y*4.3
   if s.watchId==idx and s.watchArm and not U.reduce then
    wanted=s.watchArm:Lerp(wanted,1-math.exp(-dt*12))
   end
   s.watchArm=wanted s.watchId=idx
   local block=workspace:Spherecast(aim,.56,wanted,s.query)
   local eye=aim+wanted.Unit*(block and math.max(.15,block.Distance-.3) or wanted.Magnitude)
   cam.CFrame=CFrame.lookAt(eye,aim+a.dir*2) cam.FieldOfView=70
   cam.Focus=cf(a.p)
   s.watching.Text="Menonton  "..s.info.roster[idx].name
   s.remaining.Text=s.timer.Text.."    •    "..s.data.left.." tersisa"
   return
  end
  idx=idx%n+1
 end
end
function B.render(dt)
 local s=state if not s then return end
 local tm=now()
 local alpha=1-math.exp(-16*dt)
 local m=U.reduce and 0 or tm
 local timeLeft=math.max(0,math.ceil(s.info.ends-tm))
 local waitFor=math.ceil(s.info.starts-tm)
 Actors.others(s,dt,tm) Giants.draw(s,tm)
 drawDash(s,tm)
 if not s.giftUpdate or tm-s.giftUpdate>.057 then
  s.giftUpdate=tm
  local closest=13 s.nearGift=nil s.rim.Enabled=false
  if s.motes then s.motes.Position=s.hero.p-Y*2 end
  local cam=workspace.CurrentCamera
  if not s.promptQuery then
   s.promptQuery=RaycastParams.new()
   s.promptQuery.FilterDescendantsInstances={player.Character,s.effects}
  end
  local peek=workspace:Raycast(cam.CFrame.Position,cam.CFrame.LookVector*54,s.promptQuery)
  s.nearSeed=peek and peek.Instance:GetAttribute("TinySeed")
  for i,drop in ipairs(s.info.gifts) do
   if not s.gifts[i] and tm>=drop.ready then makeGift(s,i,drop) end
   if s.gifts[i] and (workspace.CurrentCamera.CFrame.Position-drop.at).Magnitude<78 then
    local d=(drop.at-s.hero.p).Magnitude
    if d<closest and (drop.kind~=4 or (s.lastLife or R.Health)<R.Health) then closest=d s.nearGift=drop.kind s.rim.Adornee=s.gifts[i] s.rim.Enabled=true s.rim.OutlineColor=A.color(drop.kind==4 and 0x6EFFAD or 0xFFDA5B) end
    s.gifts[i]:PivotTo(cf(drop.at+Y*(.134*math.sin(m*2+i)))*rot(0,m*.77+i,0))
   end
  end
 end
 s.timer.Text=string.format("%d:%02d",math.floor(timeLeft/60),timeLeft%60)
 if s.waiting then
  s.lifeLine.Size=UDim2.fromOffset(350*math.clamp((s.waiting-tm)/3,0,1),7)
  s.returnText.Text="Kembali dalam "..math.max(1,math.ceil(s.waiting-tm)).." dtk"
  return
 end
 if s.out then
  spectate(s,dt) return
 end
 local root,hum=rig()
 if not root or not hum then return end
 local loc=root.Position-s.info.origin
 local rad=s.data and s.data.radius or 255
 local dist=v(loc.X,0,loc.Z).Magnitude
 local cam=workspace.CurrentCamera
 Controls.drag(s,cam)
 local sliding=not s.riding and tm-s.lastSlide<(s.info.world==2 and .733 or .526)
 if waitFor>0 then
   s.count.Text=s.world.name.."   "..math.min(5,waitFor)
   s.alert.Text=U.compact and "" or s.mobile and "Tahan & geser  •  Ketuk fokus" or s.pad and "RT  Pop    •    LT  Fokus" or "F  Pop    •    Z  Fokus"
 elseif dist>rad then
  s.count.Text=""
  local p=cam.CFrame:VectorToObjectSpace(-v(loc.X,0,loc.Z))
  local k=p.Z>math.abs(p.X) and "Balik arah" or math.abs(p.X)>-p.Z and (p.X>0 and "Ke kanan  >" or "<  Ke kiri") or "Maju"
  s.alert.Text="Di luar zona!   "..k.."    "..math.ceil(dist-rad).." stud"
 else
  s.count.Text=""
  s.alert.Text=tm<s.statusUntil and s.status or (s.hero.carry and "Antar nasi ke kasir" or rad-dist<18 and "Zona mendekat!" or "")
 end
 local boosted=s.boost>tm
 s.canPeek=s.zoom and not s.riding and not sliding and waitFor<=0
 if not s.canPeek then s.peek=0 end
 local sprint=not s.zoom and (s.mobile or s.sprint)
 Ride.steer(s,dt,root,hum,boosted)
 local pace=waitFor>0 and 0 or s.riding and (boosted and 54 or 42) or sliding and 33 or s.zoom and R.ScopeSpeed or boosted and 39 or sprint and 31 or 22
 local wet=s.data and tm<(s.data.soaked or 0)
 if wet then pace*=.56 end
 if pace==0 or sliding or s.riding or wet then s.pace=pace
 else
  local last=s.pace or pace
  s.pace=last+(pace-last)*(1-math.exp(-dt*(pace>last and 17 or 24)))
 end
 hum.WalkSpeed=s.pace
 if hum.FloorMaterial~=Enum.Material.Air then s.jumped=false s.ground=tm end
 if sliding and waitFor<=0 then
  local vel=root.AssemblyLinearVelocity
  root.AssemblyLinearVelocity=s.slideDir*(47-21*math.clamp((tm-s.lastSlide)/(s.info.world==2 and .733 or .526),0,1))*(wet and .56 or 1)+Y*vel.Y
 end
 hum.CameraOffset=hum.CameraOffset:Lerp(v(0,sliding and -.91 or -.142,0),alpha)
 local move=hum.MoveDirection.Magnitude
 if s.falling and hum.FloorMaterial~=Enum.Material.Air then
  if not U.reduce and not s.riding and s.third then fx(s.hero.p-Y*2.66,s.world.sky,4) end
  s.falling=false
 elseif root.AssemblyLinearVelocity.Y< -17 then s.falling=true end
 U.walk(s.hero.rig,tm,move*hum.WalkSpeed,waitFor<=0 and not sliding and not s.riding and hum.FloorMaterial~=Enum.Material.Air)
 local jump=math.clamp(root.AssemblyLinearVelocity.Y/91,-.7,.7)
 -- Auto vault over a low, narrow obstacle while sprinting.
 if move>.4 and sprint and not sliding and tm>(s.vaultAt or 0) and waitFor<=0 and hum.FloorMaterial~=Enum.Material.Air then
  s.vaultAt=tm+.098
  local delta=hum.MoveDirection*3.115
  local query=RaycastParams.new()
  query.FilterType=Enum.RaycastFilterType.Exclude
  query.FilterDescendantsInstances={player.Character,s.effects}
  query.RespectCanCollide=true
  local near=workspace:Raycast(root.Position-Y*1.248,delta,query)
  if near and math.abs(near.Normal.Y)<.34 and not workspace:Raycast(root.Position+Y*1.43,delta*1.35,query) then
   moveUp(s,43) s.vaultAt=tm+.52
  end
 end
 local targetFov=s.zoom and 42 or U.reduce and 75 or sliding and 84 or sprint and move>.1 and 80 or 75
 cam.FieldOfView=cam.FieldOfView+(targetFov-cam.FieldOfView)*(1-math.exp(-dt*(s.zoom and 19 or 12)))
 Actors.follow(s,root,hum,cam,dt,tm)
 -- On touch, the rig can face a different way from the scope.
 local facing=s.hero.dir
 if s.peekSent~=s.peek or (s.peek~=0 and tm>=s.peekSync and facing:Dot(s.peekFacing)<.999) then
  s.call("peek",s.peek==0 and 0 or {side=s.peek,facing=facing})
  s.peekSent=s.peek s.peekFacing=facing s.peekSync=tm+.13
 end
 if s.arrival and waitFor<=0 then
  s.arrival=false
  if s.third then kindle(s,s.hero.p+cam.CFrame.RightVector*2.3,s.info.me,false)
  else
   local icon=U.frame(s.health,475,-9,64,64)
   U.flame(icon,s.info.roster[s.info.me].fire or 6)
   Debris:AddItem(icon,.85)
  end
 end
 local bob=s.riding and 0 or move*math.sin(14*m)
 if not U.reduce then
  local age=R.surge(tm-s.info.starts,s.info.world,s.info.big)
  if age>=0 and age<1.32 then
   local strength=(1-age/1.32)^2
   cam.CFrame=cam.CFrame*cf(0,.24*strength*math.sin(age*27),0)*rot(0,0,.023*strength*math.sin(age*18))
  end
 end
 if not U.reduce then cam.CFrame=cam.CFrame*cf(0,bob*.023,0)*rot(0,0,sliding and -.056 or .009*bob) end
 s.kick*=math.exp(-dt*18)
 local fill=s.bag.refill-tm
 if s.zoom and not s.soundFocus then U.sfx("focus") end
 s.soundFocus=s.zoom
 if fill>0 and not s.loading then U.sfx("empty") s.loading=s.held
 elseif fill<=0 and s.loading then
  if s.loading==s.held and s.bag.energy[s.bag.slot]>0 then U.sfx("ready") end
  s.loading=nil
 end
 local charging=fill>0 and math.sin(math.clamp(fill/R.Spells[s.held].fill,0,1)*math.pi) or 0
 local swap=math.max(0,1-(tm-s.swap)*5)
 local ox=s.zoom and .59 or s.mobile and .68 or .784
 local oy=s.zoom and -.55 or -.748
 local phase=U.reduce and 0 or 1
 local kick=s.kick*phase
 local sway=phase*(move*.045*math.cos(m*7)+.012*math.sin(m*2.6))
 local lift=phase*(.037*bob-.133*jump-.416*charging-.75*swap+.051*s.kick)
 local depth=(s.zoom and -2.25 or -2.27)-math.min(1,s.viewBlend or 0)*.56
 s.equip:PivotTo(cam.CFrame*cf(ox+sway,oy+lift,depth+.179*kick-.13*charging)*rot(.206+.127*kick,math.pi+.336,phase*(-.09-.806*charging+.04*kick)))
 s.pearl.Transparency=fill>0 and .65 or .03
 if (s.shield or 0)>tm and s.alert.Text=="" then s.alert.Text="Terlindung  •  "..math.ceil(s.shield-tm).." dtk" end
 if tm<(s.skillUntil or 0) and s.alert.Text=="" then s.alert.Text=s.skill.."!"
 elseif s.dash and (s.dash.distance or math.huge)<math.huge and s.alert.Text=="" and (not U.compact or tm-s.dash.born<2) then
  local e=s.dash
  s.alert.Text=tm-e.born<2.6 and "Pesta Ceplok!   3 telur = pulih" or ("Telur  "..e.count%3 .."/3   •   "..math.ceil(e.distance).." stud   •   "..math.ceil(e.untilTime-tm).." dtk")
 elseif s.nearSeed and not U.compact and s.alert.Text=="" then s.alert.Text="Pecahkan benih"
 elseif s.nearGift and not U.compact and s.alert.Text=="" then
  s.alert.Text="Dekati  •  "..(s.nearGift==4 and "Pulihkan HP" or s.world.items[s.nearGift])
 end
 if s.giant and s.giant.alert.Visible and dist<=rad then s.alert.Text="" end
 HUD.draw(s,tm,fill)
 if waitFor<=0 and (s.fire or (s.pending or 0)>tm) and tm>=s.nextFire and fill<=0 and s.bag.energy[s.bag.slot]>0 then
  s.pending=nil
  s.nextFire=tm+R.Spells[s.held].rate+.003 s.kick=s.held==2 and .65 or s.held==3 and 1.27 or 1
  local aim=Actors.direction(s,cam)
  s.call("cast",s.peek==0 and aim or {dir=aim,facing=facing,reach=s.peekOffset.Magnitude})
  s.hero.rig.pop=tm
  if not U.reduce and not s.zoom then
   local seed=s.third and s.hero.hand.LightSeed or s.seed
   local color=s.world.hues[s.held]
   local r=s.third and .57 or .227
   local flare=effectPart(s.effects,seed.CFrame,v(r,r,r),0xFFFAE6,"ball")
   U.tween(flare,.097,{Size=v(r*2,r*2,r*2),Color=A.color(color),Transparency=1,Position=seed.Position+cam.CFrame.LookVector*.47})
   Debris:AddItem(flare,.125) burst(seed.Position,color,8,r*1.95)
   local tip=seed.Position+cam.CFrame.LookVector*r
   for j=-1,1,2 do
    local slash=effectPart(s.effects,cf(tip)*cam.CFrame.Rotation*rot(0,0,j*.7),v(r*.29,r*2.76,r*.23),j==1 and 0xFFEF99 or color,"ball")
    U.tween(slash,.087,{Size=v(.026,r*3.7,.026),Transparency=1})
    Debris:AddItem(slash,.11)
   end
  end
  U.sfx("cast",s.held,s.info.world)
 end
end
UIS.JumpRequest:Connect(function()
 if not alive() then return end
 local s=state local tm=now()
 local root,hum=rig() if not root or not hum then return end
 if hum.FloorMaterial==Enum.Material.Air and not s.jumped and tm-(s.ground or tm)>.15 and tm-(s.jumpRequest or 0)>.108 then
  s.jumped=true moveUp(s,53) U.sfx("jump")
 end
 s.jumpRequest=tm
end)
return B
