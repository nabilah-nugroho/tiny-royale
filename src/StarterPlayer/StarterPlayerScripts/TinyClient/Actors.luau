-- Shared rendering for other players, bots and the local hero.
local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local R=require(RS:WaitForChild("Rules"))
local A=require(RS:WaitForChild("Art"))
local Puppet=require(script.Parent:WaitForChild("Puppet"))
local Ride=require(script.Parent:WaitForChild("Ride"))
local Toy=require(script.Parent:WaitForChild("PopArt"))
local U=require(script.Parent:WaitForChild("UI"))
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local y=Vector3.yAxis
local C=require(game.ReplicatedStorage.Tiny.Collection)
local H={}
function H.make(s,i)
 local unit=s.info.roster[i]
 local w=unit.home or s.info.world
 local folder=Instance.new("Folder")
 folder.Name=i==s.info.me and "MyMini" or "Mini"..i
 local body=A.figure(folder,w,unit.skin)
 local size=body:GetExtentsSize().Y
 local look=unit.style or {}
 C.paint(body,w,unit.skin,look)
 if not look.hat then A.dress(body,w,unit.skin,unit.accessory) end
 body:ScaleTo(R.HeroHeight/size)
 local t={style=look,ally=unit.team~=nil and s.info.roster[s.info.me].team==unit.team,body=body,rig=Puppet.rig(body),group=folder,fx={},w=s.info.world,dir=s.info.dir,speed=0,dy=0,slide=0}
 Puppet.style(t.rig,(w-1)*3+unit.skin,unit.mastery)
 t.arms={}
 for _,i in {-1,1} do
  local upper=body[i==1 and "ArmR" or "ArmL"]
  local c=w==1 and 0xFFC097 or A.skin(w,unit.skin)
  t.arms[i]={shoulder=upper.Position,upper=upper,fore=A.ball(folder,cf(),.57,1,.57,c,"Forearm"),
   palm=A.ball(folder,cf(),.742,.69,.728,c,"Palm"),thumb=A.ball(folder,cf(),.305,.451,.362,c,"Thumb"),
   band=A.disc(folder,cf(),.357,.187,0xFFBA2B)}
 end
 t.sparks={}
 if not U.reduce then
  for j=1,(unit.fx>1 and 1 or 3) do
   local b=U.node("BillboardGui",body,{Name="ApiRasa",Adornee=body.PrimaryPart,MaxDistance=68,LightInfluence=0,AlwaysOnTop=false,Size=UDim2.fromScale(.8,.8)})
   t.sparks[j]={b,U.spark(b,unit.fire or 6)}
  end
 end
 if unit.fx>1 then
  for j=1,4 do t.fx[j]=A.aura(folder,unit.fx,j) end
 end
 if i~=s.info.me and not unit.bot and unit.tier then
  local own=i==s.info.me
  local tag=U.node("BillboardGui",body,{Name="JejakJuara",Adornee=body.PrimaryPart,
   Size=UDim2.fromOffset(100,24),StudsOffsetWorldSpace=v(0,body:GetExtentsSize().Y+(own and .61 or 1.1),0),
   SizeOffset=own and Vector2.zero or Vector2.new(0,1.25),MaxDistance=94,LightInfluence=0,AlwaysOnTop=false})
  U.rankPin(tag,unit.tier,2,true)
  t.pin=tag
 end
 if i~=s.info.me then
  local gui=U.node("BillboardGui",body,{Adornee=body.PrimaryPart,Size=UDim2.fromOffset(122,37),
   StudsOffsetWorldSpace=v(0,body:GetExtentsSize().Y+1.1,0),MaxDistance=106,AlwaysOnTop=false})
  U.text(gui,(t.ally and "◆ " or look.club and "★ " or unit.bot and "• " or "")..unit.name,0,0,122,22,15,t.ally and 0x78F2FF or U.white,nil,1.86)
  local rack=U.frame(gui,24,25,74,7,0x17234D,4)
  t.bar=U.frame(rack,1,1,72,5,0xFF795F,3)
 end
 folder.Parent=s.effects
 return t
