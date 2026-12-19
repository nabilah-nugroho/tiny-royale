-- Hand-modelled, asset-free toy figures. Front faces local +Z.
local A={}
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local smooth=Enum.Material.SmoothPlastic
local C={cream=0xFFF0C9,milk=0xFFF9E8,red=0xFF6548,rose=0xFF859A,lemon=0xFFDE57,yellow=0xFFB22D,eye=0x40202B,leaf=0x9ED344,green=0x57AB50,pine=0x208665,mint=0x58DEC0,sea=0x2BC3CA,lav=0xBD8BF0,bark=0x915032,wood=0xD38D4C,peach=0xFF9861}
A.C=C
function A.color(n)
 return Color3.fromRGB(math.floor(n/65536)%256,math.floor(n/256)%256,n%256)
end
function A.model(parent,name)
 local m=Instance.new("Model") m.Name=name m.Parent=parent return m
end
function A.part(m,name,c,size,col,solid,kind,mat)
 local p=Instance.new("Part")
 p.Name=name p.Anchored=true p.Size=size p.CFrame=c
 p.Color=A.color(col) p.Material=mat or smooth
 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.CanCollide=solid==true p.CanQuery=solid==true p.CanTouch=false
 p.CastShadow=size.X+size.Z>0.55
 if kind=="ball" then
  local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
 elseif kind=="disc" then p.Shape=Enum.PartType.Cylinder end
 p.Parent=m return p
end
function A.ball(m,c,x,y,z,col,name)
 return A.part(m,name or "Candy",c,v(x,y,z),col,false,"ball")
end
function A.disc(m,c,r,h,col,solid,name)
 return A.part(m,name or "Disc",c*rot(0,0,pi/2),v(h,r*2,r*2),col,solid,"disc")
end
function A.box(m,c,x,y,z,col,solid,name,mat)
 return A.part(m,name or "Block",c,v(x,y,z),col,solid,nil,mat)
end
local b,d,h=A.ball,A.disc,A.box
function A.link(m,c,a,z,r,col,name)
 local y,x=c:PointToWorldSpace(a),c:PointToWorldSpace(z)
 local mid=(x+y)*.5
 return A.part(m,name or "Twig",CFrame.lookAt(mid,x)*rot(0,pi/2,0),v((x-y).Magnitude,r*2,r*2),col,false,"disc")
end
function A.sign(m,c,w,hgt,label,bg,fg)
 local q=h(m,c,w,hgt,.28,bg,false,"Papan")
 local sg=Instance.new("SurfaceGui")
 sg.Face=Enum.NormalId.Back sg.CanvasSize=Vector2.new(w*46,hgt*46) sg.LightInfluence=.12 sg.Parent=q
 local l=Instance.new("TextLabel") l.Size=UDim2.fromScale(1,1) l.BackgroundTransparency=1
 l.Text=label l.TextScaled=true l.Font=Enum.Font.FredokaOne l.TextColor3=A.color(fg or C.milk) l.Parent=sg
 return q
end
function A.sprout(m,c,s)
 for i=-1,1,2 do b(m,c*cf(i*.29*s,.16*s,0)*rot(0,0,-i*.77),.43*s,1.02*s,.31*s,i==1 and C.green or C.leaf) end
end
function A.cap(m,c,s)
 b(m,c*cf(0,.1*s,0),3.36*s,.91*s,3.26*s,C.red)
 b(m,c*cf(0,.36*s,0),3.09*s,1.91*s,3.02*s,C.red)
 b(m,c*cf(0,-.17*s,0),2.95*s,.36*s,2.93*s,C.cream)
 for i=1,7 do
  local q=c*rot(0,(i-1)*2*pi/7,0)
  local alt=i%2==0
  b(m,q*cf(0,(alt and .95 or .58)*s,(alt and 1.171 or 1.466)*s)*rot(alt and -.87 or -.41,0,0),.49*s,.47*s,.129*s,C.milk)
 end
 b(m,c*cf(0,1.3*s,0),.56*s,.12*s,.56*s,C.milk)
end
function A.flower(m,c,s,pc)
 for i=1,9 do
  b(m,c*rot(0,0,i*2*pi/9)*cf(0,.98*s,0),.85*s,1.26*s,.59*s,pc or C.milk)
 end
 b(m,c*cf(0,0,.19*s),1.66*s,1.66*s,.97*s,C.lemon)
end
function A.lotus(m,c,s)
 for i=1,10 do
  local j=i%2
  b(m,c*rot(0,i*pi/5,0)*rot(.51+.58*j,0,0)*cf(0,.71*s,0),.78*s,1.52*s,.44*s,j==0 and 0xFFA9B7 or C.rose)
 end
 b(m,c*cf(0,.89*s,0),.86*s,.62*s,.86*s,C.lemon)
