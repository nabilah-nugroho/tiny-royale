local RS=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local Art=require(RS:WaitForChild("Art"))
local Rules=require(RS:WaitForChild("Rules"))
local Interiors=require(script.Parent:WaitForChild("Interiors"))
local Arena={}
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local C=Art.C
local b,d,h=Art.ball,Art.disc,Art.box
local kit=RS:WaitForChild("KedaiShapes")
local mat=Enum.Material
local function sculpt(m,k,f,x,y,z,col,material)
 local p=kit[k]:Clone()
 p.Size=v(x,y,z) p.CFrame=f p.Color=Art.color(col) p.Material=material or mat.SmoothPlastic
 p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=y+z>10
 p.Parent=m return p
end
local function band(m,f,width,thick,depth,color,wide)
 return sculpt(m,wide and "Loop" or "Rim",f*rot(0,0,pi/2),thick,width,depth,color)
end
local function finish(arena,w,o)
 for _,sign in arena.root:GetDescendants() do
  if sign:IsA("SurfaceGui") and sign.Parent.Name=="Papan" then
   local size=sign.Parent.Size
   sign.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
   sign.CanvasSize=Vector2.new(math.ceil(92*size.X/size.Y),92)
   local label=sign:FindFirstChildOfClass("TextLabel")
   if label then label.Size=UDim2.fromScale(.93,.88) label.Position=UDim2.fromScale(.035,.06) end
  end
 end
 local m=Art.model(arena.root,"Mini • "..Rules.Worlds[w].name)
 local function tile(at,x,y,z,color,material)
  return sculpt(m,"Tile",at*rot(pi/2,0,0),x,z,y,color,material)
 end
 local function beam(at,x,y,z,color,material)
  return h(m,at,x,y,z,color,false,"Detail",material or mat.Wood)
 end
 local function flower(at,r,col)
  sculpt(m,"Petal",at,r,r,.19*r,col)
  b(m,at*cf(0,0,r*.115),r*.47,r*.47,r*.24,C.yellow)
 end
 for _,p in arena.pads do
  local f=cf(p.at)
  band(m,f,13.94,.4,13.94,0x274D49)
  band(m,f*cf(0,.03,0),14.9,.17,14.9,p.kind=="rush" and C.yellow or C.mint).Material=mat.SmoothPlastic
 end
 if w==1 then
  local arch=o*cf(0,0,125)
  for _,i in {-1,1} do
   d(m,arch*cf(i*19,10,0),2.6,20,0x965538)
   d(m,arch*cf(i*19,2,0),4,4,0xDDA05E)
  end
  for j=0,14 do
   local angle=j*pi/15
   local p=arch*cf(0,20,0)*rot(0,0,angle)
   Art.link(m,p,v(19,0,0),v(19*cos(pi/15),19*sin(pi/15),0),2.39,0xA5663B)
   b(m,p*cf(19,1.14,0),6.5,7,6.22,j%2==0 and C.green or C.leaf)
   for _,i in {-1,1} do flower(p*cf(20,0,3*i)*rot(0,i==1 and 0 or pi,0),j%3==1 and 6 or 3.4,j%3==1 and C.rose or C.milk) end
  end
  local glass=o*cf(88,26,88)
  for z=-18,18,9 do
   for j=0,7 do
    local a=glass*cf(0,0,z)*rot(0,0,j*pi/8)
    Art.link(m,a,v(22,0,0),v(22*cos(pi/8),22*sin(pi/8),0),.62,0x366660)
    if z<18 then beam(a*rot(0,0,pi/16)*cf(21.5,0,4.5),.25,8.53,9,0x7BE5F7,mat.Glass).Transparency=.71 end
   end
   for _,i in {-1,1} do d(m,glass*cf(i*22,-13,z),.71,26,0x375555) end
  end
  for _,i in {-1,1} do
   beam(glass*cf(i*22,0,0),1.44,1.23,37,0x295C55)
   local a=o*cf(15*i,12,-3)
   d(m,a*cf(0,9,0),1.05,19,C.green) flower(a*cf(0,19,0),13,C.rose)
  end
  local p=o*cf(-27,0,108)
  d(m,p*cf(0,10,0),4,20,0xFFE6B5) Art.cap(m,p*cf(0,19,0)*rot(.04,0,.17),10)
 elseif w==4 then
  local p=o*cf(-13,12,-6)*rot(0,.26,0)
  d(m,p*cf(0,14,0),1.58,28,C.bark)
  beam(p*cf(0,21,0),42,2,2,0xC58342)
  for _,i in {-1,1} do
   d(m,p*cf(i*11,21,0)*rot(0,0,pi/2),3.45,14,0xEBC28A)
   d(m,p*cf(i*17,21,0)*rot(0,0,pi/2),3.68,2,0xAF5637)
  end
  sculpt(m,"Tile",p*cf(0,16,0),16,17,9,0xF0B65B,mat.Fabric)
  b(m,p*cf(0,32,0),17,16,16,0xF3C58E)
  Art.face(m,p*cf(0,32,7.51),5)
  Art.hat(m,p*cf(0,37,0)*rot(.046,0,.09),8.46)
  d(m,p*cf(0,24,0),8.7,4,0xD23C3A)
  beam(p*cf(0,17,5),11,13,1,0xD23C3A,mat.Fabric)
  sculpt(m,"Crown",p*cf(0,17,5.5)*rot(0,0,pi/2),4,8,2,0xFFC334)
  for i=0,3 do
   local a=o*rot(0,i*pi/2,0)
   for j=1,15 do
    local plant=a*cf(49+j*5,0,49+4*sin(j))
    for n=-1,1 do
     local stalk=plant*rot(.3*n,.51*j,-.36*n)
     b(m,stalk*cf(0,4,0),1,9+cos(j),1.7,0x92B722)
     b(m,stalk*cf(0,9,0),1.44,4.3,1.65,0xFFD448)
    end
   end
   local walk=a*cf(88,0,129)
   for j=-6,6 do beam(walk*cf(0,.28,3.43*j),16,.4,3.31,j%2==0 and 0xC97F3F or 0xDA924D) end
   for _,k in {-1,1} do
    for j=-1,1 do d(m,walk*cf(8*k,2.3,21*j),.9,5,C.bark) end
    beam(walk*cf(k*8,4,0),1,1,43,C.wood)
   end
  end
 end
 if w==2 then
  local drape=o*cf(-91,0,-173)
  Art.link(m,drape,v(-67,90,0),v(67,90,0),1.12,0xD3DAEF)
  for j=-6,6 do
   local p=drape*cf(j*9.82,0,1.6*cos(j*pi))
   beam(p*cf(0,46,0),10.22,78,3.7,j%2==0 and 0xC93978 or 0xE94B91,mat.Fabric)
   beam(p*cf(0,81,0),10.33,10,3.95,j%2==0 and 0xFB71A5 or 0xFF94B5,mat.Fabric)
   band(m,p*cf(0,87,0)*rot(pi/2,0,0),9,1,10,0xFFDA86)
  end
  local function badge(a)
   for j=-1,1 do beam(a*cf(8*j,0,0)*rot(0,0,-j*.34),9,j==0 and 23 or 17,1,0xFFCF56,mat.SmoothPlastic) end
   beam(a*cf(0,-9,0),21,4,1.3,0xFFBC41,mat.SmoothPlastic)
  end
  badge(drape*cf(31,44,5))
  local vanity=o*cf(103,0,187)*rot(0,pi,0)
  sculpt(m,"Tile",vanity*cf(0,67,0),116,73,4,0xFFC27B)
  sculpt(m,"Tile",vanity*cf(0,67,2.26),107,66,1.5,0x8CA4D8,mat.Glass)
  for j=-3,3 do
   local p=vanity*cf(j*15,99,5)
   b(m,p,6.5,6.5,6.5,0xFFE897).Material=mat.Neon
  end
  for _,j in {1,2} do beam(vanity*cf(-37+j*10,67,3.12)*rot(0,0,-.46),j==1 and 3 or 9,58,.14,0xDCFDFF,mat.Glass).Transparency=.44 end
  local cabinet=o*cf(0,47,-181)
  sculpt(m,"Tile",cabinet,37,41,17,C.milk)
  sculpt(m,"Tile",cabinet*cf(0,0,9),33,37,1,0xB9E7FF)
  for i=0,1 do beam(cabinet*cf(0,0,10)*rot(0,0,i*pi/2),6,21,1,0xFD485E,mat.SmoothPlastic) end
  for j=1,16 do
   local r=2+j%4
   local p=o*cf(-91+48*sin(j*4),24+(j*17)%50,96+35*cos(j*1.3))
   b(m,p,r*2,r*2,r*2,0x9AECFF).Transparency=.58
   b(m,p*cf(-r*.43,r*.55,-r*.676),r*.49,r*.26,r*.28,C.milk).Material=mat.Neon
  end
  local tub=o*cf(-98,0,97)
  for _,z in {-1,1} do
   beam(tub*cf(0,13,39.21*z),109,1.3,.6,0x65BBC5,mat.SmoothPlastic)
   beam(tub*cf(0,10.9,39.21*z),109,.62,.6,0xA4EAED,mat.SmoothPlastic)
   for k=-2,2 do flower(tub*cf(k*19,6,39.52*z)*rot(0,z<0 and pi or 0,0),6,C.sea) end
  end
  local t=o*cf(94,0,-110)*rot(0,-.26,0)
  band(m,t*cf(0,32,7),66,4.3,76,0xF4FBFF,true)
  band(m,t*cf(0,34.14,7),63,.33,73,0xD5EFFA)
  band(m,t*cf(0,23.4,7),59,2,59,0xCAEDF4)
  local sink=o*cf(105,0,116)*rot(0,pi,0)
  band(m,sink*cf(0,36,0),45,1.4,45,C.milk)
  -- Toothbrush tumbler with three angled handles and bristles.
  local cup=sink*cf(-34,31,1)
  d(m,cup*cf(0,7,0),7,14,0xFF9375)
  d(m,cup*cf(0,14,0),6.6,.3,0x753C49)
  band(m,cup*cf(0,14,0),15,.92,15,C.cream)
  for j=-1,1 do
   local u=cup*cf(j*2,7,0)*rot(0,j*.55,-j*.24)
   local color=({C.mint,C.lemon,C.rose})[j+2]
   d(m,u*cf(0,14,0),1.16,28,color)
   sculpt(m,"Badge",u*cf(0,29,0)*rot(0,0,pi/2),10,3.2,1.9,color)
   for i=0,3 do beam(u*cf(0,26+i*2,1.98),2.71,1.74,2.81,i%2==0 and C.milk or 0xA6EBFB,mat.SmoothPlastic) end
  end
  for side=0,3 do
   local a=o*rot(0,side*pi/2,0)
   for j=0,2 do
    local f=a*cf(-18,2+j*4,53)*rot(0,.086*j,0)
    tile(f,25.7,4.09,15.55,j==1 and C.milk or 0xF7839B,mat.Fabric)
    for _,i in {-1,1} do tile(f*cf(8*i,0,0),1.3,4.24,15.69,j==1 and C.sea or C.cream,mat.Fabric) end
   end
   tile(a*cf(35,3,25),18.61,6.14,10.59,0x75D9C4)
   for k=-4,4 do
    local p=a*cf(35*k,33,-189.77)
    band(m,p*rot(pi/2,0,0),10,.45,10,0x95EDF4)
    b(m,p*cf(3.9,4.8,.2),2,2,.6,C.milk)
   end
  end
 elseif w==3 then
  local stall=o*cf(-53,0,-112)
  for _,j in {-1,1} do
   local roof=stall*cf(0,65,18*j)*rot(.413*j,0,0)
   beam(roof,190,4.7,41,0x8E3A2C)
   for k=-15,15 do
    d(m,roof*cf(k*6.1,2.1,0)*rot(pi/2,0,0),3.12,42,k%3==0 and 0xCA4836 or 0xD95B3C)
   end
   beam(stall*cf(88*j,28,19),5,56,6,0x23755E)
   beam(stall*cf(88*j,18,19),5.6,3,6.4,0xFFB544)
  end
  beam(stall*cf(0,56,34),193,6.6,5,0x763D2B)
  sculpt(m,"Tile",stall*cf(0,60,38),86,23,3.6,0xFFBD52)
  Art.sign(m,stall*cf(0,60,40.01),81,19,"WARTEG",0xAC3026,0xFFDF67)
  sculpt(m,"Crown",stall*cf(0,73,37)*rot(0,0,pi/2),9,19,19,C.yellow)
  for _,j in {-2,-1,1,2} do
   local lamp=stall*cf(math.sign(j)*(35+math.abs(j)*17),44,31)
   d(m,lamp*cf(0,6,0),.6,12,C.eye)
   b(m,lamp,7,8,7,0xFFCA67).Material=mat.Neon
   d(m,lamp*cf(0,2.65,0),5,1.44,0x8C4125)
   if math.abs(j)==1 then
    local glow=Instance.new("PointLight") glow.Color=Art.color(0xFFAE55) glow.Range=33 glow.Brightness=1.85 glow.Parent=b(m,lamp,1,1,1,C.lemon)
   end
  end
  local q=o*cf(112,64,-129)*rot(1.04,-.25,.14)
  d(m,q,28,42,0x595775,false,"Panci").Material=mat.Metal
  band(m,q*cf(0,21,0),60,4,60,0xCEC6D4)
  d(m,q*cf(0,21.1,0),26.6,.8,0x452738)
  for _,j in {-1,1} do band(m,q*cf(29*j,9,0)*rot(pi/2,0,0),20,4,16,0x434059,true) end
  local start=(q*cf(0,21.6,16)).Position
  local stop=(o*cf(102,1,-81)).Position
  for j=0,12 do
   local u=j/12
   local a=cf(start:Lerp(stop,u)+v(0,math.sin(pi*u)*5,6*math.sin(pi*u)))
   b(m,a,24-8*sin(u*pi),14,17,0xF57621)
   b(m,a*cf(-3,1,5.82),9,12,6,0xFFA82D)
   if j%2==0 then b(m,a*cf(7*cos(j*2),0,8.1),4.6,3.3,3.6,j%4==0 and C.green or C.red) end
  end
  for j=1,7 do
   local p=o*cf(103+14*cos(j),.31,-86+7*sin(j))
   b(m,p,23,1.5,17,0xFF8926)
   b(m,p*cf(3,.687,1),5,.22,1.5,0xFFDF73)
  end
  for side=0,3 do
   local edge=o*rot(0,side*pi/2,0)*cf(0,0,-212)
   for j=-2,2 do
    local a=edge*cf(78*j,0,0)
    local ht=62+15*cos(j*4+side)
    beam(a*cf(0,ht/2,0),76,ht,32,j%2==0 and 0xBA7556 or 0xCDD4B6,mat.Plaster)
    beam(a*cf(0,ht,5)*rot(.27,0,0),84,6,52,0xB84231)
    for k=-1,1 do beam(a*cf(k*20,ht-13,16.9),11,16,2,0x543B4F) end
    if j%2==1 then
     local tree=a*cf(-20,ht,0)
     b(m,tree*cf(0,15,0),54,47,42,0x829E46)
     b(m,tree*cf(-20,10,0),34,36,33,0xA6C043)
    end
   end
  end
  for _,j in {-1,1} do
   local a=o*cf(44*j,0,-178)
   d(m,a*cf(0,51,0),1,102,0x68423A)
   beam(a*cf(0,78,3),26,42,1,0xBE3145,mat.Fabric)
   sculpt(m,"Crown",a*cf(0,79,4)*rot(0,0,pi/2),10,18,2,C.yellow)
  end
  local function stool(f,height,r)
   band(m,f*cf(0,1.05,0),18.63,1.35,18.63,0x423431)
   band(m,f*cf(0,height-2.2,0),18.42,.88,18.42,0xFFD278)
   band(m,f*cf(0,height-.11,0),20.42,.72,20.42,r)
   band(m,f*cf(0,height+.97,0),17.7,.21,17.7,0xFFF1AC)
   for i=0,7 do
    local z=f*rot(0,i*pi/4,0)
    d(m,z*cf(0,height*.48,8.95),.33,height-4.3,r)
   end
  end
  for _,side in {-1,1} do
   for i=-1,1 do stool(o*cf(59*side,0,30*i),15,0x922E21) end
   stool(o*cf(19*side,0,-51),12,0xCF4937)
   local f=o*cf(94*side,0,93)
   for _,z in {-1,1} do
    beam(f*cf(0,17,21.54*z),96,.68,.31,0xFFC970)
    for _,x in {-1,1} do
     beam(f*cf(40*x,2.1,16*z),5.55,3.87,5.55,0x246C59)
     beam(f*cf(40*x,12.3,16*z),5.45,.84,5.45,C.wood)
    end
   end
   band(m,f*cf(-22,19.64,0),29.7,.28,29.7,0x137F75)
   local glass=f*cf(30,18.7,-7)
   band(m,glass*cf(0,1,0),16.35,1.43,16.35,0xF5AD54)
   band(m,glass*cf(0,18,0),16,.83,16,0xFFD580)
   for i=1,5 do b(m,glass*cf(-2.9,6+i*1.8,7.25),.9,1.47,.62,0xFFCF8B) end
  end
  local cash=o*cf(-8,17,42)*rot(-.3,0,0)
  for _,j in {-1,1} do
   local f=cash*rot(0,j==1 and 0 or pi,0)
   beam(f*cf(0,0,5.53),14,5,.31,0x3E7561,mat.SmoothPlastic)
   Art.sign(m,f*cf(0,0,5.82),12,4,"Rp 12.000",0x144741,0xAAFF9E)
  end
  for i=-1,1 do
   local p=o*cf(111+i*34,0,-132)
   band(m,p*cf(0,42,0),28.7,1.3,28.7,0x242F39)
   band(m,p*cf(0,30,0),28.6,.75,28.6,0xFFCF62)
   for _,j in {-1,1} do d(m,p*cf(7*j,21,24.56)*rot(pi/2,0,0),1.63,1.54,0x252F32) end
  end
 else
  for side=0,3 do
   local a=o*rot(0,side*pi/2,0)
   for j=-2,2 do
    local p=a*cf(73*j,-18,-244-13*cos(j))
    sculpt(m,"Spire",p*rot(0,j,.11),125,105+32*cos(4*j+side),91,j%2==0 and 0x598984 or 0x73A292,mat.Grass)
   end
   if w==1 then
    for i=-2,2 do
     local q=a*cf(i*68,0,-184)
     local size=45+10*sin(i*4+side)
     d(m,q*cf(0,size*.5,0),1.68,size,C.pine)
     for _,sign in {-1,1} do b(m,q*cf(sign*6,size*.5,1)*rot(0,0,-sign*.85),18,7,5,C.leaf) end
     flower(q*cf(0,size,0)*rot(-.23,i*.27,.18*i),22,i%2==0 and C.cream or C.rose)
    end
    for j=-2,2 do
     local q=a*cf(j*24,12,-188.31)
     sculpt(m,"Badge",q*rot(0,0,pi/2),21,18,1.45,0xC48752,mat.Wood)
     d(m,q*cf(0,5,1)*rot(pi/2,0,0),.8,.56,0x664739)
    end
   else
    local pond=a*cf(93,0,93)
    for _,k in {-1,1} do
     beam(pond*cf(55*k,.12,0),1.6,.6,112,0xB69953,mat.Ground)
     beam(pond*cf(0,.12,55.6*k),108,.59,1.6,0xB69953,mat.Ground)
     for j=-2,2 do
      local leaf=pond*cf(k*51,.1,18*j)
      b(m,leaf*rot(0,0,k*.45),1.6,4.1+cos(j),2.4,C.green)
      b(m,leaf*cf(1.1,0,0)*rot(.3,0,-.6*k),1.5,5.4,2,C.leaf)
     end
    end
    local f=a*cf(0,0,-201)
    if side%2==0 then
     for _,j in {-1,1} do
      beam(f*cf(27*j,20,0),3.4,42,4,C.bark)
      beam(f*cf(0,43,11*j)*rot(j*.42,0,0),75,3.1,26,0xE5AB4D,mat.Grass)
     end
     beam(f*cf(0,34,0),61,3,5,C.wood)
     for i=-3,3 do beam(f*cf(i*8,29,0),5,8,1,i%2==0 and C.red or C.cream,mat.Fabric) end
    else
     local wheel=f*cf(0,28,18)
     for _,k in {-1,1} do beam(wheel*cf(k*6,-14,3.4)*rot(0,0,k*.39),3.17,32,2.5,C.bark) end
     band(m,wheel*rot(pi/2,0,0),52,4,52,C.bark)
     for j=0,9 do
      local spoke=wheel*rot(0,0,j*pi/5)
      beam(spoke*cf(0,13,0),1.27,26,2,C.wood)
      beam(spoke*cf(0,25,0),6,2,7,C.bark)
     end
     d(m,wheel*rot(pi/2,0,0),4,8,C.yellow)
    end
    for j=-1,1,2 do
     local p=a*cf(j*124,0,-203)
     for k=0,2 do
      local bundle=p*cf(k==2 and 0 or 10*(2*k-1),k==2 and 28 or 10,0)*rot(pi/2,0,0)
      d(m,bundle,10,23,0xE9AF4D).Material=mat.Grass
      for _,z in {-7,7} do band(m,bundle*cf(0,z,0),20.55,1.9,20.55,C.bark) end
     end
    end
   end
  end
 end
