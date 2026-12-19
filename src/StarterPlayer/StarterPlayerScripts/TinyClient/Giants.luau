-- Render the four keepers locally. The server owns collection, detection and payout.
local T=game.ReplicatedStorage.Tiny
local A,R=require(T.Art),require(T.Rules)
local U=require(script.Parent.UI)
local b,d,h=A.ball,A.disc,A.box
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local sin,cos,pi=math.sin,math.cos,math.pi
local G={}
local milk,ink,red,gold,mint,wood=0xFFFAE7,0x422429,0xE7422B,0xFFB926,0x219670,0x994C26
local function stem(m,c,x,z)
 for i=0,3 do
  local plant=c*cf(x+i*.55,0,z)*rot(0,i*.8,(i-1.5)*.15)
  d(m,plant*cf(0,4,0),.13,8,0x97BA33)
  for j=0,4 do b(m,plant*cf(j*.25,8+sin(j*.8)*.66,0),.59,1,.59,gold) end
 end
end
local function loot(m,w,c)
 if w==1 then
  b(m,c,3.1,3.18,3.18,0xE43349)
  b(m,c*cf(0,-.93,0),2.46,2.62,2.4,red)
  for i=0,4 do
   local leaf=c*rot(0,i*1.257,0)
   b(m,leaf*cf(0,1.34,.67)*rot(.32,0,0),.86,.34,2.1,0x69BA42)
   for j=1,2 do b(m,leaf*cf(0,j==1 and .3 or -.62,1.51-(j-1)*.11),.18,.31,.14,0xFFE781) end
  end
 elseif w==2 then
  b(m,c,4.2,2.6,3.1,0x12B8CF)
  b(m,c*cf(0,.52,0),3.79,1.77,2.74,0x83FAFF)
  for i=1,3 do b(m,c*cf(i-2,1.45+i%2*.51,.2),.84,.84,.84,milk) end
 elseif w==3 then
  for j=0,6 do local k=1.8-j*.209
   b(m,c*cf(j*j*.042,.96-j*.51,0)*rot(0,0,j*.196),k,k+.56,k,red)
  end
  b(m,c*cf(0,1.72,0),1.6,.56,1.61,mint)
  b(m,c*cf(-.34,2.1,0)*rot(0,0,.66),.53,1.5,.52,mint)
  b(m,c*cf(-.51,.75,.72),.19,.91,.15,0xFFB698)
 else
  for j=-1,1 do
   local a=c*cf(.59*j,0,0)*rot(0,0,-j*.35)
   d(m,a,.12,4,0x9A9F27)
   for k=-1,1 do b(m,a*cf(0,1+k*.62,0),.77,1.06,.67,gold) end
  end
  b(m,c*cf(0,-.67,0),2.24,.66,1.48,red)
 end