end
function A.hat(m,c,k)
 for i=0,5 do d(m,c*cf(0,k*(.15*i),0),k*(1.64-.252*i),.209*k,i==0 and 0xCB7937 or i%2==1 and 0xFFB94C or 0xF2A23D) end
 for i=0,7 do A.link(m,c*rot(0,i*pi/4,0),v(0,k*.86,0),v(0,k*.06,k*1.61),.029*k,0xD08636) end
end
function A.face(m,c,scale)
 local k=scale
 for i=-1,1,2 do
  b(m,c*cf(i*.424*k,0,0),.292*k,.353*k,.204*k,C.eye,"Eye")
  b(m,c*cf((i*.424-.039)*k,.058*k,.097*k),.066*k,.074*k,.045*k,0xFFFFFF,"Glint")
  b(m,c*cf(.666*i*k,-.223*k,-.061*k),.291*k,.139*k,.103*k,0xFF8D79)
  A.link(m,c,v(0,-.278*k,.073*k),v(i*.123*k,-.174*k,.049*k),.039*k,C.eye)
 end
end
function A.duck(m,c,s)
 b(m,c*cf(0,.66*s,0),2.4*s,1.54*s,1.72*s,C.lemon)
 b(m,c*cf(.49*s,1.59*s,0),1.59*s,1.57*s,1.53*s,C.lemon)
 b(m,c*cf(1.2*s,1.43*s,0),.91*s,.29*s,.94*s,C.yellow)
 for i=-1,1,2 do
  b(m,c*cf(.8*s,1.76*s,.698*s*i),.181*s,.194*s,.151*s,C.eye)
  b(m,c*cf(-.21*s,.74*s,.784*s*i),1.27*s,.79*s,.36*s,C.yellow)
 end
