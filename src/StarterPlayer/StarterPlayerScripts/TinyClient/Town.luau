-- Kampung Cangkir • scenery built locally, solid walkable surfaces owned by the server.
local shared=game.ReplicatedStorage:WaitForChild("Tiny")
local A,R=require(shared.Art),require(shared.Rules)
local kit=shared:WaitForChild("KedaiShapes")
local U=require(script.Parent.UI)
local Light=game:GetService("Lighting")
local Player=game.Players.LocalPlayer
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local M=Enum.Material
local stone,brass,wood,cream,navy,green,rose,white=0xDEC5A0,0xF5B338,0x955637,0xFFF0BC,0x234041,0x177467,0xD64A37,0xFFFAE5
local O=cf(R.Plaza)
local P={}
local function shape(m,k,o,x,y,z,c,material)
 local p
 if not k then p=A.box(m,o,x,y,z,c)
 elseif k=="Disc" then p=A.disc(m,o,x/2,y,c)
 elseif k=="Orb" then
  p=A.ball(m,o,x,y,z,c)
 else
  p=kit[k]:Clone()
  if k=="Rim" or k=="Loop" or k=="Crown" or k=="Mug" then
   p.Size=v(y,x,z) p.CFrame=o*rot(0,0,pi/2)
  else
   p.Size=v(x,y,z) p.CFrame=o
  end
  p.Color=A.color(c) p.Parent=m
 end
 p.Material=material or M.SmoothPlastic
 p.CastShadow=material~=M.Neon and x*y*z>15 and y>1 and k~="Rim"
 return p
end
local function box(m,o,x,y,z,c,mat) return shape(m,nil,o,x,y,z,c,mat) end
local function orb(m,o,x,y,z,c,mat) return shape(m,"Orb",o,x,y,z,c,mat) end
local function disc(m,o,w,y,c,mat) return shape(m,"Disc",o,w,y,w,c,mat) end
local function rim(m,o,w,y,c,mat) return shape(m,"Rim",o,w,y,w,c,mat) end
local function plaque(m,o,w,h,title,paint,ink)
 shape(m,"Badge",o,w,h,.74,paint)
 local plate=box(m,o*cf(0,0,.412),w*.94,h*.92,.05,paint)
 plate.Transparency=1
 local gui=U.node("SurfaceGui",plate,{Face=Enum.NormalId.Back,CanvasSize=Vector2.new(94*w/h,94),LightInfluence=.16,MaxDistance=182})
 local l=U.text(gui,title,0,0,94*w/h,94,48,ink or white)
 l.Font=Enum.Font.FredokaOne l.TextScaled=true
 return l
end
local function blossom(m,o,s,c)
 shape(m,"Petal",o,s,s,.23*s,c or white)
 orb(m,o*cf(0,0,s*.135),s*.39,s*.39,s*.23,brass)
end
local function lamp(m,o,h)
 disc(m,o*cf(0,.38,0),2.45,.76,0x796453,M.Slate)
 disc(m,o*cf(0,h*.49,0),.45,h,navy,M.Metal)
 disc(m,o*cf(0,1.73,0),.83,2.32,navy,M.Metal)
 disc(m,o*cf(0,h-.26,0),1.83,.38,brass,M.Metal)
 box(m,o*cf(0,h+.9,0),1.55,2.08,1.55,0xDDA55D,M.Neon)
 for i=-1,1,2 do
  for j=-1,1,2 do box(m,o*cf(.78*i,h+.9,.78*j),.16,2.13,.16,navy) end
 end
 shape(m,"Spire",o*cf(0,h+2.49,0),2.98,1.34,2.98,navy,M.Metal)
 orb(m,o*cf(0,h+3.16,0),.51,.54,.51,brass)
end
local function tree(m,o,s,i)
 local tone=({0x568D4B,0x82A744,0x498753,0xABAD40,0x327868})[1+i%5]
 shape(m,"Trunk",o*cf(0,s*.49,0),s*.92,s,s*.29,0x885534,M.Wood)
 shape(m,"Canopy",o*cf(-s*.31,s*.89,0)*rot(.16,i,.15),s*.97,s*.8,s*.97,tone)
 shape(m,"Canopy",o*cf(s*.33,s,.03*s)*rot(.31,i+.5,-.19),s*.98,s*.79,s*.93,0x699B4B)
 shape(m,"Canopy",o*cf(0,s*1.28,-.13*s)*rot(.26,i,.16),s*1.07,s*.95,s*1.13,i%2==0 and 0xA5BC4D or 0x84B553)
 if i%2==0 then
  for k=1,4 do
   local x=k*.21-.53
   orb(m,o*cf(x*s,(.9+.16*sin(k*4))*s,s*.405),s*.136,s*.15,s*.14,k%2==0 and 0xFF9130 or 0xF86432)
  end
 end
end
local function garden(m,o,s,j)
 shape(m,"Canopy",o*cf(0,.33*s,0)*rot(0,.13*sin(j),0),2*s,s,1.57*s,j%2==0 and 0x509659 or 0x65A548)
 for k=-1,1,2 do
  blossom(m,o*cf(k*.39*s,s*(.64+.04*k),.31*s)*rot(-.67,k*.46,.15*j),.59*s,k==-1 and white or (j%2==0 and 0xFF9D25 or 0xFA8281))
 end
end
local function signpost(m,o,name,tint)
 box(m,o*cf(0,3.9,0),.53,7.8,.57,wood,M.Wood)
 plaque(m,o*cf(0,6,.28),11,2.78,name,tint)
 disc(m,o*cf(0,7.97,0),.99,.34,brass)
end
local function specks(m,o,c,rate,up,span)
 local base=box(m,o,span,.06,span,white) base.Transparency=1
 local e=Instance.new("ParticleEmitter")
 e.Rate=rate e.Lifetime=NumberRange.new(1.25,2.6) e.Speed=NumberRange.new(up*.5,up)
 e.Rotation=NumberRange.new(0,180) e.RotSpeed=NumberRange.new(-34,34)
 e.SpreadAngle=Vector2.new(14,14) e.Color=ColorSequence.new(A.color(c))
 e.LightEmission=.64 e.LightInfluence=.14
 e.Texture="rbxasset://textures/particles/sparkles_main.dds"
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.36,.63),NumberSequenceKeypoint.new(1,0)})
 e.Parent=base
 return e
