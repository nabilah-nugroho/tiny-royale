-- Kampung Mini. Replicate compact public choices, build the nearest houses locally.
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local T=game.ReplicatedStorage.Tiny
local R,A=require(T.Rules),require(T.Art)
local U=require(script.Parent.UI)
local C=require(T.Collection)
local Boutique=require(script.Parent.Boutique)
local Town=require(script.Parent:WaitForChild("Town"))
local Puppet=require(script.Parent.Puppet)
local cf,v,rot=CFrame.new,Vector3.new,CFrame.Angles
local b,h,d=A.ball,A.box,A.disc
local f,txt,btn=U.frame,U.text,U.button
local S={}
local white,wood,leaf,red=0xFFF2D1,0x995334,0x167B64,0xD53F29
local defaults={{0,0},{-11,8},{1,3},{-1,-9},{0,0},{11,-4},{-10,-9},{0,0},{-16,-9}}
local function position(j,n)
 if not n or n==1 then return table.unpack(defaults[j]) end
 return R.offset(j,math.floor(n/100)-50,n%100-50)
end
local function furnish(parent,origin,j,k,n,look)
 local m=A.model(parent,"Item"..j)
 local x,z=position(j,n)
 local function q(a,y,c) return origin*cf(a+x,y,c+z) end
 local c=R.Decor[j][k+1][3]
 local dark=0x292436 local trim=0xFFF1DA
 local function neon(pos,w,y,l,color) h(m,pos,w,y,l,color).Material=Enum.Material.Neon end
 if j==1 then
  h(m,q(0,7,-13.5),40,14,1,c).Material=Enum.Material.Plaster
  h(m,q(-19.5,7,0),1,14,26,c)
  for _,y in {.5,14} do
   h(m,q(0,y,-12.94),40,.6,.36,trim)
   h(m,q(-18.94,y,0),.36,.6,26,trim)
  end
  h(m,q(-18.85,7,0),.3,8,11,0xACE2F6)
  for i=-1,1 do
   h(m,q(-18.58,7,5.46*i),.49,8.4,.34,trim)
   h(m,q(-18.58,7+3.98*i,0),.49,.36,11.4,trim)
  end
  h(m,q(-18.4,2.9,0),1.4,.47,12,trim)
  h(m,q(0,8,-12.7),6,6,.35,wood)
  h(m,q(0,8,-12.4),5.45,5.45,.3,0x108574)
  b(m,q(0,8,-12.16),4.43,3.74,.35,white)
  b(m,q(0,8,-11.9),2.7,2.65,.54,0xFFAB19)
  for _,i in {-1,1} do b(m,q(.53*i,8.2,-11.6),.25,.4,.18,dark) end
 elseif j==2 then
  h(m,q(0,1.2,0),10,2.1,4.7,c)
  h(m,q(0,3,-2),10,4,1,c)
  for _,i in {-1,1} do
   h(m,q(4.52*i,2.4,0),1.13,2.4,4.68,c)
   h(m,q(1.97*i,2.36,.35),3.83,.56,3.83,c).Material=Enum.Material.SmoothPlastic
   h(m,q(2.52*i,3.58,-.79)*rot(-.21,0,i*.19),2.28,2,.84,white)
  end
 elseif j==3 then
  d(m,q(0,.18,0),5.5,.1,trim)
  d(m,q(0,.25,0),5.26,.06,c)
  for i=1,12 do local a=i*math.pi/6 d(m,q(4.73*math.cos(a),.3,4.73*math.sin(a)),.18,.05,white) end
 elseif j==4 then
  d(m,q(0,1.55,0),2.1,3,wood)
  d(m,q(0,3.12,0),2.45,.31,trim)
  if k==1 then
   d(m,q(0,3.8,0),1.18,1.25,red)
   d(m,q(0,5,0),.12,2,leaf)
   A.flower(m,q(0,6,0),1.32,c)
  elseif k==2 then A.duck(m,q(0,3.3,0),1.75)
  else local fig=A.figure(m,math.floor(look/100),math.floor(look/10)%10)
   fig:ScaleTo(1.05) fig:PivotTo(q(0,3.3,0)) end
 elseif j==5 then
  h(m,q(0,-.2,0),40,.44,27,c)
  for i=-6,6 do h(m,q(0,.065,2*i),39.96,.086,1.944,c).Material=k==1 and Enum.Material.WoodPlanks or Enum.Material.Slate end
 elseif j==6 then
  local frame=k==3 and dark or wood local edge=k==3 and 0x4CF1FE or trim
  h(m,q(0,1.1,0),10.4,1.78,14,frame)
  neon(q(0,.48,0),10.6,.15,14.2,edge)
  h(m,q(0,3.36,-6.83),10.5,6.5,.85,frame)
  neon(q(0,5.62,-6.37),9.93,.13,.09,edge)
  h(m,q(0,2.29,0),10,1.46,13.46,trim)
  h(m,q(0,3,1.65),10.35,.89,10.56,c).Material=Enum.Material.SmoothPlastic
  h(m,q(0,3.5,-2.53),10.44,.36,1.86,c)
  for _,i in {-1,1} do h(m,q(i*2.43,3.6,-4.95)*rot(.12,0,0),4.34,1.08,2.64,k==3 and dark or trim) end
 elseif j==7 then
  h(m,q(0,4,0),10.4,.55,4.35,c)
  for _,i in {-1,1} do h(m,q(i*4.65,2,0),.52,4,4,c) end
  local glow=k==3 and 0x67F4FA or 0xFFBA72
  neon(q(0,3.8,2.18),10.3,.13,.09,glow)
  h(m,q(0,5.1,-.84),.4,1.7,.54,dark)
  h(m,q(0,6.69,-.84),5.2,3.22,.42,dark)
  h(m,q(0,6.7,-.59),4.86,2.87,.12,0x51419B)
  neon(q(0,6.74,-.49),2.4,.17,.1,glow)
  h(m,q(0,4.4,1.12),3.8,.24,1.15,dark)
  for i=-1,1 do h(m,q(0,4.56,1.12+i*.32),3.45,.07,.1,glow) end
  d(m,q(0,1.46,4.7),.27,2.65,dark)
  d(m,q(0,.32,4.7),1.47,.29,dark)
  h(m,q(0,2.92,4.7),3.62,.65,3.42,c)
  h(m,q(0,4.78,6.18),3.62,4,.66,c)
 elseif j==8 then
  h(m,q(-17.95,11.88,0),.37,.39,15,wood)
  for _,i in {-1,1} do for a=0,3 do
   h(m,q(-17.9+.19*(a%2),6.78,i*(6.68-a*.74)),.59,10,.86,c).Material=Enum.Material.SmoothPlastic
  end end
 elseif j==9 then
  d(m,q(0,.27,0),1.52,.4,wood)
  d(m,q(0,4.45,0),.14,8.63,0xE4A754)
  d(m,q(0,8.84,0),1.81,2.26,c)
  d(m,q(0,7.75,0),1.84,.27,trim).Material=Enum.Material.Neon
  b(m,q(0,7.6,0),1.46,1.39,1.46,c).Material=Enum.Material.Neon
 end
 return m