end
local function barrier(m,c,r,ht)
 local col=h(m,c*cf(0,ht*.5,0),r*2,ht,r*2,C.cream,true,"Collider")
 col.Transparency=1 col.CastShadow=false
end
local function pot(m,c,r)
 d(m,c*cf(0,.52*r,0),r,1.04*r,0xD97545,true)
 d(m,c*cf(0,1.064*r,0),1.127*r,.257*r,0xF48B56,true)
 d(m,c*cf(0,1.19*r,0),.923*r,.08*r,C.bark)
 for i=1,6 do
  b(m,c*rot(0,pi*i/3,0)*cf(.463*r,1.663*r,0)*rot(0,0,-.651),r*.623,r*1.7,r*.661,i%2==0 and C.leaf or C.green)
 end
end
local function pump(m,c,k,col)
 h(m,c*cf(0,.79*k,0),k,1.58*k,k*.882,col,true)
 d(m,c*cf(0,k*1.67,0),k*.318,k*.267,C.milk,true)
 d(m,c*cf(0,k*1.97,0),k*.112,k*.443,C.cream,true)
 h(m,c*cf(.17*k,k*2.239,0),k*.853,.158*k,.286*k,C.cream,true)
 h(m,c*cf(0,k*.832,k*.445),k*.672,k*.774,.2,C.milk)
 Art.flower(m,c*cf(0,.818*k,k*.463),k*.151,C.rose)