end
function H.equip(t,id)
 if t.held==id then return end
 if t.hand then t.hand:Destroy() end
 t.held=id t.hand=Toy.toy(t.group,t.w,id)
 C.weapon(t.hand,t.style.weapon) t.hand:ScaleTo(.98)
end
function H.snap(s,i,u,tm)
 local t=s.people[i] or H.make(s,i)
 s.people[i]=t
 if t.target then
  local vel=(u[1]-t.target)/math.clamp(tm-t.stamp,.055,.29)
  t.speed=math.min(52,v(vel.X,0,vel.Z).Magnitude) t.dy=vel.Y
  if u[3]<t.hp then t.rig.hurt=tm end
  if u[4]>t.points then t.rig.joy=tm end
 else
  t.p=u[1] t.dir=u[2]
 end
 t.peekTarget=(u[13] or Vector3.zero)*.56
 t.shield=u[12] or 0
 t.bar.BackgroundColor3=A.color(t.shield>tm and 0x80E9FF or 0xFF7964)
 t.target=u[1] t.face=u[2] t.stamp=tm t.hp=u[3] t.points=u[4] t.slide=u[6] t.riding=u[7] t.carry=u[8] t.refill=u[9]
 t.bar.Size=UDim2.fromOffset(72*u[3]/R.Health,5)
 H.equip(t,u[5])
end
local function render(t,dt,tm,turn)
 local m=U.reduce and 0 or tm
 local start=t.p-y*2.973
 if t.peek then
  start+=t.peek*.48
 end
 local base=CFrame.lookAt(start,start-t.dir)
 if t.peek then base*=rot(0,0,t.peek:Dot(t.dir:Cross(y))*.20) end
 local lean=U.reduce and 0 or turn
 if t.riding then
  if not t.ride then
   t.ride=Ride.make(t.group,t.w)
   if U.reduce then
    for _,o in t.ride:GetDescendants() do if o:IsA("Trail") then o.Enabled=false end end
   end
  end
  local tilt=math.min(1,t.speed/28)
  base=base*cf(0,.049*math.sin(m*7),0)*rot(.038*tilt,0,lean*.21)
  t.ride:PivotTo(base)
  if t.w==4 then
   for _,i in {-1,1,2} do
    local stroke=math.sin(m*8)*tilt
    t.ride["Oar"..i]:PivotTo(base*cf(2.03*i,1.46,.44*stroke)*rot(-.57*stroke,0,i*.6))
   end
  end
  base*=cf(0,1.23,0)
 elseif t.ride then
  t.ride:Destroy() t.ride=nil
 end
 t.rig.riding=t.riding
 if tm-t.slide<.51 and not t.riding then base*=rot(.48,0,-.22) end
 local q=Puppet.pose(t.rig,base,dt,tm,t.speed,t.dy,turn,U.reduce)
 if t.carry then
  if not t.rice then
   t.rice=A.model(t.group,"Bungkus")
   t.rice.PrimaryPart=A.ball(t.rice,cf(),1.364,1.161,1.36,0xFFF0CB)
   A.sprout(t.rice,cf(0,.628,0),.65)
  end
  t.rice:PivotTo(q*cf(1.817,1.694,.931))
 elseif t.rice then t.rice:Destroy() t.rice=nil end
 local pop=math.max(0,1-(tm-(t.rig.pop or 0))*5)
 local motion=math.min(1,t.speed/22)*math.sin(t.rig.step)
 local fill=t.refill and math.clamp(t.refill-tm,0,1) or 0
 local reload=math.sin(fill*math.pi)
 local held=q*cf(-.424,1.942+.091*motion+.16*pop-.41*reload,2.17-.31*pop-.17*reload)*rot(-.255*pop-.052,.079+.28*reload,-.071+.049*motion-.64*reload)
 t.hand:PivotTo(held)
 for i,arm in pairs(t.arms) do
  local shoulder=q:PointToWorldSpace(arm.shoulder+v(0,.27,0))
  local elbow=q:PointToWorldSpace(v(i*1.73,1.39+.124*motion,1.17))
  local target=held:PointToWorldSpace(v(i*.456,-.233,i==1 and .326 or -.278))
  local function segment(part,a,b,width)
   part.Size=v(width,(a-b).Magnitude+.365,width)
   part.CFrame=CFrame.lookAt((a+b)*.5,b)*rot(-math.pi/2,0,0)
  end
  segment(arm.upper,shoulder,elbow,.615)
  segment(arm.fore,elbow,target,.56)
  arm.palm.CFrame=cf(target)*held.Rotation
  arm.thumb.CFrame=arm.palm.CFrame*cf(.098*i,.221,-.132)*rot(.24,0,-.36*i)
  arm.band.CFrame=CFrame.lookAt(target:Lerp(elbow,.29),target)*rot(0,math.pi/2,0)
 end
 if (workspace.CurrentCamera.CFrame.Position-t.p).Magnitude<71 then
  for n,k in t.sparks do
   local phase=m*1.74+n*2.094
   local cycle=(m*.47+n/3)%1
   local scale=.34+.61*math.sin(math.pi*cycle)
   k[1].Size=UDim2.fromScale(scale,scale)
   local right=workspace.CurrentCamera.CFrame.RightVector
   local side=n%2==0 and -1 or 1
   local lateral=2.32+.32*math.cos(phase)
   k[1].StudsOffsetWorldSpace=right*side*lateral+y*(.01+cycle*3.59)
   k[2].Rotation=math.sin(phase)*27+((t.shield or 0)>tm and m*132 or 0)
  end
 end
 for n,k in ipairs(t.fx) do
  local ang=n*1.571+m
  A.float(k,q*v(2.59*math.cos(ang),.32+n*1.064+.215*math.sin(ang),2.59*math.sin(ang)),ang*.62)
 end
