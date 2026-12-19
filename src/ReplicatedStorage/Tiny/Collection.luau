-- Stable, append-only catalog. Prices here are preview labels only.
local C={}
C.items={
 {name="Joget Cabai",kind="emote",actor=7,tint=0xFF6549,pass=2129260587,price=19,desc="Tarian pedas saat menyapa di plaza."},
 {name="Mahkota Senja",kind="hat",actor=1,tint=0xFFAC32,pass=2131682568,price=29,desc="Mahkota tembaga dengan permata merah muda."},
 {name="Sambal Mercon",kind="weapon",actor=8,tint=0xFE4733,pass=2132114492,price=49,desc="Senjata merah emas dengan ledakan sambal saat KO."},
 {name="Cyber Frog",kind="skin",actor=10,tint=0x3AE9FE,pass=2130314554,price=79,desc="Katak • Sawah. Baju malam dan visor neon."},
 {name="Sultan Warteg",kind="skin",actor=7,tint=0xFFBD39,pass=2129864578,price=149,desc="Bakso • Warteg. Jubah merah dan mangkuk emas."},
 {name="Kembang Gula",kind="ko",actor=3,tint=0xFF84D7,pass=2129032577,price=99,desc="Semburan permen warna-warni saat KO."},
 {name="Salto Juara",kind="pose",actor=9,tint=0x71E1FF,pass=2129840545,price=129,desc="Salto di podium setiap kali menang."},
 {name="Founder Pack",kind="skin",actor=1,tint=0xD9B1FF,pass=2132324513,price=399,desc="Mushroom Mafia untuk Mushy, Mahkota Senja, dan Salto Juara."},
 {name="Royale Club",kind="club",actor=1,tint=0xFFD256,pass=2132354458,price=299,desc="VIP permanen • lounge, tag, salam, efek emas, preset ekstra dan hadiah harian."},
 {name="Golden Tempe",kind="skin",actor=8,tint=0xFFCD31,gems=50,desc="Tempe • Warteg. Lapisan emas dengan kacamata gelap."},
 {name="Disco Germ",kind="skin",actor=4,tint=0xF668FF,gems=35,desc="Germy • Bathroom. Kilau ungu dan kacamata disko."},
 {name="Mie Ayam Overlord",kind="skin",actor=9,tint=0xF7A442,gems=65,desc="Nasi • Warteg. Mi keemasan dan taburan daun bawang."},
 {name="Lompat Ceria",kind="emote",actor=2,tint=0x96EA87,coins=40,desc="Lompatan ceria saat menekan Sapa."},
 {name="Bintang Laut",kind="hat",actor=6,tint=0x66E4FC,coins=75,desc="Mahkota biru laut berkilau."},
 {name="Salam Sultan",kind="emote",actor=1,tint=0xFFCA46,club=true,desc="Salam putar khusus anggota Royale Club."},
 {name="Pijar Madu",kind="ko",actor=2,tint=0xFFE473,gems=25,desc="Kilauan madu saat lawan tereliminasi."},
 {name="100 Royale Gems",kind="product",actor=3,tint=0x7EEDFF,product=3747469086,price=49,desc="100 Gems untuk kosmetik saja. Bisa dibeli berulang."},
 {name="Lencana Juara",kind="hat",actor=9,tint=0xDD88FF,rank=2,desc="Warna mahkota mengikuti rank. Terbuka mulai Scrapper."},
}
C.slots={"skin","hat","weapon","ko","pose","emote"}
C.lounge=Vector3.new(0,52,-787)
function C.clean(t)
 local out={}
 if type(t)=="table" then
  for _,kind in C.slots do
   local i=t[kind]
   if type(i)=="number" and C.items[i] and C.items[i].kind==kind then out[kind]=i end
  end
 end
 return out
end
function C.owns(i,owned,club,tier)
 local item=C.items[i]
 if not item or item.product then return false end
 if i==9 or item.club then return club==true end
 if item.rank then return (tier or 1)>=item.rank end
 return owned[tostring(i)]==true or ((i==2 or i==7) and owned["8"]==true)
end
function C.look(a,p)
 local look=C.clean(a.wear)
 for kind,i in look do if not C.owns(i,a.owned,p:GetAttribute("TinyVIP"),p:GetAttribute("TRTier")) then look[kind]=nil end end
 look.club=p:GetAttribute("TinyVIP")==true
 look.tier=p:GetAttribute("TRTier") or 1
 return look
end
local A=require(script.Parent.Art)
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local gold=0xFFBF35
local function colors(m,map)
 for _,p in m:GetChildren() do
  if p:IsA("BasePart") then
   local key=tonumber(p.Color:ToHex(),16)
   local tone=map[key]
   if tone then p.Color=A.color(tone) p.Reflectance=.12 end
  end
 end