end
local function exterior(m,o,p,pattern,slot)
 local shell=A.model(m,"Fasad")
 local function q(x,y,z) return o*cf(x,y,z) end
 local paint=R.Decor[1][1+tonumber(pattern:sub(1,1))][3]
 local tile=({0xCB4B32,0x227C77,0x765689})[(slot-1)%3+1]
 local trim=0xFFF6DA
 h(m,q(19.5,7,0),1,14,27,paint)
 h(m,q(18.94,.5,0),.36,.64,26,trim)
 h(m,q(0,.16,15.7),39,.34,5.9,0xBF824F)
 h(m,q(0,.13,20),9,.26,3,0xDC9A61)
 for _,i in {-1,1} do
  h(shell,q(11.85*i,7,13),16.3,14,1,paint)
  h(shell,q(11.85*i,1.28,13.6),16.3,2.56,.39,wood)
  h(shell,q(11.8*i,7.44,13.63),9.5,7.21,.43,wood)
  h(shell,q(11.8*i,7.44,13.9),8.81,6.65,.3,0x74D5E6)
  h(shell,q(11.8*i,7.44,14.11),.44,6.69,.27,trim)
  h(shell,q(11.8*i,7.44,14.11),8.9,.46,.28,trim)
  h(shell,q(11.8*i,4,14.38),10.1,.5,1.8,trim)
  h(shell,q(11.8*i,3.89,15.06),8.36,1.36,1.25,tile)
  for k=-2,2 do
   b(shell,q(11.8*i+k*1.49,4.85,15),1.91,1.54,1.52,leaf)
   Town.flower(shell,q(11.8*i+k*1.49,5.25,15.72),1.61,k%2==0 and 0xFFAE26 or 0xFF738A)
  end
  h(shell,q(i*4.06,5.44,13.6),.91,10.88,.8,wood)
  h(shell,q(i*5.53,7,13.86),.75,1.64,.64,0xFFDE85).Material=Enum.Material.Neon
  h(shell,q(i*18.9,7,17.42),.82,14,.84,wood)
  h(shell,q(i*18.9,1.26,17.42),1.63,2.53,1.62,trim)
  h(shell,q(i*10.07,17.1,1.65)*rot(0,0,-i*.313),21.59,1.12,32.3,tile).Material=Enum.Material.RoofShingles

 end
 Town.gable(shell,q(0,17.1,13),paint)
 h(shell,q(0,20.82,1.6),1.34,1.14,32.65,tile)
 h(shell,q(0,11.89,13),8.1,4.25,1,paint)
 h(shell,q(0,5.19,12.78),7.38,10,.48,leaf)
 h(shell,q(0,5.12,13.09),6.51,8.8,.18,wood)
 h(shell,q(0,6.13,13.28),5.3,5.55,.19,leaf)
 b(shell,q(2.44,4.6,13.64),.77,.77,.77,0xFFCD49)
 A.sign(shell,q(0,11.99,14.07),13.7,3.11,p.DisplayName,leaf,white)
 d(shell,q(0,16.52,13.72)*rot(1.571,0,0),1.87,.4,white)
 b(shell,q(0,16.52,14.09),2.5,2.5,.66,0xFFB52B)
 for j=-1,1,2 do b(shell,q(.46*j,16.67,14.42),.24,.37,.16,wood) end
 return shell
end
local function room(p,slot,pattern,look,full)
 local m=A.model(S.root,"Kamar"..slot)
 local origin=cf(R.roomPoint(slot)-v(0,3,0))
 local parts=pattern:split(":") local layout=(parts[2] or ""):split(",")
 for j=1,full and #R.Decor or 1 do furnish(m,origin,j,tonumber(parts[1]:sub(j,j)) or 1,tonumber(layout[j]),look) end
 return m,exterior(m,origin,p,pattern,slot)
