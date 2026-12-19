-- Toko Mini and the fitting room share a draft. Only Simpan commits it.
local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local R=require(RS:WaitForChild("Rules"))
local A=require(RS:WaitForChild("Art"))
local U=require(script.Parent:WaitForChild("UI"))
local f,t,n,color=U.frame,U.text,U.node,A.color
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local W={}
local ink,paper,leaf,deep,sky=U.ink,U.paper,U.ice,U.teal,0x69D9F6
local left=Enum.TextXAlignment.Left
local function shade(obj,a,b,angle)
 obj:SetAttribute("Twilight",false)
 local old=obj:FindFirstChildOfClass("UIGradient")
 if old then old:Destroy() end
 obj.BackgroundColor3=color(0xFFFFFF)
 return n("UIGradient",obj,{Color=ColorSequence.new(color(a),color(b)),Rotation=angle or 90})
end
local function panel(p,x,y,w,h,c,r,thick)
 local box=f(p,x,y,w,h,c,r or 18)
 U.stroke(box,thick or 4,ink)
 return box
end
local function button(p,name,x,y,w,h,c,fn,r)
 local btn=n("TextButton",p,{Name=name,Text="",BackgroundColor3=color(c),Position=UDim2.fromOffset(x,y),
  Size=UDim2.fromOffset(w,h),BorderSizePixel=0,AutoButtonColor=false})
 n("UICorner",btn,{CornerRadius=UDim.new(0,r or 16)})
 local edge=U.stroke(btn,4,ink)
 btn.MouseEnter:Connect(function() edge.Color=color(paper) end)
 btn.MouseLeave:Connect(function() edge.Color=color(ink) end)
 btn.Activated:Connect(function() U.cue(1.38,.12) fn() end)
 return btn
end
local function label(p,s,x,y,w,h,size,c,align)
 local a=t(p,s,x,y,w,h,size,c or paper,align,math.max(2,size*.075))
 a.UIStroke.Color=color(ink)
 return a
end
local function action(p,s,x,y,w,h,a,b,fn)
 local btn=button(p,s,x,y,w,h,a,fn)
 local kind=({["×"]="close",["<"]="back",[">"]="next"})[s]
 if kind then
  btn.BackgroundTransparency=1 btn.UIStroke.Enabled=false
  label(btn,s,0,0,w,h,31).Visible=false
  U.icons.cap(btn,w/2,h/2,math.min(w,h),kind)
  return btn
 end
 shade(btn,a,b)
 local stripe=f(btn,10,5,w-20,6,paper,4) stripe.BackgroundTransparency=.58
 label(btn,s,8,2,w-16,h-4,31)
 return btn
end
local function view(p,x,y,size,y0,dist)
 local vp=n("ViewportFrame",p,{Name="Preview",BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),
  Size=UDim2.fromOffset(size,size),Ambient=color(0xD6CBDC),LightColor=color(0xFFF6DB),LightDirection=v(.61,-.82,-.75)})
 vp.CurrentCamera=n("Camera",vp,{CFrame=CFrame.lookAt(v(0,y0+dist*.159,dist),v(0,y0,0)),FieldOfView=30})
 return vp
end
local function character(p,x,y,size,w,k,id)
 local vp=view(p,x,y,size,id and id>1 and 2.19 or 1.91,id and id>1 and 9.4 or 7.98)
 local mini=A.dress(A.figure(vp,w,k),w,k,id)
 mini:PivotTo(rot(0,-.265,.064))
end
local function ornament(p,x,y,size,id)
 if id==1 then
  local a=f(p,x+size*.21,y+size*.21,size*.58,size*.58,nil,size)
  U.stroke(a,7,paper)
  f(a,size*.01,size*.26,size*.56,8,paper,5).Rotation=-45
 else
  local vp=view(p,x,y,size,id==3 and .08 or .26,id==2 and 2.79 or 4.11)
  A.accessory(vp,id,rot(.032,-.19,.21))
 end
end
local function shine(p,x,y,size,c)
 local star=t(p,"★",x-size/2,y-size/2,size,size,size,c or paper)
 star.Rotation=11
