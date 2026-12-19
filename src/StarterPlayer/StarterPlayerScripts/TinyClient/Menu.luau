local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local R=require(RS:WaitForChild("Rules"))
local Art=require(RS:WaitForChild("Art"))
local U=require(script.Parent:WaitForChild("UI"))
local f,txt,btn=U.frame,U.text,U.button
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local left=Enum.TextXAlignment.Left
local Puppet=require(script.Parent:WaitForChild("Puppet"))
local Album=require(script.Parent.Album)
local C=require(RS.Collection)
local Boutique=require(script.Parent.Boutique)
local Wardrobe=require(script.Parent:WaitForChild("Wardrobe"))
local Sunny=require(script.Parent:WaitForChild("Sunny"))
local M={now="load",mode=0,pref=R.profile(),room=nil,selected=1}
local function clock() return workspace:GetServerTimeNow() end
local function sync()
 U.reduce=M.pref.quiet U.sound(M.pref.sound) M.call("prefs",M.pref)
end
local function actorInfo()
 local pref=M.now=="characters" and M.draft or M.pref
 local w=pref.world local k=pref.skins[w]
 if M.now=="room" and M.room then w=M.room.private and M.room.world or (M.room.vote>0 and M.room.vote or w) k=M.pref.skins[w] end
 if M.now=="create" then w=M.selected k=M.pref.skins[w] end
 if M.now=="result" then return M.result.winnerHome or M.result.world,M.result.skin,M.result.accessory,M.result.fx end
 return w,k,pref.accessory,pref.fx
end
local function model()
 local w,k,accessory,fx=actorInfo()
 local showing=M.now=="result"
 U.hero.Position=UDim2.fromOffset(628,showing and 29 or 21)
 U.hero.Size=UDim2.fromOffset(604,showing and 435 or 591)
 if M.mini and M.onPodium~=showing then M.remove() end
 M.onPodium=showing
 if M.mini and (M.world~=w or M.skin~=k or M.fx~=fx or M.accessory~=accessory) then M.remove() end
 if not M.mini then
  M.mini=Art.figure(U.hero,w,k)
  local look=showing and M.result.winnerLook or M.pref.wear or {}
  if M.now=="characters" then look=table.clone(look) look.hat=nil end
  C.paint(M.mini,w,k,look)
  if not look.hat then Art.dress(M.mini,w,k,accessory) end M.world=w M.skin=k M.fx=fx M.accessory=accessory M.spawn=clock() M.dots={}
  M.rig=Puppet.rig(M.mini) M.rig.joy=M.spawn M.rig.wave=true
  local id=(w-1)*3+k
  Puppet.style(M.rig,id,showing and (M.result.won and R.mastery(M.pref,id) or M.result.winnerLevel) or R.mastery(M.pref,id))
  if M.now=="result" and not M.result.draw then M.rig.victory=M.spawn U.accent(id,true) end
  if M.fx>1 then
   for i=1,9 do
    M.dots[i]=Art.aura(U.hero,M.fx,i)
   end
  end
 end
end
function M.remove()
 if M.mini then M.mini:Destroy() M.mini=nil M.rig=nil end
 for _,q in ipairs(M.dots or {}) do q:Destroy() end M.dots={}
end
local function title(parent,x,y,w)
 local a=txt(parent,"Tiny",x,y,w*.375,103,96,U.gold,nil,5.3) a.Rotation=-7
 local b=txt(parent,"Royale",x+w*.37,y+2,w*.63,103,96,U.white,nil,5.3) b.Rotation=3