end
local function landscape(self,m)
 local rng=Random.new(779)
 local skyline=cf(0,0,R.StreetZ)
 box(self.root,skyline*cf(0,-.32,14),math.max(304,(game.Players.MaxPlayers+3)*44),.61,58,0x95BC5C,M.Grass)
 box(self.root,skyline*cf(0,-4.5,16),math.max(304,(game.Players.MaxPlayers+3)*44),7.73,55,0x997245,M.Slate)
 box(m,skyline*cf(0,-2.4,53),168,.32,30,0x47B8BD,M.Glass)
 for i=-1,1,2 do
  for k=1,4 do
   local x=i*(42+9*k)
   shape(m,"Stone",skyline*cf(x,-1.58,44.62),11,5.44,6.7,0x7E8073,M.Slate)
   disc(m,skyline*cf(x,-2.19,53+3*sin(k)),4.59,.19,0x68AA59)
  end
 end
 local function polar(a,r) return O*rot(0,a,0)*cf(0,0,r) end
 disc(m,O*cf(0,-3.04,0),188,6,0x8DB956,M.Grass)
 disc(m,O*cf(0,-9.6,0),185,9,0xA87954,M.Slate)
 for i=1,37 do
  local a=i*2*pi/37
  local point=polar(a,90)
  if point.Z>R.Plaza.Z-79 then
   shape(m,"Stone",point*cf(0,-9,0)*rot(.1,a,.22),24,13+rng:NextNumber()*5,16,0xA57E5F,M.Rock)
   if i%4~=1 and math.abs(point.X)>5 then tree(m,polar(a,86),rng:NextNumber(9,18),i) end
   if i%3==1 then garden(m,point*cf(0,0,-6),4.6,i) end
  end
 end
 for i=1,23 do
  local a=pi*2*i/23
  local p=polar(a,222+rng:NextNumber(-13,30))
  if p.Z<R.Plaza.Z-32 then p=cf(p.X,p.Y,R.StreetZ-120-rng:NextNumber()*14) end
  local size=rng:NextNumber(75,137)
  shape(m,"Spire",p*cf(0,-12,0)*rot(0,a*.5,.04*sin(a*8)),size*1.33,size,size,({0x568D89,0x81A6AF,0x659994})[1+i%3],M.Slate).CastShadow=false
  local hill=polar(a+.14,167)
  if hill.Z<R.Plaza.Z-36 then hill=cf(hill.X,hill.Y,R.StreetZ-72) end
  shape(m,"Canopy",hill*cf(0,-9,0),94,52+20*sin(i),83,i%2==1 and 0x79AC74 or 0x77A67F,M.Grass).CastShadow=false
 end
 for j=1,9 do
  local base=polar(j*2*pi/9,145)*cf(0,56+sin(j*8)*15,0)
  if base.Z<R.Plaza.Z-68 then base=base+v(0,31,-50) end
  for i=-1,1 do
   orb(m,base*cf(i*15,i==0 and 3 or -1,0),29,i==0 and 14 or 8,14,0xFFF7E9).CastShadow=false
  end
 end
 -- Raised paving overlays use different heights, while the playable floor stays smooth.
 local function avenue(p1,p2,w,level)
  local a,b=O*p1,O*p2
  local line=CFrame.lookAt((a+b)*.5,b)
  box(m,line*cf(0,level-.23,0),w+1.65,.44,(a-b).Magnitude,0xEACDA5,M.Limestone)
  box(m,line*cf(0,level-.1,0),w,.23,(a-b).Magnitude,0xC8A182,M.Cobblestone)
 end
 for i,gate in R.Gates do avenue(gate.Unit*22,gate,15,.045+i*.011) end
 for i=-1,1,2 do
  avenue(v(28*i,0,-23),v(28*i,0,-83),14,.11)
  avenue(v(0,0,23),v(23*i,0,62),14,.024)
  avenue(v(42*i,0,1),v(20*i,0,1),12,.038)
 end
 disc(m,O*cf(0,.009,0),80,.28,0xF3DAB4,M.Limestone)
 disc(m,O*cf(0,.063,0),77,.21,0xC69D7C,M.Cobblestone)
 disc(m,O*cf(0,.132,0),54,.13,stone,M.Limestone)
 disc(m,O*cf(0,.176,0),51,.08,0xE8CEAB,M.Pavement)
 rim(m,O*cf(0,.22,0),31,.086,0xC4824F,M.Sandstone)
 for j=0,11 do
  local ray=polar(j*pi/6,23.5)
  box(m,ray*cf(0,.241,0)*rot(0,.785,0),1.28,.076,1.28,0xB9875A,M.Pavement)
 end
 -- Routes between games and the residential lane.
 for side=-1,1,2 do
  for _,a in {.46,1.26,1.92,2.67} do lamp(m,polar(side*a,37.8),8.35) end
  for j,a in {.19,1.08,1.56,2.03,2.64} do
   local p=polar(side*a,43)
   if j~=3 and j~=5 then garden(m,p,3.53,j) end
  end
  for j,a in {1.4,1.8} do
   tree(m,polar(side*a,58),11+2*j,j)
   garden(m,polar(side*a,51),4.8,j+1)
  end
  tree(m,polar(side*2.46,82),17,2)
  for k=1,3 do garden(m,O*cf(side*(15+k*1.86),.02,-45-k*4),3.58,k) end
 end
end

local function fountain(self,m)
 local pool=0x41CFCC
 disc(m,O*cf(0,.58,0),24,.72,0xB87747,M.Sandstone)
 disc(m,O*cf(0,1.15,0),22.6,.78,stone,M.Limestone)
 rim(m,O*cf(0,1.94,0),22,1.35,green,M.Marble)
 rim(m,O*cf(0,2.58,0),22.5,.32,brass,M.Metal)
 disc(m,O*cf(0,1.82,0),20.48,.63,pool,M.Glass).Transparency=.08
 disc(m,O*cf(0,2.82,0),6.4,1.7,green,M.Marble)
 disc(m,O*cf(0,3.66,0),11,.69,cream)
 rim(m,O*cf(0,4,0),11.1,.28,brass)
 shape(m,"Mug",O*cf(1.17,6.16,0),11.34,4.7,9,0xFBF1D5)
 rim(m,O*cf(0,8.51,0),9.35,.44,0xE44C34)
 disc(m,O*cf(0,8.51,0),8.23,.2,pool)
 local face=O*cf(0,6.12,4.54)
 orb(m,face,3.55,2.87,.4,0xFFAE18)
 for i=-1,1,2 do
  orb(m,face*cf(i*.65,.14,.21),.36,.59,.19,0x462521)
  orb(m,face*cf(i*1.04,-.27,.15),.49,.29,.12,0xFF7142)
 end
 shape(m,"Loop",face*cf(0,-.33,.24)*rot(pi*.5,0,0),.68,.12,.58,wood)
 local spoon=O*cf(-2.88,10.2,-1.25)*rot(.05,0,.44)
 box(m,spoon,1.07,5,.51,0x83B5BE,M.Metal)
 orb(m,spoon*cf(0,3.46,0),2.41,3.69,.67,0xBDDFE2,M.Metal)
 local crown=A.model(m,"Couronne")
 shape(crown,"Crown",cf(),5.84,3.24,5.84,brass,M.Metal)
 rim(crown,cf(0,-1.27,0),6.2,.49,0xFFD552,M.Metal)
 for i=1,8 do
  local p=rot(0,i*pi*.25,0)
  orb(crown,p*cf(0,1.57,2.62),.72,.74,.72,0xFFDA58)
  orb(crown,p*cf(0,-.48,2.93),.47,.65,.29,i%2==0 and rose or 0x2DCDAD)
 end
 crown.WorldPivot=cf() crown:PivotTo(O*cf(0,11.6,0))
 self.crown=crown
 local anchor=box(m,O*cf(0,2,0),.1,.1,.1,white)
 anchor.Transparency=1
 for i=0,5 do
  local p=rot(0,(i+.5)*pi/3,0)
  local from=U.node("Attachment",anchor,{CFrame=p*cf(0,6.74,3.95)*rot(0,-1.57,.12)})
  local to=U.node("Attachment",anchor,{CFrame=p*cf(0,.12,8.59)*rot(0,0,-1.57)})
  U.node("Beam",anchor,{FaceCamera=true,Attachment0=from,Attachment1=to,CurveSize0=3.72,CurveSize1=3.08,Width0=.72,Width1=.38,Segments=9,LightEmission=.17,LightInfluence=.36,Transparency=NumberSequence.new(.16),Color=ColorSequence.new(A.color(0x50F2E7),A.color(0xABF9FF))})
  local foam=O*p*cf(0,2.22,8.57)
  rim(m,foam,2.02,.09,white)
  for k=1,3 do
   local dot=orb(m,foam*cf(cos(k*2)*.56,.23,sin(k*2)*.52),.42,.54,.42,white)
   table.insert(self.foam,{dot,foam,k*2+i})
  end
 end
 self.dust=specks(m,O*cf(0,8,0),0xFFD567,4,2.2,7)