end
local function effect(p,x,y,size,id)
 if id==1 then ornament(p,x,y,size,id) return end
 local vp=view(p,x,y,size,0,5.4)
 for i=1,3 do
  local a=({cf(-.359,-.191,0),cf(.548,.534,-.141),cf(.666,-.632,.125)})[i]
  local k=({.784,.499,.364})[i]
  if id==2 or id==5 then
   for j=0,4 do
    A.ball(vp,a*rot(0,0,j*math.pi*.4+.22)*cf(0,.438*k,0),.64*k,1.04*k,.467*k,id==5 and ({0xF34DB6,0x6D73FF,0x33DAFD,0x75FF62,0xFF8543})[j+1] or 0xFFBE12)
   end
   A.ball(vp,a*cf(0,0,.094),1.09*k,1.09*k,.54*k,0xFFE636)
   A.ball(vp,a*cf(-.14*k,.15*k,.372*k),.281*k,.16*k,.08*k,paper)
  elseif id==3 then
   local orb=A.ball(vp,a,k*1.72,k*1.72,k*1.72,sky) orb.Transparency=.24
   A.ball(vp,a*cf(-.245*k,.417*k,.709*k)*rot(0,0,.56),.611*k,.258*k,.077*k,paper)
   A.ball(vp,a*cf(.469*k,-.35*k,.61*k),.25*k,.25*k,.16*k,0xFFA1E6)
  else
   for j=1,5 do A.ball(vp,a*rot(0,0,j*1.256+.5)*cf(0,.499*k,0),.74*k,1.08*k,.433*k,0xFF78A9) end
   A.ball(vp,a*cf(0,0,.185*k),.693*k,.693*k,.475*k,0xFFE15B)
  end
 end
end
local function base(x,y,w,h,name,close)
 local shadow=f(U.content,x+1,y+9,w,h,0x142326,27)
 shadow.BackgroundTransparency=.18
 local box=panel(U.content,x,y,w,h,deep,26,6)
 shade(box,U.paper,0xD8C1F5)
 local top=panel(box,0,0,w,83,leaf,23,5)
 shade(top,0x9261C2,U.teal)
 for i=1,5 do
  local p=f(top,16+i*41,6,24,70,paper,7) p.Rotation=21 p.BackgroundTransparency=.87
 end
 label(top,name,76,0,w-152,79,51)
 action(top,"×",w-73,9,65,64,0xFF6383,0xFB1D47,close).TextLabel.UITextSizeConstraint.MaxTextSize=45
 return box
end
local function ribbon(p,x,y,w,str,c)
 local tag=panel(p,x,y,w,38,c or 0xFFE053,11,3)
 t(tag,str,3,0,w-6,38,22,ink)
 return tag
end
local themes={
 {0xACFE63,0x13C997},{0x60EDFF,0x3383FB},{0xFFDC4B,0xFF763D},{0xF19BFF,0x9552FC}
}
local function product(p,x,y,w,h,name,desc,theme,art,fn)
 local card=button(p,name,x,y,w,h,paper,fn,19)
 shade(card,theme[1],theme[2],56)
 local dim=math.min(h-10,w*.425)
 local disc=f(card,11,(h-dim)/2,dim,dim,paper,dim) disc.BackgroundTransparency=.73
 shine(card,24,36,35) shine(card,dim+1,h-37,33)
 art(card,11,(h-dim)/2,dim)
 local start=dim+20
 local space=w-start-12
 label(card,name,start,12,space,48,34,paper,left)
 t(card,desc,start,60,space,34,21,ink,left)
 local price=panel(card,start,h-66,math.min(space,223),50,leaf,13,3)
 shade(price,0xCEFF57,0x57E42D)
 label(price,"Coba gratis",6,0,price.Size.X.Offset-12,50,25)
 return card
end
local function banner(p,fn)
 local a=button(p,"Paket Juara",208,105,857,186,paper,fn,21)
 shade(a,0x15D39A,0x89F04C,14)
 for j=0,3 do
  local q=f(a,15+j*51,8,29,167,paper,14) q.Rotation=19 q.BackgroundTransparency=.87
 end
 character(a,2,10,170,1,1,2)
 character(a,205,17,153,4,1,2)
 character(a,80,-8,202,3,1,2)
 for _,pos in {{38,52},{155,19},{240,151},{306,42},{734,45},{799,66},{637,149}} do shine(a,pos[1],pos[2],34) end
 label(a,"Paket Juara",354,14,393,65,52,paper,left)
 t(a,"Mahkota + Kilau bintang",355,66,458,35,25,ink,left)
 local tag=ribbon(a,359,121,174,"UNGGULAN") tag.Rotation=-2
 local c=panel(a,616,106,216,61,0xFFDC3C,15,3)
 shade(c,0xFFF268,0xFFAF14)
 label(c,"Coba gratis",6,1,204,58,30)