end
local function ranks()
 local list={}
 for _,p in Players:GetPlayers() do
  table.insert(list,{p=p,w=p:GetAttribute("ServerWins") or 0,k=p:GetAttribute("ServerKO") or 0,l=p:GetAttribute("ServerLoot") or 0})
 end
 table.sort(list,function(a,b)
  if a.w~=b.w then return a.w>b.w end
  if a.k~=b.k then return a.k>b.k end
  if a.l~=b.l then return a.l>b.l end
  return a.p.UserId<b.p.UserId
 end)
 return list
end
local function fieldGuide(p)
 require(script.Parent.Sunny).book(S.menu,{
  id=S.castIndex,
  changed=function(i) S.castIndex=i end,
  back=function() S.page=nil S.refresh() end,
  choose=function(id,hat,fx)
   S.call("showcase",{id=id,hat=hat,fx=fx})
   S.page=nil S.refresh()
  end,
  store=function(id)
   Boutique.tab=1 Boutique.index=5
   for j,entry in C.items do
    if entry.actor==id and entry.kind=="skin" then Boutique.index=j Boutique.tab=entry.gems and 2 or 4 break end
   end
   S.page="Atelier" S.fromRoster=true S.refresh()
  end,
 })
end
local function rankPath(p)
 local wins=S.menu.pref.battleXP or 0
 local title,index,progress,paint,nextTier=R.tier(wins)
 local panel=f(p,296,93,688,520,U.paper,24,3)
 txt(panel,"Jejak Juara",30,12,425,55,36,U.ink,Enum.TextXAlignment.Left)
 btn(panel,"×",603,15,57,53,U.red,function() S.page=nil S.refresh() end)
 local band=f(panel,27,79,634,90,paint,18)
 U.icons.draw(band,"crown",46,40,61)
 txt(band,title,95,6,229,43,30,U.white,Enum.TextXAlignment.Left)
 txt(band,wins.." Royale Points",323,9,287,36,21,U.paper,Enum.TextXAlignment.Right)
 local rail=f(band,96,53,512,15,U.ink,8)
 local fill=f(rail,0,0,0,15,U.gold,8)
 local goal=UDim2.fromOffset(512*progress,15)
 if U.reduce then fill.Size=goal else U.tween(fill,.32,{Size=goal}) end
 for i,tier in R.Tiers do
  local card=f(panel,28+323*math.floor((i-1)/5),185+((i-1)%5)*52,310,45,i==index and U.gold or i<index and U.ice or 0xDBD0E5,13)
  local seal=f(card,7,5,36,35,tier[3],14)
  txt(seal,i,0,0,36,35,19,U.white)
  txt(card,tier[1],54,0,152,45,20,U.ink,Enum.TextXAlignment.Left)
  txt(card,"RP",214,0,32,45,17,0x985018)
  txt(card,tostring(tier[2]),237,0,65,45,19,U.ink)
 end
 txt(panel,nextTier and (nextTier[2]-wins).." RP lagi menuju "..nextTier[1] or "Rank tertinggi tercapai!",22,452,644,46,23,U.teal)
end
local function scores(p)
 local panel=f(p,320,149,640,432,U.paper,21,3)
 txt(panel,"Peringkat server",17,9,482,52,32,U.teal)
 btn(panel,"×",562,10,55,52,U.red,function() S.page=nil S.refresh() end)
 txt(panel,"Pemain",15,65,260,36,19,U.ink)
 for j,title in {"Menang","KO","Jarahan"} do txt(panel,title,285+(j-1)*110,65,109,36,18,U.ink) end
 S.list=U.node("ScrollingFrame",panel,{Position=UDim2.fromOffset(12,105),Size=UDim2.fromOffset(616,276),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=6})
 S.signature=nil
 txt(panel,"Dihitung dari ronde yang selesai di server ini",4,387,632,34,17,U.teal)