end
local function window(m,f,w,h,paint)
 box(m,f,w+.64,h+.71,.44,0x593F36,M.Wood)
 box(m,f*cf(0,0,.23),w,h,.17,paint or 0x638C98,M.Glass)
 shape(m,"Trim",f*cf(0,0,.48),w*1.16,h*1.07,1.05,cream)
end
local function roof(m,f,w,d,h,col)
 shape(m,"Gable",f*cf(0,h*.5-.2,0),w,h,d,col,M.Slate)
 local pitch=math.atan((h-.34)*2/w)
 for i=-1,1,2 do
  local p=f*cf(w*.25*i,h*.5,0)*rot(0,0,-pitch*i)
  box(m,p,w*.5/cos(pitch)+1.42,.75,d+1.43,col,M.Slate)
  box(m,p*cf(0,0,d*.5+.72),w*.5/cos(pitch)+1.66,1.12,.75,0x6E3F2D,M.Wood)
 end
 box(m,f*cf(0,h,0),.89,.88,d+2.54,col,M.Slate)
end
local function awning(m,f,count,width,tint)
 for i=1,count do
  shape(m,"Valance",f*cf((i-(count+1)*.5)*width,0,2.22),width,3.94,4.62,i%2==1 and tint or white,M.SmoothPlastic)
 end
end
local function clockhouse(self,m)
 local p=O*cf(0,0,-67)
 box(m,p*cf(0,11,0),33,22,19,0xD99356,M.WoodPlanks)
 box(m,p*cf(0,7,9.51),28,14,.71,0x693D29,M.Wood)
 for i=-1,1,2 do
  box(m,p*cf(15.59*i,10,9.65),1.52,20,1.4,wood,M.Wood)
  window(m,p*cf(9.62*i,7,10),6.23,8.51,0xFFCA78)
  tree(m,p*cf(i*16,0,-6),19,4)
 end
 shape(m,"Arch",p*cf(0,6.43,10.09),10.32,13,1.12,cream)
 shape(m,"Door",p*cf(0,5.94,10.58),8.72,11.83,.56,green,M.WoodPlanks)
 shape(m,"Loop",p*cf(0,7.11,10.95)*rot(pi/2,0,0),3.86,.42,3.86,brass)
 disc(m,p*cf(0,7.11,10.85)*rot(pi/2,0,0),2.99,.25,0xFFDF91,M.Neon)
 awning(m,p*cf(0,12,10.1),15,2.21,0x277460)
 roof(m,p*cf(0,21,0),34,21,7.8,0xB04C30)
 box(m,p*cf(0,29,0),12.32,14,14,0xF4C681,M.Brick)
 for i=-1,1,2 do box(m,p*cf(5.77*i,30,7),1.16,12,1.1,wood,M.Wood) end
 box(m,p*cf(0,36,0),14,.88,15,0x673B2B,M.Wood)
 shape(m,"Spire",p*cf(0,41.4,0),16,10.5,16,0x287270,M.Slate)
 disc(m,p*cf(0,47,0),.51,5,brass)
 orb(m,p*cf(0,49.63,0),1.39,1.39,1.39,brass)
 local dial=p*cf(0,30.3,7.75)
 disc(m,dial*rot(pi/2,0,0),10,1,wood)
 disc(m,dial*cf(0,0,.54)*rot(pi/2,0,0),9,.38,cream)
 rim(m,dial*cf(0,0,.8)*rot(pi/2,0,0),9.49,.44,brass,M.Metal)
 for i=1,12 do box(m,dial*rot(0,0,i*pi/6)*cf(0,3.6,.78),.28,.71,.13,wood) end
 self.dial=dial
 self.hour=box(m,dial,.51,2.4,.3,navy)
 self.minute=box(m,dial,.28,3.4,.31,navy)
 orb(m,dial*cf(0,0,1.39),.82,.82,.64,rose)
 shape(m,"Badge",p*cf(0,18.34,10.41),32,7.6,.91,brass)
 plaque(m,p*cf(0,18.34,11),31.35,6.87,"Tiny Royale",0x613528,cream)
 for j=-1,1,2 do blossom(m,p*cf(j*13,18.32,11.54),2.35,white) end
end
local function wheel(self,m,o)
 local wm=A.model(m,"Kincir")
 for j=0,3 do
  local f=rot(0,0,j*pi*.5)
  box(wm,f*cf(0,4.2,0),.5,8.66,.66,wood)
  shape(wm,"Railing",f*cf(1.06,5.15,0)*rot(0,0,pi/2),6.51,2.63,.49,cream)
 end
 disc(wm,cf()*rot(pi/2,0,0),1.96,1.47,brass)
 wm.WorldPivot=cf() wm:PivotTo(o)
 self.wheel=wm self.rotor=o
end

