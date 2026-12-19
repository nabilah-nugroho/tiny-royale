local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local C,R,A=require(RS.Collection),require(RS.Rules),require(RS.Art)
local U=require(script.Parent.UI)
local Puppet=require(script.Parent.Puppet)
local Toy=require(script.Parent.PopArt)
local Market=game:GetService("MarketplaceService")
local pl=game.Players.LocalPlayer
local f,txt,btn=U.frame,U.text,U.button
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local left=Enum.TextXAlignment.Left
local B={}
local categories={{5,4,3,8,1,7},{10,11,12,16,17},{13,14,18},{1,2,3,4,5,6,7,8},{9,15}}
local filters={"Sorotan","Gems","Gratis","Robux","Club","Koleksi"}
local labels={skin="SKIN",hat="AKSESORI",ko="ELIMINASI",weapon="SENJATA",emote="EMOTE",pose="KEMENANGAN",club="KEANGGOTAAN",product="ISI ULANG"}
local function owned(a,i)
 return C.owns(i,a.owned,pl:GetAttribute("TinyVIP"),pl:GetAttribute("TRTier"))
end
local function price(item)
 if item.gems then return item.gems.." Gems" end
 if item.coins then return item.coins.." koin" end
 if item.rank then return "Scrapper" end
 if item.club then return "Club" end
 return item.price.." R$"
end
local function model(p,i,x,y,d,full)
 local item=C.items[i]
 local actor=item.actor
 local w,k=math.ceil(actor/3),(actor-1)%3+1
 if item.kind=="product" then
  local q=f(p,x,y,d,d)
  local v1=f(q,d*.246,d*.264,d*.51,d*.51,0x49D3FF,d*.085)
  v1.Rotation=45 U.stroke(v1,3,0xDCFAFF)
  U.node("UIGradient",v1,{Color=ColorSequence.new(A.color(0xFFFFFF),A.color(0x5A4DD7)),Rotation=45})
  f(v1,d*.037,d*.036,d*.22,d*.12,U.white,8)
  txt(q,"100",0,d*.29,d,d*.47,d*.26,U.white,nil,3)
  return q
 end
 local view=U.view(p,w,k,x,y,d,1)
 local avatar=view:FindFirstChildOfClass("Model")
 avatar:PivotTo(cf())
 local look={[item.kind]=i,tier=math.max(2,pl:GetAttribute("TRTier") or 1)}
 if i==9 or i==15 then A.dress(avatar,w,k,5)
 elseif i==8 then look.hat=2 end
 C.paint(avatar,w,k,look)
 local cam=view.CurrentCamera
 if item.kind=="weapon" then
  avatar:Destroy()
  local toy=Toy.toy(view,3,1)
  C.weapon(toy,i)
  cam.CFrame=CFrame.lookAt(v(4,1,-2),v(0,0,0)) cam.FieldOfView=33
  toy:PivotTo(rot(.32,0,0))
  return view,nil,toy
 end
 cam.CFrame=CFrame.lookAt(v(0,2.96,10.67),v(0,2.07,0))
 cam.FieldOfView=full and 32 or (look.hat or i==9 or i==15) and 30 or 27
 avatar:PivotTo(rot(0,-.31,0))
 if item.kind=="ko" or item.kind=="club" then
  for j=1,7 do
   local a=j*2*math.pi/7
   local spark=f(p,x+d*(.47+.46*math.sin(a)),y+d*(.51+.36*math.cos(a)),d*.05,d*.05,j%2==0 and item.tint or U.gold,d)
   U.stroke(spark,1.4,U.white)
  end
 end
 if not full then return view end
 cam.CFrame=CFrame.lookAt(v(0,3.22,10.67),v(0,2.48,0))
 local rig=Puppet.rig(avatar)
 Puppet.style(rig,actor,1)
 return view,rig
end
function B.preview(parent,i,x,y,d)
 local item=C.items[i]
 local view,rig,weapon=model(parent,i,x,y,d,true)
 local start=os.clock() local connection
 connection=game:GetService("RunService").RenderStepped:Connect(function(dt)
  if not view.Parent then connection:Disconnect() return end
  local t=os.clock()-start
  local u=t%3.25
  if rig then
   local isPose=item.kind=="pose" or i==8
   if isPose then rig.victory=t-u end
   if item.kind=="emote" then rig.wave=true rig.joy=t-u end
   local motion=C.motion(i==8 and 7 or i,u,U.reduce)
   Puppet.pose(rig,rot(0,-.26+(U.reduce and 0 or math.sin(t*1.62)*.45),0)*motion,dt,t,0,0,0,U.reduce)
  elseif weapon then weapon:PivotTo(rot(.38,U.reduce and 0 or math.sin(t*1.7)*.57,0)) end
 end)
 view.Destroying:Once(function() connection:Disconnect() end)
