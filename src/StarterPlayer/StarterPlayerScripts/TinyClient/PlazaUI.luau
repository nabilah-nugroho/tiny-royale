-- Plaza and waiting room HUD. Keep world geometry and room authority separate from UI.
local T=game.ReplicatedStorage.Tiny
local R,A=require(T.Rules),require(T.Art)
local ids=require(T:WaitForChild("SunnyAssets"))
local U=require(script.Parent.UI)
local ui=require(script.Parent.Sunny)
local tile=require(script.Parent.Atlas)
local icon=require(script.Parent.PopHUD).icon
local me=game.Players.LocalPlayer
local f,txt,tap,shade=U.frame,ui.text,ui.tap,ui.gradient
local cream,ink,gold,white=0xFFF7E9,0x191938,0xFFD12B,0xFFFFFF
local left=Enum.TextXAlignment.Left
local off=UDim2.fromOffset
local P={}
local function panel(p,x,y,w,h,r,yellow)
 local edge=yellow and 0xE68C0D or 0xDFA971
 local depth=math.min(9,h*.062)
 f(p,x,y+depth+5,w,h,0x321628,r).BackgroundTransparency=.77
 f(p,x,y+depth,w,h,edge,r)
 local face=f(p,x,y,w,h,cream,r)
 shade(face,yellow and 0xFFDF35 or 0xFFFFFA,yellow and 0xFFB70B or 0xFFE8BF)
 U.stroke(face,1.3,yellow and 0xFFF289 or white)
 return face
end
local function button(p,name,x,y,w,h,fn,yellow,r)
 local b=tap(p,name,x,y,w,h,fn)
 panel(b,0,0,w,h,r or h*.37,yellow)
 return b
end
local function picture(p,sheet,key,x,y,w,h)
 local a=U.node("ImageLabel",p,{Name=key.."Art",BackgroundTransparency=1,Size=off(w,h),Position=off(x,y)})
 tile(a,sheet,key,ids[sheet],ids[sheet.."Size"])
 return a
end
local function title(p,str,x,y,w,h,size,color)
 return txt(p,"Caption",str,x,y,w,h,size,color or ink)
end
local function rankBadge(p,name,x,y,w,h,dark)
 local badge=f(p,x,y,w,h,dark and 0xAA570B or gold,h/2)
 shade(badge,dark and 0xC3761D or 0xFFED63,dark and 0x914011 or 0xFFB715)
 U.stroke(badge,1,0xFFE68E)
 local star=title(badge,"★",0,-h*.12,h*1.12,h*1.18,h,dark and gold or 0x934712)
 star.Font=Enum.Font.GothamBold
 title(badge,name,h,0,w-h-8,h,h*.74,dark and white or ink)