end
local function panel(label,back)
 local base=f(U.content,62,101,556,527,U.paper,34,5) base.Rotation=0
 local tag=f(base,30,-42,math.min(436,76+#label*26),83,U.gold,20,4.3) tag.Rotation=0
 txt(tag,label,13,1,tag.Size.X.Offset-26,81,49)
 if back then btn(base,"×",477,14,59,57,U.red,back,43) end
 if not U.reduce then base.Position=UDim2.fromOffset(-588,101) U.tween(base,.305,{Position=UDim2.fromOffset(62,101)},true) end
 return base
end
local function page(id,mode) M.draw(id,mode) end
local function home() page("home") end
local function mainMenu()
 local p=U.content
 local ticket=f(p,82,81,493,569,0x0A5145,21)
 local menu=f(ticket,-7,-10,493,569,U.paper,21,3)
 for i=0,13 do f(menu,14+i*34,560,22,17,U.paper,9) end
 local top=f(menu,14,13,465,166,U.teal,14)
 for k=0,14 do f(top,k*31,0,31,25,k%2==0 and U.red or U.paper,9) end
 local egg=f(top,27,56,101,86,U.white,44,3)
 local y=f(egg,21,9,66,63,U.gold,34,2)
 for _,x in {15,44} do f(y,x,22,7,11,U.ink,4) end
 txt(y,"ᴗ",17,26,32,26,21,U.ink)
 U.icons.draw(egg,"crown",43,-3,45)
 local n=txt(top,"Tiny",143,16,269,73,69,U.gold,left,3)
 txt(top,"Royale",142,72,295,90,84,U.paper,left,3)
 local links={"play","characters","shop","settings"}
 for i,name in {"Main","Karakter","Toko","Pengaturan"} do
  local a,l=btn(menu,name,23,196+(i-1)*70,447,59,i==1 and U.gold or U.paper,function() if i==1 then M.call("street") else page(links[i]) end end,i==1 and 37 or 26)
  l.Position=UDim2.fromOffset(73,0) l.Size=UDim2.fromOffset(294,59) l.TextXAlignment=left
  if i==1 or i==4 then U.icons.cap(a,33,29,46,i==1 and "play" or "gear")
  else U.icons.draw(a,i==2 and "crown" or "shop",33,28,49) end
  txt(a,"›",389,0,44,56,40,U.ink)
 end
 for i=1,30 do f(menu,16+i*15,477,9,2,0xBA996F) end
 local album=btn(menu,"Album",23,492,155,57,U.mint,function() page("album") end,25)
 for i,value in {M.pref.coins,M.pref.wins} do
  local c=f(menu,212+(i-1)*142,499,112,43,U.ink,13)
  U.icons.draw(c,i==1 and "coin" or "cup",3,20,50)
  txt(c,value,24,1,83,42,23,U.white)
 end
end
local function characters()
 local d=M.draft
 local function back()
  local tab=M.fromShop
  M.draft=nil M.fromShop=nil
  if tab then M.draw("shop",tab) else home() end
 end
 Sunny.book(M,{
  id=(d.world-1)*3+d.skins[d.world],hat=d.accessory,fx=d.fx,customize=M.mode>1,
  back=back,choose=function(i,hat,fx)
   d.world=math.ceil(i/3) d.skins[d.world]=(i-1)%3+1
   d.accessory=hat d.fx=fx
   M.pref=d sync()
   back()
  end,
 })
end
local function shop() Wardrobe.shop(M,home) end
local function settings()
 local a=panel("Pengaturan",home)
 for i,s in ipairs({"Preferensi","Kontrol"}) do
  btn(a,s,33+251*(i-1),85,235,60,M.mode==i and U.gold or 0xF2DFBC,function() page("settings",i) end,25)
 end
 if M.mode==2 then
  for i,r in ipairs({{"Aksi","PC","HP"},{"Lari","Shift","Otomatis"},{"Lompat 2×","Spasi","Lompat"},{"Slide","C","Slide"},{"Fokus","Z / Klik kanan","Ikon bidik"},{"Pop","F / Klik kiri","Tahan + geser"},{"Ganti","Q / 1 / 2","Ketuk item"},{"Isi ulang","R","Panah putar"}}) do
   local y=155+(i-1)*44
   if i%2==0 then f(a,30,y,488,42,0x493660,12) end
   for j,str in ipairs(r) do txt(a,str,35+(j-1)*162,y,157,45,i==1 and 23 or 21,j==2 and U.teal or U.ink) end
  end
 else
  for i,r in ipairs({{"Suara","sound"},{"Kurangi gerakan","quiet"},{"Kejutan server","pranks"},{"HUD ringkas  ·  H","compact"},{"Bantuan bidik","assist"},{"Musik & suasana","music"}}) do
   local y=153+46*(i-1) local value=if i>=4 then U[r[2]] else M.pref[r[2]]
   txt(a,r[1],39,y,346,44,23,U.ink,left)
   local toggle=btn(a,value and "ON" or "OFF",399,y+3,116,38,value and U.mint or 0xEAD8BA,function()
    if i>=4 then U[r[2]]=not value if i==6 then U.scene() end else M.pref[r[2]]=not value sync() end page("settings",1)
   end,25)
   toggle.Name=({"Sound","Motion","Pranks","CompactHUD","Assist","Music"})[i]
  end
  btn(a,"Tutorial",34,436,235,59,U.gold,function() page("tutorial",1) end,25)
  btn(a,"Selesai",282,436,237,59,U.mint,home,25)
 end
end
local function selectWorld(a,selected,y,handler,counts)
 local focus=R.index(selected,4) and selected or M.pref.world
 local stage=f(U.content,664,138,557,414,U.paper,28,4)
 U.map(stage,focus,11,11,535,314)
 txt(stage,R.Worlds[focus].name,16,328,525,49,38,U.ink)
 txt(stage,table.concat(R.Worlds[focus].places,"   •   "),16,375,525,28,18,U.teal)
 for i,r in ipairs(R.Worlds) do
  local sel=selected==i
  local q=btn(a,"",34+251*((i-1)%2),y+127*math.floor((i-1)/2),233,112,sel and r.tint or U.white,function() handler(i) end)
  local vp=U.map(q,i,5,5,223,102)
  local strip=f(vp,0,68,223,34,0x10213E,10)
  strip.BackgroundTransparency=.1
  txt(strip,r.name,8,0,119,34,20,sel and U.gold or U.white,left)
  if counts then txt(strip,counts[i].." suara",137,0,80,34,17,U.mint) end
  if sel then U.stroke(q,4,U.teal) end
 end
end
local function friends()
 local a=panel("Pilih map",function() page("play") end)
 txt(a,"Bareng teman di server yang sama",38,70,467,47,26,U.ink,left)
 selectWorld(a,M.selected,136,function(i) M.selected=i page("create",1) end)
 btn(a,"Buat ruang",36,422,481,66,U.mint,function() M.call("create",M.selected) end)
end
local function play()
 local a=panel("Bareng teman",function() M.call("street") end)
 txt(a,"Buat atau gabung ruang privat",37,72,471,50,33,U.ink,left)
 txt(a,"Bagikan kode ke teman di server ini",38,157,478,39,21,U.muted)
 btn(a,"Pilih map & buat ruang",36,230,482,74,U.mint,function() M.selected=M.pref.world page("create") end,31)
 local input=U.node("TextBox",a,{Position=UDim2.fromOffset(36,400),Size=UDim2.fromOffset(241,66),Text="",ClearTextOnFocus=true,
  BackgroundColor3=Art.color(U.white),Font=Enum.Font.FredokaOne,TextSize=24,PlaceholderText="Kode ruang",PlaceholderColor3=Art.color(U.muted),TextColor3=Art.color(U.ink)})
 U.node("UICorner",input,{CornerRadius=UDim.new(0,17)}) U.stroke(input,3)
 btn(a,"Gabung",292,400,226,66,U.white,function()
  local code=input.Text:match("^%s*(%d%d%d%d)%s*$")
  if code then M.call("join",code) else U.note("Masukkan kode 4 angka") end
 end)
end
local function room()
 local r=M.room
 local a=U.content
 U.logo(a,207,5,.86)
 txt(a,r.private and "Ruang teman" or "Pilih arena",337,8,287,62,42,U.white,left,3)
 M.count=txt(a,"",634,13,524,50,26,U.gold,nil,2)
 btn(a,"×",1204,12,55,55,U.red,function() M.call("toStreet") end)
 local focus=r.private and r.world or r.vote
 local features={{"Lengkung bunga","Rumah kaca","Hutan jamur"},{"Lantai licin","Bak bebek","Tirai mandi"},{"Tumpahan sup","Etalase lauk","Dapur belakang"},{"Padi","Gubuk tani","Jembatan"}}
 for n,i in {3,2,1,4} do
  local world=R.Worlds[i]
  local q=btn(a,"",21,85+137*(n-1),1238,127,0xFFFFFF,function() if not r.private or r.host then M.call("vote",i) end end)
  q.Name="Vote"..i
  q.UIGradient:Destroy() U.glass(q,focus==i)
  local vp=U.map(q,i,3,3,514,121)
  vp.CurrentCamera.FieldOfView=35
  local strip=f(q,8,52,249,68,U.ink,17)
  strip.BackgroundTransparency=.18
  txt(strip,world.name,14,0,225,39,33,U.white,left,2)
  txt(strip,({"Flora  •  Jalur kebun","Busa  •  Vertikal","Kuliner  •  Jarak dekat","Panen  •  Area terbuka"})[i],14,38,225,24,17,0xEEDDFD,left)
  U.plan(q,i,528,8,111)
  txt(q,"Landmark",664,9,300,37,24,0xEDD2FF,left)
  for j,place in features[i] do
   local chip=f(q,660+(j-1)*131,53,125,51,0x2B1D3E,12)
   txt(chip,place,6,1,113,49,18,U.white).TextWrapped=true
  end
  local vote=f(q,1068,33,154,61,focus==i and U.gold or 0x72548D,16)
  local votes=not r.private and r.counts and r.counts[i]
  txt(vote,votes and (votes.." suara") or focus==i and "Dipilih" or "Pilih",2,0,150,61,23,focus==i and U.ink or U.white)
 end
 local names=f(a,21,638,561,65,U.paper,18,2)
 txt(names,table.concat(r.names or {},"   •   "),13,4,535,57,18,U.white).TextWrapped=true
 a=f(a,586,220,660,483)
 if r.private then
  txt(a,r.size==1 and "Bagikan kode ke teman di server ini" or "Hanya pemain di ruang ini yang ikut",10,414,310,64,19,U.white)
  if r.host then btn(a,r.size==1 and "Mulai dengan bot" or "Mulai ronde",344,422,319,60,U.mint,function() M.call("start") end)
  else txt(a,"Menunggu pemilik ruang",344,422,319,60,22,U.gold) end
 elseif r.host and r.size==1 then
  txt(a,"Tanpa suara, map akan diundi.",5,414,329,66,17,U.white)
  btn(a,"Mulai sekarang",344,422,319,60,U.mint,function() M.call("start") end)
 else txt(a,"Seri atau tanpa suara? Map diundi!",36,416,580,65,21,U.white) end
end
local function result()
 local r=M.result
 local world=R.Worlds[r.world]
 local id=((r.ownHome or r.world)-1)*3+(r.ownSkin or M.pref.skins[r.world])
 local lvl=R.mastery(M.pref,id)
 local a=panel(r.draw and "Seri!" or r.won and "Menang!" or "Hasil ronde")
 local band=f(a,33,73,490,152,r.won and U.mint or world.tint,24,3)
 if not U.reduce then
  band.Rotation=-3 U.tween(band,.32,{Rotation=0},true)
 end
 U.view(band,r.ownHome or r.world,r.ownSkin or M.pref.skins[r.world],3,8,133)
 txt(band,R.Cast[id][1].."  Lv. "..lvl.."    +"..(r.xpGain or 0).." XP",142,16,318,37,23,U.ink,left)
 txt(band,r.draw and "Seri" or "#"..r.rank,139,48,168,89,75,U.ink,left)
 txt(band,"dari "..r.total..(r.squad and " tim" or ""),291,77,171,54,32,U.ink,left)
 local values={r.points,r.damage or 0,r.healing or 0,string.format("%d:%02d",math.floor(r.seconds/60),r.seconds%60)}
 for i,label in {"KO","Damage","Pulih","Bertahan"} do
  local box=f(a,33+123*(i-1),242,117,84,0x291C41,16)
  txt(box,label,4,4,109,28,17,0xD2B0EF)
  txt(box,values[i],4,33,109,42,29,U.white)
 end
 local rewards=f(a,33,340,489,57,U.ink,16)
 U.icons.draw(rewards,"coin",28,28,46)
 txt(rewards,"+"..(r.bonus or 0).." koin akhir",55,0,182,57,20,U.gold)
 txt(rewards,"+"..(r.matchXP or 0).." RP",243,0,233,57,23,0xF1C8FF)
 btn(a,"Main lagi",33,419,227,80,U.ice,function() M.call(r.private and "rematch" or "quick",r.squad and "squad" or "solo") end,27)
 btn(a,"Ke plaza",271,419,251,80,U.gold,function() M.call("street") end,29)
end
local guide=require(script.Parent:WaitForChild("Tutorial"))
local pages={atelier=function() Boutique.draw(U.content,M,function() M.draw("atelier") end,function()
 if M.backPage=="result" then M.draw("result") else M.draw("shop") end
end,false) end,tutorial=function() guide(M,home) end,album=function() Album.open(M,home) end,home=mainMenu,characters=characters,shop=shop,settings=settings,create=friends,play=play,room=room,result=result}
function M.draw(id,mode)

 if id=="characters" and not M.draft then M.draft=R.profile(M.pref) M.angle=0 end
 if id~="characters" then M.draft=nil M.fromShop=nil M.angle=0 end
 M.now=id M.mode=mode or 1 M.count=nil
 U.clear() U.scene(0)
 U.stage.Visible=not ({atelier=true,room=true,create=true,shop=true,album=true})[id]
 U.stage.Position=UDim2.fromOffset(id=="characters" and 47 or id=="load" and -567 or 0,0)
 if id=="create" or id=="room" or id=="atelier" or id=="load" or id=="characters" then M.remove() else model() end
 if id=="characters" then U.stage.Visible=false U.fade.Visible=false end
 if id=="load" then
  U.stage.Visible=false
  U.fade.Visible=false Sunny.splash(M)
 else
  local reduced=U.reduce
  if mode then U.reduce=true end
  pages[id]()
  U.reduce=reduced
  if id=="atelier" or id=="tutorial" or id=="characters" or id=="shop" or id=="album" or id=="room" or id=="create" then return end
  if id=="result" then
   local r=M.result
   local wins=r.battleXP or M.pref.battleXP or 0
   local title,idx,pct,paint,nextRank=R.tier(wins)
   local promoted=idx>select(2,R.tier(r.oldXP or wins))
   if (r.winnerLook or {}).club and not r.draw then
    for j=1,12 do
     local theta=j*math.pi/6
     local star=txt(U.content,"✦",907+168*math.cos(theta),216+137*math.sin(theta),42,44,31,U.gold,nil,1.3)
     if not U.reduce then U.tween(star,.92,{Rotation=125,TextTransparency=.42}) end
    end
   end
   local crown=f(U.content,707,39,442,58,U.ink,28,3)
   U.icons.draw(crown,"crown",35,26,53)
   txt(crown,r.draw and "SERI" or "JUARA   •   "..r.winner,70,1,351,54,26,U.gold)
   btn(U.content,promoted and "Lencana" or "Pose",1149,105,115,48,U.paper,function()
    Boutique.index=promoted and 18 or 7 Boutique.tab=promoted and 3 or 4 M.backPage="result" M.draw("atelier")
   end,18)
   local banner=f(U.content,682,430,492,78,paint,20,3)
   U.icons.draw(banner,"crown",39,36,54)
   local headline=txt(banner,promoted and "NAIK RANK!   "..title or title,72,0,404,38,25,U.gold)
   txt(banner,nextRank and (nextRank[2]-wins).." RP lagi ke "..nextRank[1] or "Rank tertinggi",72,34,404,27,17,U.white)
   local rail=f(banner,80,64,382,7,U.ink,4)
   local fill=f(rail,0,0,0,7,U.gold,4)
   local goal=UDim2.fromOffset(382*pct,7)
   if promoted then
    local ribbon=f(U.content,718,382,420,45,U.gold,17,2)
    txt(ribbon,R.Tiers[idx-1][1].."   →   "..title,6,0,408,44,22,U.ink)
    if not U.reduce then
     ribbon.Rotation=-5 U.tween(ribbon,.52,{Rotation=0},true)
    end
    task.delay(.72,function() if ribbon.Parent then U.sfx("win") end end)
   end
   local tag=f(U.content,682,521,492,170,U.paper,22,3)
   local medal=f(tag,13,12,120,112,U.gold,22)
   U.view(medal,r.mvpHome or r.world,r.mvpSkin or r.skin,3,0,110,r.mvpHat)
   txt(tag,r.isMVP and "MVP   •   KAMU" or "MVP",145,6,330,31,21,U.teal)
   txt(tag,r.mvp or "—",144,36,332,44,32,U.ink)
   txt(tag,(r.mvpKO or 0).." KO    •    "..(r.mvpDamage or 0).." damage",140,83,340,34,20,U.muted)
   local strip=f(tag,12,128,468,32,U.ice,12)
   txt(strip,(r.prize or 0)>0 and ("Kolektor teratas   •   "..r.loot.." barang   +"..r.prize.." koin") or r.most>0 and ("Kolektor   "..(r.ties>1 and "Seri" or r.collector).."   •   "..r.most.." barang") or "Belum ada barang terkumpul",7,0,454,32,17,U.teal)
   if U.reduce then fill.Size=goal else
    U.tween(fill,.68,{Size=goal})
    tag.Position=UDim2.fromOffset(682,730)
    U.tween(tag,.4,{Position=UDim2.fromOffset(682,521)},true)
    if r.won or r.isMVP then
     for i=1,24 do
      local piece=f(U.content,i%2==0 and 0 or 1260,580,11,19,({U.gold,U.red,U.mint,U.white})[1+i%4],4)
      local dx=40+(i*73)%370
      local x=i%2==0 and dx or 1280-dx
      U.tween(piece,.4+i%4*.07,{Position=UDim2.fromOffset(x,15+i*83%216),Rotation=i*43})
      task.delay(.69,function()
       if piece.Parent then U.tween(piece,1.05,{Position=UDim2.fromOffset(x+45,730),Rotation=i*79,BackgroundTransparency=1}) end
      end)
      game:GetService("Debris"):AddItem(piece,1.85)
     end
    end
   end
   return
  end
  local badge=f(U.content,771,607,292,56,U.paper,27)
  U.stroke(badge,5,U.ink) badge.Rotation=0 U.icons.draw(badge,"crown",1,18,66)
  txt(badge,R.Worlds[M.world].names[M.skin],11,1,269,53,27,U.ink)
 end
end
function M.pick(data)
 M.remove() M.now="pick" M.count=nil M.choice=data
 U.clear() U.fade.Visible=false U.scene(data.world)
 Sunny.book(M,{id=((data.home or data.world)-1)*3+data.skin,hat=data.accessory,match=data,
  back=function() M.call("toStreet") end})
end
function M.render(dt)
 if M.now=="pick" or M.now=="load" or M.now=="characters" then return end
 local tm=clock()
 local turn=1
 if M.count then
  local r=M.room
  if r.private then M.count.Text="Kode   "..r.code.."        "..r.size.." / "..R.Limit.." pemain"
  else M.count.Text=r.size.." pemain     ·     "..math.max(0,math.ceil(r.deadline-tm)).." detik" end
 end
 local phase=U.reduce and 0 or tm
 local cam=workspace.CurrentCamera
 local z=R.LobbyZ
 local aspect=cam.ViewportSize.X/math.max(cam.ViewportSize.Y,1)
 local dist=15.9*math.max(1,1.77/math.max(.36,aspect))
 local market=M.now=="shop" and 75 or 0
 local shift=(1-turn)*6.981+market-(M.now=="characters" and .892 or 0)
 cam.CameraType=Enum.CameraType.Scriptable
 cam.FieldOfView=32
 cam.CFrame=CFrame.lookAt(v(shift+math.sin(phase*.58)*.225,4.428,z+dist),v(shift,3.015,z))
 if M.mini then
  local since=tm-M.spawn
  local hop=U.reduce and 0 or (since<.46 and .81*math.sin(math.pi*since/.46) or 0)
  local run=1-turn
  local base=cf(0,hop*.47,0)*rot(0,(M.angle or 0)+run*1.17-.262+.141*math.sin(phase*1.418),0)
  if M.now=="result" and not M.result.draw then
   local look=M.result.winnerLook or {}
   base*=C.motion(look.pose,since,U.reduce)
   if look.club and not U.reduce then base*=rot(0,math.pi*2*math.min(1,since/1.3),0) end
  end
  Puppet.pose(M.rig,base,dt,tm,run*27,0,0,U.reduce)
  for i,q in ipairs(M.dots) do local a=i*2.397+phase*.971
   local pos=v(math.cos(a)*(2.07+.19*math.sin(a*3)),.51+((i*.463+phase*.356)%3.901),.88*math.sin(a))
   Art.float(q,pos,M.fx==3 and 0 or a*.61)
  end
 end
end
return M