end
local skins={{0xE53542,0xA6CC32,0xF5659D},{0xBF60D9,0xBED731,0x84B8F5},{0xBB7348,0xFFBE4A,C.cream},{0x9CCC44,0x80BA44,0x6AB74A}}
function A.skin(world,id) return skins[world][id] end
-- All minis stand on y=0, facing +Z. Keep one named piece per moving limb.
local tops={{3.93,3.66,4.14},{3.42,3.12,3.47},{3.32,2.72,3.33},{3.88,3.72,3.34}}
local bows={{1.11,.77,.52},{.84,.94,.9},{.46,1.02,.77},{.94,.67,.71}}
function A.figure(parent,w,k)
 local m=A.model(parent,"Mini")
 local root=h(m,cf(),.1,.1,.1,C.milk,false,"Anchor")
 root.Transparency=1 m.PrimaryPart=root
 local base=skins[w][k]
 local white,ink,peach=0xFFFAEB,0x321C34,0xFB8078
 local function oval(x,y,z,dx,dy,dz,col,rz,name)
  return b(m,cf(x,y,z)*rot(0,0,rz or 0),dx,dy,dz,col,name)
 end
 local function leaf(x,y,z,s,angle,col)
  local a=cf(x,y,z)*rot(0,0,angle)
  b(m,a,s*.62,s*1.17,.26*s,col)
  b(m,a*cf(0,-.05*s,.124*s),.052*s,s*.76,s*.054,0xCBF078)
 end
 local function fleck(x,y,z,k0)
  oval(x,y,z,.174*k0,.094*k0,.054*k0,white,.54)
 end
 local function eye(x,y,z,k0)
  local e=cf(x,y,z)
  b(m,e,.306*k0,.387*k0,.207*k0,ink,"Eye").Reflectance=.08
  b(m,e*cf(.018*k0,-.087*k0,.077*k0),.18*k0,.117*k0,.047*k0,0xA05A3D,"Glint")
  b(m,e*cf(-.044*k0,.068*k0,.089*k0),.091*k0,.104*k0,.04*k0,0xFFFFFF,"Glint")
  b(m,e*cf(.069*k0,-.038*k0,.092*k0),.042*k0,.046*k0,.025*k0,white,"Glint")
  b(m,e*cf(0,.273*k0,-.024)*rot(0,0,x>0 and -.11 or .11),.246*k0,.058*k0,.104*k0,ink,"Brow")
 end
 local function cheeks(x,y,z,angle)
  for _,i in {-1,1} do
   local a=cf(i*x,y,z)*rot(0,i*angle,0)
   b(m,a,.35,.161,.099,peach)
   b(m,a*cf(-.043,.023,.048),.093,.038,.025,0xFFD5B9)
  end
 end
 local function excited(y,z,scale)
  oval(0,y-.037,z,.343*scale,.27*scale,.127,ink,0,"Mouth").Transparency=1
  oval(0,y-.099*scale,z+.049,.224*scale,.098*scale,.043,peach,0,"Mouth").Transparency=1
 end
 local function smile(y,z)
  excited(y,z,1)
  for _,i in {-1,1} do
   A.link(m,cf(0,y,z),v(0,-.049,0),v(i*.085,-.026,-.003),.031,ink,"Smile")
   A.link(m,cf(0,y,z),v(i*.077,-.03,-.003),v(i*.144,.036,-.012),.031,ink,"Smile")
  end
 end
 -- Fit eyes, blush and highlights to the actual ellipsoid at their own heights.
 local function face(y,xr,yr,zr,cy,cz,scale)
  local function surface(x,py)
   return cz+zr*math.sqrt(math.max(0,1-(x/xr)^2-((py-cy)/yr)^2))
  end
  local x=.421*scale
  for _,i in {-1,1} do eye(i*x,y,surface(x,y)+.012,scale) end
  cheeks(x*1.58,y-.192,surface(x*1.58,y-.192)+.015,math.asin(x*1.58/xr)*.83)
  smile(y-.157,surface(0,y-.16)+.025)
 end
 local function limbs(x,y,feet,hands)
  for _,i in {-1,1} do
   oval(.406*i,.27,.095,.652,.561,.792,feet,.04*i,i==1 and "FootR" or "FootL").Material=Enum.Material.Leather
   oval(x*i,y,.096,.493,.839,.524,hands,.47*i,i==1 and "ArmR" or "ArmL")
  end
 end
 local function scarf(y,z,s,col)
  oval(0,y,0,1.96*s,.381,1.92*s,col).Material=Enum.Material.Fabric
  oval(.443*s,y-.233,z-.068,.303,.66,.177,col,.604).Material=Enum.Material.Fabric
  oval(.341*s,y-.023,z,.36,.355,.225,0xFFC033)
  fleck(.305*s,y+.033,z+.104,.614)
 end
 local trim=({{0xD63641,0x6E9F2B,0xE45B94},{0x952CD7,0xA7CD28,0x86BBFA},{0xB95536,0xEF9A26,0xE73738},{0xD73641,0x80442D,0xD33548}})[w][k]
 local leather,gold,skin=0x623630,0xFFB727,0xFFC097
 local function shape(key,c,x,y,z,color)
  local p=script.Parent.KedaiShapes[key]:Clone()
  p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.UsePartColor=true
  p.Size=v(x,y,z) p.CFrame=c p.Color=A.color(color) p.Material=smooth p.Parent=m return p
 end
 local function tile(x,y,z,sx,sy,sz,color)
  return shape("Tile",cf(x,y,z),sx,sy,sz,color)
 end
 local function crown(c,s)
  shape("Crown",c*rot(0,0,pi/2),s*.55,s,s,gold)
  d(m,c*cf(0,-.22*s,0),.497*s,.086*s,0xFFDF67)
  b(m,c*cf(0,-.03*s,.464*s),.17*s,.19*s,.08*s,0xEB364B)
 end
 local function pilot(y,z,tilt)
  local a=cf(0,y,z)*rot(-.26,0,tilt)
  b(m,a,1.66,.24,.23,leather)
  for _,i in {-1,1} do
   local p=a*cf(i*.441,0,0)*rot(0,.37*i,.13*i)
   b(m,p,.923,.674,.344,gold)
   b(m,p*cf(0,0,.091),.771,.535,.28,0x50344F)
   b(m,p*cf(-.11,.11,.224)*rot(0,0,.65),.205,.087,.031,0xFFA998)
  end
 end
 local function scowl(y,z,span)
  for _,i in {-1,1} do
   oval(span*i,y,z,.245,.381,.142,ink,0,"Eye")
   oval(span*i-.044,y+.076,z+.067,.055,.068,.021,0xFFDFBD,0,"Glint")
   oval(span*i,y+.189,z+.051,.427,.139,.107,ink,i*.42,"Brow")
   oval((span+.208)*i,y-.172,z-.021,.31,.15,.086,0xF38770)
   A.link(m,cf(0,y-.23,z+.022),v(0,0,0),v(.084*i,-.039,0),.019,ink,"Smile")
  end
  excited(y-.206,z+.044,.85)
 end
 local function kit(suit,hands)
  limbs(.81,.994,0x573133,hands)
  tile(0,.952,0,1.327,1.21,1.07,suit)
  tile(0,.551,0,1.408,.348,1.117,leather)
  tile(0,.63,.591,.374,.26,.09,gold)
  tile(0,.636,.641,.203,.114,.025,leather)
  tile(0,1,-.624,1.223,1.053,.621,0x995232).Material=Enum.Material.Leather
  for _,side in {-1,1} do
   tile(side*.49,1,-.946,.096,.78,.081,leather)
   tile(side*.49,1.21,-1.01,.146,.123,.05,gold).Material=Enum.Material.Metal
  end
  tile(0,1.19,-.837,1.203,.609,.304,0xD38842)
  tile(0,.967,-1,.326,.255,.075,0x65352A)
  for _,i in {-1,1} do
   oval(.48*i,1.07,.543,.127,.82,.092,leather,i*.19)
  end
  scarf(1.456,.631,.818,trim)
  oval(-1.01,1.259,-.689,.521,1.483,.189,trim,-1.002)
  oval(-.964,1.042,-.649,.304,1.339,.171,trim,-.689)
 end
 if w==1 then
  kit(({0xCF8242,0x84B534,0x714887})[k],skin)
  tile(0,2.142,0,2.02,1.391,1.649,skin)
  oval(0,2.33,-.273,2.396,1.798,1.743,leather)
  for _,i in {-1,1} do
   oval(1.012*i,2.042,.288,.391,.518,.414,skin)
   oval(.899*i,2.432,.648,.318,.799,.419,leather,i*.102)
   oval(.416*i,2.729,.771,.566,.832,.306,leather,-i*.73)
  end
  scowl(2.112,.838,.432)
  if k==1 then
   local a=cf(0,2.688,-.048)*rot(-.093,0,.076)
   b(m,a,3.671,.603,3.468,0xF5C688)
   for j=1,16 do b(m,a*rot(0,j*pi/8,0)*cf(0,-.125,1.307),.222,.247,.962,0xFFE3A6) end
   b(m,a*cf(0,.261,0),3.967,.947,3.768,0xB61E33)
   b(m,a*cf(0,.511,0),3.675,1.438,3.534,0xE53542)
   for j=1,7 do
    local p=a*rot(0,j*2*pi/7+.26,0)*cf(0,.785,1.635)*rot(-.77,0,0)
    b(m,p,.596,.487,.168,0xFFF3D8)
   end
   b(m,a*cf(-.42,1.155,.286)*rot(-.24,0,.113),.603,.114,.563,white)
   fleck(-1.28,3.493,1.062,1.25)
  elseif k==2 then
   oval(0,2.87,-.218,2.817,1.504,2.388,0x659427)
   for _,i in {-1,1} do
    local a=cf(i*.756,2.993,.508)*rot(-.27,.11*i,-.87*i)
    b(m,a,1.262,2.421,1.312,0xA7CD2E)
    b(m,a*cf(0,0,.641),.055,1.633,.063,0x688C25)
    for j=-1,1 do b(m,a*cf(-.152*i,j*.348,.568)*rot(0,0,-.799*i),.044,.541,.137,0x79A22A) end
   end
   oval(.203,3.741,0,.173,.804,.19,0x618421,-.556)
   leaf(.656,4.003,0,.642,-1.597,0xB4DC41)
  else
   for j=0,7 do
    local p=cf(0,2.43,-.37)*rot(0,0,j*pi/4)*cf(0,1.218,0)
    b(m,p,1.086,1.321,.779,0xEA4F93)
    b(m,p*cf(-.143,.209,.34),.241,.417,.062,0xFF90B9)
   end
   oval(0,2.975,0,2.385,1.051,2.088,0x9C4259)
   pilot(3.021,1.006,.077)
  end
 elseif w==2 then
  local tone=({0xA74FD5,0xAAD834,0x84B8F5})[k]
  limbs(1.05,.947,tone,tone)
  oval(0,1.696,0,2.893,2.816,2.519,tone).Reflectance=.075
  for j=1,3 do
   local a=j*.46
   oval(.94*cos(a),1.7+.94*sin(a),-.946,.33-j*.047,.33-j*.047,.21,white).Transparency=.38
  end
  if k==1 then
   for j=0,9 do
    local a=cf(0,1.704,0)*rot(0,0,j*pi/5)
    b(m,a*cf(0,1.419,0),.343,.852,.337,tone)
    b(m,a*cf(0,1.788,0),.413,.411,.435,0xD56AD9)
   end
   for i=1,5 do oval(sin(i*2.5)*.848,1.392+cos(i*2.5)*.747,-1.05,.35,.373,.359,0xD979EA) end
  else
   for j=1,7 do b(m,rot(0,j*pi*2/7,0)*cf(0,.68,1.058),1.043,1.092,1.16,tone) end
  end
  if k==3 then
   tile(0,1.831,.95,1.879,1.304,.684,0xCFD8FF)
   scowl(1.825,1.299,.42)
   oval(0,2.628,-.167,2.94,1.789,2.612,0x839BDF)
   oval(0,2.441,.179,3.375,.499,3.032,0xB1D5FF)
   for j=1,4 do
    local a=cf((-1)^j*1.458,1.122+j*.563,.653)
    b(m,a,.434,.434,.434,0x6ADCFD).Transparency=.31
    b(m,a*cf(-.055,.11,.177),.112,.097,.045,white)
   end
  else
   oval(0,1.932,0,3.026,.389,2.673,leather)
   tile(0,1.953,1.14,2.14,1.018,.508,k==1 and gold or 0x51333E)
   tile(0,1.951,1.324,1.904,.803,.244,k==1 and 0x67407D or 0x52B9E4)
   if k==1 then
    for _,i in {-1,1} do oval(.415*i,1.935,1.454,.238,.333,.074,ink,0,"Eye") end
   else
    for i=1,3 do oval(.74-i*.271,1.96,1.455,i==1 and .237 or .086,.764,.021,0xB6F4FF,-.54) end
    d(m,cf(.298,3.043,0)*rot(.1,0,-.1),.344,.225,0x669D22)
   end
   smile(1.26,1.22)
   for i=1,5 do oval(.79*cos(i*1.2),2.733+.222*sin(i*1.2),.734,.198,.201,.197,k==1 and 0xE58AEB or 0xE6EF6A) end
  end
 elseif w==3 then
  local rice=k==3
  local tone=rice and 0xFFF0D5 or k==2 and 0xFFBF49 or 0xC78256
  limbs(1.21,1.106,leather,tone)
  oval(0,.85,0,2.491,1.106,2.107,k==2 and 0xD7762A or leather)
  tile(0,1.753,0,2.558,1.841,1.996,tone)
  tile(0,1.47,-1.021,1.41,1.33,.245,trim).Material=Enum.Material.Fabric
  tile(0,1.86,-1.156,1.48,.43,.135,leather)
  tile(0,1.7,-1.25,.33,.29,.1,gold).Material=Enum.Material.Metal
  if k==2 then
   for j=1,18 do
    local a=cf(1.074*cos(j*2.37),1.779+.758*sin(j*2.37),j%2==1 and .99 or -1)*rot(0,0,j)
    b(m,a,.468,.277,.118,j%3==0 and 0xFFE399 or 0xDF8628)
   end
   tile(0,1.926,0,2.793,.208,2.111,leather)
   for _,i in {-1,1} do
    local a=cf(.591*i,1.834,1.124)*rot(0,0,.095*i)
    shape("Tile",a,1.076,.776,.235,0x382133)
    b(m,a*cf(-.194,.116,.111)*rot(0,0,-.42),.146,.478,.031,0x744156)
   end
   smile(1.226,1.044)
   leaf(.166,2.79,.35,.673,-1.144,0x76B43C)
  else
   scowl(1.649,1.024,.489)
   oval(0,2.316,0,2.951,.639,2.734,rice and trim or white)
   if rice then
    oval(0,2.618,0,2.684,1.311,2.359,white)
    for j=1,25 do
     local r=math.sqrt(j/26)
     oval(r*1.238*cos(2.4*j),2.64+.64*math.sqrt(1-r*r),r*1.085*sin(2.4*j),.426,.348,.516,white,j)
    end
    oval(-1.38,1.812,-.43,.332,1.412,.291,trim,-.471)
    for j=1,2 do oval(1.459,1.732,.254*j,.087,2.07,.087,0xB45D30,-.13*j) end
   else
    d(m,cf(0,2.476,0),1.542,.225,white)
    d(m,cf(0,2.603,0),1.423,.07,0xFD922C)
    for j=1,6 do oval(.882*cos(j),2.734,.85*sin(j),.869,.875,.881,j%3==0 and 0xD54923 or 0x995037) end
    for j=-1,1 do leaf(.43*j,3.037,0,.806,-.8*j,0x86BB3C) end
   end
  end
 else
  local green=({0x91C83C,0x81BD49,0x67B849})[k]
  kit(green,green)
  oval(0,2.141,0,3.013,1.855,2.304,green)
  oval(0,1.823,.496,2.664,.951,1.521,0xFFE292)
  for _,i in {-1,1} do
   oval(i*.756,2.675,.421,1.204,1.257,1.218,k==3 and trim or green)
   oval(i*.756,2.697,.848,.931,.967,.647,white)
   oval(i*.706,2.681,1.045,.612,.716,.394,ink,0,"Eye")
   oval(i*.706-.119,2.817,1.211,.163,.146,.085,white,0,"Glint")
   oval(i*.153,2.263,1.139,.069,.085,.054,leather)
  end
  cheeks(1.004,2.106,.907,.623) smile(2.002,1.239)
  if k==1 then
   A.hat(m,cf(0,3.151,-.212)*rot(-.179,0,-.097),.851)
  elseif k==2 then
   oval(0,2.948,-.318,2.912,1.471,2.23,leather)
   for _,i in {-1,1} do oval(1.316*i,2.351,.069,.497,1.521,.835,0x9F5C30) end
   pilot(3.243,.798,.064)
  else
   oval(0,2.944,0,2.863,.595,2.138,trim)
   crown(cf(0,3.184,.937),.727)
   leaf(-1.217,3.324,-.29,.92,1.224,green)
  end
 end
 -- Enamel home crest with one to three inlaid pearls.
 local crest=cf(-.39,w==2 and 1.02 or .93,w==2 and 1.096 or w==3 and 1.043 or .587)
 b(m,crest,.398,.398,.121,gold).Material=Enum.Material.Metal
 b(m,crest*cf(0,0,.049),.318,.318,.094,trim)
 for j=1,k do b(m,crest*cf((j-(k+1)/2)*.088,0,.097),.069,.098,.043,white) end
 return m