end
function G.new(s)
 local w=s.info.world
 local spec=R.Errands[w]
 local root=A.model(s.effects,"Raksasa")
 local base=cf(s.info.big)
 local function part(x,y,z) return base*cf(x,y,z) end
 local coat=({0x398956,0x3DBFCD,0xC53826,0x008578})[w]
 local skin=({0xFAD09C,0xFFDC43,0xCC8453,0x82BF3C})[w]
 local g={root=root,base=base,head=A.model(root,spec.boss),tool=A.model(root,"Kegiatan"),arms={},items={},waves={}}
 s.giant=g
 for _,i in {-1,1} do
  b(root,part(i*5,3,1),8,6.5,12,wood)
  b(root,part(i*5,9,0),8.2,15,9,0x304E58)
  g.arms[i]=b(root,part(i*10,21,2),6.6,6.6,6.6,coat)
 end
 b(root,part(0,18,0),23,25,18,coat)
 b(root,part(0,16.7,3.2),19.4,19.9,14.6,w==2 and 0x8DEAF1 or 0xFFE3AC)
 b(root,part(0,26,0),23,4,19,w==3 and mint or red)
 for i=-1,1 do b(root,part(i*2,17.1,10.38),.88,.88,.72,wood) end
 local head=g.head
 b(head,cf(),27,23,23,skin)
 for _,i in {-1,1} do
  b(head,cf(i*12,-.25,0),5,6,5,skin)
  b(head,cf(i*5,1,10.54),3.44,4.36,1.84,ink)
  b(head,cf(i*5-.59,1.97,11.37),.93,1.13,.45,milk)
  b(head,cf(i*5,4.19,10.03)*rot(0,0,i*.17),3.5,.78,.79,wood)
  b(head,cf(i*7.3,-1.85,9.39)*rot(0,i*.52,0),3.9,1.75,1,0xFF8564)
 end
 if w==2 then b(head,cf(0,-2.1,11.5),9.3,3,5,0xFF8918)
 else
  b(head,cf(0,-2.53,11.04),4.1,2.74,1.3,ink)
  b(head,cf(0,-3.16,11.5),2.79,1.09,.73,0xFF786E)
 end
 local m=g.tool
 if w==1 then
  A.hat(head,cf(0,8,0),11)
  A.flower(head,cf(-8.4,10,10),2.63,0xFF8974)
  d(m,cf(),4.1,7.3,0x39C6B1)
  d(m,cf(0,3.6,0),4.4,.65,mint)
  A.link(m,cf(),v(0,-2,0),v(-8,3,0),1.07,mint)
  b(m,cf(-8,3,0),3.41,3.33,3.23,gold)
  for i=-1,1 do
   local a=part(2+i*4,0,15)
   d(root,a*cf(0,3,0),2.7,6,0xB55739)
   d(root,a*cf(0,6,0),3.2,1,wood)
   d(root,a*cf(0,8,0),.27,4,mint)
   A.flower(root,a*cf(0,11,0),1.9,i==0 and 0xFF94B4 or milk)
  end
 elseif w==2 then
  for i=-2,2 do b(head,cf(i*4,9+cos(i)*1.46,2),10,8,12,milk) end
  A.duck(head,cf(0,13,2),2.63)
  b(root,part(0,6,0),38,17,35,0x2A91BB)
  d(root,part(0,11,0),19,2.9,milk)
  d(root,part(0,12.6,0),17,1.2,0x40D6EC)
  for i=1,13 do b(root,part(15*cos(i*.48),14,15*sin(i*.48)),6,4,6,milk) end
  b(m,cf(),8,5.2,5.4,0xFFBC26)
  for i=1,5 do b(m,cf(3*sin(i),1.68,1.21*cos(i)),3.3,2.59,3.7,milk) end
 elseif w==3 then
  d(head,cf(0,9,0),13,6,milk)
  for i=-2,2 do b(head,cf(i*5,13+cos(i)*2,1),11,11,18,milk) end
  d(head,cf(0,7.6,0),13.1,1.35,red)
  d(root,part(0,6.1,16),9,12,0x344552)
  d(root,part(0,12,16),9.7,1.5,0x859294)
  d(root,part(0,12.8,16),8.5,.6,0xF6791B)
  for i=-1,1,2 do h(root,part(i*10,10,16),5,2,3,ink) end
  d(m,cf(0,-3.7,0),.68,16,wood)
  b(m,cf(0,-11,0),4.4,2,4.4,wood)
 else
  A.hat(head,cf(0,8.6,0),12.4)
  for i=-1,1,2 do b(head,cf(i*6,6,5),7,7,6,skin) end
  d(root,part(0,4,14),8,8,wood)
  for i=1,4 do d(root,part(0,i*2,14),8.4,.65,0xD59B4F) end
  d(root,part(0,8.3,14),7.6,.46,gold)
  for j=-2,2 do stem(root,base,j*2.3,18) end
  d(m,cf(),1.1,21,0xBE7631)
  b(m,cf(0,-10,0),4,4,4,wood)
 end
 head.WorldPivot=cf() m.WorldPivot=cf()
 g.palm=b(root,part(-10,17,5),6.7,6.7,6.7,skin)
 b(m,cf(2.1,.18,0),6.44,6.64,6.7,skin)
 for i=1,6 do
  local p=b(root,part(0,15,15),1,1,1,w==1 and 0x79EBFF or w==4 and gold or milk)
  p.Transparency=w==3 and .5 or .14
  g.waves[i]=p
 end
 for i,p in s.info.goods do
  local model=A.model(root,spec.loot) loot(model,w,cf())
  local tray=d(model,cf(0,-2.48,0),2.06,.34,0xA55E31)
  tray.Material=Enum.Material.Wood
  d(model,cf(0,-2.25,0),1.91,.14,0xFFCB52)
  model.WorldPivot=cf() model:PivotTo(cf(p))
  g.items[i]=model
 end
 g.alert=U.frame(s.hud,470,76,340,43,U.gold,15,2)
 g.alert.Visible=false
 g.warning=U.frame(g.alert,8,37,324,4,0xCC4035,2)
 g.message=U.text(g.alert,"",5,0,330,43,19,U.ink)
 g.box=U.frame(s.hud,15,298,280,68,0x182747,13,2)
 g.title=U.text(g.box,"",9,4,238,30,19,0xFFD35B)
 g.hint=U.text(g.box,"",8,33,264,29,16,U.teal)
 g.arrow=U.text(g.box,"↑",242,0,39,37,28,0xFFCF47)