local function props(m,f,j)
 -- Each shopkeeper has left a different part of today's work beside the entrance.
 local stand=f*cf(11,0,5)
 if j==1 then
  local can=stand*rot(0,.14,-.025)
  disc(m,can*cf(0,3.47,0),7,6.73,0x60B99A,M.Metal)
  rim(m,can*cf(0,6.85,0),7.34,.41,cream)
  disc(m,can*cf(0,6.89,0),5.86,.21,navy)
  shape(m,"Loop",can*cf(3.39,4,0)*rot(pi/2,0,0),6,1.2,6,green)
  disc(m,can*cf(-4,4,0)*rot(0,0,.76),1.35,7.83,green)
  disc(m,can*cf(-6.66,6.88,0)*rot(0,0,.76),2.54,1.18,brass)
  blossom(m,can*cf(0,3.3,3.53),3.53,cream)
  for side=-1,1,2 do
   local ivy=f*cf(side*15.61,16,-.57)
   for k=0,4 do
    local p=ivy*cf(sin(k*3.85),-k*1.87,.44)*rot(0,.1,k%2==0 and .6 or -.56)
    shape(m,"Canopy",p,2.06,3.06,1.28,k%2==0 and green or 0x88BE46)
    if k%2==1 then blossom(m,p*cf(0,.18,.73),1.58) end
   end
  end
 elseif j==2 then
  for i=1,3 do
   local t=stand*cf(0,i*1.42-.59,0)*rot(0,i*.16-.4,0)*rot(-pi/2,0,0)
   shape(m,"Tile",t,7.93,5.47,1.43,({0xE9A494,white,0x6BC8C7})[i],M.Fabric)
  end
  shape(m,"Tile",stand*cf(.52,5.04,.09)*rot(-pi/2,.36,0),5,2.82,1.43,0xFB8EAE)
  for i=0,1 do
   local p=stand*cf(5.67+i*2.47,0,-.5)
   disc(m,p*cf(0,2.36,0),2.24,4.7,i==0 and green or 0xF8A443)
   disc(m,p*cf(0,5.12,0),1.26,.93,cream)
   box(m,p*cf(0,5.77,.39),.56,.51,1.79,navy)
  end
  for side=-1,1,2 do
   local tile=f*cf(15.62*side,8.8,-.78)
   for k=-3,3 do box(m,tile*cf(0,2.51*k,0),1.31,2.38,.69,k%2==0 and 0x66D4D5 or cream,M.CeramicTiles) end
  end
 elseif j==3 then
  box(m,stand*cf(0,2.22,0),9.6,4.3,4.76,green,M.WoodPlanks)
  box(m,stand*cf(0,4.51,0),10.4,.52,5.1,cream)
  for k=-1,1 do
   local plate=stand*cf(k*3.23,4.86,.57)
   disc(m,plate,3,.25,white)
   if k==0 then orb(m,plate*cf(0,.53,0),2.63,1.29,2.64,white)
   else for a=1,5 do
    local slice=plate*cf(.87*sin(a*1.26),.38,.87*cos(a*1.26))*rot(.19,a,.12)
    box(m,slice,1,.65,1,k<0 and 0xD88734 or 0x9F4221,M.Sandstone)
   end end
  end
  plaque(m,stand*cf(0,2.37,2.6),7,2.17,"NASI",rose)
  local hot=f*cf(-13,13,1)
  for k=0,6 do
   local s=2.2-.211*k
   orb(m,hot*cf(-.15*k*k,-.73*k,0),s,s+.61,s,0xE6341B)
  end
  disc(m,hot*cf(.2,1.54,0)*rot(0,0,-.34),.91,1.86,green)
 else
  local patch=f*cf(13,0,5)
  box(m,patch*cf(0,.18,0),12,.39,7.5,0x82A53D,M.Grass)
  for k=-2,2 do
   local stalk=patch*cf(k*2.31,.29,.6*sin(k*4))*rot(0,0,-.13*k)
   disc(m,stalk*cf(0,3,0),.28,6,0x8EAE35)
   for j=0,3 do
    orb(m,stalk*cf(.22*(-1)^j,4.17+j*.64,0)*rot(0,0,-.56*(-1)^j),.84,1.44,.84,0xFFC444)
   end
  end
  shape(m,"Railing",patch*cf(0,1.61,3.73),12,2.56,.71,wood,M.Wood)
 end
end
local function portal(self,m,j)
 local f=R.GateFrames[j]
 local tint=({0x308562,0x369DB8,0xC24132,0xD08C28})[j]
 local wall=({0xD9E7A4,0xACE1DF,0xF2CB8D,0xEBD59C})[j]
 local glow=({0xB7E665,0x6DE6FA,0xFFA857,0xFFDB57})[j]
 local roofColor=({0x346B49,0x27677F,0xAE4125,0xAE692C})[j]
 disc(m,f*cf(0,.056,0),28,.25,stone,M.Pavement)
 box(m,f*cf(0,9,-10),32,18,16,wall,j==2 and M.CeramicTiles or M.Plaster)
 box(m,f*cf(0,1.8,-1.94),32,3.6,.7,tint,M.Brick)
 box(m,f*cf(0,18,-10),33.6,.95,17.64,wood,M.Wood)
 roof(m,f*cf(0,18,-10),33,16,7,roofColor)
 for i=-1,1,2 do
  local x=11.72*i
  box(m,f*cf(i*15.42,9,-1.57),1.03,18,.94,wood,M.Wood)
  window(m,f*cf(x,8,-1.46),5.58,7.42,j==3 and 0xFFC778 or 0x709DA6)
  box(m,f*cf(x,3.82,-.31),6.64,1.25,2.02,roofColor,M.WoodPlanks)
  garden(m,f*cf(x,4.68,-.32),2.32,i+j)
  for z=0,1 do window(m,f*cf(i*16.04,8.55,-6-z*7.31)*rot(0,i*pi/2,0),4.64,7.57) end
 end
 shape(m,"Arch",f*cf(0,7.97,-1.04),16.6,16.12,1.84,wood,M.Wood)
 shape(m,"Door",f*cf(0,7.51,-.03),14.59,15.02,.71,cream)
 shape(m,"Door",f*cf(0,7.01,.36),13.18,14.03,.29,glow,M.Neon)
 shape(m,"Door",f*cf(0,6.67,.54),11.91,13.36,.17,tint)
 -- Tiny layered landscapes in the doorways.
 local bg=f*cf(0,0,.69)
 disc(m,bg*cf(-2.1,9.15,0)*rot(pi/2,0,0),2.56,.16,0xFFE49B)
 for k=-1,1 do
  shape(m,"Canopy",bg*cf(k*3.27,3,.29+k*.06),5.16,k==0 and 8 or 6.33,.35,({0x9CC949,0x6DDDEA,0xF48137,0xF9CF45})[j])
 end
 for i=1,3 do
  box(m,bg*cf(0,i*1.74,.61),7-i*1.53,.46,.26,cream)
 end
 local l=plaque(m,f*cf(0,17.49,1.53),21.4,4.67,string.upper(R.Worlds[j].name),0x593424,white)
 l.TextStrokeColor3=A.color(wood)
 for _,side in {-1,1} do
  orb(m,f*cf(side*9.62,17.51,1.98),.61,.61,.28,brass)
 end
 if j==1 then
  for i=-1,1,2 do
   local p=f*cf(i*12,0,-9)
   disc(m,p*cf(0,21,0),5.61,7,cream)
   orb(m,p*cf(0,25.31,0),13.37,8.99,12.21,rose)
   for k=-1,1 do orb(m,p*cf(k*3.52,27.55-math.abs(k)*.56,4.7),2.51,1.88,1.4,white) end
  end
  for i=-1,1 do blossom(m,f*cf(i*5.51,22-math.abs(i),-1.83),4.74,i==0 and 0xFFBB42 or white) end
 elseif j==2 then
  A.duck(m,f*cf(0,24.58,-9.52),3.42)
  for i=1,9 do
   local radius=1.11+i%4*.61
   local p=orb(m,f*cf(12*sin(i*3.56),18+i*1.28,-5+3*cos(i)),radius,radius,radius,0x9DF2FF,M.Glass)
   p.Transparency=.24
   table.insert(self.bubbles,{p,p.CFrame,i})
  end
 elseif j==3 then
  for i=-1,1,2 do awning(m,f*cf(i*11.81,12.53,-1.41),5,1.66,rose) end
  local bowl=f*cf(0,25.1,-10)
  disc(m,bowl,12.93,4.52,0x275962,M.Metal)
  rim(m,bowl*cf(0,2.2,0),13.3,.65,cream)
  disc(m,bowl*cf(0,2.19,0),11.99,.32,0xFA8233)
  box(m,bowl*cf(2,5,0)*rot(0,0,-.43),.88,9,.88,wood)
  orb(m,bowl*cf(4,9.3,0),2.94,3.67,1.37,wood)
 else
  local wind=f*cf(0,27.8,-1.45)
  box(m,f*cf(0,24,-2.4),2.72,10,2.5,wood)
  disc(m,wind*rot(pi/2,0,0),3.2,10.5,wood)
  wheel(self,m,wind*cf(0,0,5.13))
 end
 props(m,f,j)
 local anchor=f*cf(-10,0,6.6)
 disc(m,anchor*cf(0,.57,0),6.3,.97,tint)
 rim(m,anchor*cf(0,1.06,0),6.51,.23,cream)
 self.mascots[j]={at=anchor*cf(0,1.15,0),w=j}
 self.motes[j]=specks(m,f*cf(0,.39,1.84),glow,3,4.3,7.65) self.motes[j].Enabled=not U.reduce