end
local player=game.Players.LocalPlayer
local Market=game:GetService("MarketplaceService")
local function passCard(a,key,title,x,actionFn)
 local id=R.Passes[key]
 local attr="Tiny"..key
 local price
 local card=action(a,title,x,497,418,65,key=="VIP" and 0xFFDF43 or 0xD871FF,key=="VIP" and 0xFF8025 or 0x6248FF,function()
  if player:GetAttribute(attr) then actionFn() return end
  if not price then U.note("Harga belum tersedia") return end
  local ok=pcall(function() Market:PromptGamePassPurchase(player,id) end)
  if not ok then U.note("Pembelian belum tersedia") end
 end)
 local function refresh()
  local own=player:GetAttribute(attr)
  card.TextLabel.UITextSizeConstraint.MaxTextSize=25
  card.TextLabel.Text=own and (key=="VIP" and "Pakai VIP" or "Kirim kejutan 5 detik") or title.."  •  "..(price and (price.." Robux") or "Belum tersedia")
 end
 local conn=player:GetAttributeChangedSignal(attr):Connect(refresh)
 card.Destroying:Once(function() conn:Disconnect() end)
 refresh()
 task.spawn(function()
  local ok,item=pcall(function() return Market:GetProductInfoAsync(id,Enum.InfoType.GamePass) end)
  if ok and item.IsForSale and item.PriceInRobux and card.Parent then price=item.PriceInRobux refresh() end
 end)
end
local function shop(M,home)
 local tab=M.mode
 local a=base(94,77,1092,583,"TOKO MINI",home)
 local cart=panel(a,21,-14,112,104,0xFFDB52,25,4) cart.Rotation=-8
 for i=0,4 do
  f(cart,8+i*19,11,20,36,i%2==0 and 0xF84453 or paper,8)
 end
 f(cart,13,48,86,45,0x97522F,7)
 f(cart,20,50,71,29,0x4E2B29,6)
 f(cart,12,76,88,9,0xF6B254,5)
 for i=0,2 do f(cart,26+i*21,60,17,17,({leaf,0xFF667D,sky})[i+1],10) end
 for i,name in ipairs({"Pilihan","Karakter","Aksesori","Efek"}) do
  local sel=i==tab
  local b=button(a,name,20,105+(i-1)*115,166,102,leaf,function() M.draw("shop",i) end)
  shade(b,sel and 0xFFF882 or 0x976ECB,sel and 0xFFAD24 or U.teal)
  if i==1 then U.icons.draw(b,"gift",83,34,72)
  elseif i==2 then character(b,46,-1,73,1,1)
  elseif i==3 then ornament(b,44,-3,77,2)
  else effect(b,47,1,71,3) end
  label(b,name,4,62,158,38,25)
 end
 local function edit(category,w,k,hat,fx)
  M.draft=R.profile(M.pref)
  local d=M.draft d.world=w or d.world
  if k then d.skins[d.world]=k end
  d.accessory=hat or d.accessory d.fx=fx or d.fx
  M.fromShop=tab M.angle=0
  M.draw("characters",category)
 end
 if tab==1 then
  banner(a,function() edit(2,nil,nil,2,2) end)
  product(a,208,310,416,170,"Pita beri","Aksesori",themes[4],function(p,x,y,s) ornament(p,x,y,s,3) end,function() edit(2,nil,nil,3) end)
  product(a,643,310,422,170,"Gelembung","Efek",themes[2],function(p,x,y,s) effect(p,x,y,s,3) end,function() edit(3,nil,nil,nil,3) end)
 else
  for i=1,4 do
   local w=R.Worlds[i]
   local title=tab==2 and w.name or tab==3 and R.Accessories[i] or R.Effects[i]
   local note=tab==2 and "3 karakter" or tab==3 and "Aksesori" or "Efek"
   product(a,208+435*((i-1)%2),105+196*math.floor((i-1)/2),422,179,title,note,themes[i],function(p,x,y,s)
    if tab==2 then character(p,x,y,s,i,M.pref.skins[i])
    elseif tab==3 then ornament(p,x,y,s,i) else effect(p,x,y,s,i) end
   end,function()
    if tab==2 then edit(1,i) elseif tab==3 then edit(2,nil,nil,i) else edit(3,nil,nil,nil,i) end
   end)
  end
 end
 action(a,"Butik Royale",208,497,418,65,0xFFDE66,0xFF9921,function()
  local b=require(script.Parent.Boutique) b.tab=1 b.index=5 M.backPage="shop" M.draw("atelier")
 end)
 if player:GetAttribute("TinyVIP") and tab==1 then
  action(a,"Club",917,15,107,59,0xA06AE4,0x6639AC,function() edit(2,nil,nil,5,5) end)
 end
 passCard(a,"Prank","Kejutan 5 dtk",647,function() M.call("surprise") end)