end
local function surge(g,s,t,tm,w)
 local age,source,radius,cycle=R.surge(t,w,s.info.big)
 local style=R.Surge[w]
 local soaked=s.data and tm<(s.data.soaked or 0)
 local delta=(s.hero.p or s.info.pos)-source
 local eta=(v(delta.X,0,delta.Z).Magnitude-radius)/48
 local danger=age>=0 and eta<=.45 and eta>-.065
 if not s.out and not s.waiting then
  if age<0 and g.warned~=cycle then g.warned=cycle U.cue(.91,.18) end
  if danger and g.leap~=cycle and not soaked then g.leap=cycle U.cue(1.6,.23) end
  if soaked and not g.wet then U.cue(.54,.18) end
 end
 g.wet=soaked
 g.alert.Visible=not s.out and not s.waiting and age<7 and (soaked or age<0 or eta>-.24)
 if g.alert.Visible then
  g.warning.Size=UDim2.fromOffset(324*math.clamp(1-math.max(0,eta)/3,0,1),4)
  g.alert.BackgroundColor3=A.color(soaked and U.paper or danger and U.gold or style[3])
  g.message.Text=if soaked then "Melambat sebentar" elseif age<0 then style[1].."  •  "..math.ceil(-age).." dtk" elseif eta<-.065 then "Gelombang lewat" elseif danger then "Lompat sekarang!" else style[1].."  •  "..string.format("%.1f",eta).." dtk  •  Naik atau lompat"
 end
 if age<0 or age>=7 then
  if g.ring then g.ring:Destroy() g.ring=nil end
  return age
 end
 if not g.ring then
  g.ring=A.model(g.root,"Gelombang")
  g.front={} g.drops={}
  for i=1,48 do
   local water=h(g.ring,cf(source),1,2,4,style[2])
   water.Transparency=.23
   local crest=h(g.ring,cf(source),1,.36,1,style[3])
   g.front[i]={water,crest}
   if not U.reduce then
    g.drops[i]=b(g.ring,cf(source),1,1,1,i%3==0 and style[2] or style[3])
   end
  end
  U.cue(.69,.29)
 end
 local r=math.max(1,radius)
 for i,pair in g.front do
  local a=i*pi/24
  local height=2.18+(U.reduce and 0 or .33*sin(i*1.7+age*7))
  local frame=cf(source)*rot(0,a,0)*cf(0,0,r)
  pair[1].Size=v(.133*r,height,4.4)
  pair[1].CFrame=frame*cf(0,height/2,0)
  pair[2].Size=v(.133*r,.47,1.16)
  pair[2].CFrame=frame*cf(0,height,1.42)
  local p=g.drops[i]
  if p then
   local u=(age*1.42+i*.371)%1
   if age<.65 then
    local progress=age/.65
    p.CFrame=cf(source)*rot(0,a,0)*cf(0,13*(1-progress)+sin(progress*pi)*(11+i%8),5+progress*(18+i%13))
    p.Size=v(1.5,3.6,1.5)
   else
    local y=height+sin(u*pi)*(1.5+i%5)
    p.CFrame=frame*cf(0,y,5*u-1)*rot(u*4,0,.63)
    p.Size=if w==2 then v(2,2,2) elseif w==4 then v(.64,.72,3) else v(1.12,2.11,1.12)
   end
  end
 end
 return age