end
local function plate(m,c,r,number)
 for i=1,number do
  d(m,c*cf(0,i*1.162-.63,0),r*(.921+i*.007),1.16,C.milk,true)
  d(m,c*cf(0,i*1.162-.349,0),r*(.932+i*.007),.257,C.pine)
 end
end
local function tea(m,c,k)
 d(m,c*cf(0,k,0),k*.788,k*2,0xBE6027,true)
 d(m,c*cf(0,2*k,0),k*.864,.743,C.cream,true)
 for i=1,6 do
  h(m,c*rot(0,i*pi/3,0)*cf(k*.392,k*2.063,0)*rot(.146,0,.29),k*.404,k*.38,k*.38,0xFFC980)
  d(m,c*cf(.11*k,2*k,0)*rot(0,0,-.364)*cf(0,i*k*.204,0),k*.099,k*.21,i%2==0 and C.red or C.milk)
 end
 d(m,c*cf(-.56*k,2.19*k,.52*k)*rot(pi/2,0,0),.466*k,k*.153,C.green)
 d(m,c*cf(-.56*k,2.19*k,.61*k)*rot(pi/2,0,0),.398*k,k*.05,C.lemon)
end
local function rice(m,c,k)
 for i=-1,1,2 do
  local q=c*rot(0,0,.215*i)
  d(m,q*cf(0,.57*k,0),.207,1.247*k,C.green)
  b(m,q*cf(1.417,k*.441,0)*rot(0,0,-.57),1.603,k,1.493,C.leaf)
  Art.link(m,q,v(0,k*1.183,0),v(2.6,k*1.286,0),.22,0xC59934)
  Art.link(m,q,v(2.6,k*1.286,0),v(5.14,k*1.281-2.4,0),.2,0xC59934)
  for j=1,4 do
   b(m,q*cf(1.277*j,k*1.281-.272*(j-1)^2,0)*rot(0,0,.385),1.243,2.563,1.354,j%2==1 and C.lemon or C.yellow)
  end
 end
