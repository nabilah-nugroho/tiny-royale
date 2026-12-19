-- Tiny Royale | module shared between Studio server, client and simulations.
local R = {}
local C=require(script.Parent:WaitForChild('Collection'))
R.Worlds = {
 {name="Garden", tint=0xBCE777, sky=0xFFF1C5, names={"Mushy","Leafy","Bloomi"}, items={"Bloom Pop","Leaf Loop","Spore Bonk"}, hues={0xFFD548,0x91EC50,0xFF684C}, places={"Rumah kaca","Kolam teratai","Kebun bunga","Hutan jamur"}},
 {name="Bathroom", tint=0x77E8E4, sky=0xCDFBFF, names={"Germy","Bacti","Moldy"}, items={"Odol Pop","Bubble Duck","Soap Slam"}, hues={0x4AECEE,0xFFE06F,0xFF7FBA}, places={"Wastafel","Bak bebek","Rak sabun","Pojok busa"}},
 {name="Warteg", tint=0xFFAF76, sky=0xFFE0C6, names={"Bakso","Tempe","Nasi"}, items={"Sambal Splash","Kerupuk Ring","Es Teh Pop"}, hues={0xFF5530,0xFFF29B,0xFFA33E}, places={"Etalase","Meja makan","Piring nasi","Pojok teh"}},
 {name="Sawah", tint=0xFFDD67, sky=0xFFE5AE, names={"Katak","Kodok","Bunglon"}, items={"Lotus Splash","Padi Wand","Caping Spin"}, hues={0x62E2FF,0xFFE03A,0xFF9263}, places={"Gubuk bambu","Kolam","Panen raya","Jembatan"}}
}
R.Species={"Embun Jamur","Busa Bebek","Tunas Nasi","Kunang Padi"}
R.ItemRarities={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Secret"}
R.Odds={5000,2500,1500,700,250,45,5}
R.Mutations={"Normal","Golden","Crystal","Rainbow","Cosmic"}
R.MOdds={8500,1000,350,125,25}
R.Sizes={"Tiny","Normal","Large","Giant"}
R.SOdds={2000,6500,1300,200}
R.Cost={0,60,165}
R.Passes={VIP=2121960483,Prank=2122182649}
R.Accessories={"Tanpa aksesori","Mahkota","Pita beri","Halo neon","Tiara Prisma"}
R.Effects={"Tanpa efek","Kilau bintang","Gelembung","Kelopak sakura","Pelangi"}
R.Spells={
 {power=22,rate=0.205,charges=30,fill=1.14,reach=205},
 {power=14,rate=0.121,charges=48,fill=1.42,reach=175},
 {power=43,rate=0.61,charges=15,fill=1.70,reach=265}
}
R.BotNames={"Koko","Pipi","Panci","Lili","Bolu","Onde","Piko","Boba","Milo","Ubi","Lulu","Biji"}
R.Limit=12
R.HeroHeight=5.45
function R.center(root,hum)
 local hip=hum.RigType==Enum.HumanoidRigType.R6 and 2 or hum.HipHeight
 return root.Position+Vector3.yAxis*(3-hip-root.Size.Y*.5)
end
function R.body(p,riding)
 return p+Vector3.yAxis*(riding and 1.01 or -.22)
end
function R.eye(p,riding)
 return p+Vector3.yAxis*(riding and 2.26 or 1.03)
end
-- Camera and server muzzle share a bounded, collision-tested lateral reach.
R.ScopeSpeed=9
function R.peekOffset(p,forward,side,params)
 if side~=1 and side~=-1 then return Vector3.zero end
 local right=forward:Cross(Vector3.yAxis)
 if right.Magnitude<.01 then return Vector3.zero end
 local delta=right.Unit*(side*1.65)
 local hit=workspace:Spherecast(R.eye(p,false),.32,delta,params)
 if hit then return delta.Unit*math.max(0,hit.Distance-.08) end
 return delta
end
R.Lives=3
R.Health=160
R.Jackpot=60
R.Errands={
 {boss="Bu Tunas",task="menyiram bunga",loot="Stroberi",tint=0xFF5352,z=-45},
 {boss="Bebek Busa",task="mandi busa",loot="Sabun",tint=0x45DDF7,z=-40},
 {boss="Bu Sambal",task="mengaduk sup",loot="Cabai",tint=0xFF4029,z=-28},
 {boss="Pak Caping",task="merontokkan padi",loot="Padi",tint=0xFFD647,z=-45},
}
R.Surge={
 {"Siraman Bu Tunas",0x46CCED,0xBEF7FD},
 {"Busa meluap",0xA792FF,0xFAF4FF},
 {"Sup tumpah",0xFF7718,0xFFDD64},
 {"Hembusan sekam",0xE4A128,0xFFF1B1}
}
function R.surge(t,w,big)
 local cycle=math.floor((t-12)/36)
 local age=t-15-cycle*36
 local source=big+Vector3.new(0,0,w==3 and 16 or 10)
 return age,source,age*48,cycle
end
function R.watch(t)
 local tick=math.max(0,t)%12
 return tick>=9, tick>=7.2 and tick<9, 12-tick
end
R.MatchLength=300
R.ShortLength=240
R.LobbyZ=560
R.VoteSeconds=15
function R.index(x,n)
 return type(x)=="number" and x>=1 and x<=n and x==math.floor(x)
end
R.StreetZ=-852
R.Plaza=Vector3.new(0,0,-720)
R.Gates={Vector3.new(-51,0,-35),Vector3.new(51,0,-35),Vector3.new(-54,0,26),Vector3.new(54,0,26)}
R.GateFrames={}
for j,offset in R.Gates do
 local point=R.Plaza+offset
 R.GateFrames[j]=CFrame.lookAt(point,point+offset.Unit)
end
R.Stage=R.Plaza+Vector3.new(-28,0,63)
R.Steps={Vector3.new(10,1,55),Vector3.new(18,3.35,61),Vector3.new(27,5.75,58),Vector3.new(35,8.1,64),Vector3.new(44,10.4,60)}
R.Kiosk=R.Plaza+Vector3.new(-40,0,2)
R.Podium=R.Plaza+Vector3.new(40,0,2)
R.Lanes={-28,28}
R.Daily={{"Mampir ke Kampung Mini",25},{"Kunjungi rumah tetangga",20},{"Selesaikan satu ronde",35}}
R.Decor={
 {"Dinding",{"Vanila",0,0xFFE3B8},{"Daun mint",25,0xA6DFCB},{"Rosela",45,0xF6ABAD}},
 {"Sofa",{"Karamel",0,0xBD6636},{"Pandan",40,0x168875},{"Ubi",65,0x9950B8}},
 {"Karpet",{"Laut",0,0x468CC1},{"Madu",30,0xF8AB32},{"Stroberi",50,0xE34B65}},
 {"Pajangan",{"Bloomi",0,0xF98CAC},{"Bebek",35,0xFFCA2D},{"Mini pilihan",80,0x7BCF6C}},
 {"Lantai",{"Kayu susu",0,0xDEAB79},{"Semen",25,0x797685},{"Terakota",45,0xC37961}},
 {"Ranjang",{"Senja",0,0xEF848C},{"Matcha",40,0x66B88A},{"Galaxy",65,0x6650A5}},
 {"Meja",{"Jati",0,0x944C31},{"Awan",35,0xB7D7DB},{"Neon",70,0x242333}},
 {"Tirai",{"Krim",0,0xFFEDCD},{"Sakura",25,0xEB779D},{"Malam",40,0x433853}},
 {"Lampu",{"Madu",0,0xFFD469},{"Melon",25,0x95EBC8},{"Aurora",50,0x74DAFE}}
}
-- XZ limits per furniture group. Wall finishes and curtains stay attached.
R.Bounds={[2]={-13,-6,6,10},[3]={-11,12,-4,7},[4]={-3,3,-9,-4},[6]={7,13,-5,5},[7]={-12,-8,-10,-5},[9]={-17,-15,-10,2}}
function R.offset(cat,x,z)
 local t=R.Bounds[cat]
 if not t then return 0,0 end
 return math.clamp(math.round(x),t[1],t[2]),math.clamp(math.round(z),t[3],t[4])
end
function R.house(data)
 local h=type(data)=="table" and data or {}
 local result={selected={},owned={},layout={},day=R.index(h.day,1000000) and h.day or 0,daily={}}
 for j=1,#R.Daily do
  local x=type(h.daily)=="table" and h.daily[j]
  result.daily[j]=R.index(x,2) and x or 0
 end
 for j,cat in R.Decor do
  local n=type(h.layout)=="table" and h.layout[j]
  result.layout[j]=R.index(n,9999) and n or 1
  for k=1,3 do
   local id=(j-1)*3+k
   result.owned[id]=k==1 or (type(h.owned)=="table" and h.owned[id]==true)
  end
  local chosen=type(h.selected)=="table" and h.selected[j]
  result.selected[j]=R.index(chosen,3) and result.owned[(j-1)*3+chosen] and chosen or 1
 end
 return result
end
function R.roomPoint(slot)
 return Vector3.new((slot%2==0 and 1 or -1)*(math.ceil(slot/2)+(slot>0 and 1 or 0))*42,3,R.StreetZ)
end
-- IDs follow the same world/skin order as the plaza gallery.
R.Cast={
 {"Mushy","Si optimis","Ia belajar memantul dari jamur payung tempatnya berteduh.","Lenting","Pad lompat juga memberi turbo 2 detik.",0xFF6753,"bounce",1.22,"drop","Lompat payung"},
 {"Leafy","Si usil","Kurir kebun ini pernah menyelinap ke saku Bu Tunas untuk mengambil benih.","Langkah Senyap","Waktu untuk berhenti saat dilihat bertambah 0,4 detik.",0x97CF44,"swish",1.68,"button","Salam angin"},
 {"Bloomi","Si penyayang","Dulu ia merawat kelopak layu di sudut rumah kaca.","Embun Pagi","Paket HP memulihkan 64 HP, biasanya 48.",0xFF7AAF,"drop",1.64,"clear","Mekar pagi"},
 {"Germy","Si penasaran","Ia mengoleksi benda berkilau yang hanyut di bawah bak mandi.","Magnet Busa","Bisa mengambil telur emas dari jarak 8 stud.",0xBF60D9,"drop",1.15,"bounce","Putar gelembung"},
 {"Bacti","Si nekat","Ia menemukan jalan pintas ke wastafel lewat seluncuran sabun.","Lintasan Licin","Pad laju memberi tambahan turbo 1,5 detik.",0xBFE649,"bounce",.88,"swish","Seluncur ungu"},
 {"Moldy","Si santai","Ia sering tidur di atas spons sambil menunggu busa surut.","Anti Lengket","Efek lambat gelombang hanya 0,65 detik.",0x84B8F5,"drop",.81,"button","Goyang jeli"},
 {"Bakso","Si bintang","Ia menyeberangi kuah mendidih demi menyelamatkan satu telur emas.","Kuning Ganda","Setiap telur emas juga memulihkan hingga 5 HP.",0xFFA628,"button",1.28,"bounce","Putar wajan"},
 {"Tempe","Si pelindung","Ia selalu berdiri paling depan saat teman-temannya menyeberangi meja.","Kulit Renyah","Serangan lawan pertama tiap nyawa berkurang hingga 8 HP.",0xF38A38,"thump",1.64,"button","Kuda-kuda"},
 {"Nasi","Si setia","Ia menghitung setiap butir yang tertinggal saat warteg tutup.","Bekal Rahasia","Sekali per ronde, jarahan pertama yang jatuh terselamatkan.",0xFFE6B9,"button",.86,"clear","Hormat koki"},
 {"Katak","Si penjelajah","Ia memetakan sawah dari atas kincir setiap musim panen.","Jalur Pematang","Setelah respawn, dapat turbo 3 detik.",0xEBBC49,"bounce",.72,"drop","Lompat panen"},
 {"Kodok","Si penggembara","Ia membawa pulang bunga yang tersangkut di pintu air.","Kantong Teratai","Bisa mengambil jarahan raksasa dari jarak 7,5 stud.",0x50DCA8,"drop",1.38,"swish","Tari teratai"},
 {"Bunglon","Si pemberani","Ia menanam benih di tepi sawah yang ikut bergoyang saat ia melompat.","Tunas Baru","Saat HP turun ke 40 atau kurang, turbo 3 detik sekali tiap nyawa.",0x9ED642,"swish",1.22,"bounce","Pucuk juara"}
}
R.MasteryXP={0,15,40,80,140}
function R.mastery(profile,id)
 local xp=profile and profile.mastery and profile.mastery[id] or 0
 local level=1
 while R.MasteryXP[level+1] and xp>=R.MasteryXP[level+1] do level+=1 end
 return level,xp,R.MasteryXP[level+1]
end
function R.gain(a,id,ko,loot,won)
 local gained=10+math.min(6,ko*2)+math.min(4,loot)+(won and 5 or 0)
 a.mastery[id]=math.min(1000000,a.mastery[id]+gained)
 return gained
end

R.Pass={15,20,25,25,35,40,45,50,60,100}
R.RankUnit=100
function R.profile(d)
 d=type(d)=="table" and d or {}
 local a={skins={},accessory=1,fx=1,world=1,sound=d.sound~=false,quiet=d.quiet==true,pranks=d.pranks~=false,wins=0}
 for i=1,4 do
  local k=type(d.skins)=="table" and d.skins[i]
  a.skins[i]=R.index(k,3) and k or 1
 end
 if R.index(d.world,4) then a.world=d.world end
 if R.index(d.accessory,#R.Accessories) then a.accessory=d.accessory end
 if R.index(d.fx,#R.Effects) then a.fx=d.fx end
 a.house=R.house(d.house)
 a.coins=R.index(d.coins,100000000) and d.coins or 0
 a.level=R.index(d.level,3) and d.level or 1
 a.auto=d.auto==true
 a.introDone=d.introDone==true
 a.mastery={}
 for i=1,12 do
  local xp=type(d.mastery)=="table" and d.mastery[i]
  a.mastery[i]=R.index(xp,1000000) and xp or 0
 end
 a.book=type(d.book)=="table" and table.clone(d.book) or {}
 a.rev=R.index(d.rev,100000000) and d.rev or 0
 if R.index(d.wins,10000000) then a.wins=d.wins end
 a.battleXP=math.max(a.wins*R.RankUnit,R.index(d.battleXP,2000000000) and d.battleXP or 0)
 a.seasonXP=R.index(d.seasonXP,2000000000) and d.seasonXP or 0
 a.wear=C.clean(d.wear)
 a.owned=type(d.owned)=="table" and table.clone(d.owned) or {}
 a.presets=type(d.presets)=="table" and table.clone(d.presets) or {}
 a.gems=R.index(d.gems,2000000000) and d.gems or 0
 a.clubDay=R.index(d.clubDay,1000000) and d.clubDay or 0
 a.walletReady=d.walletReady==true
 a.passClaim=R.index(d.passClaim,#R.Pass) and d.passClaim or 0
 return a
end
function R.vote(votes,random)
 local best=-1
 local options={}
 for i=1,4 do
  local n=votes[i] or 0
  if n>best then best=n options={i} elseif n==best then table.insert(options,i) end
 end
 return options[(random or math.random)(1,#options)]
end
function R.zone(left,duration)
 local x=math.clamp((duration-left-18)/(duration-21),0,1)
 return 252*(1-x)^1.38 + 3
end
function R.inventory()
 return {slot=1,slots={1,0},energy={R.Spells[1].charges,0},nextCast=0,refill=0}
end
function R.equip(b,slot)
 if not R.index(slot,2) or b.slots[slot]==0 or slot==b.slot then return false end
 b.slot=slot b.refill=0 return true
end
function R.loot(b,item)
 if not R.index(item,3) or item==1 then return false end
 if b.slots[2]==item and b.energy[2]==R.Spells[item].charges then return false end
 b.slots[2]=item b.energy[2]=R.Spells[item].charges
 if b.slot==2 then b.refill=0 end
 return true
end
function R.reload(b,now)
 local a=R.Spells[b.slots[b.slot]]
 if b.energy[b.slot]>=a.charges or b.refill~=0 then return false end
 b.refill=now+a.fill
 return true
end
function R.charge(b,now)
 if b.refill~=0 and now>=b.refill then
  b.energy[b.slot]=R.Spells[b.slots[b.slot]].charges b.refill=0 return true
 end
 return false
end
function R.cast(b,now)
 R.charge(b,now)
 local i=b.slot
 if b.nextCast>now or b.refill~=0 or b.energy[i]<=0 then return false end
 b.nextCast=now+R.Spells[b.slots[i]].rate
 b.energy[i]=b.energy[i]-1
 if b.energy[i]==0 then R.reload(b,now) end
 return true
end
R.Tiers={
 {"Rookie",0,0x466459},{"Scrapper",1,0x945331},{"Brawler",3,0x27658C},
 {"Vanguard",7,0x206967},{"Elite",12,0x655096},{"Champion",20,0xAE501D},
 {"Titan",35,0xA6384A},{"Colossus",55,0x503778},{"Tiny Legend",80,0x113E6E},{"The Royale",120,0x662345}
}
for i,row in R.Tiers do
 row[2]*=R.RankUnit
 row[3]=({0x975631,0x737D9B,0xC4672D,0x3467B8,0x803DB2,0xB72879,0xAD2F46,0xBD6122,0x995025,0x67266C})[i]
end
function R.tier(wins)
 wins=math.max(0,math.floor(tonumber(wins) or 0))
 local i=1
 while R.Tiers[i+1] and wins>=R.Tiers[i+1][2] do i+=1 end
 local rank,nextRank=R.Tiers[i],R.Tiers[i+1]
 local progress=if nextRank then (wins-rank[2])/(nextRank[2]-rank[2]) else 1
 return rank[1],i,progress,rank[3],nextRank
end
return R