end
local function updateRanks()
 local list=ranks()
 for i,line in S.rows do
  local a=list[i]
  line.Text=a and (i.."   "..a.p.DisplayName.."     "..a.w.." menang   "..a.k.." KO") or "–"
 end
 if S.page~="Rank" then return end
 local sig=""
 for _,a in list do sig..=a.p.UserId.."/"..a.w.."/"..a.k.."/"..a.l..(a.p:GetAttribute("TRRank") or "")..";" end
 if sig==S.signature then return end
 S.signature=sig S.list:ClearAllChildren() S.list.CanvasSize=UDim2.fromOffset(0,56*#list)
 for i,a in list do
  local line=f(S.list,5,56*(i-1),599,51,a.p==me and U.mint or U.white,13)
  txt(line,i,0,0,42,51,21,U.ink)
  U.node("ImageLabel",line,{Position=UDim2.fromOffset(43,3),Size=UDim2.fromOffset(45,45),BackgroundTransparency=1,Image="rbxthumb://type=AvatarHeadShot&id="..a.p.UserId.."&w=150&h=150"})
  txt(line,a.p.DisplayName,91,0,169,28,18,U.ink).TextScaled=true
  txt(line,a.p:GetAttribute("TRRank") or "Rookie",91,25,169,22,15,U.teal)
  for j,n in {a.w,a.k,a.l} do txt(line,n,268+110*(j-1),0,109,51,22,U.teal) end
 end
end
local function visit(slot)
 if S.town then S.town.goal=nil end
 S.page=nil S.call("visit",slot) S.refresh()
end
local function hall()
 local origin=cf(S.wait.door)
 local m=S.root
 local function q(x,y,z) return origin*cf(x,y,z) end
 for j=-8,8 do h(m,q(0,.041,j*2),52,.077,1.964,j%2==0 and 0xDFAD73 or 0xF2CA8C).Material=Enum.Material.Wood end
 h(m,q(0,9,-17),53,18,1,0x308976).Material=Enum.Material.WoodPlanks
 for j=-6,6 do
  h(m,q(j*4,3,-16.38),3.85,6,.4,0x885232)
  h(m,q(j*4,6,-16.19),4,.54,.74,0xFFC26B)
  b(m,q(3.6*j,15.9-2.3*math.cos(.22*j),-15.2),1.12,1.22,1.12,j%2==0 and 0xFFDE60 or white).Material=Enum.Material.Neon
 end
 Town.waitDecor(m,origin)
 for _,i in {-1,1} do
  h(m,q(i*26,8,0),1,16,35,0xFED594)
  h(m,q(i*25,6,0),.58,.53,34,wood)
  h(m,q(i*25,10,0),.5,6,22,0x84DDDF)
  for j=-2,2 do h(m,q(i*24.5,10,j*5),.59,7,.65,wood) end
  h(m,q(i*16,1.8,-11),15,2.87,4,wood)
  h(m,q(i*16,3.17,-11),15.5,.73,4.64,red)
  h(m,q(i*16,4.77,-13),15.5,3.7,1,red)
  A.duck(m,q(i*20.7,3.7,-11),1.35)
  d(m,q(i*21,2,6),2.17,4,red)
  for k=-2,2 do b(m,q(i*21+k,6,6)*rot(0,0,-.42*k),2,7,2,leaf) end
 end
 local lamp=h(m,q(-15,7,1),.1,.1,.1,white)
 lamp.Transparency=1 lamp.CanQuery=false
 U.node("PointLight",lamp,{Range=14,Brightness=.47,Color=A.color(0xFFF2DC)})
 d(m,q(-13,.121,-5),4.71,.09,white)
 d(m,q(-13,.184,-5),4.52,.09,red)
 for j=0,15 do
  local a=j*math.pi/8
  d(m,q(-13+math.cos(a)*4,.239,-5+math.sin(a)*4),.23,.03,0xFFBC3D)
 end
end
local PlazaUI=require(script.Parent.PlazaUI)
function S.waiting(data,menu,call)
 if not S.wait then
  S.stop() S.menu=menu S.call=call S.page=nil S.users={} S.tick=0
  S.root=A.model(workspace,"RuangTungguVisual")
  menu.remove() menu.now="waiting"
  U.clear() U.fade.Visible=false
  S.wait=data workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable hall()
  U.cue(1.1)
  local cover=f(U.root,0,0,1280,720,0xFFF7E9)
  cover.ZIndex=20
  U.tween(cover,U.reduce and .04 or .37,{BackgroundTransparency=1})
  game:GetService("Debris"):AddItem(cover,.42)
 end
 S.wait=data
 if S.ballot then S.ballot(data) else S.refresh() end
end

local input=game:GetService("UserInputService")
local plum,pink,shell=0x332431,0xFF95B6,0xF2E6D4
local function view(parent,x,y,w,height,center,dist)
 local vp=U.node("ViewportFrame",parent,{Size=UDim2.fromOffset(w,height),Position=UDim2.fromOffset(x,y),BackgroundTransparency=1,Ambient=A.color(0xCBC1C1),LightColor=A.color(0xFFF0D9),LightDirection=v(-.34,-1,-.65)})
 local eye=v(.58,.83,1).Unit*dist
 vp.CurrentCamera=U.node("Camera",vp,{CFrame=CFrame.lookAt(center+eye,center),FieldOfView=24})
 return vp
end
local function resetDrag()
 if S.drag then S.drag:Disconnect() S.drag=nil end
 if S.release then S.release:Disconnect() S.release=nil end
end
local function edit(p,a)
 local house=a.house local j=S.cat local k=S.choice or house.selected[j]
 local id=(j-1)*3+k local item=R.Decor[j][k+1]
 local owned=house.owned[id]
 local look=me:GetAttribute("TRMini") or 111
 f(p,-2100,-1200,5480,3120,shell)
 local base=f(p,0,0,1280,720,shell)
 local vp=view(base,0,0,1280,499,v(0,4,0),104)
 local active
 for i=1,#R.Decor do
  local model=furnish(vp,cf(),i,i==j and k or house.selected[i],i==j and S.pos or house.layout[i],look)
  if i==j then active=model end
 end
 local header=f(base,46,67,263,86,plum,22)
 txt(header,"KAMPUNG MINI",0,7,263,26,16,pink)
 txt(header,"Rumah "..me.DisplayName,7,32,249,44,24,white).TextScaled=true
 local wallet=f(base,955,71,158,60,plum,19)
 U.icons.draw(wallet,"coin",5,30,48) txt(wallet,a.coins,36,0,116,60,25,white)
 btn(base,"×",1146,68,66,67,U.red,function() S.page=nil S.choice=nil S.pos=nil S.tick=0 S.refresh() end)
 local rack=f(base,17,488,1246,250,plum,33)
 for i,row in R.Decor do
  local button,label=btn(rack,row[1],22+(i-1)*134,13,126,49,j==i and pink or 0x503C4B,function()
   S.cat=i S.choice=nil S.pos=nil S.refresh()
  end,19)
  button.Name="Tab"..i
  label.TextColor3=A.color(j==i and plum or white)
 end
 for i=1,3 do
  local o=R.Decor[j][i+1] local num=(j-1)*3+i
  local card=btn(rack,"",27+(i-1)*254,76,239,133,i==k and 0x694358 or 0x493546,function()
   S.choice=i S.refresh()
  end)
  card.Name="Decor"..num
  card.UIStroke.Color=A.color(i==k and pink or 0x6A5262)
  local thumb=view(card,0,0,239,91,v(0,0,0),40)
  local sample=furnish(thumb,cf(),j,i,1,look)
  local center,size=sample:GetBoundingBox()
  local dist=math.max(size.X,size.Y,size.Z)*3.42
  thumb.CurrentCamera.CFrame=CFrame.lookAt(center.Position+v(.58,.83,1).Unit*dist,center.Position)
  txt(card,o[1],3,91,232,36,20,white)
  local state=house.selected[j]==i and "✓" or house.owned[num] and "Milikmu" or tostring(o[2])
  local badge=f(card,145,6,86,29,house.owned[num] and U.mint or U.gold,13)
  txt(badge,state,0,0,86,29,15,plum)
 end
 local function changed() return k~=house.selected[j] or (S.pos or house.layout[j])~=house.layout[j] end
 local action,label=btn(rack,"",821,142,375,63,pink,function()
  if not changed() then return end
  if not owned and a.coins<item[2] then U.note("Kurang "..(item[2]-a.coins).." koin") return end
  S.call("decorate",{id=id,pos=S.pos or house.layout[j]})
 end,24)
 action.Name="ApplyDecor"
 local function sync() label.Text=not changed() and "Terpasang" or owned and "Simpan" or "Beli & pasang   •   "..item[2].." koin" end
 sync()
 txt(rack,R.Bounds[j] and "Geser di rumah untuk memindahkan" or "Pilih untuk melihat pratinjau",778,76,454,54,19,white)
 if not R.Bounds[j] then return end
 btn(base,"Atur ulang",1010,397,184,52,white,function() S.pos=1 S.refresh() end,19)
 local touch,from,pivot,x0,z0
 local pad=f(base,326,0,626,484)
 pad.Active=true
 pad.InputBegan:Connect(function(e)
  if e.UserInputType~=Enum.UserInputType.MouseButton1 and e.UserInputType~=Enum.UserInputType.Touch then return end
  touch=e from=e.Position pivot=active:GetPivot()
  x0,z0=position(j,S.pos or house.layout[j])
 end)
 S.release=input.InputEnded:Connect(function(e) if touch==e or e.UserInputType==Enum.UserInputType.MouseButton1 then touch=nil end end)
 S.drag=input.InputChanged:Connect(function(e)
  if not touch or (touch~=e and e.UserInputType~=Enum.UserInputType.MouseMovement) then return end
  local delta=(e.Position-from)*44.2/vp.AbsoluteSize.Y
  local right=vp.CurrentCamera.CFrame.RightVector
  local offset=right*delta.X+v(-right.Z,0,right.X)*delta.Y/.584
  local x,z=R.offset(j,x0+offset.X,z0+offset.Z)
  S.pos=(x+50)*100+z+50
  active:PivotTo(pivot+v(x-x0,0,z-z0)) sync()
 end)
end
local function openPage(page)
 S.page=page S.refresh()
end
local function modeSelect(p)
 U.sky(p)
 U.logo(p,202,8,1.15)
 txt(p,"Battle Royale",347,9,591,69,51,U.white,nil,3)
 txt(p,"Pilih mode",402,76,479,38,25,0xF3D5FF)
 btn(p,"×",1183,32,62,60,U.red,function() openPage(nil) end)
 local pick=S.selectedMode or 1
 for i,title in {"Solo","Squad"} do
  local panel=btn(p,"",122+(i-1)*530,136,505,412,0xFFFFFF,function()
   S.selectedMode=i openPage("Mode")
  end)
  panel.Name=title panel.UIGradient:Destroy() U.glass(panel,pick==i)
  local m=U.map(panel,i==1 and 3 or 1,6,6,493,270)
  local dark=f(m,0,0,493,270,0x30204D,14)
  U.node("UIGradient",dark,{Rotation=90,Transparency=NumberSequence.new(.88,.12)})
  if i==1 then U.view(panel,1,1,103,0,299,2)
  else
   U.view(panel,4,1,8,45,220,1)
   U.view(panel,1,3,284,45,220,1)
   U.view(panel,3,3,117,15,273,2)
  end
  txt(panel,title,12,280,481,62,46,pick==i and U.gold or U.white,nil,2)
  txt(panel,i==1 and "12 peserta   •   Bertahan paling akhir" or "4 tim   •   3 pemain per tim",15,347,475,45,23,U.white)
  if pick==i then
   local tick=f(panel,16,16,46,46,U.gold,24,2) txt(tick,"✓",0,0,46,46,30,U.ink)
  end
 end
 txt(p,"Slot kosong akan diisi bot.",275,557,730,35,19,0xF3D8FF)
 btn(p,"Main",428,601,424,83,U.gold,function() S.call("quick",pick==2 and "squad" or "solo") end,38)
 btn(p,"Ruang teman",890,613,266,59,U.paper,function() S.call("friends") end,24)
end
local function milestones(p)
 U.sky(p)
 local a=S.menu.pref
 local xp=a.seasonXP
 local nextLevel=a.passClaim+1
 U.logo(p,208,11,1.12)
 txt(p,"Jejak Royale",369,21,572,66,40,U.white,nil,2)
 btn(p,"×",1184,35,60,58,U.red,function() openPage(nil) end)
 local band=f(p,105,111,1070,126,U.paper,23,2)
 txt(band,"Level "..math.min(10,math.floor(xp/100)),20,4,222,59,34,U.gold)
 txt(band,xp.." XP  •  "..(xp>=1000 and "Semua level tercapai" or (100-xp%100).." XP ke hadiah berikutnya"),435,8,606,49,23,U.white,Enum.TextXAlignment.Right)
 local rail=f(band,32,75,1006,23,U.ink,10)
 f(rail,0,0,1006*math.min(1,xp/1000),23,U.gold,10)
 for j,value in R.Pass do
  local earned=j<=a.passClaim
  local ready=j==nextLevel and xp>=j*100
  local box=f(p,107+(j-1)%5*215,257+math.floor((j-1)/5)*141,204,127,U.paper,19,2)
  txt(box,"Lv. "..j,6,3,190,31,20,0xEAD7FF)
  U.icons.draw(box,"coin",58,54,41)
  txt(box,"+"..value,76,32,96,43,29,U.gold)
  if ready then btn(box,"Klaim",16,79,172,41,U.gold,function() S.call("pass",j) end,18)
  else txt(box,earned and "Diambil" or (xp>=j*100 and "Klaim berurutan" or j*100 .." XP"),5,77,194,38,19,earned and 0x91FFBD or 0xE3D6FF) end
 end
 txt(p,"Setiap level memberi 5 Gems dan koin. Progresmu tetap tersimpan.",151,548,978,48,24,U.white)
 btn(p,"Misi harian",333,609,294,65,U.paper,function() openPage("Daily") S.call("daily") end,24)
 btn(p,"Pilih mode",651,609,294,65,U.gold,function() openPage("Mode") end,24)
end
function S.refresh()
 resetDrag()
 if S.controls then if S.wait or S.page=="Decor" or S.page=="Mode" or S.page=="Pass" or S.page=="Book" or S.page=="Atelier" then S.controls:Disable() else S.controls:Enable() end end
 if not S.root then return end
 U.content:ClearAllChildren()
 local p=U.content local a=S.menu.pref
 if S.page=="Mode" then modeSelect(p) return end
 if S.page=="Pass" then milestones(p) return end
 if S.page=="Atelier" then Boutique.draw(p,S.menu,S.refresh,function() local prev=S.fromRoster S.fromRoster=nil openPage(prev and "Book" or nil) end,true) return end
 if not S.wait and S.page=="Book" then fieldGuide(p) return end
 if S.wait then PlazaUI.vote(S) S.tick=0 return end
 if S.page=="Decor" then edit(p,a) return end
 local own=me:GetAttribute("TRSlot") or 1
 local function tab(name)
  if S.page==name then S.page=nil else S.page=name end
  S.refresh()
 end
 local function goNext()
  local options={}
  for _,pl in Players:GetPlayers() do
   local id=pl:GetAttribute("TRSlot")
   if pl~=me and id then table.insert(options,id) end
  end
  if #options==0 then U.note("Belum ada tetangga di server ini") return end
  table.sort(options) S.next=S.next%#options+1 visit(options[S.next])
 end
 local strip=f(p,200,640,879,62,U.paper,23,3)
 strip.Visible=S.expanded==true and not S.page
 if strip.Visible then btn(p,"Tutup",929,568,122,58,U.paper,function() S.expanded=false S.refresh() end,22) end
 for i,s in {"Plaza","Rumahku","Tetangga","Dekor","Toko","Juara","Harian","Menu"} do
  local action=({function() visit(0) end,function() visit(own) end,goNext,
   function() tab("Decor") end,
   function() visit(-1) end,function() tab("Rank") end,
   function() tab("Daily") if S.page then S.call("daily") end end,
   function() S.call("leave") end})[i]
  btn(strip,s,8+(i-1)*108,6,103,50,(i==4 or i==5) and U.gold or U.ice,function() S.expanded=false action() end,17)
 end
 if S.page=="Path" then rankPath(p) return end
 if S.page=="Rank" then scores(p) S.tick=0 return end
 if not S.page then
  Town.controls(S,p)
  S.clubExit=btn(p,"Ke plaza",1018,295,210,56,U.gold,function() visit(0) end,22) S.clubExit.Visible=false
  PlazaUI.lobby(S,{
   play=function() openPage("Mode") end,
   explore=function() S.expanded=true S.refresh() end,
   friends=function() S.call("friends") end,
   shop=function() Boutique.tab=1 Boutique.index=5 openPage("Atelier") end,
   path=function() S.expanded=false tab("Path") end,
   pathRewards=function() openPage("Pass") end,
   book=function()
    local look=me:GetAttribute("TRMini") or 111
    S.castIndex=(math.floor(look/100)-1)*3+math.floor(look/10)%10
    tab("Book")
   end,
  })
  S.shop=btn(p,"Buka toko",506,553,268,65,U.gold,function() S.cat=6 tab("Decor") end,25)
  S.shop.Visible=false
  S.board=btn(p,"Lihat peringkat",506,553,268,65,U.gold,function() tab("Rank") end,25)
  S.board.Visible=false
  S.placeLabel=txt(p,"Kampung Mini",360,65,560,46,27,U.paper,nil,3)
  local dock=f(p,347,131,586,82)
  S.dock=dock
  S.status=txt(dock,"",7,3,572,35,22,white,nil,3)
  S.roster=txt(dock,"",9,39,566,40,17,white,nil,2) S.roster.TextWrapped=true
  S.tick=0
  return
 end
 S.placeLabel=nil

 local panel=f(p,43,156,466,390,U.paper,22,4)
 txt(panel,"Misi harian",15,9,354,51,32,U.ink)
 btn(panel,"×",393,7,56,51,U.red,function() S.page=nil S.refresh() end)
 do
  for i,goal in R.Daily do
   local y=63+(i-1)*91 local state=a.house.daily[i]
   txt(panel,goal[1],16,y,267,45,19,U.ink)
   txt(panel,"+"..goal[2].." koin",16,y+39,267,30,19,U.teal)
   local button=btn(panel,({"Belum","Klaim","Diambil"})[state+1],290,y+7,153,60,state==1 and U.gold or U.ice,function() if state==1 then S.call("claim",i) end end,20)
   button.Name="Claim"..i
  end
  txt(panel,"Diperbarui setiap pukul 07.00 WIB",10,338,446,32,18,U.muted)
 end
end

function S.stop()
 S.fromRoster=nil
 S.ballot=nil
 Town.stop(S)
 if S.zoom then me.CameraMinZoomDistance=S.zoom[1] me.CameraMaxZoomDistance=S.zoom[2] S.zoom=nil end
 resetDrag() S.choice=nil S.pos=nil
 S.occluded={} S.crown=nil S.wait=nil S.page=nil
 if S.root then S.root:Destroy() S.root=nil S.users={} end
end
function S.start(menu,call)
 S.stop()
 S.menu=menu S.call=call S.expanded=false S.page=nil S.cat=1 S.next=0 S.tick=0 S.users={}
 S.root=A.model(workspace,"KampungVisual")
 S.root.DescendantAdded:Connect(function(obj)
  if obj:IsA("BasePart") and obj.Size.Magnitude>5 then obj.CanQuery=true end
 end)
 menu.remove() menu.now="street"
 U.clear() U.fade.Visible=false U.scene(0)
 local cam=workspace.CurrentCamera
 S.zoom={me.CameraMinZoomDistance,me.CameraMaxZoomDistance}
 me.CameraMode=Enum.CameraMode.Classic me.CameraMaxZoomDistance=65 me.CameraMinZoomDistance=6
 cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=56
 local hum=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
 if hum then cam.CameraSubject=hum end
 cam.CFrame=CFrame.lookAt(R.Plaza+v(0,9,54),R.Plaza+v(0,4.7,35))
 S.hintUntil=0
 Town.start(S,furnish) S.refresh()
end
local function updateNearby(pos,tm)
 Town.near(S,pos,tm)
 local keep={} local waiting,live={},{} local deadline=0
 if not S.wait then updateRanks() end
 local where="Kampung Mini"
 for _,p in Players:GetPlayers() do
  local slot=p:GetAttribute("TRSlot")
  local pattern=p:GetAttribute("TRRoom") local look=p:GetAttribute("TRMini")
  local q=p:GetAttribute("TRQueue")
  if q=="wait" then table.insert(waiting,p.DisplayName) deadline=p:GetAttribute("TRDeadline") or 0
  elseif q=="battle" then table.insert(live,p.DisplayName) end
  if not slot or not pattern or not look then continue end
  local dist=(pos-R.roomPoint(slot)).Magnitude
  if dist<15 then where="Rumah "..p.DisplayName end
  local x=S.users[p] or {}
  S.users[p]=x keep[p]=true
  local full=dist<39 or (x.full and dist<51)
  if x.room and (dist>163 or full~=x.full or x.pattern~=pattern or x.look~=look or slot~=x.slot) then x.room:Destroy() x.room=nil end
  if not x.room and dist<152 then x.full=full x.room,x.facade=room(p,slot,pattern,look,full) x.slot=slot x.pattern=pattern end
  if x.room then
   local delta=pos-R.roomPoint(slot)
   local open=math.abs(delta.X)<19.9 and delta.Z<14.7 or math.abs(delta.X)<4.6 and delta.Z<18
   if open~=x.open or x.current~=x.facade then
    for _,part in x.facade:GetDescendants() do
     if part:IsA("BasePart") then part.LocalTransparencyModifier=open and 1 or 0
     elseif part:IsA("SurfaceGui") then part.Enabled=not open end
    end
    x.open=open x.current=x.facade
   end
  end
  local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local show=hr and ((S.wait and p==me and p:GetAttribute("TRWaiting")) or (not S.wait and p:GetAttribute("TRSocial"))) and (hr.Position-pos).Magnitude<125
  local styleKey=p:GetAttribute("TRStyle") or "{}"
  local club=p:GetAttribute("TinyVIP")==true
  if x.body and (not show or x.look~=look or styleKey~=x.styleKey or x.club~=club) then x.body:Destroy() x.body=nil end
  if show and not x.body then
   local w,k=math.floor(look/100),math.floor(look/10)%10
   x.styleKey=styleKey x.club=club
   x.style=game:GetService("HttpService"):JSONDecode(styleKey)
   x.body=A.figure(S.root,w,k)
   local size=x.body:GetExtentsSize().Y
   C.paint(x.body,w,k,x.style)
   if not x.style.hat then A.dress(x.body,w,k,look%10) end
   x.body:ScaleTo(R.HeroHeight/size)
   if club and not x.entered and not U.reduce then
    x.entered=true
    for j=1,16 do
     local a=j*math.pi/8
     local pos=hr.Position+v(2.8*math.sin(a),-2.8,2.8*math.cos(a))
     local spark=A.ball(S.root,cf(pos),.18,.53,.18,0xFFCE4C)
     spark.Material=Enum.Material.Neon
     U.tween(spark,.59+j*.035,{Position=pos+v(0,5+j%3,0),Transparency=1})
     game:GetService("Debris"):AddItem(spark,1.26)
    end
   end
   x.rig=Puppet.rig(x.body)
   local id=(w-1)*3+k
   local levels=p:GetAttribute("TRMastery") or ""
   Puppet.style(x.rig,id,tonumber(levels:sub(id,id)) or 1)
   local gui=U.node("BillboardGui",x.body,{Adornee=x.body.PrimaryPart,Size=UDim2.fromOffset(144,club and 67 or 46),StudsOffsetWorldSpace=v(0,club and 7.43 or 6.89,0),MaxDistance=80})
   gui.Enabled=p~=me gui.Name="JejakJuara" gui.LightInfluence=0 gui.AlwaysOnTop=false
   if p~=me then txt(gui,p.DisplayName,0,club and 44 or 23,144,23,15,U.paper,nil,2) end
   if club then txt(gui,"★  ROYALE CLUB",0,0,144,20,14,U.gold,nil,1.8) end
   x.tag=gui x.level=nil
  end
  local tier=p:GetAttribute("TRTier") or 1
  if x.tag and x.tag.Parent and x.level~=tier then
   if x.pin then x.pin:Destroy() end
   x.pin=U.rankPin(x.tag,tier,(p==me and 15 or 1)+(club and 21 or 0),false) x.level=tier
  end
  x.look=look
 end
 for p,x in S.users do if not keep[p] then
  if x.body then x.body:Destroy() end if x.room then x.room:Destroy() end S.users[p]=nil
 end end
 if S.wait then
  local r=S.wait local remain=math.max(0,math.ceil(r.deadline-workspace:GetServerTimeNow()))
  S.timer.Text=r.private and "Privat" or remain.." dtk"
 elseif not S.page then
  if math.abs(pos.X)<21 and math.abs(pos.Z-R.StreetZ-10)<13 then where="Kedai Mini" end
  local islandView=(pos-R.Plaza).Magnitude<93
  if islandView then
   for j,gate in R.Gates do
    if (pos-R.Plaza-gate).Magnitude<12 then where="Masuk  •  "..R.Worlds[j].name end
   end
  end
  if S.clubExit then S.clubExit.Visible=(pos-C.lounge).Magnitude<22 end
  S.shop.Visible=not S.expanded and ((pos-R.Kiosk).Magnitude<13 or math.abs(pos.X-42)<18 and pos.Z<R.StreetZ+23)
  S.board.Visible=not S.expanded and ((pos-R.Podium).Magnitude<13 or math.abs(pos.X+42)<18 and pos.Z<R.StreetZ+23)
  S.placeLabel.Text=(S.town.goal or where=="Kampung Mini" or where=="Kedai Mini") and "" or where
  table.sort(waiting) table.sort(live)
  local n=#waiting
  S.dock.Visible=not S.expanded and not S.town.panel.Visible and not S.town.goal and (n>0 or #live>0 or ((pos-R.Plaza).Magnitude<46 and tm<(S.hintUntil or 0))) and not S.shop.Visible and not S.board.Visible
  S.status.Position=UDim2.fromOffset(7,(n==0 and #live==0) and 39 or 3)
  S.status.Text=n>0 and ("Antrean battle   "..n.." / "..R.Limit.."   •   "..math.max(0,math.ceil(deadline-workspace:GetServerTimeNow())).." dtk") or (islandView and "Main cepat atau pilih gerbang arena" or "Ikuti jembatan ke plaza")
  S.roster.Text=n>0 and table.concat(waiting,"  •  ") or #live>0 and "Sedang bermain   "..table.concat(live,"  •  ") or ""
 end
end
function S.render(dt)
 local hr=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
 if not hr or not S.root then return end
 local tm=workspace:GetServerTimeNow()
 local pos=hr.Position
 if tm>=S.tick then S.tick=tm+.22 updateNearby(pos,tm) end
 local cam=workspace.CurrentCamera
 if S.wait then
  local c=S.wait.door+v(-13,2.52,-5)
  local aspect=U.screen.AbsoluteSize.X/math.max(1,U.screen.AbsoluteSize.Y)
  cam.FieldOfView=50 cam.CFrame=CFrame.lookAt(c+v(0,3.26,14.6),c)*cf(4.09*aspect,0,0) cam.Focus=cf(c)
 else
  local human=me.Character:FindFirstChildOfClass("Humanoid")
  if human and cam.CameraSubject~=human then cam.CameraSubject=human end
  for _,obj in S.occluded do
   if obj.Parent then obj.LocalTransparencyModifier=0 end
  end
  table.clear(S.occluded)
  local body=S.users[me] and S.users[me].body
  for _,obj in cam:GetPartsObscuringTarget({pos,pos+v(0,1.6,0)},body and {body} or {}) do
   if obj:IsDescendantOf(S.root) and obj.LocalTransparencyModifier<1 and not obj:FindFirstAncestor("Fasad") then
    obj.LocalTransparencyModifier=.83
    table.insert(S.occluded,obj)
   end
  end
  Town.animate(S,hr,tm)
 end
 for p,x in S.users do
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if x.body and root and hum then
   local flat=root.CFrame.LookVector*v(1,0,1)
   local foot=R.center(root,hum)-v(0,3,0)
   if S.wait and p==me then foot=S.wait.door+v(-13,.26,-5) flat=v(.47,0,1) end
   x.rig.riding=hum.SeatPart~=nil
   if x.rig.riding then foot=hum.SeatPart.Position+v(0,.2,0) end
   if flat.Magnitude>.01 then
    local wave=p:GetAttribute("TRWave") or -10
    x.rig.wave=tm-wave<1.65
    if x.rig.wave then x.rig.joy=wave end
    if p==me and not S.wait then U.walk(x.rig,tm,root.AssemblyLinearVelocity.Magnitude,hum.FloorMaterial~=Enum.Material.Air and not hum.SeatPart) end
    Puppet.pose(x.rig,CFrame.lookAt(foot,foot-flat)*(x.rig.wave and C.motion(x.style.emote,tm-wave,U.reduce) or cf()),dt,tm,(root.AssemblyLinearVelocity*v(1,0,1)).Magnitude,root.AssemblyLinearVelocity.Y,0,U.reduce)
   end
  end
 end
end
return S