end
function P.lobby(S,actions)
 local a=S.menu.pref
 ui.screen(U.content,"PlazaHUD",function(p,W,px,top)
  local x=28
  local y=math.max(47,top+11,54/px)
  local rank,idx,pct=R.tier(a.battleXP)
  local profile=button(p,"Rank",x,y,402,130,actions.path,false,65)
  local look=me:GetAttribute("TRMini") or 111
  local w,k=math.floor(look/100),math.floor(look/10)%10
  f(profile,10,8,114,114,0xECD7A6,58)
  local vf=ui.portrait(profile,3*(w-1)+k,10,8,114,114,a.wear or {},look%10)
  U.node("UICorner",vf,{CornerRadius=UDim.new(.5,0)})
  txt(profile,"Player",me.DisplayName,139,4,239,46,41,ink,left)
  rankBadge(profile,rank,143,52,math.max(160,47+#rank*16),36,true)
  local rail=f(profile,136,98,230,19,0x86531F,10)
  shade(rail,0x794320,0xC78A4B)
  if pct>0 then shade(f(rail,2,2,226*math.clamp(pct,0,1),15,gold,9),0xFFEE57,0xFFAD00) end
  local wallet=f(p,W-306,50,265,68,ink,36)
  U.stroke(wallet,1.5,0xEBA735)
  U.icons.draw(wallet,"coin",33,34,61)
  title(wallet,tostring(a.coins),67,1,178,64,44,white)
  local friends=button(p,"Bareng teman",W-335,145,303,73,actions.friends,false,36)
  icon(friends,"people",58,32,55,0xF3A500)
  icon(friends,"people",35,40,53,0x269FE5)
  title(friends,"Bareng teman",87,2,202,69,29)
  if S.expanded then return end
  local sy=y+171
  local side=math.min(155,(739-sy)/3-15)
  for j,item in {{"Karakter","Karakter",actions.book},{"Jejak Royale","JejakRoyale",actions.pathRewards},{"Butik","Butik",actions.shop}} do
   local b=button(p,item[1],x+10,sy+(j-1)*(side+19),side,side,item[3],false,side*.24)
   local d=side*(j==2 and .55 or .72)
   picture(b,"Icons",item[2],(side-d)/2,2,d,d)
   if j==2 then
    title(b,"Jejak",3,side*.53,side-6,side*.22,32)
    title(b,"Royale",3,side*.72,side-6,side*.22,32)
   else title(b,item[1],3,side*.68,side-6,side*.25,28) end
  end
  local bx=W/2-390
  local main=button(p,"Main",bx,783,437,119,actions.play,true,59)
  local play=title(main,"▶",64,0,98,119,105) play.Font=Enum.Font.GothamBlack
  U.node("UIStroke",play,{Thickness=3,Color=A.color(ink)})
  title(main,"Main",163,2,221,110,70)
  local explore=button(p,"Jelajah",bx+460,793,320,101,actions.explore,false,51)
  picture(explore,"Icons","Jelajah",23,9,84,84)
  title(explore,"Jelajah",109,3,190,94,43)
 end)
end
function P.vote(S)
 ui.screen(U.content,"ArenaBallot",function(p,W,px,top)
  local r=S.wait
  local cut=W*.395
  local cx=cut*.524
  local y=math.max(53,top+6,51/px)
  local mode=button(p,"Pemain",cx-197,y,394,79,function()
   local names=p:FindFirstChild("Roster")
   if names then names:Destroy() return end
   local row=f(p,24,y+96,cut-48,#S.wait.names>4 and 209 or 79,ink,31) row.Name="Roster"
   local users=title(row,table.concat(S.wait.names,"   •   "),14,9,cut-76,row.Size.Y.Offset-18,25,white)
   users.TextWrapped=true
  end,false,41)
  icon(mode,"people",54,40,59,ink)
  local label=title(mode,"",87,1,287,77,44)
  local name=f(p,cx-161,662,322,74,ink,38)
  U.stroke(name,2,0xFFC838)
  title(name,me.DisplayName,12,0,298,68,48,white)
  rankBadge(p,R.tier(S.menu.pref.battleXP),cx-130,728,260,56,false)
  local host=r.private and r.host
  local exit=button(p,"Keluar",cx-(host and 249 or 150),814,host and 237 or 300,86,function() S.call("toStreet") end)
  icon(exit,"exit",host and 43 or 57,43,59,ink)
  title(exit,"Keluar",host and 76 or 98,2,host and 153 or 172,80,43)
  if host then
   local go=button(p,"Mulai",cx+11,814,237,86,function() S.call("start") end,true)
   title(go,"Mulai",0,0,237,86,45)
  end
  local width=W-cut-26
  local board=panel(p,cut,30,width,873,70)
  local tw=math.min(311,width*.30)
  txt(board,"Headline",r.private and "Kode "..r.code or "Pilih Arena",52,22,width-tw-117,98,86,ink,left)
  txt(board,"Subtitle",r.private and (host and "Kamu pemilik ruang" or "Dipilih pemilik ruang") or "Suara terbanyak menang",57,112,width-tw-107,57,45,ink,left)
  local clock=panel(board,width-tw-45,41,tw,116,58,true)
  icon(clock,"clock",tw*.21,59,79,ink)
  S.timer=title(clock,"",tw*.37,4,tw*.57,107,54)
  local cells={}
  local gap=20
  local cw=(width-78)/2
  local ch=293
  for n,j in {3,2,1,4} do
   local map=R.Worlds[j].name
   local card=tap(board,"Vote"..j,29+(n-1)%2*(cw+gap),207+math.floor((n-1)/2)*(ch+gap),cw,ch,function()
    if S.wait and (not S.wait.private or S.wait.host) then S.call("vote",j) end
   end)
   f(card,0,9,cw,ch,0x813509,35).BackgroundTransparency=.76
   local rim=f(card,0,0,cw,ch,white,35)
   local art=picture(card,"Arenas",map,5,5,cw-10,ch-10)
   U.node("UICorner",art,{CornerRadius=UDim.new(0,31)})
   local shadeBox=f(card,5,5,cw-10,ch-10,ink,31)
   U.node("UIGradient",shadeBox,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.57,1),NumberSequenceKeypoint.new(.85,.14),NumberSequenceKeypoint.new(1,.02)})})
   local cw2=math.min(168,cw*.35)
   txt(card,"Arena",map,26,ch-82,cw-cw2-58,69,50,white,left)
   local counter=f(card,cw-cw2-25,ch-70,cw2,46,cream,24)
   U.stroke(counter,1,0xFFF9DB)
   local count=title(counter,"",3,0,cw2-6,45,31)
   local mark=f(card,cw-86,14,72,70)
   local tick=panel(mark,0,0,72,70,35,true)
   local check=title(tick,"✔",0,0,72,70,55,0x5C2907) check.Font=Enum.Font.GothamBlack
   cells[j]=function(data)
    local selected=(data.private and data.world or data.vote)==j
    rim.BackgroundColor3=A.color(selected and gold or white)
    local pad=selected and 11 or 5
    art.Position=off(pad,pad) art.Size=off(cw-pad*2,ch-pad*2)
    shadeBox.Position=art.Position shadeBox.Size=art.Size
    mark.Visible=selected
    counter.BackgroundColor3=A.color(selected and gold or cream)
    count.Text=data.private and (selected and "Dipilih" or "—") or data.counts[j].." suara"
   end
  end
  S.ballot=function(data)
   label.Text=(data.squad and "Squad" or "Solo").."   •   "..data.size.."/"..R.Limit
   for j,paint in cells do paint(data) end
   local row=p:FindFirstChild("Roster")
   if row then
    local height=#data.names>4 and 209 or 79
    row.Size=off(cut-48,height) row.Caption.Size=off(cut-76,height-18)
    row.Caption.Text=table.concat(data.names,"   •   ")
   end
   S.timer.Text=data.private and "Privat" or math.max(0,math.ceil(data.deadline-workspace:GetServerTimeNow())).." dtk"
  end
  S.ballot(r)
 end)
end
return P