end
function A.accessory(m,id,c)
 if not id or id==1 then return end
 local gold=0xFFBB22
 if id==5 then
  d(m,c*cf(0,.04,0),.55,.145,0x331163)
  d(m,c*cf(0,.124,0),.56,.072,0xFFD756)
  for i=-3,3 do
   local p=c*rot(0,i*.59,0)*cf(0,.21,.434)*rot(.31,0,0)
   local scale=1-.191*math.abs(i)
   local gem=h(m,p*cf(0,.215*scale,0)*rot(0,0,.785),.41*scale,.41*scale,.14,0xA665FF)
   gem.Color=Color3.fromHSV((i+3)/7,.74,1)
   b(m,p*cf(0,.57*scale,0),.112,.112,.112,0xFFFDAF).Material=Enum.Material.Neon
   b(m,p*cf(0,.185*scale,.086),.091,.161,.054,0xFFFFFF)
  end
 elseif id==2 then
  d(m,c*cf(0,.123,0),.52,.305,gold)
  d(m,c*cf(0,.02,0),.551,.083,0xFFF490)
  d(m,c*cf(0,.23,0),.538,.077,0xF18D17)
  for j=0,5 do
   local p=c*rot(0,j*pi/3,0)*cf(0,.212,.428)*rot(.27,0,0)
   h(m,p*cf(0,.113,0)*rot(0,0,pi/4),.33,.33,.137,0xFFDC36)
   b(m,p*cf(0,.364,0),.146,.148,.147,0xFFF6AA)
   b(m,p*cf(0,-.095,.105),.157,.168,.09,j%2==0 and 0xF72766 or 0x28CFEB)
  end
 elseif id==3 then
  for i=-1,1,2 do
   local wing=c*cf(.392*i,.158,0)*rot(0,-.19*i,.22*i)
   b(m,wing,.799,.647,.335,0xF43675)
   b(m,wing*cf(0,.037,.069),.695,.501,.297,0xFF689B)
   b(m,wing*cf(.133*i,.14,.184),.156,.085,.046,0xFFCFEA)
   b(m,c*cf(.261*i,-.143,-.087)*rot(0,0,.559*i),.31,.764,.18,0xCF175A)
  end
  b(m,c*cf(0,.118,.118),.423,.436,.391,0xFFC73B)
  b(m,c*cf(0,.136,.264),.276,.259,.14,0xFFF6B3)
 elseif id==4 then
  for j=0,15 do
   local a=j*pi/8
   local seg=A.link(m,c,v(.81*sin(a),.374,.81*cos(a)),v(.81*sin(a+pi/8),.374,.81*cos(a+pi/8)),.053,0x62E7FF)
   seg.Material=Enum.Material.Neon
  end
  for j=0,2 do
   local q=c*rot(0,2.094*j,0)*cf(0,.38,.811)
   b(m,q,.252,.252,.252,j==0 and 0xFFF994 or 0xFF80BF)
   b(m,q,.092,.536,.093,C.milk)
  end
 end