end
function H.others(s,dt,tm)
 for _,t in pairs(s.people) do
  if (s.info.origin-t.p).Magnitude>600 then continue end
  local alpha=1-math.exp(-dt*24)
  local look=t.dir:Lerp(t.face,alpha)
  local turn=t.dir:Cross(t.face).Y
  t.dir=look.Magnitude>.048 and look.Unit or t.face
  t.p=t.p:Lerp(t.target,alpha)
  t.peek=(t.peek or Vector3.zero):Lerp(t.peekTarget or Vector3.zero,alpha)
  -- Distant characters update less often on small screens.
  local distance=(workspace.CurrentCamera.CFrame.Position-t.p).Magnitude
  t.dt=(t.dt or 0)+dt
  if distance<72 or t.dt>=(distance<139 and .032 or .066) then
   render(t,t.dt,tm,turn) t.dt=0
  end
 end
end
function H.follow(s,root,hum,cam,dt,tm)
 local t=s.hero
 t.p=tm<s.info.starts and s.info.pos or R.center(root,hum) t.riding=s.riding t.slide=s.lastSlide t.refill=s.bag.refill
 local vel=root.AssemblyLinearVelocity
 t.speed=v(vel.X,0,vel.Z).Magnitude t.dy=vel.Y
 local origin=R.eye(t.p,s.riding)
 local facing=cam.CFrame.Rotation
 local front=facing.LookVector
 local flat=v(front.X,0,front.Z)
 local turn=t.dir:Cross(flat).Y
 if flat.Magnitude>.035 then t.dir=flat.Unit end
 -- Smooth entry, clamp immediately if cover moves into the camera path.
 local reach=R.peekOffset(t.p,t.dir,s.peek,s.query)
 local prior=s.peekOffset:Dot(t.dir:Cross(y))
 local goal=reach:Dot(t.dir:Cross(y))
 if prior*goal<=0 then prior=0 end
 local amount=math.min(math.abs(goal),math.abs(prior)+dt*13)
 s.peekOffset=t.dir:Cross(y)*(math.sign(goal)*amount)
 origin+=s.peekOffset
 local offset=facing:VectorToWorldSpace(v(s.riding and 4.38 or 3.72,1.72,s.riding and 17.35 or 10.2))
 local target=(s.first or s.zoom) and 0 or 1
 local raw=s.viewBlend or target
 local step=dt/(U.reduce and .095 or s.zoom and .19 or .315)
 raw+=math.clamp(target-raw,-step,step)
 s.viewBlend=raw
 local weight=raw*raw*(3-2*raw)
 local block=weight>0 and workspace:Spherecast(origin,.65,offset,s.query)
 local limit=block and math.max(0,block.Distance-.32) or offset.Magnitude
 local prev=s.followDist or limit
 s.followDist=math.min(limit,prev+(limit-prev)*(1-math.exp(-dt*10)))
 local dist=weight*s.followDist
 local third=dist>(s.third and 3.45 or 4.05)
 cam.CFrame=cf(origin+offset.Unit*dist)*facing
 if third~=s.third then
  s.third=third
  t.group.Parent=third and s.effects or nil
 end
 if third then
  render(t,dt,tm,turn)
  local fade=math.clamp((8.5-dist)/4.75,0,1)
  if fade~=s.heroFade or fade>0 then
   for _,part in t.group:GetDescendants() do if part:IsA("BasePart") then part.LocalTransparencyModifier=fade end end
   s.heroFade=fade
  end
 end