end
local function ramp(m,c,height,length,width,col)
 local a=math.atan(height/length)
 h(m,c*cf(0,height/2-.561,length/2)*rot(a,0,0),width,1.058,math.sqrt(height^2+length^2)+.491,col,true,"Rampa")
 for i=-1,1,2 do
  h(m,c*cf(i*(width*.5-.22),height/2-.524,length/2)*rot(a,0,0),.507,1.133,math.sqrt(height^2+length^2),C.cream)
 end
end
local function tableStage(m,c,stone,w,sign)
 local side=w==1 and C.green or w==2 and C.sea or w==3 and C.pine or C.bark
 for i=-1,1,2 do for j=-1,1,2 do h(m,c*cf(i*15,5.868,j*12),2.26,11.762,2.26,side,true,"Tiang") end end
 h(m,c*cf(0,11.42,0),35,1.19,29,stone,true,"Panggung",mat.WoodPlanks)
 for _,i in {-1,1} do
  local edge=c*cf(i*15.84,16,0)
  sculpt(m,"Badge",edge*rot(0,pi/2,0),14,1.55,3.65,w==1 and 0xF9D477 or C.wood,mat.Wood)
  for _,j in {-1,1} do
   d(m,c*cf(i*15,2.22,j*12),1.83,4.52,C.bark)
   d(m,c*cf(i*15,4.42,j*12),1.86,.47,0xF9CF68)
  end
 end
 h(m,c*cf(0,10.498,0),34.776,.726,28.878,side)
 ramp(m,c*cf(0,0,14.262),12,23,13,stone)
 ramp(m,c*cf(0,0,-14.262)*rot(0,pi,0),12,23,13,stone)
 for i=-1,1,2 do
  h(m,c*cf(i*15.842,14,0),3.33,4,13,side,true,"Pagar")
 end
 Art.sign(m,c*cf(-10.32,9.275,14.478),13.165,2.987,sign,side)