end
local function stage(self,m)
 local stage=cf(R.Stage)*rot(0,2.65,0)
 self.stage=stage
 disc(m,stage*cf(0,.64,0),19.56,1.2,wood,M.WoodPlanks)
 disc(m,stage*cf(0,1.76,0),18.16,1.1,0xC9575B)
 disc(m,stage*cf(0,2.36,0),17.9,.26,0x234045)
 for i=1,3 do rim(m,stage*cf(0,2.51,0),17-i*2,.13,0x51747C) end
 disc(m,stage*cf(0,2.51,0),8,.14,brass)
 for _,i in {-1,1} do
  disc(m,stage*cf(i*8,7,-4),.67,14,brass)
  for j=1,4 do orb(m,stage*cf(i*8,1.36+j*2.28,-3.57),.71,.71,.71,cream,M.Neon) end
 end
 plaque(m,stage*cf(0,13,-4),21,4,"GALERI MINI",0x9A394B)
 self.caption=plaque(m,stage*cf(0,2,9.29),10.34,2.62,"Jamur",green)
 for j,step in R.Steps do
  local c=cf(R.Plaza+step)
  local colour=({0xCA5F4F,0x519B80,0xDB8F37,0xAE649F,0x328B98})[j]
  disc(m,c*cf(0,-step.Y*.5,0),7.9,step.Y,colour,M.SmoothPlastic)
  for _,i in {-.34,.34-step.Y} do disc(m,c*cf(0,i,0),8.34,.61,0xF4C381,M.Wood) end
  rim(m,c,7.42,.1,white)
  local top=plaque(m,c*cf(0,-.31,0)*rot(0,pi,0)*rot(-pi*.5,0,0),4,3.39,tostring(j),colour)
  plaque(m,c*cf(0,-step.Y*.47,-4.08)*rot(0,pi,0),3.2,math.min(2.1,step.Y*.75),tostring(j),navy)
  top.Parent.Parent.CanQuery=false
 end
 local first=cf(R.Plaza+v(19,0,53))*rot(0,pi,0)
 signpost(m,first,"LATIHAN",green)
 plaque(m,first*cf(0,6,-.38)*rot(0,pi,0),11,2.78,"LATIHAN",green)
 local last=cf(R.Plaza+R.Steps[5])
 for j=1,3 do
  local o=cf(R.Plaza+v(22+j*4.32,0,75))*rot(0,.48,j*.086-.23)
  local colour=({rose,green,brass})[j]
  local height=11+j*1.6
  disc(m,o*cf(0,height*.5,0),3.06,height,colour)
  disc(m,o*cf(0,2.45,0),3.21,.86,0x83A1A8,M.Metal)
  disc(m,o*cf(0,.98,0),3,2.12,0xE79B92)
  shape(m,"Spire",o*cf(0,height+1.48,0),3.14,3.12,3.14,cream)
  shape(m,"Spire",o*cf(0,height+3.12,0),1.24,1.37,1.24,navy)
 end
 disc(m,last*cf(0,4.5,3),.37,9,wood)
 plaque(m,last*cf(0,7,3)*rot(0,-2.18,0),8.7,3,"FINIS",rose)
end

local function market(self,m,S,furnish)
 local street=cf(0,0,R.StreetZ)
 local function q(x,y,z) return street*cf(x,y,z) end
 -- Two promenades around the clock house.
 box(m,q(0,-.44,51),80,.8,18,0x88B859,M.Grass)
 
 for _,i in {-1,1} do
  box(m,q(i*28,.063,42),16,.1,39,0x9A6340,M.WoodPlanks)
  for _,a in {-1,1} do
   box(m,q(i*28+a*7.85,1.18,47),.38,2.5,27,wood,M.Wood)
   box(m,q(i*28+a*7.85,2.48,47),.62,.25,27,0xECC27E)
  end
  lamp(m,q(i*36,0,38),8)
  lamp(m,q(i*36,0,60),8)
  signpost(m,q(i*19,0,62),i==1 and "TOKO" or "RUMAH",green)
  signpost(m,q(i*19,0,33)*rot(0,pi,0),"PLAZA",wood)
  plaque(m,q(i*19,6,33.38),11,2.78,i==1 and "TOKO" or "JUARA",green)
  box(m,q(i*42,.062,12),31,.16,11,stone,M.Pavement)
 end
 box(m,q(0,.05,10),38,.17,16,0xC8A988,M.Pavement)
 for _,x in {-42,0,42} do
  local f=q(x,0,-6.8)
  local hue=x==0 and 0xEDBA83 or x>0 and 0x93CFBC or 0xB2583C
  local roofPaint=x==0 and 0xB1482E or x>0 and 0x227468 or 0x3B505A
  local height=x==0 and 25 or 21
  box(m,f*cf(0,height*.5,0),38,height,15,hue,x<0 and M.Brick or M.Plaster)
  box(m,f*cf(0,height-.24,0),39,.84,16,cream)
  roof(m,f*cf(0,height,0),39,16,8,roofPaint)
  for i=-1,1,2 do
   box(m,f*cf(i*18.11,9.85,7.6),1.54,20.1,1.61,wood,M.Wood)
   window(m,f*cf(i*13.35,height-4,7.72),5.13,5.57,0x85ADB0)
  end
  window(m,f*cf(0,height+2.45,7.67),4.56,4.62,0xFFD07A)
  if x==0 then
   for j=-1,1,2 do window(m,f*cf(10*j,6,7.71),10.28,8.5,0xFFA65B) end
   shape(m,"Door",f*cf(0,5.24,7.9),7.45,10.62,.84,green,M.Wood)
   awning(m,f*cf(0,11.76,7.91),17,2.08,rose)
   plaque(m,f*cf(0,16.97,8.02),19.56,5.15,"KEDAI MINI",0x743D28)
   for j=-1,1,2 do
    local p=q(12*j,0,10)
    disc(m,p*cf(0,2,0),2,4,wood)
    disc(m,p*cf(0,4,0),9.6,.47,0xFFF3D4,M.Wood)
    rim(m,p*cf(0,4.16,0),9.57,.28,0xD87744)
    disc(m,p*cf(0,4.33,0),4.12,.26,green)
    for k=-1,1 do
     orb(m,p*cf(k*1.01,4.95,k==0 and -.93 or .44),1.62,1.42,1.61,k==0 and rose or brass)
    end
    for k=0,3 do
     local seat=p*rot(0,k*pi/2,0)*cf(0,0,6.5)
     disc(m,seat*cf(0,1.1,0),2.51,2.2,wood,M.Wood)
     disc(m,seat*cf(0,2.11,0),3.84,.7,0xC04C38,M.SmoothPlastic)
    end
   end
  elseif x>0 then
   awning(m,f*cf(0,11.24,7.85),17,2.03,0x177467)
   plaque(m,f*cf(0,15.46,8.21),19.26,4.49,"PERABOT",green)
   box(m,q(42,5,1.3),32,10,.54,0x593927,M.Wood)
   box(m,q(42,2,6),32,4,3,green,M.WoodPlanks)
   box(m,q(42,4,6),33,.67,3.66,cream,M.Wood)
   plaque(m,q(42,2.08,7.65),17,2.53,"DEKOR RUMAH",wood)
   for i=-1,1,2 do
    box(m,q(42+11*i,6,1.81),9,8.4,.45,wood,M.Wood)
    for j=1,2 do
     box(m,q(42+11*i,j*4,2.73),9,.39,2.65,cream)
     if i==1 then A.duck(m,q(42+11*i,4*j+.21,2.67),1.04)
     else shape(m,"Mug",q(31,4*j+1.1,2.74),4.34,1.8,3.53,j==1 and cream or rose) end
    end
   end
   local clerk=A.figure(m,3,1) clerk:ScaleTo(1.57) clerk:PivotTo(q(42,3.42,3.84))
   for i,j in {2,6,9} do
    local obj=furnish(m,cf(),j,3,1,111) obj:ScaleTo(.34)
    local center,size=obj:GetBoundingBox()
    obj:PivotTo(obj:GetPivot()+(q(30+(i-1)*6+(i==3 and 10 or 0),4.36+size.Y/2,6).Position-center.Position))
   end
  else
   box(m,q(-42,7.22,1.4),33,13.79,1.14,wood,M.Wood)
   box(m,q(-42,7.11,2.14),32.01,12.55,.51,navy)
   plaque(m,q(-42,15.06,2),19.68,4.29,"JUARA SERVER",navy,cream)
   S.rows={}
   for i=1,5 do
    local sign=A.sign(m,q(-42,14.06-2.34*i,2.5),29,2.03,"",navy,i==1 and 0xFFE077 or white)
    S.rows[i]=sign.SurfaceGui.TextLabel
   end
  end
 end
 for j=-1,1,2 do
  tree(m,q(j*57,0,11),6,j+4)
  lamp(m,q(j*59,0,17),8)
  garden(m,q(j*61,0,11),3.21,3)
 end