end
W.shop=shop
function W.editor(M,home,commit)
 local d=M.draft
 local tab=M.mode
 local w=d.world
 local function back()
  local prev=M.fromShop
  M.draft=nil M.fromShop=nil M.angle=0
  if prev then M.draw("shop",prev) else home() end
 end
 local a=base(41,79,669,578,"AVATAR",back)
 shade(a,U.paper,0xD4B1F3)
 local header=a:FindFirstChildOfClass("Frame")
 shade(header,0xA272C8,U.teal)
 local function show(i) M.draw("characters",i) end
 for i,title in ipairs({"Karakter","Aksesori","Efek"}) do
  local selected=tab==i
  action(a,title,20+(i-1)*213,103,202,67,selected and 0xFFF272 or 0x4C99FA,selected and 0xFF9221 or 0x234BA9,function() show(i) end)
 end
 if tab==1 then
  for i,world in ipairs(R.Worlds) do
   local b=button(a,world.name,20+159*i-159,191,149,58,i==w and world.tint or 0x27778D,function() d.world=i show(1) end)
   t(b,world.name,2,0,145,58,23,i==w and ink or paper)
  end
 else
  label(a,"Berlaku di semua map",21,191,623,52,27)
 end
 local list=tab==1 and R.Worlds[w].names or tab==2 and R.Accessories or R.Effects
 local active=tab==1 and d.skins[w] or tab==2 and d.accessory or d.fx
 local gap=636/#list
 for i,title in ipairs(list) do
  local sel=i==active
  local width=gap-12
  local card=button(a,title,22+gap*(i-1),270,width,179,paper,function()
   if i==5 and not player:GetAttribute("TinyVIP") then U.note("Item VIP • buka Toko Mini") return end
   if tab==1 then d.skins[w]=i elseif tab==2 then d.accessory=i else d.fx=i end
   M.angle=0 show(tab)
  end)
  shade(card,sel and 0xFFF77B or 0xD1F2D0,sel and 0xFFAC34 or 0x86CDB5)
  local size=math.min(width,138)
  local x=(width-size)/2
  if tab==1 then character(card,x,1,size,w,i,d.accessory)
  elseif tab==2 then ornament(card,x,0,size,i) else effect(card,x,0,size,i) end
  t(card,title,5,135,width-10,37,24,ink)
  if i==5 then ribbon(card,-2,-8,63,"VIP") end
  if sel then
   local check=panel(card,width-37,-9,43,40,leaf,17,3)
   f(check,8,21,14,6,ink,3).Rotation=42
   f(check,15,17,23,6,ink,3).Rotation=-47
  end
 end
 action(a,"Batal",21,474,196,83,0x69D7FF,0x2380EE,back)
 action(a,"Simpan",235,474,412,83,0xCEFF51,0x55DB22,function()
  M.pref=d commit()
  M.draft=nil M.fromShop=nil M.angle=0
  home() U.note("Avatar dipakai!")
 end)
 local badge=panel(U.content,791,568,407,94,paper,24,3)
 U.stroke(badge,2,paper)
 t(badge,R.Worlds[w].names[d.skins[w]],8,0,391,55,35,ink)
 t(badge,R.Accessories[d.accessory].."  •  "..R.Effects[d.fx],9,50,389,35,21,U.teal)
 local function spin(dir) M.angle=(M.angle or 0)+math.pi*dir/4 end
 action(U.content,"<",747,421,86,84,0xFFF17B,0xFFAF2A,function() spin(-1) end)
 action(U.content,">",1143,421,86,84,0xFFF17B,0xFFAF2A,function() spin(1) end)
end
return W