end
local function themeProp(w,m,c,k,n)
 if w==1 then
  if n==0 then pot(m,c,k)
  elseif n==1 then Art.log(m,c,k,k*1.075)
  elseif n==2 then
   d(m,c*cf(0,k*.628,0),k*.48,k*1.36,C.cream,true)
   Art.cap(m,c*cf(0,k*1.409,0),k*.76)
   local p=d(m,c*cf(0,1.63*k,0),k*1.159,.831,C.red,true) p.Transparency=1
  else
   h(m,c*cf(0,k*.578,0),2*k,1.16*k,k*1.148,0x66AE4B,true).Transparency=1
   sculpt(m,"Tile",c*cf(0,k*.574,0)*rot(pi/2,0,0),2.04*k,k*1.19,k*1.17,0x669842,mat.Grass)
   for j=-1,1 do b(m,c*cf(j*k*.647,k*1.014,0),k*.984,k*.729,k*1.125,C.leaf) end
   for _,side in {-1,1} do b(m,c*cf(side*k*.55,k*.48,k*.51),k*.92,k*.83,k*.46,side>0 and C.leaf or C.green) end
   Art.stem(m,c*cf(0,k*.88,0),k*.476,C.milk)
  end
 elseif w==2 then
  if n==0 then pump(m,c,1.326*k,C.rose)
  elseif n==1 then Art.duck(m,c*rot(0,-.874,0),k*.964) barrier(m,c,k*.729,1.5*k)
  elseif n==2 then
   for j=0,2 do h(m,c*cf(0,(j+.5)*k*.497,0)*rot(0,.128*j,0),2.318*k,k*.491,1.564*k,j==1 and C.milk or C.sea,true,"Handuk") end
  else
   h(m,c*cf(0,k*.421,0),k*2.183,k*.85,k*1.477,C.rose,true,"Sabun")
   for j=1,5 do b(m,c*cf(cos(j)*k*.748,.854*k,sin(j)*k*.581),k*.566,k*.532,k*.561,0xD1EEFF) end
  end
 elseif w==3 then
  if n==0 then tea(m,c,k)
  elseif n==1 then
   plate(m,c,k,math.floor(k*.92))
  elseif n==2 then
   plate(m,c,k,2)
   b(m,c*cf(0,2.31,0),1.76*k,k*1.8,k*1.647,C.milk)
   b(m,c*cf(0,2.31+k*.799,0),k*.822,k*.247,k*.635,0xFFAD32)
   barrier(m,c,.659*k,k+.862)
  else
   d(m,c*cf(0,k*.71,0),.65*k,1.49*k,0xE6452D,true)
   d(m,c*cf(0,k*1.574,0),.47*k,.257*k,C.lemon,true)
   d(m,c*cf(0,k*1.93,0),.159*k,.53*k,C.yellow,true)
   Art.sprout(m,c*cf(0,k*.638,k*.661),k*.478)
  end
 else
  if n==0 then
   for j=-1,1 do rice(m,c*cf(j*k*.689,0,sin(j)*2),k*1.62) end
   h(m,c*cf(0,2,0),k*1.694,4.033,k*.836,C.green,true)
  elseif n==1 then
   d(m,c*cf(0,k*.33,0),k*.963,k*.66,0xD6A234,true).Material=mat.Wood
   for _,y in {.11,.54} do d(m,c*cf(0,k*y,0),k*.98,.44,0x955430).Material=mat.Wood end
   for i=0,5 do b(m,c*rot(0,i*pi/3,0)*cf(0,k*.33,k*.962),.68,.73,.32,0xFFD882) end
   Art.hat(m,c*cf(0,k*.713,0),k*.76)
  elseif n==2 then
   Art.log(m,c,k*.708,.865*k) Art.log(m,c*cf(k,0,0),k*.516,k*1.1)
   Art.sprout(m,c*cf(0,.935*k,0),k*.612)
  else
   h(m,c*cf(0,k*.376,0),1.684*k,.753*k,k*1.24,0xCD9647,true)
   for i=-1,1,2 do h(m,c*cf(i*k*.46,k*.378,0),.724,k*.806,k*1.26,C.bark) end
  end
 end