end
local function carts(m)
 local cart=cf(R.Kiosk)*rot(0,pi/2,0)
 box(m,cart*cf(0,2.37,0),11.6,2.84,4.7,0xD44E55,M.Wood)
 box(m,cart*cf(0,3.89,0),12,.45,5.17,cream)
 for _,i in {-1,1} do
  box(m,cart*cf(i*5.3,6.3,0),.47,5.5,.47,wood)
  disc(m,cart*cf(3.66*i,1.37,2.47)*rot(pi/2,0,0),2.81,.63,navy)
  rim(m,cart*cf(3.66*i,1.37,2.84)*rot(pi/2,0,0),2.52,.24,brass)
 end
 awning(m,cart*cf(0,8.81,-2.3),7,1.83,rose)
 plaque(m,cart*cf(0,9.71,.66),9.41,3.16,"TOKO",wood)
 for j=-1,1 do disc(m,cart*cf(j*3.2,4.55,0),1.26,.96,cream) A.cap(m,cart*cf(j*3.2,5.16,0),.78) end
 local podium=cf(R.Podium)*rot(0,-pi/2,0)
 for j=-1,1 do
  box(m,podium*cf(j*3.61,1.4,0),3.51,j==0 and 4.31 or 2.78,4.72,cream,M.Marble)
  box(m,podium*cf(j*3.61,j==0 and 3.65 or 2.83,0),3.55,.37,4.77,green)
 end
 plaque(m,podium*cf(0,1.82,2.59),10.91,3,"JUARA",navy)
 disc(m,podium*cf(0,4,0),3.63,.52,brass)
 disc(m,podium*cf(0,5.3,0),1.16,2.55,brass)
 shape(m,"Mug",podium*cf(.78,7.24,0),7.43,3.28,6,brass,M.Metal)
 shape(m,"Loop",podium*cf(-3.29,7.56,0)*rot(pi/2,0,0),2.38,.61,2.38,brass,M.Metal)
end

local function vacant(m,index)
 local o=cf(index*42,0,R.StreetZ)
 local k=math.abs(index)%3
 local p=o*cf(-6,0,2)*rot(0,.24*math.sin(index),0)
 if k==2 then
  for i=1,3 do
   local book=p*cf(0,1.42+(i-1)*2.78,0)*rot(0,.15*sin(i*4),0)
   local c=({green,rose,0x416181})[i]
   box(m,book,17.65,2.44,12.5,cream,M.Sandstone)
   for j=-1,1,2 do box(m,book*cf(0,1.25*j,0),18.61,.28,13.4,c) end
   box(m,book*cf(-9.06,0,0),.68,2.64,13.26,c)
   box(m,book*cf(2.4,.18,6.74),1.84,.08,2.16,brass)
  end
  shape(m,"Mug",p*cf(0,10.46,0),9.56,4.1,7.83,0xE88C51)
  garden(m,o*cf(11,0,9),4.7,4)
 elseif k==0 then
  for i=-1,1,2 do
   local pot=p*cf(7*i,0,0)
   disc(m,pot*cf(0,3,0),9,6,0xC25839,M.Sandstone)
   rim(m,pot*cf(0,6,0),10,.96,0xFFAE71)
   tree(m,pot*cf(0,5.93,0),i==1 and 9 or 12,3+i)
  end
 else
  tree(m,p,16,index)
  for j=1,3 do garden(m,o*cf(j*5-1,0,5*sin(j*2)),4.4,j) end
 end
end
local function row(self,index)
 local p=cf(index*42,0,R.StreetZ)
 local m=A.model(self.root,"Jalur "..index)
 box(m,p*cf(0,.043,25),42,.25,15,stone,M.Limestone)
 box(m,p*cf(0,.13,25),42,.121,13,0xC3A280,M.Cobblestone)

 if math.abs(index)>=2 then
  box(m,p*cf(0,1,41.35),42,2,1.47,0x578348,M.Grass)
  for j=-2,2 do shape(m,"Canopy",p*cf(8.2*j,1.52,41.32)*rot(0,.22*j,0),9,2.82,3.7,0x649442) end
  tree(m,p*cf(-18,0,39),7+index%3,index)
  garden(m,p*cf(4,0,37),3.28,index)
  lamp(m,p*cf(15,0,34),8)
  
  tree(m,p*cf(13,0,-31),13,index+1)
  shape(m,"Canopy",p*cf(0,2,-39),51,18,32,0x5E955C)
 end
 self.streets[index]=m