end
function A.dress(m,w,k,id)
 local y=tops[w][k]
 local pose=id==3 and cf(.47,y-(w==4 and .013 or .135),bows[w][k])*rot(-.18,.09,-.28)
  or id==4 and cf(0,y,0)*rot(.084,0,-.12) or cf((w==4 and k==2) and .26 or -.093,y-.095,.084)*rot(.06,-.11,.108)
 A.accessory(m,id,pose)
 return m
end
-- Small camera-facing charms orbit on the client. No collisions or emitters.
function A.aura(parent,kind,j)
 local m=A.model(parent,"Aura")
 local star=kind==2 or kind==5
 local root=h(m,cf(),.05,.05,.05,C.milk,false,"Pivot") root.Transparency=1 m.PrimaryPart=root
 local size=(.76+(j%3)*.19)
 if kind==3 then
  local bubble=b(m,cf(),.49,.49,.49,0x69DDFB)
  bubble.Transparency=.44 bubble.Reflectance=.19
  b(m,cf(-.081,.131,.184)*rot(0,0,.537),.182,.069,.042,0xFFFFFF)
  b(m,cf(.133,-.106,.174),.123,.088,.047,0xFF9DF1)
 else
  for i=1,5 do
   local a=rot(0,0,i*math.pi*.4)*cf(0,.112,0)
   local lobe=b(m,a,star and .109 or .15,star and .291 or .201,.093,star and C.lemon or 0xFF709B)
   if star then lobe.Material=Enum.Material.Neon end
   if kind==5 then lobe.Color=Color3.fromHSV((j*.147)%1,.79,1) end
  end
  b(m,cf(0,0,.039),.181,.181,.068,star and 0xFFFAC3 or C.lemon)
 end
 m:ScaleTo(size)
 for _,part in m:GetChildren() do part.CastShadow=false end
 return m