end
-- Two side routes, each with a climbable lip and a single solid cover core.
local function stations(arena,w,o)
 local tint=({0x398961,0x5AAACC,0xBB4534,0x978447})[w]
 local cream=0xFFF0C8
 for _,side in {-1,1} do
  local m=Art.model(arena.root,({"Kebun Bibit","Rak Mandi","Bekal","Lumbung"})[w])
  local c=o*cf(side*132,0,0)*rot(0,side==1 and 0 or pi,0)
  local function slab(y,width,height,depth,col,material)
   return sculpt(m,"Tile",c*cf(0,y,0)*rot(pi/2,0,0),width,depth,height,col,material)
  end
  local material=({mat.Wood,mat.Fabric,mat.SmoothPlastic,mat.WoodPlanks})[w]
  h(m,c*cf(0,2.95,0),19,5.9,15,tint,true,"Deck").Transparency=1
  slab(2.94,20,5.86,16,tint,material)
  slab(5.53,20.32,.82,16.3,cream,material)
  slab(.58,20.14,.64,16.1,0x49313A)
  ramp(m,c*cf(-4,0,7.5),5.92,13,9,cream)
  for j=1,2 do
   local q=c*cf(-4,1,-16+j*3)
   h(m,q*cf(0,.985*(j-1),0),9,1.97*j,3.15,tint,true,"Step").Transparency=1
   sculpt(m,"Tile",q*cf(0,.985*(j-1),0)*rot(pi/2,0,0),9,3.18,j*1.97,tint,material)
  end
  local f=c*cf(4,5.94,0)
  local function jar(y,r,height,color)
   return d(m,f*cf(0,y,0),r,height,color)
  end
  local top=({9,10,8,9})[w]
  d(m,f*cf(0,top/2,0),4.1,top,tint,true,"Cover").Transparency=1
  if w==1 then
   jar(4,4.38,8,0xCA6640).Material=mat.Sandstone
   jar(8,4.98,1.92,0xEC9757) jar(9,4.46,.25,0x56392F)
   for j=1,5 do b(m,f*rot(0,j*1.257,0)*cf(2,11,0)*rot(0,0,-.84),3.6,7,2,j%2==0 and C.green or C.leaf) end
   Art.stem(m,f*cf(0,9,0),5,side==1 and 0xFA7699 or C.yellow)
  elseif w==2 then
   local soap=side==1 and 0xFF8FA9 or 0x74DFCE
   jar(4,4.42,8,soap) b(m,f*cf(0,8,0),8.85,4,8.85,soap)
   jar(10,2,1.8,cream) jar(12,.75,2,0xACBACD).Material=mat.Metal
   sculpt(m,"Tile",f*cf(-1.6,13,0),6,1.32,2,cream)
   Art.duck(m,f*cf(0,3.6,4.3),.65)
   for j=1,4 do b(m,f*cf(-4.8,j*.51,3-j),2,2,2,0xD6FAFF).Transparency=.43 end
  elseif w==3 then
   jar(3.4,4.5,6.8,cream) jar(7,4.86,.88,0xD44130) jar(7.8,4.32,.8,0xF56B42)
   jar(8.8,1.34,1.36,0x52353A)
   for _,i in {-1,1} do b(m,f*cf(i*4.58,5.63,0),2.94,1.16,2.3,0x633C32) end
   Art.sign(m,f*cf(0,3.51,4.56),6,3,side==1 and "SAMBAL" or "KUAH",0xAA302B,cream)
   for j=1,2 do d(m,c*cf(0,4,6+j*.47)*rot(0,0,pi/2),.18,16,0xFFC365) end
  else
   jar(4.2,4.45,8.4,0xCAA057).Material=mat.Wood
   for j=1,4 do jar(j*2.12,4.63,.52,0x885735) end
   b(m,f*cf(0,8.4,0),8.86,3,8.86,cream)
   rice(m,f*cf(0,9,0),8)
   for j=1,8 do b(m,f*rot(0,j*.785,0)*cf(3,9.45,0),1.24,.67,.71,0xFFE8AF) end
  end
 end