end
local function figure(m,w,k,at,scale)
 local mascot=A.figure(m,w,k)
 mascot:ScaleTo(scale)
 mascot:PivotTo(at)
 local pose,size=mascot:GetBoundingBox()
 mascot:PivotTo(at+v(0,at.Y-pose.Y+size.Y*.5,0))
 return mascot
end
local function selectMini(self,n)
 if self.display then self.display:Destroy() end
 self.id=(n-1)%12+1
 local w,k=math.ceil(self.id/3),(self.id-1)%3+1
 self.caption.Text=R.Worlds[w].names[k]
 self.display=figure(self.root,w,k,self.stage*cf(0,2.61,0),2.1)
 self.origin=self.display:GetPivot()
end
local function stream(self,S,pos)
 local near=(pos-v(0,0,R.StreetZ+8)).Magnitude
 if near<174 and not self.market then
  self.market=A.model(self.root,"Pasar")
  market(self,self.market,S,self.furnish)
 elseif near>197 and self.market then
  self.market:Destroy() self.market=nil S.rows={}
 end
 local center=(pos-R.Plaza).Magnitude
 if center>235 and self.core.Parent then
  self.core.Parent=nil
 elseif center<212 and not self.core.Parent then self.core.Parent=self.root end
 for i,spot in R.Gates do
  local distance=(pos-R.Plaza-spot).Magnitude
  if distance<122 and not self.facades[i] then
   local m=A.model(self.root,R.Worlds[i].name)
   self.facades[i]=m
   portal(self,m,i)
  elseif distance>143 and self.facades[i] then
   self.facades[i]:Destroy() self.facades[i]=nil self.motes[i]=nil
   if i==2 then self.bubbles={} elseif i==4 then self.wheel=nil end
  end
 end
 local south=(pos-R.Plaza-v(0,0,60)).Magnitude
 if south<121 and not self.south then
  self.south=A.model(self.root,"Festival")
  stage(self,self.south)
 elseif south>143 and self.south then
  self.south:Destroy() self.south=nil
 end
end
function P.start(S,furnish)
 local root=S.root
 local self={root=root,streets={},mascots={},foam={},motes={},bubbles={},step=0,next=0,old={}}
 S.town=self
 local settings={ClockTime=15.45,Brightness=2.22,ExposureCompensation=-.14,
  Ambient=A.color(0xA0AAAE),OutdoorAmbient=A.color(0xB4C2D2),FogStart=91,FogEnd=228,FogColor=A.color(0xB7DCFA),
  GlobalShadows=true,ShadowSoftness=.35,ColorShift_Top=A.color(0x3B2414)}
 for k,val in settings do self.old[k]=Light[k] Light[k]=val end
 self.grade=U.node("ColorCorrectionEffect",Light,{Name="Kampung Sore",Contrast=.035,Saturation=-.03,TintColor=A.color(0xFFFBF6)})
 self.sun=U.node("SunRaysEffect",Light,{Name="Sinar Sore",Intensity=.027,Spread=.83})
 local scenery=A.model(root,"Alun-Alun")
 landscape(self,scenery)
 fountain(self,scenery)
 clockhouse(self,scenery)
 carts(scenery)
 self.core=scenery self.facades={} self.furnish=furnish self.id=7
 S.rows={}
 stream(self,S,R.Plaza+v(0,0,37))
 for _,obj in scenery:GetDescendants() do
  if obj:IsA("BasePart") and obj.Size.Magnitude<5 then obj.CastShadow=false end
 end
 self.oldZoom=Player.CameraMinZoomDistance
 Player.CameraMinZoomDistance=20
 task.delay(.29,function()
  if S.town==self then Player.CameraMinZoomDistance=self.oldZoom end
 end)
end
function P.stop(S)
 local self=S.town if not self then return end
 S.town=nil
 if self.core then self.core:Destroy() end
 for k,val in self.old do Light[k]=val end
 self.grade:Destroy() self.sun:Destroy()
 U.plazaBed(nil)
end
local function guide(self,S,p)
 local nav=U.frame(p,455,65,370,54,U.paper,18,2)
 self.nav=nav nav.Visible=false
 self.arrow=U.text(nav,"↑",8,0,41,54,33,green)
 self.distance=U.text(nav,"",48,0,263,54,20,U.ink)
 U.button(nav,"×",317,3,47,47,U.red,function() self.goal=nil nav.Visible=false end)
 if not S.expanded then return end
 local row=U.frame(p,370,568,540,60,U.paper,20,2)
 local goals={{"Galeri",R.Stage},{"Latihan",R.Plaza+R.Steps[1]},{"Kedai",v(0,0,R.StreetZ+10)}}
 U.text(row,"Arah ke",4,2,102,55,19,green)
 for i,goal in goals do
  U.button(row,goal[1],108+(i-1)*143,5,136,50,U.mint,function()
   self.goal=goal self.route={}
   local root=Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
   if root then
    local from=root.Position-R.Plaza
    local side=from.X<0 and -1 or 1
    if math.abs(from.X)<3 then side=goal[2].X<0 and -1 or 1 end
    local function waypoint(x,z) table.insert(self.route,R.Plaza+v(x,0,z)) end
    if goal[1]=="Kedai" then
     if from.Z>17 then waypoint(side*22,14) end
     if from.Z> -38 then waypoint(side*27,-34) end
     if from.Z> -85 then waypoint(side*28,-82) end
     if from.Z> -100 then waypoint(side*27,-105) end
    else
     if from.Z< -110 and math.abs(from.X)>56 then waypoint(from.X,-106) end
     if from.Z< -95 then waypoint(side*28,-104) end
     if from.Z< -55 then waypoint(side*27,-48) end
     if from.Z< -10 then waypoint(side*22,-10) end
     if from.Z<8 then waypoint(side*21,23) end
    end
   end
   S.expanded=false S.refresh()
  end,19)
 end
end
local function compass(self,S,pos)
 if S.page or not self.nav or not self.nav.Parent then return end
 if self.goal and not S.expanded then
  local offset=self.goal[2]-pos
  local distance=(offset*v(1,0,1)).Magnitude
  if distance<14 then
   self.goal=nil self.nav.Visible=false U.cue(1.2) return
  end
  while self.route[1] and ((self.route[1]-pos)*v(1,0,1)).Magnitude<7 do table.remove(self.route,1) end
  if self.route[1] then
   offset=self.route[1]-pos
   distance=(offset*v(1,0,1)).Magnitude
   for j,pt in self.route do distance+=(pt-(self.route[j+1] or self.goal[2])).Magnitude end
  end
  local cam=workspace.CurrentCamera
  local ahead=cam.CFrame.LookVector*v(1,0,1)
  if ahead.Magnitude>.01 then
   local localDir=CFrame.lookAt(Vector3.zero,ahead):VectorToObjectSpace(offset)
   self.arrow.Rotation=math.deg(math.atan2(localDir.X,-localDir.Z))
  end
  self.nav.Visible=true
  self.distance.Text=self.goal[1].."   •   "..math.ceil(distance).." stud"
 else self.nav.Visible=false end