end
function C.paint(m,w,k,look)
 if not look then return end
 local base=m:GetPivot()
 local item=C.items[look.skin]
 local id=item and item.actor==(w-1)*3+k and look.skin
 if id==4 then
  colors(m,{[0x91C83C]=0x418A9E,[0xFFB94C]=0x15173B,[0xF2A23D]=0x20506E,[0xD73641]=0xF442A4,[0xCB7937]=0x37DCFA})
  A.ball(m,base*cf(0,2.66,1.25),2.72,.56,.31,0x102444)
  A.ball(m,base*cf(0,2.68,1.389),2.19,.119,.07,0x57F5FF).Material=Enum.Material.Neon
 elseif id==5 then
  colors(m,{[0xFFF0C9]=gold,[0xFFFAEB]=gold,[0x623630]=0x8F1734,[0xC78256]=0xCD7640})
  A.ball(m,base*cf(0,1.26,-1.042),2.86,2.06,.52,0xAF1A33)
  for _,i in {-1,1} do A.ball(m,base*cf(1.27*i,1.38,-.66)*rot(0,0,-.25*i),.38,1.49,.73,gold) end
  A.disc(m,base*cf(0,2.4,0),1.58,.16,gold)
 elseif id==8 then
  colors(m,{[0xB61E33]=0x201529,[0xE53542]=0x483663,[0xFFF3D8]=0xFFC660,[0xCF8242]=0x281D38,[0xD63641]=0x8038AB})
  for _,i in {-1,1} do A.ball(m,base*cf(i*.445,2.113,.93),.811,.52,.13,0x261A33) end
  A.box(m,base*cf(0,2.16,.92),.49,.062,.065,gold)
 elseif id==10 then
  colors(m,{[0xFFBF49]=0xFFDA42,[0xD7762A]=0xFFB62D,[0xDF8628]=0xFFF1A3,[0xFFE399]=0xE79310})
  for _,p in m:GetChildren() do if p:IsA("BasePart") and p.Color==A.color(0xFFDA42) then p.Material=Enum.Material.Metal p.Reflectance=.27 end end
  A.disc(m,base*cf(0,.79,1.03)*rot(math.pi/2,0,0),.235,.12,gold)
 elseif id==11 then
  colors(m,{[0xA74FD5]=0x4E288C,[0xD56AD9]=0x30EBFB,[0x67407D]=0xFF49BB,[0xFFB727]=0x7BFCFF})
  for j=0,9 do
   local at=base*cf(0,1.704,0)*rot(0,0,j*math.pi/5)*cf(0,1.788,.16)
   A.ball(m,at,.241,.23,.18,j%2==0 and 0xFF61BA or 0xFFF08B).Material=Enum.Material.Neon
  end
 elseif id==12 then
  colors(m,{[0xFFF0D5]=0xFFC55A,[0xFFFAEB]=0xFFCB52,[0xE73738]=0x39AC66})
  for j=1,9 do
   local at=base*cf(.17*(j-5),3.04+.12*math.sin(j),.312)*rot(0,.5*math.sin(j),.24*math.sin(j))
   A.ball(m,at,.24,.28,1.67,0xFFE173)
   A.box(m,at*cf(0,.138,.38*math.sin(j)),.134,.121,.22,0x62AC48)
  end
 end
 if look.hat then
  local before=#m:GetChildren()
  A.dress(m,w,k,2)
  for j,p in m:GetChildren() do
   if j>before then
    if p.Color==A.color(0xFFBB22) or p.Color==A.color(0xFFDC36) then
     p.Color=A.color(look.hat==18 and (((look.tier or 1)*67)%256)*65536+0x65EE or look.hat==14 and 0x23CCFF or 0xFA823D)
    else p.Color=A.color(look.hat==2 and 0xFF65B7 or 0xE6FFFF) end
   end
  end
 end
end
function C.weapon(m,id)
 if id~=3 then return end
 for i,p in m:GetChildren() do
  if p:IsA("BasePart") and p.Transparency<1 and p.Name~="LightSeed" and p.Name~="Pearl" then
   p.Color=A.color(p.Material==Enum.Material.Metal and gold or i%3==0 and 0x8C2431 or 0xF54932)
  end
 end
end
function C.motion(look,t,quiet)
 if quiet then return cf() end
 if look==7 then
  local a=math.clamp(t/.86,0,1)
  return cf(0,1.04*math.sin(math.pi*a),0)*cf(0,1.8,0)*rot(2*math.pi*a,0,0)*cf(0,-1.8,0)
 elseif look==1 then return cf(.25*math.sin(t*10),.3*math.abs(math.sin(t*8)),0)*rot(0,.45*math.sin(t*9),.21*math.cos(t*10))
 elseif look==13 then return cf(0,1.04*math.abs(math.sin(t*6)),0)*rot(.12,0,.28*math.sin(t*6))
 elseif look==15 then return cf(0,.53*math.sin(t*math.pi/1.65),0)*rot(0,math.pi*2*math.clamp(t/1.65,0,1),.17) end
 return cf()
end
return C
