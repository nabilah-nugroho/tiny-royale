-- Room-scale landmarks inside the same playable 384-stud floor and zone.
local A=require(game:GetService("ReplicatedStorage"):WaitForChild("Tiny"):WaitForChild("Art"))
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local white,cream,steel,blue,aqua,teal,wood,bark,red,yellow,green,ink=0xFFFEF1,0xFFF0C5,0x9DAFC6,0x399EDC,0x49DDEC,0x14888A,0xD79046,0x673B2D,0xF34D32,0xFFBC28,0x257948,0x183338
local function build(arena,w,o,pad,gift,ramp,tea,pump)
 local m=arena.root
 local function block(c,x,y,z,a,solid,name,material)
  return A.box(m,c,x,y,z,a,solid==true,name,material)
 end
 local function disc(c,r,ht,col,solid) return A.disc(m,c,r,ht,col,solid) end
 local function ball(c,x,y,z,col) return A.ball(m,c,x,y,z,col) end
 local function pipe(c,a,b,r)
  local q=A.link(m,c,a,b,r,steel,"Chrome")
  q.Material=Enum.Material.Metal q.Reflectance=.19
 end
 local function sign(c,l,h,s,bg,fg) A.sign(m,c,l,h,s,bg,fg or white) end
 local function window(c,width,height)
  block(c,width,height,1,0x9CE3FA,false,"Daylight",Enum.Material.Neon).Transparency=.4
  for j=-1,1,2 do
   block(c*cf(width*.5*j,0,1.2),2,height,3,cream)
   block(c*cf(0,height*.5*j,1.2),width+4,2,3,cream)
  end
  for j=-2,2 do block(c*cf(width*j/6,0,1.1),1.2,height,2,teal) end
  block(c*cf(0,height*.21,1.2),width,1.5,2,cream)
 end
 local bath=w==2
 block(o*cf(0,-2,0),384,4,384,bath and 0x7CB4CA or 0xA47855,true,"Nat")
 local tile=bath and 32 or 24
 local count=384/tile
 for i=1,count do
  for j=1,count do
   local c=o*cf((i-.5)*tile-192,.006,(j-.5)*tile-192)
   block(c,tile-.47,.15,tile-.47,bath and ((i+j)%2==0 and 0x6FAFDF or 0x75BCE4) or ((i+j)%2==0 and 0xCAA391 or 0xD3AD99),false,"Keramik",Enum.Material.Marble)
  end
 end
 for side=0,3 do
  local wall=o*rot(0,side*pi/2,0)*cf(0,0,-192)
  block(wall*cf(0,56,0),388,112,3,bath and 0x81BCD0 or cream,true,"Dinding").Transparency=bath and 0 or 1
  if bath then
   for j=0,4 do
    for i=-5,5 do
     block(wall*cf(i*35,11+j*22,1.6),34.5,21.55,.71,j==1 and ((i%2==0) and 0x67CEE0 or 0x4DB2DC) or ((i+j)%2==0 and 0x3D6BA7 or 0x487FB9))
    end
   end
   if side%2==1 then window(wall*cf(0,80,2.5),146,39) end
  else
   block(wall*cf(0,18,1.6),384,36,1.3,green)
   for j=-9,9 do block(wall*cf(21*j,17,2.47),1,34,.7,0x218857) end
   block(wall*cf(0,36,2.5),384,3,3,wood)
  end
  block(wall*cf(0,3,2.5),384,6,2,bath and blue or bark)
 end
 local lid=block(o*cf(0,112,0),387,2,387,bath and 0xE4FBFC or 0xF3CF92,false,"Plafon")
 lid.CastShadow=false
 if not bath then lid.Transparency=1 else
 for i=-1,1 do
  block(o*cf(0,107,i*122),384,5,5,bath and white or bark)
  for _,j in {-1,1} do
   local p=o*cf(j*94,0,i*111)
   pipe(p,v(0,87,0),v(0,111,0),.48)
   disc(p*cf(0,86,0),12,3,bath and teal or red)
   disc(p*cf(0,84.3,0),10.4,.6,cream).Material=Enum.Material.Neon
  end
 end
 end
 if bath then
  -- Open shower with a rainfall head, glass partition, hot/cold taps and drain.
  local q=o*cf(-96,0,-112)
  block(q*cf(0,1,0),107,2,110,white,true,"Shower")
  block(q*cf(0,2.02,0),101,.2,104,0x82D6DC)
  pipe(q,v(-18,12,-51),v(-18,83,-51),1.9)
  pipe(q,v(-18,83,-51),v(-18,83,-5),1.9)
  pipe(q,v(-18,83,-5),v(-18,77,-5),1.9)
  disc(q*cf(-18,77,-5),16,3,steel)
  disc(q*cf(-18,75,-5),14,1,ink)
  for i=0,11 do
   local pos=q*cf(-18+11*cos(i*pi/6),0,-5+11*sin(i*pi/6))
   disc(pos*cf(0,38,0),.37,72,aqua).Transparency=.54
   ball(pos*cf(0,2.5,0),3,1.1,3,white)
  end
  disc(q*cf(-18,2.3,-5),7,.4,steel)
  for i=-2,2 do block(q*cf(-18+i*2,2.56,-5),.81,.18,9,ink) end
  for _,i in {-1,1} do
   disc(q*cf(-18+12*i,24,-50)*rot(pi/2,0,0),5,5,steel)
   disc(q*cf(-18+12*i,24,-47)*rot(pi/2,0,0),3.6,2,i==1 and red or blue)
  end
  local glass=block(q*cf(52,39,-10),1,75,88,0x7DE6FF,true,"Kaca")
  glass.Transparency=.72
  for _,j in {-54,34} do block(q*cf(52,39,j),2.4,77,2.4,steel) end
  pump(m,q*cf(28,2,-28),13,0xFB689F)
  pump(m,q*cf(28,2,-7),10,blue)
  -- Porcelain toilet with a lifted lid, tank, flush button and open seat.
  local t=o*cf(94,0,-110)*rot(0,-.26,0)
  block(t*cf(0,33,-34),58,66,22,white,true,"Toilet")
  block(t*cf(0,66,-34),61,4,25,0xE1EFF5,true)
  disc(t*cf(0,69,-34),5,2,steel)
  disc(t*cf(0,10,4),18,20,white,true)
  ball(t*cf(0,19,7),62,26,73,white)
  disc(t*cf(0,23,7),29,11,white,true)
  ball(t*cf(0,30,7),52,4,61,0x60D7F0)
  for i=0,19 do
   local a=i*pi/10
   local p=t*cf(28*sin(a),32,7+33*cos(a))*rot(0,a,0)
   local seat=block(p,11.3,4,9,white,true,"Dudukan") seat.Transparency=1 seat.CastShadow=false
  end
  ball(t*cf(0,55,-21)*rot(-.1,0,0),54,59,7,0xEFFAFF)
  ball(t*cf(0,55,-18)*rot(-.1,0,0),47,49,5,0xD3EBF4)
  for i=0,1 do
   local roll=t*cf(-48,10+20*i,0)
   disc(roll,13,20,white,true)
   disc(roll*cf(0,10.1,0),5,.3,0xAA815B)
  end
  -- Foam bath, shallow solid water and a ramp from the open side.
  local tub=o*cf(-98,0,97)
  block(tub*cf(0,8,0),119,16,78,white,true,"Bathtub")
  block(tub*cf(0,16.5,0),111,1,72,0x43D4ED,true,"Air")
  for _,i in {-1,1} do
   block(tub*cf(56*i,18,0),7,6,78,white,true)
   block(tub*cf(0,18,36*i),117,6,7,white,true)
   for _,j in {-1,1} do disc(tub*cf(56*i,10.5,36*j),4,21,white,true) end
  end
  pipe(tub,v(-54,19,0),v(-54,35,0),2)
  pipe(tub,v(-54,35,0),v(-36,35,0),2)
  disc(tub*cf(-36,26,0),1.36,17,aqua).Transparency=.38
  A.duck(m,tub*cf(-9,16,3)*rot(0,1,0),11)
  for j=1,18 do
   local r=4+j%6
   ball(tub*cf(43*cos(j*2.4),17,27*sin(j*2.4)),r,r,r,0xE8FFFF).Transparency=.22
  end
  ramp(m,tub*cf(26,0,-38)*rot(0,pi,0),21,41,20,0xF790AA)
  gift(tub*cf(24,17,0),3)
  -- Double-door vanity, framed mirror and tap.
  local sink=o*cf(105,0,116)*rot(0,pi,0)
  block(sink*cf(0,14,0),91,28,54,teal,true,"Wastafel")
  for _,j in {-1,1} do
   block(sink*cf(22*j,14,27),42,24,2,0x7DE0D5)
   disc(sink*cf(8*j,16,29)*rot(pi/2,0,0),1.81,3,steel)
  end
  block(sink*cf(0,29,0),99,4,61,white,true)
  disc(sink*cf(0,33,0),22,6,white,true)
  disc(sink*cf(0,36.1,0),19,.35,blue)
  pipe(sink,v(0,30,-24),v(0,51,-24),2)
  pipe(sink,v(0,51,-24),v(0,51,-7),2)
  block(sink*cf(0,64,-69),101,74,4,teal)
  local mirror=block(sink*cf(0,64,-66),95,68,3,0xB4E5FA)
  mirror.Reflectance=.34
  for i=0,1 do block(sink*cf(22+9*i,64,-64)*rot(0,0,-.4),4+i*3,56,1,0xE9FCFF) end
  pump(m,sink*cf(35,31,-8),9,0x66DCA1)
  -- Bath mat, towels, soft soaps.
  block(o*cf(0,.16,0),85,.2,73,0x317DA8,false,"Keset",Enum.Material.Fabric)
  for j=-3,3 do block(o*cf(j*11,.29,0),7,.1,70,0x4AA7BD) end
  for j=0,3 do
   local a=o*rot(0,j*pi/2,0)
   local z=a*cf(-18,0,53)
   for k=0,2 do
    block(z*cf(0,2+k*4,0)*rot(0,k*.086,0),25,4,15,k==1 and white or 0xF57B93,true,"Handuk",Enum.Material.Fabric)
   end
   local bar=a*cf(35,0,25)
   block(bar*cf(0,3,0),18,6,10,0x75D9C4,true,"Sabun")
   ball(bar*cf(0,5,0),19,4,11,0x75D9C4)
  end
  pad(o*cf(93,0,-53),"lift") pad(o*cf(109,0,70),"lift")
  pad(o*cf(-23,0,105),"lift") pad(o*cf(-94,2,-79),"lift")
 else
  -- Warteg frontage and service counter, facing the dining room.
  local c=o*cf(-53,0,-112)
  block(c*cf(0,9,0),176,18,43,0x24764C,true,"Etalase")
  for i=-4,4 do block(c*cf(19*i,9,21.7),17,14,1,0x52AA67) end
  block(c*cf(0,19,0),183,3,48,wood,true,"Konter",Enum.Material.Wood)
  for j=0,1 do
   local shelf=c*cf(0,20.5+j*15,0)
   block(shelf,170,1,35,steel,true)
   for i=-3,3 do
    local a=shelf*cf(i*23,1.3,0)
    block(a,21,2,29,0xDFE5DF)
    block(a*cf(0,1.05,0),19,.35,27,0xB86A29)
    local dish=(i+3+j)%4
    for l=-1,1 do
     local p=a*cf(l%2*5-2,2.4,8*l)
     if dish==0 then
      ball(p,12,3,8,white) ball(p*cf(0,1.74,0),5,3,5,yellow)
     elseif dish==1 then
      block(p*rot(.18,0,.19),11,5,6,0xDD7222)
      for b=-1,1 do ball(p*cf(3*b,2.9,0),1.7,1.3,3,cream) end
     elseif dish==2 then
      ball(p,13,6,8,0x65A637) ball(p*cf(3,2.9,1),5,2,3,red)
     else
      ball(p,11,7,8,0xC3451E) ball(p*cf(4,1,0),7,3,3,cream)
     end
    end
    if j==0 then sign(a*cf(0,-2,18.8),21,5,({"TELUR","TEMPE","SAYUR","AYAM"})[dish+1],cream,ink) end
   end
  end
  for _,x in {-84,-28,28,84} do block(c*cf(x,36,17),2,35,2,steel) end
  block(c*cf(0,35,17),168,32,.71,0x8DEAE7,true,"Kaca").Transparency=.81
  block(c*cf(0,52,0),175,3,40,green,true)
  sign(c*cf(0,10,22.8),75,13,"PESAN DI SINI",red,cream)
  local kitchen=o*cf(111,0,-132)
  block(kitchen*cf(0,12,0),109,24,45,0xA85731,true,"Dapur")
  block(kitchen*cf(0,24,0),114,3,48,steel,true)
  for i=-1,1 do
   local p=kitchen*cf(34*i,0,0)
   block(p*cf(0,12,23),31,19,1,wood)
   block(p*cf(0,17,25),13,2,2,bark)
   disc(p*cf(0,26,0),15,2,ink)
   disc(p*cf(0,35,0),14,16,i==1 and red or steel,true)
   disc(p*cf(0,44,0),15,2,cream)
   disc(p*cf(0,46,0),4,3,ink)
   for _,j in {-1,1} do block(p*cf(j*15,39,0),6,2,4,ink) end
  end
  local menu=o*cf(184,53,-45)*rot(0,-pi/2,0)
  block(menu,69,54,2,bark)
  for i,s in ipairs({"DAFTAR MENU","Nasi Rames   15k","Telur Balado   5k","Tempe Goreng   3k","Es Teh Manis   4k"}) do
   sign(menu*cf(0,30-i*10,1.3),65,10,s,ink,i==1 and yellow or white)
  end
  for _,side in {-1,1} do
   local tableCF=o*cf(94*side,0,93)
   block(tableCF*cf(0,17,0),97,3,43,wood,true,"Meja",Enum.Material.Wood)
   block(tableCF*cf(0,15,0),95,2,41,bark)
   for _,j in {-1,1} do
    local bench=tableCF*cf(0,0,35*j)
    block(bench*cf(0,7,0),82,2,13,0xCD753A,true,"Bangku",Enum.Material.Wood)
    for _,k in {-1,1} do
     block(tableCF*cf(40*k,8,16*j),5,16,5,bark,true)
     block(bench*cf(34*k,3,0),5,6,11,green,true)
    end
   end
   local plate=tableCF*cf(-22,19,0)
   disc(plate,15,1.3,white,true)
   disc(plate*cf(0,.736,0),13,.36,green)
   ball(plate*cf(-2,4.27,0),17,7.45,17,white)
   ball(plate*cf(3,6.94,2),12,3.28,11,white)
   ball(plate*cf(3,8,2),6,3,6,yellow)
   for j=1,4 do ball(plate*cf(9,2,j*4-10),5,4,4,red) end
   local sauce=tableCF*cf(24,18.5,11)
   disc(sauce,5.81,1.23,0x37271C,true)
   disc(sauce*cf(0,13,0),5.74,25,0x412319,true)
   ball(sauce*cf(0,25,0),11.47,7.15,11.47,0x412319)
   disc(sauce*cf(0,30,0),2.36,8,0x352018,true)
   disc(sauce*cf(0,34,0),2.71,2.87,red,true)
   disc(sauce*cf(0,35.52,0),2.42,.26,yellow)
   disc(sauce*cf(0,13,0),5.81,14,green)
   for j=-1,1,2 do
    disc(sauce*cf(0,13+j*7,0),5.84,.49,yellow)
    local face=sauce*rot(0,j==1 and pi or 0,0)
    sign(face*cf(0,14,5.83),9,4,"KECAP",red,cream)
    sign(face*cf(0,10,5.83),8,2.6,"MANIS",green,yellow)
   end
   local spoon=tableCF*cf(0,19,-14)*rot(0,side*.13,0)
   ball(spoon*cf(14,1.1,0),17,2.32,10,steel).Material=Enum.Material.Metal
   block(spoon*cf(-6,1,0),31,.86,3.6,steel,true,"Sendok",Enum.Material.Metal)
   tea(m,tableCF*cf(30,18.7,-7),10)
   ramp(m,tableCF*cf(-side*48,0,0)*rot(0,-side*pi/2,0),18.5,29,13,wood)
   gift(tableCF*cf(6,18.5,4),3)
   pad(o*cf(side*96,0,39),"lift")
   pad(o*cf(side*78,0,-71),"lift")
   for i=-1,1 do
    local stool=o*cf(59*side,0,i*30)
    disc(stool*cf(0,7,0),9,14,red,true)
    disc(stool*cf(0,14,0),10,2,red,true)
   end
   local seat=o*cf(19*side,0,-51)
   disc(seat*cf(0,5,0),9,10,red,true)
   disc(seat*cf(0,11,0),10,2,yellow,true)
  end
  local till=o*cf(-8,0,42)
  block(till*cf(0,6,0),31,12,18,bark,true,"Kasir")
  block(till*cf(0,13,0),33,2,20,wood,true)
  sign(till*cf(0,7,-9.2)*rot(0,pi,0),26,8,"KASIR",green)
  block(till*cf(0,17,0)*rot(-.3,0,0),16,7,11,ink,true)
  sign(o*cf(0,31,185)*rot(0,pi,0),93,18,"TERIMA KASIH",green,cream)
 end
 -- Clear aisles between the fixtures, away from the pads and walls.
 local spots=bath and {{-164,-38},{-115,-25},{-52,-33},{-12,-159},{22,-63},{162,-117},{158,-28},{162,74},{38,164},{2,123},{-69,166},{-171,60}}
  or {{-171,-57},{-140,4},{-51,-71},{43,-131},{99,-68},{164,-84},{161,11},{163,105},{62,163},{6,141},{-99,163},{-165,85}}
 for i,p in ipairs(spots) do
  local pose=o*cf(p[1],0,p[2])
  arena.spawns[i]=pose.Position
  gift(pose*cf(0,0,p[2]>0 and -10 or 10),i%3==0 and 4 or 2)
 end
 gift(o,3)
 for _,i in {-1,1} do
  pad(o*cf(i*97,0,0),"rush")
  gift(o*cf(i*44,0,0),4)
  gift(o*cf(i*19,0,21),2)
  gift(o*cf(i*144,0,-48),3)
  gift(o*cf(i*43,0,139),4)
 end
end
return build
