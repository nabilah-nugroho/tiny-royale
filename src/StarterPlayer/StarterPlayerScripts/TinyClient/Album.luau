local R=require(game.ReplicatedStorage.Tiny.Rules)
local A=require(game.ReplicatedStorage.Tiny.Art)
local U=require(script.Parent.UI)
local f,t,b=U.frame,U.text,U.button
local night,ice=0xFFFEF3,0x92EDFF
local L={}
local shades={0xB1FFE2,0x83F677,0x6FD7FF,0xD1A5FF,0xFFCD39,0xFF79A7,0xFFFBCE}
local function portrait(parent,x,y,size,item)
 local vp=U.node("ViewportFrame",parent,{BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(size,size),
  Ambient=A.color(0xDED5DA),LightColor=A.color(0xFFF3DD),LightDirection=Vector3.new(.6,-1,-.6)})
 local cam=U.node("Camera",vp,{FieldOfView=31,CFrame=CFrame.lookAt(Vector3.new(1,2.65,8.1),Vector3.new(0,1.45,0))})
 vp.CurrentCamera=cam
 local cf,rot=CFrame.new,CFrame.Angles
 local m=A.model(vp,"Bud")
 local w=item.w
 local hue=({0x97CC5B,0x76D9FA,0xFFFAE0,0xFFD65A})[w]
 local color=({hue,0xFFB02A,0x95F5FF,hue,0x976CF7})[item.mutation]
 local function oval(c,a,h,z,k) return A.ball(m,c,a,h,z,k) end
 oval(cf(0,1.29,0),2.28,2.34,2.03,color)
 A.face(m,cf(0,1.36,.924),1.1)
 for i=-1,1,2 do
  oval(cf(.525*i,.31,.27),.67,.46,.91,0xFF9134)
  oval(cf(1.09*i,1,.14)*rot(0,0,i*.48),.47,.78,.55,color)
 end
 if w==1 then A.cap(m,cf(0,2.14,0),.81)
 elseif w==2 then
  oval(cf(0,1.065,.98),.62,.215,.42,0xFF9A24)
  for j=1,3 do oval(cf(.44*j-.86,2.24,.03),.78,.69,.71,ice).Transparency=.25 end
 elseif w==3 then
  A.sprout(m,cf(0,2.48,0),1.04)
  for j=-2,2 do oval(cf(.31*j,2.22-.077*j*j,.326),.39,.624,.453,color) end
 else A.hat(m,cf(0,2.08,0),.876) end
 if item.mutation==2 then A.accessory(m,2,cf(0,2.82,0))
 elseif item.mutation==3 then
  for i=-1,1,2 do A.box(m,cf(i*1.34,1.66,0)*rot(0,0,.785),.43,.43,.43,ice).Material=Enum.Material.Glass end
 elseif item.mutation==4 then
  for j=1,7 do oval(cf(j*.41-1.64,2.69-.111*(j-4)^2,-.7),.49,.53,.4,shades[j]) end
 elseif item.mutation==5 then
  A.accessory(m,4,cf(0,3,0)) A.flower(m,cf(-1.24,1.96,.51),.255,U.gold)
 end
 m:ScaleTo(({.81,.96,1.04,1.13})[item.size])
 if not U.reduce then U.tween(cam,.53,{FieldOfView=27},true) end
end
local function show(parent,item,x,y)
 local c=shades[item.tier]
 -- Mount only after the entire card is ready.
 local box=f(nil,x,y,428,164,night,21) U.stroke(box,3,c)
 portrait(box,1,1,155,item)
 t(box,R.Species[item.w],152,8,257,37,28,U.ink)
 t(box,R.ItemRarities[item.tier].."  •  "..(R.Odds[item.tier]/100).."%",152,47,257,30,23,0x853E08)
 t(box,R.Sizes[item.size].."  /  "..R.Mutations[item.mutation],145,79,272,32,21,U.teal)
 local odds=R.Odds[item.tier]*R.MOdds[item.mutation]*R.SOdds[item.size]/1e10
 t(box,string.format("Kombinasi %.8g%%",odds),146,112,270,24,17,U.ink)
 t(box,R.Worlds[item.w].name.."   +"..item.value.." koin",152,135,257,23,16,0x984009)
 box.Parent=parent
 return box
end
function L.dismiss()
 local current=L.last
 L.last=nil
 if current then current:Destroy() end