end
local function checkout(panel,i,menu)
 local item=C.items[i]
 local id=item.product or item.pass
 local state=btn(panel,"Cek harga…",22,468,404,58,U.gold,nil,21)
 local label=state.TextLabel
 if item.club or item.rank then
  label.Text=item.rank and "Terbuka di Scrapper" or "Khusus Royale Club"
  return
 end
 if not id or id==0 then label.Text="Belum dijual" return end
 local active=false
 state.Activated:Connect(function()
  if not active or B.pending then return end
  B.pending=i
  local ok=pcall(function()
   if item.product then Market:PromptProductPurchase(pl,id)
   else Market:PromptGamePassPurchase(pl,id) end
  end)
  if not ok then B.pending=nil U.note("Checkout belum tersedia") end
 end)
 task.spawn(function()
  local ok,data=pcall(Market.GetProductInfoAsync,Market,id,item.product and Enum.InfoType.Product or Enum.InfoType.GamePass)
  if not label.Parent then return end
  if not ok then label.Text="Harga belum tersedia" return end
  active=data.IsForSale and data.PriceInRobux~=nil and menu.pref.walletReady
  label.Text=active and ("Beli   •   "..data.PriceInRobux.." Robux") or data.IsForSale and "Dompet belum siap" or "Belum dijual"
  if not active then state.BackgroundColor3=A.color(U.ice) end
 end)
end
Market.PromptGamePassPurchaseFinished:Connect(function(p,id)
 if p==pl and B.pending and C.items[B.pending].pass==id then B.pending=nil end
end)
Market.PromptProductPurchaseFinished:Connect(function(user,id)
 if user==pl.UserId and B.pending and C.items[B.pending].product==id then B.pending=nil end
end)
function B.unlock(menu,i)
 local item=C.items[i]
 if not item then return end
 if not U.content:FindFirstChild("Atelier") then U.note(item.name.."  •  Terbuka!") return end
 local layer=f(U.content,0,0,1280,720,0x140D28)
 layer.Name="Unlock" layer.ZIndex=24 layer.BackgroundTransparency=.28 layer.Active=true
 local p=f(layer,365,96,550,520,U.paper,27,3)
 txt(p,item.product and "Gems diterima" or "Koleksi baru!",15,10,520,64,43,U.gold,nil,2)
 B.preview(p,i,133,64,284)
 txt(p,item.name,12,341,526,54,33,U.white,nil,2)
 if not item.product and i~=9 then
  btn(p,"Pakai sekarang",23,425,291,66,U.gold,function() menu.call("wear",i) layer:Destroy() end,23)
  btn(p,"Nanti",326,425,198,66,U.ice,function() layer:Destroy() end,23)
 else btn(p,"Lanjut",86,425,378,66,U.gold,function() layer:Destroy() end) end
 if not U.reduce then p.Position=UDim2.fromOffset(365,176) U.tween(p,.28,{Position=UDim2.fromOffset(365,96)},true) end
 U.sfx("win")