end
function P.controls(S,p)
 local self=S.town
 guide(self,S,p)
 local ui=U.frame(p,420,536,440,82,U.paper,24,3)
 self.panel=ui ui.Visible=false
 U.button(ui,"<",9,9,64,64,cream,function() selectMini(self,self.id-1) end)
 U.button(ui,">",366,9,64,64,cream,function() selectMini(self,self.id+1) end)
 self.choose,self.label=U.button(ui,"Pakai di lobi",81,11,277,60,U.gold,function() S.call("showcase",self.id) end,23)
 local train=U.frame(p,419,80,442,56,U.paper,16,2)
 self.train=train train.Visible=false
 self.clock=U.text(train,"",6,3,430,50,21,navy)
end
function P.near(S,pos,tm)
 local self=S.town
 if not self then return end
 stream(self,S,pos)
 local delta=pos-R.Plaza
 local limit=math.ceil((game.Players.MaxPlayers+3)*.5)
 local ix=math.round(pos.X/42)
 local busy={}
 for _,other in game.Players:GetPlayers() do
  local slot=other:GetAttribute("TRSlot")
  if slot then busy[math.round(R.roomPoint(slot).X/42)]=true end
 end
 if math.abs(pos.Z-R.StreetZ)<153 then
  for j=math.max(-limit,ix-4),math.min(limit,ix+4) do
   if not self.streets[j] then row(self,j) end
   local lane=self.streets[j]
   if math.abs(j)>1 then
    local park=lane:FindFirstChild("Kebun")
    if busy[j] then
     if park then park:Destroy() end
    elseif not park then vacant(A.model(lane,"Kebun"),j) end
   end
  end
 end
 for j,m in self.streets do
  if math.abs(j-ix)>5 or math.abs(pos.Z-R.StreetZ)>171 then m:Destroy() self.streets[j]=nil end
 end
 local bed=if math.abs(pos.Z-R.StreetZ)<32 and math.abs(pos.X)<62 then "Warung" elseif delta.Magnitude<22 or (delta-R.Gates[2]).Magnitude<21 then "Tetes" elseif (delta-R.Gates[4]).Magnitude<26 then "Pagi" else "Kebun"
 if self.bed~=bed then U.plazaBed(bed) self.bed=bed end
 for i,x in self.mascots do
  local range=(x.at.Position-pos).Magnitude
  if not x.model and range<101 then x.model=figure(self.root,i,1,x.at,1.37) x.origin=x.model:GetPivot()
  elseif x.model and range>115 then x.model:Destroy() x.model=nil end
 end
 local range=(pos-R.Stage).Magnitude
 if not self.display and self.south and range<81 then selectMini(self,self.id)
 elseif self.display and range>99 then self.display:Destroy() self.display=nil end
 if S.page then return end
 self.panel.Visible=range<21 and not S.expanded
 if self.panel.Visible then
  local look=Player:GetAttribute("TRMini") or 0
  local same=math.floor(look/100)==math.ceil(self.id/3) and math.floor(look/10)%10==(self.id-1)%3+1
  self.label.Text=same and "Dipakai" or "Pakai "..self.caption.Text
 end
 self.train.Visible=(delta-v(26,4,60)).Magnitude<31 and not S.expanded
 if self.train.Visible then
  local msg="Lompat berurutan dari 1 ke 5"
  if self.step==5 then msg="Selesai!   "..string.format("%.1f dtk   •   Rekor %.1f",self.elapsed,self.best)
  elseif self.step>0 then msg=string.format("Latihan   %d / 5    •    %.1f dtk",self.step,tm-self.since) end
  self.clock.Text=msg
 else self.step=0 end
end
function P.animate(S,hr,tm)
 local self=S.town
 if not self then return end
 compass(self,S,hr.Position)
 if self.train and self.train.Visible and not S.page then
  local hum=hr.Parent:FindFirstChildOfClass("Humanoid")
  if hum and hum.FloorMaterial~=M.Air then
   local foot=R.center(hr,hum)-v(0,3,0)-R.Plaza
   for i,step in R.Steps do
    local delta=foot-step
    if math.abs(delta.Y)<.7 and delta.Magnitude<4.43 then
     if i==1 and self.step~=1 then self.step=1 self.since=tm U.cue(1.1)
     elseif i==self.step+1 then
      self.step=i U.cue(1.1+i*.17)
      if i==5 then
       self.elapsed=tm-self.since self.best=math.min(self.best or math.huge,self.elapsed) U.sfx("ready")
      end
     end
     break
    end
   end
   if foot.Y<.58 and self.step<5 then self.step=0 end
  end
 end
 if tm<self.next then return end
 self.next=tm+1/25
 local quiet=U.reduce
 if self.quiet~=quiet then
  self.quiet=quiet self.dust.Enabled=not quiet
  for _,e in self.motes do e.Enabled=not quiet end
 end
 local time=tm%86400
 if not self.last or tm>self.last+2 then
  self.last=tm
  self.minute.CFrame=self.dial*rot(0,0,-time*pi/1800)*cf(0,1.48,1.12)
  self.hour.CFrame=self.dial*rot(0,0,-time*pi/21600)*cf(0,1.07,1.35)
 end
 if quiet then return end
 if (hr.Position-R.Plaza).Magnitude<111 then
  self.crown:PivotTo(O*cf(0,11.68+.32*sin(tm*2),0)*rot(0,tm*.41,0))
  if self.wheel then self.wheel:PivotTo(self.rotor*rot(0,0,tm*.58)) end
  for _,item in self.bubbles do item[1].CFrame=item[2]+v(0,.8*sin(tm*1.14+item[3]),0) end
  if (hr.Position-R.Plaza).Magnitude<52 then
   for _,item in self.foam do local a=item[3] item[1].CFrame=item[2]*cf(.48*cos(a),.17+.63*math.abs(sin(tm*3+a)),.55*sin(a)) end
  end
 end
 if self.display then self.display:PivotTo(self.origin*rot(0,.42*sin(tm*.9),.024*cos(tm*2))) end
 for i,x in self.mascots do
  if x.model then x.model:PivotTo(x.origin*rot(0,.25*sin(tm+i),.032*cos(tm*2+i))) end
 end
end
function P.waitDecor(m,f)
 shape(m,"Tile",f*cf(-12.55,8.36,-16.24),6.24,5.1,.52,wood)
 blossom(m,f*cf(-12.55,8.36,-15.85),3.4,rose)
 for i=-1,1,2 do
  local p=f*cf(i*20.3,9.74,-16.3)
  shape(m,"Tile",p,6.8,6.8,.58,wood)
  shape(m,"Tile",p*cf(0,0,.34),6.1,6.1,.25,cream)
  if i==1 then blossom(m,p*cf(0,0,.69),4.3,rose)
  else shape(m,"Mug",p*cf(0,.12,.79),4.63,2.6,1.2,green) end
 end
 for j=-6,6 do
  local a=j*3.6 local y=15.9-2.3*cos(.22*j)
  if j<6 then A.link(m,f,v(a,y,-15.2),v(a+3.6,15.9-2.3*cos(.22*(j+1)),-15.2),.084,wood) end
 end
end
P.flower=blossom
function P.gable(m,o,paint) shape(m,'Gable',o,39.6,6.32,.91,paint,M.WoodPlanks) end
return P