end
-- Converge the over-shoulder view at the visible point under the screen centre.
function H.direction(s,cam)
 local dir=cam.CFrame.LookVector
 local at=cam.CFrame.Position
 local from=R.eye(s.hero.p,s.riding)+s.peekOffset
 local back=(from-at):Dot(dir)
 local wall=workspace:Raycast(at,dir*300,s.query)
 local depth=wall and wall.Distance or 300
 if not s.seedQuery then
  s.seedQuery=RaycastParams.new()
  s.seedQuery.FilterDescendantsInstances={s.effects,game.Players.LocalPlayer.Character}
 end
 local seed=workspace:Raycast(at,dir*depth,s.seedQuery)
 local direct=seed and seed.Instance.Parent and seed.Instance.Parent.Name:match("^Benih%d")
 if direct then depth=(seed.Instance.Position-at):Dot(dir) end
 local point,best=nil,math.huge
 local tm=workspace:GetServerTimeNow()
 for _,t in s.people do
  if t.ally then continue end
  local b=R.body(t.p,t.riding)+(t.peek or Vector3.zero)
  local delta=b-at
  local n=delta:Dot(dir)
  if n<=back+.1 or n>=depth or t.hp<=0 then continue end
  local miss=(delta-dir*n).Magnitude
  local padding=math.min(2.1,n*(s.zoom and .014 or s.mobile and .044 or .028))
  if U.assist~=false and not direct and miss<2.184+padding and tm>=(t.shield or 0) then
   local score=if miss<2.184 then n else 350+miss/n*1000
   local target=R.body(t.target or t.p,t.riding)+(t.peekTarget or Vector3.zero)
   if score<best and (target-b).Magnitude<7 and not workspace:Raycast(at,target-at,s.query)
    and not workspace:Raycast(from,target-from,s.query) and (target-from).Magnitude>.1 then
    point=target best=score
   end
  end
  if miss<2.184 then depth=n end
 end
 if point then s.assistUntil=tm+.13 return (point-from).Unit end
 if depth<=back+.1 then return dir end
 return (at+dir*depth-from).Unit
end
return H