end
function G.draw(s,tm)
 local g=s.giant
 if not g or tm<(g.update or 0) then return end
 g.update=tm+.05
 local info=s.info local w=info.world local spec=R.Errands[w]
 local t=tm-info.starts
 local spill=surge(g,s,t,tm,w)
 local look,warn,left=R.watch(t)
 local phase=U.reduce and 0 or (tm%6283.185307179586)
 local progress=look and 1 or warn and (1.8-left+3)/1.8 or math.max(0,1-(t%12)*2.4)
 progress=math.clamp(progress,0,1)
 local swing=sin(phase*2.5)*(1-progress)
 local yaw=-.42*(1-progress)+progress*.86*sin((3-left)*1.3)
 g.head:PivotTo(g.base*cf(0,36+.32*swing,0)*rot(.38+.22*progress,yaw,.046*swing))
 local tool=if w==1 then cf(11,18+swing,15)*rot(0,0,.75+.16*swing)
  elseif w==2 then cf(10+swing*2,23+2*swing,11)*rot(0,0,.4*swing)
  elseif w==3 then cf(5+3*swing,23,16+3*cos(phase*2.5))*rot(0,0,-.21)
  else cf(4,21+3.4*swing,14)*rot(0,0,-.21)
 if w==3 and not U.reduce and spill>-.76 and spill<.82 then
  local lift=math.sin((spill+.76)/1.58*pi)
  tool=cf(4,23+lift*8,16+lift*5)*rot(-lift*.82,0,-.21)
 end
 g.tool:PivotTo(g.base*tool)
 g.palm.CFrame=g.base*cf(-10,16+.49*swing,9)
 for i,arm in g.arms do
  local a=g.base*v(9*i,22,1)
  local z=i==1 and g.base*tool*v(2.1,.18,0) or g.palm.Position
  arm.Size=v(6,6,(a-z).Magnitude+3.2)
  arm.CFrame=CFrame.lookAt((a+z)*.5,z)
 end
 for i,p in g.waves do
  local a=(phase*(w==3 and .52 or 1.35)+i/6)%1
  local pos=if w==1 then tool*v(-8,3,0)+v(-a*2,-7*a,.74*sin(i)) elseif w==2 then v(9*cos(i),13+a*17,9+5*sin(i))
   elseif w==3 then v(4*cos(i)+a,14+10*a,16+4*sin(i)) else v(5*cos(i)*a,9+7*sin(a*pi),14+6*a)
  p.Position=g.base*pos
  local r=if w==1 or w==4 then .61 else .65+2.14*a
  p.Size=v(r,r*(w==1 and 2 or 1),r)
  p.Transparency=(U.reduce or look) and 1 or w==3 and .6+.4*a or a*.76
 end
 if not s.data then return end
 local at=s.hero.p or info.pos
 local nearest,dist=nil,math.huge
 for i,model in g.items do
  local pos=info.goods[i]
  local show=tm>=(s.data.goods[i] or 0) and (pos-info.origin).Magnitude<s.data.radius+3
  if show then
   if not model.Parent then model.Parent=g.root end
   local delta=pos-at
   if delta.Magnitude<dist then nearest=delta dist=delta.Magnitude end
   if delta.Magnitude<86 and not U.reduce and tm>=(g.nextLoot or 0) then model:PivotTo(cf(pos+Vector3.yAxis*(.12*math.sin(phase*2+i)))*rot(0,.7*phase+i,0)) end
  elseif model.Parent then model.Parent=nil end
 end
 if tm>=(g.nextLoot or 0) then g.nextLoot=tm+.065 end
 local near=(at-info.big).Magnitude<72
 local danger=near and (look or warn)
 local count=s.data.loot or 0
 g.box.Visible=not s.out and not s.waiting and ((not U.compact and not s.zoom) or danger) and (nearest~=nil or count>0 or danger)
 g.title.Text=spec.loot.."  "..count.."    •    Rekor "..(s.data.most or 0)
 g.hint.Text=if danger then (look and "Diam! Sedang dilihat" or "Awas, mulai menoleh") elseif nearest then "Ambil diam-diam   "..math.floor(dist).." stud" else "Kolektor teratas +60 koin"
 g.box.BackgroundColor3=A.color(danger and (look and 0x842C40 or 0x72422D) or 0x182747)
 g.hint.TextColor3=A.color(danger and 0xFFF7BB or 0xFFF3DF)
 g.arrow.Visible=nearest~=nil
 if nearest then
  local v0=workspace.CurrentCamera.CFrame:VectorToObjectSpace(nearest)
  g.arrow.Rotation=math.deg(math.atan2(v0.X,-v0.Z))
 end
end
return G