end
function A.float(m,p,angle)
 m:PivotTo(cf(p)*workspace.CurrentCamera.CFrame.Rotation*rot(0,.32*sin(angle),angle))
end
function A.item(parent,w,i)
 local m=A.model(parent,"Pop")
 local root=h(m,cf(),.1,.1,.1,C.cream) root.Transparency=1 m.PrimaryPart=root
 local function ball(x,y,z,a,b1,c,col) return b(m,cf(x,y,z),a,b1,c,col) end
 if w==1 then
  d(m,cf(0,.102,0),.095,1.36,i==3 and C.bark or C.green)
  A.sprout(m,cf(0,.153,0),.419)
  if i==1 then A.flower(m,cf(0,.789,0),.356)
  elseif i==2 then
   for j=0,6 do b(m,cf(0,.45,0)*rot(0,0,j*.498-1.45)*cf(0,.546,0),.28,.5,.364,C.leaf) end
   ball(0,.614,0,.456,.493,.46,C.sea).Transparency=.241
  else A.cap(m,cf(0,.66,0),.476) end
 elseif w==2 then
  if i==1 then
   h(m,cf(0,-.251,0),.291,.754,.327,C.sea)
   h(m,cf(0,.111,0),.66,.53,1.119,0xFF7574)
   h(m,cf(0,.111,-.546),.725,.591,.173,C.mint)
   h(m,cf(0,.344,0),.679,.091,1.099,C.milk)
   d(m,cf(0,.108,.598)*rot(pi/2,0,0),.348,.25,C.cream)
   for j=-1,1 do ball(.079*j,.238,.841,.134,.236,.496,j==-1 and C.sea or j==1 and C.rose or C.milk) end
   A.flower(m,cf(0,.127,-.654),.145)
  elseif i==2 then
   A.duck(m,cf(0,-.21,0)*rot(0,-pi/2,0),.46)
   ball(0,.793,.471,.499,.499,.499,0x9BE9FF).Transparency=.265
  else
   d(m,cf(),.159,1.49,C.sea) h(m,cf(0,.652,0),1.333,.823,.668,C.rose)
   for j=-1,1 do ball(j*.375,.935,0,.409,.457,.479,0xE0FBFF) end
  end
 elseif w==3 then
  if i==1 then
   d(m,cf(0,.056,0),.383,1.019,0xEF4329)
   ball(0,.562,0,.762,.522,.762,0xEF4329)
   d(m,cf(0,.769,0),.24,.203,C.lemon) d(m,cf(0,.983,0),.094,.259,C.yellow)
   ball(0,.115,-.376,.46,.571,.088,C.cream)
   A.sprout(m,cf(0,.123,-.434),.217)
   for j=0,5 do ball(-.37-.164*sin(j*pi/5),.32-.1*j,0,.188,.199,.184,C.green) end
  elseif i==2 then
   for j=0,11 do
    local r=cf(0,.131,0)*rot(0,0,pi*j/6)
    b(m,r*cf(0,.481,0),.338,.328,.293,C.cream)
    b(m,r*cf(0,.246,.117),.246,.23,.248,C.milk)
   end
  else
   d(m,cf(),.429,.963,0xD67C32)
   d(m,cf(0,.497,0),.459,.074,C.cream)
   d(m,cf(0,.822,0)*rot(0,0,.292),.061,.857,C.red)
   d(m,cf(.372,.584,0)*rot(pi/2,0,0),.239,.13,C.leaf)
   for j=0,4 do h(m,cf(.241*sin(j*1.26),.535,.24*cos(j*1.26))*rot(.379,j,0),.174,.177,.17,0xFFCA70) end
  end
 else
  if i==1 then
   d(m,cf(),.128,1.024,C.green) A.lotus(m,cf(0,.244,0),.524)
   ball(0,1.154,0,.479,.479,.479,0x7BECFF)
  elseif i==2 then
   for j=-1,1 do
    local a=rot(0,0,.351*j) d(m,a,.06,1.776,C.green)
    for z=1,4 do b(m,a*cf(0,.406+z*.14,0)*rot(0,0,sin(z)*.84),.163,.248,.231,C.lemon) end
   end
   d(m,cf(),.233,.21,C.red)
  else A.hat(m,cf(0,.1,0)*rot(.216,0,-.156),.566) end
 end
 return m
