local A=require(game.ReplicatedStorage:WaitForChild("Tiny"):WaitForChild("Art"))
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local b,d,h=A.ball,A.disc,A.box
local cream,gold,ink=0xFFF8DD,0xFFB821,0x221F3B
local R={names={"Siput Kilat","Bebek Turbo","Gerobak Es Teh","Teratai Laju"}}
function R.make(parent,w)
 local m=A.model(parent,R.names[w])
 local anchor=h(m,cf(),.1,.1,.1,cream,false,"Base")
 anchor.Transparency=1 m.PrimaryPart=anchor
 local c=({0x80DC56,0xFFE037,0xD3342E,0x2AC88A})[w]
 local trim=({0x218B72,0xFE9817,0xFFB42A,0x187A70})[w]
 local function lamp(x,y,z,color)
  b(m,cf(x,y,z),.265,.2,.208,color).Material=Enum.Material.Neon
 end
 if w==3 then
  h(m,cf(0,.663,0),2.74,.773,3.64,c,false,"Bak",Enum.Material.Wood)
  for i=-1,1,2 do
   h(m,cf(0,.65,1.832*i),2.67,.218,.085,cream)
   for j=-1,1,2 do
    h(m,cf(i*1.25,.716,j*1.764),.143,.674,.21,trim,false,"Trim",Enum.Material.Metal)
    local a=cf(i*1.364,.533,j*1.16)*rot(0,0,math.pi/2)
    d(m,a,.534,.37,ink)
    d(m,a*cf(0,-i*.198,0),.389,.098,cream)
    d(m,a*cf(0,-i*.27,0),.193,.104,trim)
   end
   local cup=cf(i*.978,1.04,-1.393)
   d(m,cup*cf(0,.359,0),.309,.73,0x8C3216)
   d(m,cup*cf(0,.36,0),.32,.199,gold)
   d(m,cup*cf(0,.735,0),.354,.092,cream)
   d(m,cup*cf(.042,.92,0)*rot(0,0,-i*.21),.043,.469,0x56FFD8)
   h(m,cf(i*1.08,1.111,1.135),.129,.23,1.85,cream)
  end
  h(m,cf(0,1.048,0),2.83,.167,3.74,trim,false,"Kayu",Enum.Material.Wood)
  b(m,cf(0,.64,-1.915),.743,.524,.136,cream)
  b(m,cf(0,.64,-1.98),.33,.317,.13,gold)
 elseif w==4 then
  d(m,cf(0,.585,0),1.813,.327,trim)
  for j=1,10 do
   local q=rot(0,j*math.pi/5,0)
   b(m,q*cf(0,.766,1.014)*rot(-.19,0,0),1.086,.462,2.267,c)
   b(m,q*cf(0,.989,1.594)*rot(-.38,0,0),.73,.38,1.49,j%2==1 and 0xFF719E or 0xFFC7DB)
  end
  A.lotus(m,cf(0,1,1.559),.751)
  for _,i in {-1,1,2} do
   local oar=A.model(m,"Oar"..i)
   oar.PrimaryPart=h(oar,cf(),.165,2.28,.165,0xB37336,false,"Grip",Enum.Material.Wood)
   b(oar,cf(0,-1.416,0),.74,1.144,.218,0xDF9C40).Material=Enum.Material.Wood
  end
  d(m,cf(0,.493,0),1.705,.068,0x4BCEDF).Material=Enum.Material.Neon
 else
  b(m,cf(0,.593,0),3.06,1.166,4.448,trim)
  b(m,cf(0,.807,0),3.185,.943,4.593,c)
  if w==1 then
   b(m,cf(0,1.089,-1.212),2.29,1.824,1.914,0xF47C35)
   for i=1,13 do
    local a=i*.592 local radius=.054*i
    b(m,cf(math.sin(a)*radius,1.122+math.cos(a)*radius,-2.153+.435*radius^2),.251,.255,.19,0xFFCE65)
   end
   for i=-1,1,2 do
    A.link(m,cf(),v(.619*i,1.075,1.537),v(i*.798,1.808,1.753),.121,c)
    b(m,cf(i*.798,1.809,1.753),.597,.62,.6,cream)
    b(m,cf(i*.798,1.809,2.026),.246,.311,.148,ink)
   end
  else
   b(m,cf(0,1.572,1.658),1.696,1.659,1.568,c)
   b(m,cf(0,1.431,2.278),1.152,.354,.883,trim)
   b(m,cf(0,.993,-1.861)*rot(-.648,0,0),1.031,.497,1.29,c)
   for i=-1,1,2 do
    b(m,cf(i*.579,1.747,2.169),.204,.254,.196,ink)
    b(m,cf(i*.584,1.791,2.25),.071,.088,.066,cream)
    b(m,cf(i*1.472,.891,-.222)*rot(.198,0,0),.58,.719,1.957,0xFFBD17)
   end
  end
 end
 for i=-1,1,2 do
  lamp(i*.919,.696,w==3 and -1.9 or -1.807,0xFF604B)
  lamp(i*.919,.696,w==3 and 1.9 or 1.807,cream)
 end
 b(m,cf(0,1.123,0),1.927,.419,1.765,ink).Material=Enum.Material.Leather
 for i=-1,1,2 do
  local q=A.part(m,"Wake",cf(i*.777,.433,-2.31),v(.1,.1,.1),0x9DF6FF,false)
  q.Transparency=1
  local a=Instance.new("Attachment",q) a.Position=v(.193,0,0)
  local z=Instance.new("Attachment",q) z.Position=v(-.193,0,0)
  local tail=Instance.new("Trail",q)
  tail.Attachment0=a tail.Attachment1=z tail.Lifetime=.187 tail.MinLength=.16
  tail.Color=ColorSequence.new(A.color(cream),A.color(c))
  tail.WidthScale=NumberSequence.new(1,0)
  tail.Transparency=NumberSequence.new(.37,1)
 end
 return m
end
function R.stop(s)
 if s.drive then s.drive:Destroy() s.drive=nil end
 if s.mount then s.mount:Destroy() s.mount=nil end
end
function R.steer(s,dt,root,hum,boost)
 if not s.riding then R.stop(s) return end
 if not s.drive then
  local a=Instance.new("Attachment") a.Name="TinySeat" a.Parent=root s.mount=a
  local l=Instance.new("LinearVelocity")
  l.Name="TinyRide" l.Attachment0=a l.RelativeTo=Enum.ActuatorRelativeTo.World
  l.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
  l.PrimaryTangentAxis=Vector3.xAxis l.SecondaryTangentAxis=Vector3.zAxis
  l.PlaneVelocity=Vector2.zero l.MaxForce=root.AssemblyMass*320
  l.Parent=root s.drive=l
 end
 local dir=hum.MoveDirection
 local wanted=Vector2.new(dir.X,dir.Z)*(boost and 54 or 42)
 s.drive.PlaneVelocity=s.drive.PlaneVelocity:Lerp(wanted,1-math.exp(-dt*8))
end
return R