end
function B.draw(p,menu,again,close,plaza)
 local a=menu.pref
 local tab=B.tab or 1
 local list=categories[tab]
 if not list then
  list={}
  for i,item in C.items do if owned(a,i) then table.insert(list,i) end end
 end
 local i=table.find(list,B.index or 0) and B.index or list[1] or 13
 local item=C.items[i]
 local page=math.max(0,math.floor(((table.find(list,i) or 1)-1)/6))
 local main=f(p,0,0,1280,720) main.Name="Atelier"
 U.sky(main)
 U.logo(main,202,4,1.02)
 txt(main,"Butik Royale",344,10,322,68,40,U.white,left,2)
 local wallet=f(main,689,20,476,54,U.paper,16,2)
 U.icons.draw(wallet,"coin",26,26,40)
 txt(wallet,a.coins,49,2,101,50,23,U.gold)
 txt(wallet,"◆  "..(a.walletReady and a.gems or "–"),155,2,126,50,22,0x76EAFF)
 txt(wallet,a.battleXP.." RP",290,2,166,50,21,U.white)
 btn(main,"×",1191,16,59,59,U.red,close)
 local grid=f(main,23,101,748,549,U.paper,24,2)
 for j,title in filters do
  btn(grid,title,12+(j-1)*122,13,115,51,tab==j and U.gold or U.paper,function() B.tab=j B.index=nil again() end,18)
 end
 for slot=1,6 do
  local index=list[page*6+slot]
  if not index then break end
  local entry=C.items[index]
  local selected=index==i
  local card=btn(grid,"",15+(slot-1)%3*241,82+math.floor((slot-1)/3)*226,232,215,0xFFFFFF,function() B.index=index again() end)
  card.Name="Preview"..index card.UIGradient:Destroy() U.glass(card,selected)
  local chip=f(card,8,7,123,23,0x251932,8)
  txt(chip,labels[entry.kind],2,0,119,23,12,entry.tint)
  model(card,index,54,17,127,false)
  txt(card,entry.name,5,143,222,34,20,U.white,nil,1)
  local status=owned(a,index) and (a.wear[entry.kind]==index and "Terpasang" or "Dimiliki") or entry.price and "Pratinjau" or price(entry)
  txt(card,status,5,176,222,31,18,selected and U.gold or 0xEAD5FF)
 end
 if #list==0 then
  txt(grid,"Koleksimu masih kosong",41,172,657,70,36,U.white)
  btn(grid,"Lihat hadiah gratis",194,290,360,65,U.gold,function() B.tab=3 B.index=13 again() end,23)
 end
 if #list>6 then
  btn(main,"<",245,656,50,50,U.paper,function() B.index=list[math.max(1,page*6-5)] again() end)
  txt(main,(page+1).." / "..math.ceil(#list/6),301,658,118,46,21,U.white)
  btn(main,">",429,656,50,50,U.paper,function() B.index=list[page*6+7] or list[1] again() end)
 else txt(main,"Tiny Coins    •    Royale Gems    •    Royale Points",36,661,722,39,18,0xEADAFF) end
 local detail=f(main,789,101,469,549,U.paper,24,2)
 txt(detail,item.name,10,8,449,55,33,U.white,nil,2)
 local club=i==9 and owned(a,i)
 local pad=f(detail,79,294,312,42,0x2A1D42,22) U.stroke(pad,2,item.tint)
 B.preview(detail,i,88,56,293)
 txt(detail,item.desc,25,344,419,65,18,0xF4E4FF).TextWrapped=true
 if club then
  local claimed=a.clubDay>=math.floor(workspace:GetServerTimeNow()/86400)
  btn(detail,claimed and "Sudah diklaim" or "Ambil 5 Gems",14,420,207,50,U.ice,function() if not claimed then menu.call("clubGift") end end,18)
  btn(detail,plaza and "Ke lounge" or "Ke plaza",232,420,220,50,U.gold,function() if plaza then close() menu.call("lounge") else menu.call("street") end end,19)
  txt(detail,"Hadiah berganti setiap 00.00 UTC",10,485,449,33,16,U.white)
 elseif owned(a,i) then
  local worn=a.wear[item.kind]==i
  txt(detail,worn and "Terpasang" or "Milikmu",10,412,449,40,20,0xA8F6CE)
  btn(detail,worn and "Lepas" or "Pakai sekarang",22,468,424,58,U.gold,function() menu.call("wear",i) end,23)
 elseif item.coins or item.gems then
  local enough=(item.coins and a.coins>=item.coins) or (item.gems and a.gems>=item.gems)
  txt(detail,item.gems and "Royale Gems" or "Tiny Coins",12,410,440,42,19,item.tint)
  btn(detail,enough and ("Buka   •   "..price(item)) or ("Perlu "..price(item)),22,468,424,58,enough and U.gold or U.ice,function()
   if enough then menu.call("redeem",i)
   elseif item.gems then B.tab=2 B.index=17 again()
   else U.note("Dapatkan koin dari pertandingan dan misi harian.") end
  end,22)
 else
  txt(detail,item.product and "Pembelian berulang" or item.rank and "Hanya dari performa pertandingan" or "Kosmetik permanen",12,411,445,41,18,item.tint)
  checkout(detail,i,menu)
 end
 if tab==6 or tab==5 then
  local n=B.preset or 1
  local max=pl:GetAttribute("TinyVIP") and 3 or 1
  if n>max then n=1 end
  btn(main,"Preset "..n,789,658,147,48,U.ice,function() B.preset=n%max+1 again() end,18)
  btn(main,"Simpan",943,658,152,48,U.gold,function() menu.call("saveStyle",n) end,18)
  btn(main,"Pakai",1101,658,157,48,U.paper,function() menu.call("loadStyle",n) end,18)
 elseif not a.walletReady then btn(main,"Cek dompet",789,658,469,48,U.ice,function() menu.call("wallet") end,19)
 else txt(main,"Kosmetik tidak menambah statistik.",786,656,471,45,18,0xEFDAFA) end
end
return B