end
function A.log(m,c,r,ht)
 d(m,c*cf(0,ht/2,0),r,ht,C.bark,true,"Kayu")
 for i=0,4 do d(m,c*cf(0,ht+i*.019,0),r*(.92-.173*i),.055,i%2==0 and 0xFABC6B or 0xC77F44) end
end
function A.stem(m,c,k,pc)
 d(m,c*cf(0,1.47*k,0),.072*k,2.98*k,C.green)
 A.sprout(m,c*cf(0,k,0),k)
 A.flower(m,c*cf(0,3*k,0)*rot(-.226,0,.18),.59*k,pc)
end
function A.lobby(parent,z,edit)
 local m=A.model(parent,edit and "TinyPreview" or "TinyLobby")
 local c=cf(0,0,z)
 h(m,c*cf(0,-.536,0),105,1,115,0x9AC65D,true,"Taman",Enum.Material.Grass)
 A.log(m,c*cf(3.55,0,0),2.964,.976)
 local rng=Random.new(38)
 for j=-11,11 do
  local x=j*2.38
  h(m,c*cf(x,3.72,-18.5),2.141,7.45,.754,0xF4BD76)
  b(m,c*cf(x,7.28,-18.5),2.137,1.984,.753,0xF4BD76)
  b(m,c*cf(x,.21,-10-rng:NextNumber(0,5)),7,rng:NextNumber(5,12),5,j%2==0 and 0x60AC52 or C.green)
  if j%2==0 then A.stem(m,c*cf(x,0,-9)*rot(0,x*.057,0),rng:NextNumber(1.5,3.1),j%4==0 and C.milk or C.rose) end
 end
 for j=-1,1,2 do
  local base=c*cf(3.55+j*5.72,0,-3)
  d(m,base*cf(0,1.293,0),1.116,2.74,C.cream)
  A.cap(m,base*cf(0,2.951,0)*rot(0,0,j*.162),1.819)
  for i=1,5 do
   A.stem(m,c*cf(3.55+j*(2.916+.808*i),0,1.99-i*.307)*rot(0,j*.26,0),rng:NextNumber(.419,.92),i%3==0 and C.lemon or C.milk)
  end
  for i=0,5 do b(m,c*cf(j*(6.42+i*1.374),9.36,-1.623+i*.653),5.216,4.261,5.684,i%2==1 and C.green or C.leaf) end
 end
 for i=1,47 do
  local x=rng:NextNumber(-13,14)
  if math.abs(x-3.55)>2.892 then A.sprout(m,c*cf(x,.19,rng:NextNumber(-3.17,3.43)),rng:NextNumber(.41,1.298)) end
 end
 if edit then
  A.figure(m,1,1):PivotTo(c*cf(3.55,1.088,0)*rot(0,-.293,0))
  A.sign(m,c*cf(-3.31,4.226,0)*rot(0,0,.097),7.14,1.672,"Tiny Royale",C.eye,C.lemon)
  A.sign(m,c*cf(-3.15,2.717,0)*rot(0,0,-.045),4.916,.854,"PLAY   /   F5",C.mint,C.eye)
 end
 return m