end
function Arena.build(parent,w,origin)
 local world=Rules.Worlds[w]
 local m=Art.model(nil,world.name)
 local ground=cf(origin)
 local arena={root=m,world=w,center=origin,pads={},gifts={},spawns={}}
 local function pad(c,style)
  local col=style=="lift" and C.mint or 0xFFCB5A
  local q=d(m,c*cf(0,.217,0),6.43,.47,col,true,style)
  d(m,c*cf(0,.485,0),5.431,.088,C.pine)
  for i=-1,1,2 do
   h(m,c*cf(i*1.24,.568,0)*rot(0,i*.532,0),3.636,.124,.916,col)
  end
  table.insert(arena.pads,{at=q.Position,kind=style})
 end
 local function gift(c,kind)
  local at=(c*cf(0,2.2,0)).Position
  for _,drop in arena.gifts do if (drop.at-at).Magnitude<9 and drop.kind==kind then return end end
  table.insert(arena.gifts,{at=(c*cf(0,2.2,0)).Position,kind=kind,ready=0})
 end
 if w==2 or w==3 then
  Interiors(arena,w,ground,pad,gift,ramp,tea,pump)
  stations(arena,w,ground)
 finish(arena,w,ground)
 m.Parent=parent
  return arena
 end
 local floor=({0x88BD4E,0x9EDCEB,0xE6B073,0x91B752})[w]
 local stone=({0xD1A267,0xFFF3DB,0xFFC77F,0xCA924C})[w]
 h(m,ground*cf(0,-2.01,0),384,4,384,floor,true,"Ground",Enum.Material.Grass)
 for i=0,3 do
  local wall=ground*rot(0,i*pi/2,0)*cf(0,0,-192)
  local wallh=w==2 and 63 or w==3 and 27 or 14
  h(m,wall*cf(0,wallh/2,0),388,wallh,3.74,({0xB77E44,0x6CC7D6,0x329C87,0x7DAC51})[w],true,"Tepi")
  local high=h(m,wall*cf(0,66,0),386,132,1,C.milk,true) high.Transparency=1
  for j=-7,7 do
   local c=wall*cf(25.48*j,0,0)
   if w==1 then
    h(m,c*cf(0,10,1.95),23,20,2.54,0xE6B46E)
    b(m,c*cf(0,18,-5),36,36+14*sin(j),29,0x60A343)
    if j%4==0 then Art.stem(m,c*cf(0,0,5),10,C.milk) end
   elseif w==2 then
    for a=0,2 do h(m,c*cf(0,10.5+21*a,2),25.127,20.68,1,(a+j)%2==0 and 0x9FEFE3 or 0x76DCDA) end
   elseif w==3 then
    h(m,c*cf(0,16.5,3),24.771,17.431,2,0xD5F9E6)
    h(m,c*cf(0,28,3.68)*rot(.451,0,0),25.481,2,13,j%2==0 and C.milk or C.red)
   else
    b(m,c*cf(0,3,-16),53,39+27*cos(j),54,j%2==0 and 0x619E75 or 0x88B866)
    if j%2==0 then rice(m,c*cf(0,0,4),26) end
   end
  end
 end
 if w==1 then
  for i=0,1 do h(m,ground*rot(0,i*pi/2,0)*cf(0,.015*i,0),24,.18,376,0xEAC479,false,"Trail",mat.Sand) end
  for j=1,16 do
   local a=ground*rot(0,pi*j/8,0)*cf(0,0,72)
   sculpt(m,"Tile",a*cf(0,.1,0)*rot(pi/2,0,0),27.1,18,.18,0xDAA86A,mat.Sandstone)
  end
 elseif w==2 then
  for i=-7,7 do
   h(m,ground*cf(i*24,0,0),.484,.116,381,0xDDFDF8)
   h(m,ground*cf(0,0,i*24),381,.116,.484,0xDDFDF8)
  end
 elseif w==3 then
  for i=-9,9 do
   h(m,ground*cf(0,0,i*20),381,.11,.312,0xBB7B43)
   if i%2==1 then h(m,ground*cf(0,.012,i*20+9.93),381,.077,19.6,0xE5A76B) end
  end
  for j=0,3 do Art.sign(m,ground*rot(0,j*pi/2,0)*cf(0,21,-178),89,16.45,"WARTEG",C.pine,C.milk) end
 else
  for j=-1,1,2 do
   for k=-1,1,2 do
    h(m,ground*cf(j*93,.015,k*93),110,.25,111,0x50AFB1,false,"Irigasi",mat.Glass).Transparency=.14
    for a=1,10 do
     local c=ground*cf(j*(94+43*cos(a*1.71)),.248,k*(89+47*sin(a*1.71)))
     d(m,c,6,.23,C.green) if a%4==0 then Art.lotus(m,c,2.21) end
    end
   end
  end
 end
 tableStage(m,ground,stone,w,world.name)
 pad(ground*cf(28,0,0),"lift") pad(ground*cf(-28,0,0),"lift")
 gift(ground*cf(0,12,0),3)
 for i=0,3 do
  local q=ground*rot(0,pi*i/2,0)
  local hub=q*cf(88,0,88)
  tableStage(m,hub,stone,w,world.places[i+1])
  if w==4 and (i==0 or i==2) or w==1 and i==0 or w==3 and i==0 then
   for x=-1,1,2 do for z=-1,1,2 do h(m,hub*cf(x*14,19,z*11),1.02,14,1.02,C.bark,true) end end
   for j=-1,1,2 do
    local roof=h(m,hub*cf(0,29,j*7.95)*rot(j*.386,0,0),39,1.14,18.31,w==4 and C.peach or C.mint,true,"Atap")
    if w==1 then roof.Transparency=1 roof.CastShadow=false
    else
     roof.Material=mat.WoodPlanks roof.Color=Art.color(0xB67536)
     for n=-5,5 do h(m,roof.CFrame*cf(n*3.58,.61,0),3.41,.39,18.8+n%3,n%2==0 and 0xEFBA52 or 0xE4A444,false,"Jerami",mat.Grass) end
     h(m,roof.CFrame*cf(0,-.75,8.89*j),40,1.5,1.22,0x7D4629,false,"Bambu",mat.Wood)
    end
   end
  end
  if w==2 then
   d(m,hub*cf(0,5.98,-4),7.34,2,C.cream,true) d(m,hub*cf(0,7,-4),6.4,.17,0x51CFFC)
  end
  gift(hub*cf(0,12,0),2+i%2)
  pad(q*cf(59,0,88),"lift")
  pad(q*cf(0,0,102)*rot(0,pi,0),"rush")
  local lane={{44,49,7},{-33,72,9},{31,116,8},{-34,139,10},{47,158,8},{134,124,10},{154,77,10},{137,36,7},{115,58,6},{9,55,6},{164,157,11}}
  for j,k in ipairs(lane) do
   local a=q*cf(k[1],0,k[2])*rot(0,.372*(i+j),0)
   themeProp(w,m,a,k[3],(i+j)%4)
  end
  if w==3 then
   local a=q*cf(-73,0,38)
   h(m,a*cf(0,3,0),30,6,4,C.pine,true)
   for j=-1,1 do b(m,a*cf(j*8,7.18,0),7.51,3.67,5.89,j==0 and C.cream or C.red) end
  elseif w==4 then
   for j=1,4 do rice(m,q*cf(-77+j*5,0,40),9+sin(j)) end
  elseif w==1 then
   for j=1,4 do Art.stem(m,q*cf(-80+j*7,0,38),4+j*.42,j==1 and C.rose or C.milk) end
  else
   local a=q*cf(-67,0,38) Art.duck(m,a,7.34) barrier(m,a,4.55,11.06)
  end
  for _,k in ipairs({{0,138,2},{-48,103,4},{38,25,4},{76,0,3},{108,133,2},{144,98,4},{57,61,2}}) do gift(q*cf(k[1],0,k[2]),k[3]) end
 end
 -- Place spawns around the perimeter. The server resolves the exact floor at run time.
 for i=1,12 do
  local a=(i-1)*pi/6+.187
  table.insert(arena.spawns,origin+v(math.sin(a)*158,0,math.cos(a)*158))
 end
 stations(arena,w,ground)
 finish(arena,w,ground)
 m.Parent=parent
 return arena
end
return Arena