end
function L.reveal(item)
 L.dismiss()
 if U.compact and U.content:FindFirstChild("RoundHUD") then U.sfx(item.tier>=5 and "win" or "pickup") return end
 local battle=U.content:FindFirstChild("RoundHUD")
 local x,y=battle and 16 or 24,battle and 373 or 224
 local box
 if battle then
  box=f(nil,x,y,278,59,0x172846,16)
  U.stroke(box,1.6,shades[item.tier])
  portrait(box,2,1,56,item)
  t(box,R.Species[item.w],58,2,211,28,21,0xFFF4D7)
  t(box,R.ItemRarities[item.tier].."  •  +"..item.value.." koin",58,29,211,25,17,0xFFCF55)
 else
  box=show(nil,item,x,y)
 end
 box.Name="CollectionReveal"
 box.ZIndex=28
 local function close()
  if L.last==box then L.dismiss() end
 end
 local skip=U.node("TextButton",box,{Name="DismissItem",Text="",BackgroundTransparency=1,ZIndex=5,Size=UDim2.fromScale(1,1)})
 skip.Activated:Connect(close)
 L.last=box
 task.delay(battle and (item.tier>=5 and 2 or 1.28) or (item.tier>=5 and 3.25 or 1.68),close)
 box.Parent=U.content
 if not U.reduce then
  box.Position=UDim2.fromOffset(-box.Size.X.Offset-5,y)
  U.tween(box,.22,{Position=UDim2.fromOffset(x,y)},true)
 end
 U.sfx(item.tier>=5 and "win" or "pickup")
end
function L.open(M,home)
 local a=M.pref
 local q=M.filters or {order=0,w=0,size=0,mutation=0}
 M.filters=q
 local book={}
 for _,it in a.book do
  if (q.w==0 or it.w==q.w) and (q.size==0 or it.size==q.size) and (q.mutation==0 or it.mutation==q.mutation) then table.insert(book,it) end
 end
 if q.order>0 then
  table.sort(book,function(x,y)
   if q.order==1 and x.tier~=y.tier then return x.tier<y.tier end
   if q.order==2 and x.w~=y.w then return R.Species[x.w]>R.Species[y.w] end
   return x.date<y.date
  end)
 end
 local controls=f(U.content,715,489,466,170,night,22) U.stroke(controls,5,U.ink)
 local function filter(k,label,n,x,y)
  b(controls,label,x,y,207,59,ice,function() q[k]=(q[k]+1)%(n+1) M.draw("album",1) end,21)
 end
 filter("order",({"Terbaru","Kelangkaan","Spesies A–Z"})[q.order+1],2,16,17)
 filter("w",q.w==0 and "Semua map" or R.Worlds[q.w].name,4,242,17)
 filter("size",R.Sizes[q.size] or "Semua ukuran",4,16,93)
 filter("mutation",R.Mutations[q.mutation] or "Semua mutasi",5,242,93)
 local i=math.clamp(M.mode,1,math.max(1,#book))
 local p=f(U.content,75,97,610,540,night,26) U.stroke(p,6,U.ink)
 local shelf=f(U.content,715,79,466,394,U.ink,25,4)
 local start=math.floor((i-1)/9)*9
 for j=1,9 do
  local pos=start+j
  local it=book[#book-pos+1]
  local x,y=15+(j-1)%3*147,14+math.floor((j-1)/3)*125
  if it then
   local cell=b(shelf,"",x,y,139,115,i==pos and U.gold or shades[it.tier] or ice,function() M.draw("album",pos) end)
   portrait(cell,12,0,114,it)
   if i==pos then U.icons.cap(cell,118,92,38,"check") end
  else
   local cell=f(shelf,x,y,139,115,0x293352,15)
   for _,deg in {-45,45} do f(cell,65,28,9,59,0x1B233C,6).Rotation=deg end
  end
 end
 t(p,"ALBUM   /   "..#book.." temuan",20,14,465,50,33,U.ink)
 b(p,"×",521,12,63,57,U.red,home)
 local seen={}
 for _,it in a.book do seen[it.w]=true end
 for j,s in R.Species do t(p,seen[j] and s or R.Worlds[j].name.."  ?",(j-1)*148+12,70,139,36,19,seen[j] and U.teal or U.muted) end
 if #book>0 then
  local it=book[#book-i+1]
  show(p,it,91,126)
  t(p,os.date("!%d/%m/%Y",it.date).."    •    "..i.." / "..#book,90,291,430,21,16,U.teal)
  b(p,"<",14,172,59,73,ice,function() M.draw("album",i==1 and #book or i-1) end)
  b(p,">",536,172,59,73,ice,function() M.draw("album",i%#book+1) end)
 else t(p,#a.book>0 and "Tidak ada yang cocok" or "Cari gelembung hijau dan POP benihnya!",22,140,566,139,25,U.ink) end
 t(p,a.coins.." koin    •    Gear Lv "..a.level,14,311,582,47,31,0x984009)
 local cost=R.Cost[a.level+1]
 t(p,cost and "Buka "..R.Worlds[a.world].items[a.level+1].." di slot 2 ronde berikutnya" or "Gear maksimum",15,362,580,40,20,U.teal)
 b(p,cost and "Beli • "..cost or "Maksimum",23,425,270,81,U.gold,function() if cost then M.call("upgrade",a.level) end end)
 b(p,a.auto and "Auto • Aktif" or "Auto • Mati",309,425,275,81,U.mint,function() M.call("auto") end)
end
return L