end
function A.market(parent,z)
 local m=A.model(parent,"Kios")
 local c=cf(78.55,0,z)
 h(m,c*cf(0,-.33,0),66,.63,66,0x9CCD62,true)
 h(m,c*cf(0,3,-2.623),9.866,7.86,.723,C.bark,true)
 for i=-8,8 do
  h(m,c*cf(.578*i,3.814,-2.187),.552,8,.204,i%2==0 and 0xC27642 or 0xB26936)
 end
 for i=1,2 do
  local y=i*1.746+.219
  h(m,c*cf(0,y,-1.59),9.29,.236,1.257,0xFBB466)
 end
 A.duck(m,c*cf(2.551,3.871,-1.572)*rot(0,-.79,0),.62)
 A.lotus(m,c*cf(-2.704,3.826,-1.536),.889)
 A.cap(m,c*cf(2.637,2.369,-1.681),.638)
 A.sprout(m,c*cf(-2.657,2.621,-1.563),.836)
 d(m,c*cf(-2.657,2.34,-1.563),.49,.571,0xEEA569)
 for i=-1,1,2 do
  h(m,c*cf(i*3.907,3.637,-.692),.582,7.64,.657,0xF8B25C)
  b(m,c*cf(i*7,1.212,-2),6.321,6.666,7,C.green)
  for j=1,7 do
   A.stem(m,c*cf((4.573+.9*j)*i,0,-6+j*.943),1.853+math.sin(j)*.732,j%2==1 and C.rose or C.cream)
  end
 end
 for j=-6,6 do
  local col=j%2==1 and C.milk or 0xFF6652
  h(m,c*cf(j*.821,6.823,-.533)*rot(.344,0,0),.822,.348,4.489,col,true)
  b(m,c*cf(j*.821,6.067,1.514),.864,.861,.481,col)
 end
 for j=-8,8 do h(m,c*cf(j*.523,.491,1.259),.498,1.009,.671,j%2==1 and 0x51CA9C or 0x38C39C) end
 h(m,c*cf(0,.907,0),9.431,.29,3.631,0xF3B767,true)
 return m
end
return A
