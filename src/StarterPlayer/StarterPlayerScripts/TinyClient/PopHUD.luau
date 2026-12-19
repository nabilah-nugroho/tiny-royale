-- Tiny Royale round display. All coordinates are relative to UI's 1280 x 720 safe canvas.
local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local A=require(RS:WaitForChild("Art"))
local R=require(RS:WaitForChild("Rules"))
local U=require(script.Parent:WaitForChild("UI"))
local Toy=require(script.Parent:WaitForChild("PopArt"))
local UIS=game:GetService("UserInputService")
local H={}
local frame,txt,node,col=U.frame,U.text,U.node,A.color
local white,night,yellow,mint=0xFFF6DF,0x162443,0xFFCB39,0x66FACC
local paper,teal,amber,line=0x142442,0x91F1DB,0xFFD35A,0xFFF0CE
local mid=Vector2.new(.5,.5)
local function bar(root,x,y,w,h,c,angle)
 local p=frame(root,x,y,w,h,c,math.min(w,h)/2)
 p.AnchorPoint=mid p.Rotation=angle or 0
 return p
end
local function circle(p,x,y,size,c)
 return bar(p,x,y,size,size,c)
end
local function outline(p,x,y,size,c,w)
 local a=circle(p,x,y,size)
 U.stroke(a,w,c)
 return a
end
local function icon(p,kind,x,y,size,c)
 local box=frame(p,x,y,64,64)
 box.AnchorPoint=mid U.scale(box,size/64)
 local function line(a,b,k,l,w)
  local dx,dy=k-a,l-b
  return bar(box,(a+k)/2,(b+l)/2,math.sqrt(dx*dx+dy*dy)+w,w,c,math.deg(math.atan2(dy,dx)))
 end
 if kind=="pop" then
  for j=0,7 do
   local a=math.rad(j*45)
   local u,z=math.cos(a),math.sin(a)
   line(32+u*17,32+z*17,32+u*(j%2==0 and 29 or 24),32+z*(j%2==0 and 29 or 24),5)
  end
  circle(box,32,32,24,c)
  circle(box,29,28,7,white)
 elseif kind=="focus" then
  outline(box,32,32,44,c,5)
  circle(box,32,32,9,c)
  for _,i in {-1,1} do
   line(32,32+i*15,32,32+i*29,5)
   line(32+i*15,32,32+i*29,32,5)
  end
 elseif kind=="reload" then
  for _,j in {0,1} do
   local p0=frame(box,32,32,64,64) p0.AnchorPoint=mid p0.Rotation=j*180
   for i=0,7 do
    local a=math.rad(-161+i*18)
    bar(p0,32+21*math.cos(a),32+21*math.sin(a),12,6,c,90+math.deg(a))
   end
   bar(p0,51,15,19,6,c,76)
   bar(p0,45,23,19,6,c,-12)
  end
 elseif kind=="slide" then
  for _,x0 in {17,38} do
   line(x0,15,x0+14,31,8) line(x0+14,31,x0-4,47,8)
  end
  line(8,55,46,55,4)
 elseif kind=="ride" then
  line(10,34,18,16,6) line(18,16,46,16,6) line(46,16,54,34,6)
  bar(box,32,39,58,21,c)
  for _,dx in {15,49} do
   bar(box,dx,50,11,14,c)
   circle(box,dx,39,9,paper)
  end
 elseif kind=="view" then
  bar(box,32,35,56,36,c) bar(box,31,17,22,16,c)
  circle(box,32,35,28,paper) circle(box,32,35,17,c) circle(box,29,32,6,paper)
 elseif kind=="hp" then
  bar(box,32,32,52,18,c) bar(box,32,32,18,52,c)
 elseif kind=="people" then
  circle(box,31,17,23,c) bar(box,31,44,43,23,c)
 elseif kind=="clock" then
  outline(box,32,32,46,c,6) line(32,17,32,32,5) line(32,32,42,37,5)
 elseif kind=="exit" then
  line(10,9,10,55,6) line(10,9,31,9,6) line(10,55,31,55,6)
  line(24,32,55,32,6) line(43,20,55,32,6) line(43,44,55,32,6)
 elseif kind=="mouse" or kind=="alt" then
  local shell=frame(box,13,4,38,56,nil,18) U.stroke(shell,5,c)
  bar(box,kind=="mouse" and 23 or 41,20,12,19,c)
 elseif kind=="loot" then
  line(9,23,32,11,5) line(32,11,55,23,5) line(9,23,32,35,5) line(32,35,55,23,5)
  line(9,23,9,45,5) line(55,23,55,45,5) line(9,45,32,56,5) line(32,56,55,45,5) line(32,35,32,56,5)
 end
 return box
end
local function plate(p,x,y,w,h)
 local box=frame(p,x,y,w,h,paper,math.min(16,h/2))
 box.BackgroundTransparency=.225 U.stroke(box,1.6,line).Transparency=.46 box:SetAttribute("Twilight",true)
 node("UIGradient",box,{Color=ColorSequence.new(col(0xFFFFFF),col(0xDEEBFF)),Rotation=90})
 return box
end
local function button(p,name,x,y,w,h,c,r,fn)
 local box=node("TextButton",p,{Name=name,Text="",Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y),
  BackgroundColor3=col(c),AutoButtonColor=false,BorderSizePixel=0})
 node("UICorner",box,{CornerRadius=UDim.new(0,r)})
 local edge=U.stroke(box,2.5,line)
 if fn then box.Activated:Connect(fn) end
 return box,edge
end
local function round(p,name,x,y,d,kind,fn)
 local a=button(p,name,x-d/2,y-d/2,d,d,paper,d/2,fn)
 a.BackgroundTransparency=.37
 a.UIStroke.Transparency=.16
 icon(a,kind,d/2,d*.50,d*.56,white)
 return a
end
local function itemIcon(p,w,i)
 local view=node("ViewportFrame",p,{Name="Miniatur",BackgroundTransparency=1,Size=UDim2.fromOffset(86,80),
  Position=UDim2.fromOffset(1,2),Ambient=col(0xDDD6EC),LightColor=col(0xFFFAE9),LightDirection=Vector3.new(-.5,-1,.5)})
 local focus=Vector3.new(0,.23,0)
 view.CurrentCamera=node("Camera",view,{CFrame=CFrame.lookAt(Vector3.new(2.8,1.54,-3.36),focus),FieldOfView=25})
 Toy.toy(view,w,i)
 return view
end
local function slot(p,s,i,fn)
 local box,edge=button(p,"Slot"..i,0,0,200,87,paper,15,function() fn(i) end)
 box.BackgroundTransparency=.09 box:SetAttribute("Twilight",true)
 local empty=icon(box,"loot",43,45,54,0x73A5B3)
 local name=txt(box,"",82,8,117,29,21,white)
 local amt=txt(box,"",84,34,112,42,34,night)
 local fill=frame(box,11,79,178,5,0xD7EAEF,5)
 local value=frame(fill,0,0,178,5,yellow,5)
 local chip=frame(box,10,-10,37,29,0xFFE6A2,9)
 txt(chip,tostring(i),0,0,37,28,21,night)
 return {button=box,edge=edge,name=name,amt=amt,fill=fill,value=value,chip=chip,empty=empty}
end
local function key(parent,k,x,y,w)
 local a=frame(parent,x,y,w or 36,32,0xFFE6A2,8)
 txt(a,k,2,0,(w or 36)-4,32,21,night)
 return a
end
function H.layout(s)
 local touch=UIS.PreferredInput==Enum.PreferredInput.Touch
 local pad=UIS.PreferredInput==Enum.PreferredInput.Gamepad
 s.mobile=touch s.pad=pad
 local full=not U.compact and not s.zoom
 local reveal=U.content:FindFirstChild("CollectionReveal")
 if reveal and not full then reveal:Destroy() end
 s.touchBox.Visible=touch s.keys.Visible=not touch and full
 s.driveBtn.Visible=touch or full
 s.viewBtn.Visible=touch or full
 s.reload.Visible=touch or full
 s.board.Visible=full or s.out==true
 s.boardScale.Scale=touch and .8 or 1
 s.board.Position=UDim2.fromOffset(15,96) s.radar.Visible=full if s.teamLabel then s.teamLabel.Visible=full end
 s.timer.Parent.Position=UDim2.fromOffset(236,13)
 s.hudSwitch.Position=UDim2.fromOffset(1198,12)
 s.hudSwitch.Size=UDim2.fromOffset(66,55)
 s.hudSwitch.BackgroundColor3=col(full and paper or 0x28496B)
 s.hudLabel.Text=touch and "HUD" or (pad and "←" or "H")
 for _,star in s.stars do star.Visible=true end
 for _,feed in s.toasts do feed.Visible=full or feed:GetAttribute("Personal")==true end
 s.health.Position=UDim2.fromOffset(404,658)
 s.exit.Visible=touch
 s.driveKey.Visible=not touch and full s.viewKey.Visible=not touch and full
 s.viewKey.TextLabel.Text=pad and "↑" or "V"
 s.driveKey.TextLabel.Text=pad and "RB" or "E"
 s.driveBtn.Position=UDim2.fromOffset(touch and 1158 or 1039,touch and 223 or 608)
 s.viewBtn.Position=UDim2.fromOffset(touch and 1056 or 1150,touch and 223 or 608)
 s.pcTips.Visible=not pad
 s.padTips.Visible=pad
 s.map.Visible=full
 s.reloadKey.Visible=not touch and full
 s.reloadKey.TextLabel.Text=pad and "X" or "R"
 for i,k in ipairs(s.slots) do
  k.chip.Visible=not touch and not pad and full
  k.centered=nil
 end
 s.reload.Position=UDim2.fromOffset(touch and 326 or 868,557)
end
local function scope(parent)
 local overlay=frame(parent,640,360,0,0)
 overlay.Name="Scope2x" overlay.Visible=false overlay.ZIndex=0
 local screen=frame(overlay,0,0,0,0,0x0D1424)
 screen.AnchorPoint=mid screen.Size=UDim2.fromOffset(3000,2000)
 screen.BackgroundTransparency=.93
 for i=0,3 do
  local a=math.pi*i/2
  local p=frame(overlay,math.cos(a)*735,math.sin(a)*735,1010,3200,0x101626)
  p.AnchorPoint=mid p.Rotation=i*90
  node("UIGradient",p,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.13,.43),NumberSequenceKeypoint.new(1,.13)})})
 end
 outline(overlay,0,0,468,night,8)
 outline(overlay,0,0,458,white,1.7)
 for i=0,31 do
  local a=math.pi*i/16
  local u,z=math.cos(a),math.sin(a)
  bar(overlay,217*u,217*z,i%4==0 and 19 or 9,i%4==0 and 4 or 2,night,i*11.25)
  if i%8==0 then
   bar(overlay,124*u,124*z,164,2,night,i*11.25)
   for j=1,4 do
    bar(overlay,(44+j*28)*u,(44+j*28)*z,3,j%2==0 and 15 or 9,night,i*11.25)
   end
  end
 end
 local pill=plate(overlay,71,136,69,37)
 txt(pill,"2×",0,0,69,37,24,amber)
 return overlay
end
local function standings(s)
 local board=frame(U.content,15,96,242,136)
 s.boardScale=U.scale(board) board.Name="TopKO" s.board=board
 s.ranks={}
 for i=1,3 do
  local row=plate(board,0,(i-1)*47,240,41)
  local medal=frame(row,-2,1,35,38,({0xFFB435,0xAAA5CA,0xDE8058})[i],9)
  txt(medal,i,0,0,35,38,24,white,nil,1.3)
  local name=txt(row,"",79,0,110,41,18,white,Enum.TextXAlignment.Left)
  local score=txt(row,"",190,0,43,41,20,white)
  s.ranks[i]={name,score}
 end
 s.toasts={}
end
function H.score(s,x)
 local list={}
 for i,row in ipairs(x.u) do list[i]=i end
 table.sort(list,function(i,j)
  local a,b=x.u[i],x.u[j]
  if a[4]~=b[4] then return a[4]>b[4] end
  if (a[3]>0)~=(b[3]>0) then return a[3]>0 end
  return i<j
 end)
 for rank,pair in ipairs(s.ranks) do
  local i=list[rank]
  if pair.id~=i then
   if pair.icon then pair.icon:Destroy() pair.icon=nil end
   if i then
    local r=s.info.roster[i]
    pair.icon=U.view(pair[1].Parent,r.home or s.info.world,r.skin,33,-3,46,r.accessory)
   end
   pair.id=i
  end
  pair[1].Text=i and (i==s.info.me and "Kamu" or s.info.roster[i].name) or "—"
  pair[1].TextColor3=col(i==s.info.me and yellow or white)
  pair[2].Text=i and (tostring(x.u[i][4])) or ""
 end
end
function H.pop(s,event)
 local box=plate(U.content,915,100,342,42)
 box.Name="KOFeed"
 local own=event.source==s.info.me
 local victim=event.who==s.info.me
 if victim then
  s.streak=0
  s.cause=event.source==0 and "Terjebak zona" or "KO oleh "..event.by
  s.reason.Text=s.cause.."   •   "..(event.remaining or 0).." nyawa"
  if not U.reduce then
   s.returnCard.Position=UDim2.fromOffset(450,251)
   U.tween(s.returnCard,.23,{Position=UDim2.fromOffset(450,227)},true)
  end
 elseif own then
  s.streak=(s.streak or 0)+1
  if s.stamp then s.stamp:Destroy() end
  local badge=frame(U.content,493,466,294,46,night,20,2)
  s.stamp=badge
  local target=s.info.roster[event.who]
  if target then U.view(badge,target.home or s.info.world,target.skin,5,-4,53,target.accessory) end
  txt(badge,(event.remaining==0 and "OUT" or "KO").."  "..event.name,57,0,166,46,19,white)
  local chain=frame(badge,226,5,62,36,yellow,15)
  txt(chain,"×"..s.streak,0,0,62,36,22,night)
  if not U.reduce then
   badge.Position=UDim2.fromOffset(493,492)
   U.tween(badge,.17,{Position=UDim2.fromOffset(493,466)},true)
  end
  game:GetService("Debris"):AddItem(badge,1.38)
 end
 box:SetAttribute("Personal",own or victim)
 box.Visible=(not U.compact and not s.zoom) or own or victim
 local who=event.source==0 and "Zona" or own and "Kamu" or event.by
 txt(box,who,6,0,134,42,21,own and teal or night)
 local stamp=frame(box,145,6,52,30,event.source==0 and U.red or yellow,9)
 txt(stamp,"KO",0,0,52,30,20,night)
 txt(box,victim and "Kamu" or event.name,202,0,134,42,21,victim and 0xFF998D or night)
 local function layout()
  for i,o in ipairs(s.toasts) do o.Position=UDim2.fromOffset(s.mobile and 21 or 913,(s.mobile and 442 or 155)+44*(i-1)) end
 end
 table.insert(s.toasts,1,box)
 if #s.toasts>(s.mobile and 1 or 2) then table.remove(s.toasts):Destroy() end
 layout()
 task.delay(3.2,function()
  if not box.Parent then return end
  local index=table.find(s.toasts,box)
  if index then table.remove(s.toasts,index) end
  box:Destroy() layout()
 end)
end
local function vitals(s,ui)
 local h=plate(ui,404,658,472,47) s.health=h h.Name="Vitality"
 U.icons.draw(h,"heart",19,22,45)
 s.hp=txt(h,"",41,0,108,47,23,white,nil,1.4)
 local rail=frame(h,152,10,308,24,0x25182E,7)
 s.lost=frame(rail,0,0,308,24,0xE43F50,6)
 s.fill=frame(rail,0,0,308,24,0xFFFFFF,6)
 s.lifeGrad=node("UIGradient",s.fill,{Color=ColorSequence.new(col(0xC2FF64),col(0x4CD250)),Rotation=90})
 s.empty=frame(h,155,38,301,4,0x3E2B52,2)
 s.energy=frame(s.empty,0,0,301,4,yellow,2)
 s.ammoReadout=txt(h,"",124,-48,220,42,29,white,nil,3) s.ammoReadout.Visible=false
 s.stars={}
 local lives=plate(s.board,0,141,116,34)
 for j=1,R.Lives do s.stars[j]=txt(lives,"♥",3+(j-1)*37,0,36,33,26,white,nil,1.5) end
end
function H.mount(s,fn)
 local ui=frame(U.content,0,0,1280,720)
 ui.Name="RoundHUD" s.hud=ui
 local edges=node("Frame",U.screen,{Name="DamageEdges",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,ZIndex=0})
 s.edges=edges s.rims={}
 for i=0,3 do
  local side=i%2==0
  local rim=node("Frame",edges,{BackgroundColor3=col(0xF02939),BorderSizePixel=0,
   Size=UDim2.fromScale(side and .155 or 1,side and 1 or .167),
   Position=UDim2.fromScale(i==2 and .845 or 0,i==3 and .833 or 0)})
  node("UIGradient",rim,{Rotation=i*90,Transparency=NumberSequence.new({
   NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.44,.73),NumberSequenceKeypoint.new(1,1)})})
  table.insert(s.rims,rim)
 end
 standings(s)
 s.scope=scope(ui)
 s.radar=U.plan(ui,s.info.world,1040,12,139)
 s.radar.Name="MiniMap"
 s.teamDots={}
 local team=s.info.roster[s.info.me].team
 if team then
  for i,member in s.info.roster do
   if i~=s.info.me and member.team==team then
    local dot=circle(s.radar,69,69,9,0x52EDFF)
    U.stroke(dot,1.6,night) s.teamDots[i]=dot
   end
  end
  local label=plate(ui,804,13,160,46)
  txt(label,"◆ Squad "..team,0,0,160,46,21,0xA4F5FF)
  s.teamLabel=label
 end
 s.arrow=frame(s.radar,69,69,0,0)
 for _,i in {-1,1} do local bar1=bar(s.arrow,4*i,0,6,18,yellow,28*-i) U.stroke(bar1,1.2,night) end
 local status=plate(ui,236,13,364,55)
 U.scale(status,.86)
 icon(status,"clock",34,30,34,amber)
 s.timer=txt(status,"",55,0,91,60,32,white)
 frame(status,157,14,2,32,0xC4DFE5)
 icon(status,"people",191,30,35,teal)
 s.left=txt(status,"",207,0,49,60,30,white)
 frame(status,263,14,2,32,0xC4DFE5)
 icon(status,"pop",291,30,35,amber)
 s.ko=txt(status,"",311,0,44,60,30,amber)
 s.map=plate(ui,568,13,213,46) s.map.UIStroke.Color=col(0xFFE6A2) s.map.UIStroke.Thickness=1.7
 txt(s.map,"Arena: "..s.world.name,4,0,205,46,23,white,nil,1.3)
 vitals(s,ui)
 s.slots={slot(ui,s,1,fn.slot),slot(ui,s,2,fn.slot)}
 s.reload=round(ui,"Isi ulang",0,0,92,"reload",fn.reload)
 s.reloadKey=key(s.reload,"R",55,65)
 s.keys=frame(ui,15,647,292,53)
 U.scale(s.keys,.799)
 s.pcTips=plate(s.keys,0,0,456,53)
 key(s.pcTips,"F",294,10)
 icon(s.pcTips,"pop",348,26,30,night)
 key(s.pcTips,"Z",375,10)
 icon(s.pcTips,"focus",429,26,32,night)
 key(s.pcTips,"C",11,10)
 icon(s.pcTips,"slide",64,27,30,white)
 key(s.pcTips,"Q",94,10)
 txt(s.pcTips,"⇄",134,2,43,48,25,white)
 key(s.pcTips,"M",195,10)
 icon(s.pcTips,"exit",259,26,29,white)
 s.padTips=plate(s.keys,0,0,292,53)
 txt(s.padTips,"RT  Pop    LT  Fokus    B  Slide",6,1,280,50,20,night)
 s.driveBtn=round(ui,"Kendaraan",0,0,86,"ride",fn.ride)
 s.driveKey=key(s.driveBtn,"E",52,57,40)
 s.viewBtn=round(ui,"Kamera",0,0,86,"view",fn.view)
 s.viewKey=key(s.viewBtn,"V",52,57)
 s.touchBox=frame(ui,0,0,1280,720)
 s.exit=round(s.touchBox,"Keluar",1231,113,66,"exit",fn.exit)
 s.slideBtn=round(s.touchBox,"Slide",947,573,99,"slide",fn.slide)
 s.peekButtons={}
 for _,side in {-1,1} do
  local btn=button(s.touchBox,side<0 and "PeekLeft" or "PeekRight",side<0 and 854 or 946,211,82,82,paper,41,function() fn.peek(side) end)
  btn.Visible=false btn.BackgroundTransparency=.23
  txt(btn,side<0 and "‹" or "›",0,-6,82,82,62,white)
  s.peekButtons[side]=btn
 end
 s.peekHelp=txt(ui,"",457,500,366,36,21,white,nil,2)
 s.peekHelp.Visible=false
 s.zoomButton=round(s.touchBox,"Fokus",953,375,99,"focus",fn.zoom)
 local pop,edge=button(s.touchBox,"Pop",1011,330,164,164,night,82)
 pop.BackgroundTransparency=.33 edge.Color=col(line) edge.Thickness=4
 s.pop=pop
 s.pulse=circle(pop,82,82,140,yellow) s.pulse.BackgroundTransparency=.85
 local bullet=frame(pop,82,82,0,0) bullet.Rotation=-47
 bar(bullet,0,-21,33,58,white)
 frame(bullet,-17,-25,34,31,white,4)
 bar(bullet,0,-23,36,5,paper)
 local shell=frame(bullet,-15,14,30,28,nil,5) U.stroke(shell,5,white)
 bar(bullet,0,34,31,4,white)
 bar(pop,116,48,5,27,white,23) bar(pop,116,48,5,27,white,113)
 s.alert=txt(ui,"",420,75,440,37,22,yellow,nil,3)
 s.count=txt(ui,"",207,210,866,103,69,yellow,nil,5)
 s.center=frame(ui,640,360,0,0)
 s.mark=txt(ui,"",-1,0,148,43,30,yellow,nil,3)
 s.mark.Position=UDim2.fromOffset(672,318)
 s.returnCard=plate(U.content,450,227,380,116)
 s.returnCard.Visible=false
 s.reason=txt(s.returnCard,"",12,5,356,35,20,teal)
 s.lifeLine=frame(s.returnCard,15,102,350,7,teal,4)
 s.returnText=txt(s.returnCard,"",10,43,360,61,32,night)
 s.cross={} s.hitLines={}
 for i=1,4 do
  local q=bar(s.center,0,0,11,4,white,i*90)
  U.stroke(q,1.4,night)
  s.cross[i]=q
  local a=(i+.5)*math.pi/2
  local mark=bar(s.center,21*math.cos(a),21*math.sin(a),14,5,yellow,90*i+45)
  U.stroke(mark,1.5,night)
  s.hitLines[i]=mark
 end
 U.stroke(circle(s.center,0,0,5,white),1,night)
 s.charge=plate(ui,565,414,150,14)
 s.chargeFill=frame(s.charge,3,3,144,8,mint,4)
 s.charge.Visible=false
 s.mark.Visible=false
 s.hudSwitch=button(ui,"HUD",1050,14,194,47,paper,16,fn.compact)
 s.hudLabel=txt(s.hudSwitch,"HUD",0,0,194,47,23,white)
 s.hudLabel.Size=UDim2.new(1,-16,1,0) s.hudLabel.Position=UDim2.fromOffset(8,0)
 H.layout(s)
end
function H.snapshot(s,x,me)
 for i,dot in s.teamDots do
  local row=x.u[i]
  dot.Visible=row~=nil and row[3]>0
  if dot.Visible then
   local pos=row[1]-s.info.origin
   dot.Position=UDim2.fromOffset(69+math.clamp(pos.X*.35,-63,63),69+math.clamp(pos.Z*.35,-63,63))
  end
 end
 s.ko.Text=tostring(me[4]) s.left.Text=tostring(x.left)
 local life=math.clamp(me[3],0,R.Health)
 if s.lastLife~=life then
  s.fill.Size=UDim2.fromScale(life/R.Health,1)
  s.hp.Text=life.." / "..R.Health
  s.lifeGrad.Color=ColorSequence.new(col(life<=40 and 0xFF9B62 or 0xA4F892),col(life<=40 and 0xF14551 or 0x28CC99))
  if s.chipTween then s.chipTween:Cancel() end
  if s.lastLife and life<s.lastLife and not U.reduce then
   s.chipTween=U.tween(s.lost,.52,{Size=s.fill.Size})
  else s.lost.Size=s.fill.Size end
  s.lastLife=life
 end
 for j,a in s.stars do a.TextColor3=col((me[10] or 0)>=j and 0xFF6860 or 0x7182A5) end
 local slot=s.bag.slot
 local item=s.bag.slots[slot]
 local spell=R.Spells[item]
 local count=s.bag.energy[slot] or 0
 s.energy.Size=UDim2.fromScale(spell and count/spell.charges or 0,1)
 s.ammoReadout.Text=spell and count.." / "..spell.charges or ""
 for i,k in ipairs(s.slots) do
  local item=s.bag.slots[i]
  local active=s.bag.slot==i
  k.button.Visible=item>0 and not s.zoom
  if k.id~=item then
   if k.view then k.view:Destroy() end
   k.view=item>0 and itemIcon(k.button,s.info.world,item) or nil
   k.empty.Visible=item==0 k.fill.Visible=item~=0
   k.name.Text=item>0 and s.world.items[item] or "Ambil item"
   k.id=item
  end
  local hue=active and 0xFFE059 or line
  k.button.BackgroundColor3=col(active and 0x28496B or paper)
  k.edge.Color=col(hue) k.edge.Thickness=active and 4 or 2
  k.chip.BackgroundColor3=col(active and hue or U.ice)
  k.amt.TextColor3=col(active and white or 0xE2D8ED)
  if item>0 then
   local cap=R.Spells[item].charges
   local count=s.bag.energy[i]
   k.amt.Text=count.." / "..cap
   k.value.BackgroundColor3=col(count<=cap*.25 and U.red or hue)
   k.value.Size=UDim2.fromScale(count/cap,1)
  else
   k.amt.Text="+" k.amt.TextSize=24
  end
 end
end
function H.damage(s,event)
 if U.reduce or s.out then return end
 s.pops=s.pops or {}
 local point,visible=workspace.CurrentCamera:WorldToViewportPoint(event.p)
 if not visible then return end
 local side=event.ko and 1 or s.chain%2==0 and -1 or 1
 local px=math.clamp((point.X-s.hud.AbsolutePosition.X)*1280/s.hud.AbsoluteSize.X,110,1170)
 local py=math.clamp((point.Y-s.hud.AbsolutePosition.Y)*720/s.hud.AbsoluteSize.Y,190,545)
 local root=frame(s.hud,px+side*57,py-11,0,0)
 root.Name="DamageBurst" root.ZIndex=7
 local accent=event.ko and 0xFFAD35 or event.amount>=35 and 0xFFDE5B or 0xFEFFF8
 local scale=U.scale(root,.39)
 local number=txt(root,(event.ko and "KO  " or "")..tostring(event.amount),-88,-34,176,67,event.ko and 41 or 35,accent,nil,3)
 number.Rotation=side*8
 U.tween(scale,.119,{Scale=event.ko and 1.08 or 1.03},true)
 U.tween(root,.48,{Position=UDim2.fromOffset(px+side*(s.chain%3==0 and 117 or 88),py-84)})
 for i=1,6 do
  local angle=i*math.pi/3+.25
  local c,d=math.cos(angle),math.sin(angle)
  local ray=bar(root,c*29,d*23,14,5,i%2==0 and yellow or 0x5DEBC8,math.deg(angle))
  U.tween(ray,.21,{Position=UDim2.fromOffset(c*61,d*48),BackgroundTransparency=1,Size=UDim2.fromOffset(3,3)})
 end
 table.insert(s.pops,root)
 if #s.pops>5 then table.remove(s.pops,1):Destroy() end
 task.delay(event.ko and .62 or .34,function()
  if not root.Parent then return end
  U.tween(scale,.185,{Scale=.69})
  U.tween(number,.19,{TextTransparency=1,Rotation=0})
  U.tween(number.UIStroke,.19,{Transparency=1})
  game:GetService("Debris"):AddItem(root,.21)
 end)
end
function H.draw(s,tm,fill)
 if s.focusLayout~=s.zoom then s.focusLayout=s.zoom H.layout(s) end
 s.alert.Visible=not s.zoom or (s.lastLife or 160)<=40 or tm<s.statusUntil or s.alert.Text:find("zona")~=nil
 s.ammoReadout.Visible=s.zoom
 for i,k in ipairs(s.slots) do
  local single=s.slots[2].id==0
  k.button.Visible=not s.zoom and (k.id or 0)>0
  if k.button.Visible and k.centered~=single then k.centered=single k.button.Position=UDim2.fromOffset(single and 540 or 432+(i-1)*215,559) end
 end
 if s.radar.Visible and s.hero.p then
  local pos=s.hero.p-s.info.origin
  s.arrow.Position=UDim2.fromOffset(69.5+math.clamp(pos.X*.35,-61,61),69.5+math.clamp(pos.Z*.35,-61,61))
  local dir=workspace.CurrentCamera.CFrame.LookVector
  s.arrow.Rotation=math.deg(math.atan2(dir.X,-dir.Z))
 end
 local age=tm-(s.damageAt or 0)
 local red=math.max(math.clamp(1-age/.51,0,1),(s.lastLife or 160)<=40 and .39 or 0)
 s.edges.Visible=red>0
 if red>0 then
  local opacity=(U.reduce and .112 or .26)*red*red
  for _,rim in s.rims do rim.BackgroundTransparency=1-opacity end
 end
 local hit=tm<s.markUntil
 s.mark.Visible=hit and (U.reduce==true or s.finish or s.chain>=3)
 s.scope.Visible=s.zoom
 s.driveBtn.BackgroundColor3=col(s.riding and 0x28496B or paper)
 s.driveBtn.UIStroke.Color=col(s.riding and teal or line)
 s.viewBtn.UIStroke.Color=col(s.third and teal or line)
 s.slideBtn.Visible=not s.riding
 for side,btn in s.peekButtons do
  btn.Visible=s.canPeek==true and s.mobile
  btn.UIStroke.Color=col(s.peek==side and teal or line)
  btn.BackgroundColor3=col(s.peek==side and 0x28496B or paper)
 end
 s.peekHelp.Visible=s.canPeek==true and not s.mobile and not U.compact
 s.peekHelp.Text=s.peek==-1 and "‹  Kiri" or s.peek==1 and "Kanan  ›" or s.pad and "LB   •   Intip   •   RB" or "Q   •   Intip   •   E"
 s.pcTips.Visible=not s.pad and not s.canPeek
 s.driveKey.Visible=not s.mobile and not U.compact and not s.canPeek
 if s.lastBlend~=s.viewBlend or s.equip~=s.lastEquip or s.wasZoom~=s.zoom or s.wasThird~=s.third then
  s.lastBlend=s.viewBlend s.wasThird=s.third
  s.wasZoom=s.zoom s.lastEquip=s.equip
  for _,p in s.equip:GetDescendants() do
   if p:IsA("BasePart") then p.LocalTransparencyModifier=(s.zoom or s.third) and 1 or math.min(1,s.viewBlend*3.8) end
  end
 end
 local gap=(s.zoom and 6 or 11)+(U.reduce and 0 or s.kick*6)
 for i,q in ipairs(s.cross) do
  local a=i*math.pi/2
  q.Visible=not s.zoom or hit
  q.Position=UDim2.fromOffset(gap*math.cos(a),gap*math.sin(a))
  q.BackgroundColor3=col(tm<s.flash and 0xFC4248 or hit and yellow or tm<(s.assistUntil or 0) and U.mint or white)
  local line=s.hitLines[i]
  line.Visible=hit
  if hit then
   local punch=U.reduce and 0 or math.max(0,1-(tm-s.struck)*6)
   local z=a+.7854
   line.Position=UDim2.fromOffset((18+12*punch)*math.cos(z),(18+12*punch)*math.sin(z))
   line.Size=UDim2.fromOffset((s.finish and 22 or 12)+punch*8,5)
   line.BackgroundColor3=col(s.finish and yellow or mint)
  end
 end
 s.pulse.BackgroundColor3=col(fill>0 and mint or s.fire and 0xFFA030 or yellow)
 s.zoomButton.BackgroundColor3=col(s.zoom and 0x28496B or paper)
 s.zoomButton.UIStroke.Color=col(s.zoom and teal or line)
 s.slideBtn.UIStroke.Color=col(tm-s.lastSlide<1.19 and U.red or line)
 s.charge.Visible=fill>0
 if fill>0 then
  local pct=1-math.clamp(fill/R.Spells[s.held].fill,0,1)
  s.chargeFill.Size=UDim2.new(pct,-6*pct,0,8)
  local k=s.slots[s.bag.slot]
  k.amt.Text=string.format("%.1f s",fill)
  k.value.BackgroundColor3=col(mint) k.value.Size=UDim2.fromScale(pct,1)
 end
end
function H.gear(s,a)
 if not s.buy or not a then return end
 local price=R.Cost[a.level+1]
 s.buy.TextLabel.Text=price and ("Gear "..a.level.."   •   "..a.coins.." / "..price.." koin") or "Gear maksimal"
 s.autoBuy.TextLabel.Text=a.auto and "Auto • Aktif" or "Auto • Mati"
end
function H.spectator(s,x,me)
 s.hud.Visible=false s.board.Visible=true
 local box=plate(U.content,231,521,818,165)
 box.Name="Spectator"
 local endcap=plate(U.content,403,154,474,76)
 txt(endcap,"RONDEMU SELESAI",10,3,454,35,24,amber)
 txt(endcap,s.cause or "Nyawa habis",10,37,454,31,20,night)
 game:GetService("Debris"):AddItem(endcap,3.4)
 txt(box,"#"..x.rank.." / "..#s.info.roster,14,3,145,54,27,amber)
 txt(box,me[4].." KO",174,3,93,54,23,night)
 txt(box,string.format("%d:%02d",math.floor(x.seconds/60),x.seconds%60),277,3,108,54,23,night)
 s.watching=txt(box,"",395,3,407,54,24,teal)
 U.button(box,"Menu",19,62,166,85,U.paper,function() s.call("leave") end,28)
 U.button(box,"Berikutnya",205,62,s.info.quick and 275 or 592,85,U.white,function()
  s.focus=(s.focus or 1)%#s.info.roster+1
 end,28)
 if s.info.quick then
  U.button(box,"Ke lobi",502,62,297,85,U.mint,function() s.call("toStreet") end,31)
 end
 local gear=plate(U.content,372,441,536,66)
 s.buy=U.button(gear,"Upgrade gear",10,9,294,48,U.gold,function() s.call("upgrade",s.pref.level) end,22)
 s.autoBuy=U.button(gear,"Auto",319,9,208,48,U.mint,function() s.call("auto") end,22)
 H.gear(s,s.pref)
 local prompt=U.button(box,"Lihat kostum",839,88,168,64,U.paper,function()
  if box:FindFirstChild("Peek") then box.Peek:Destroy() return end
  local peek=frame(box,583,-364,234,276,U.paper,18,2) peek.Name="Peek"
  local entry=({8,11,5,4})[s.info.world]
  require(script.Parent.Boutique).preview(peek,entry,12,28,210)
  txt(peek,require(RS.Collection).items[entry].name,9,5,216,38,21,white)
  txt(peek,"Butik Royale di plaza",9,225,216,37,17,white)
 end,18)
 local top=plate(U.content,484,68,312,58)
 s.remaining=txt(top,"",8,0,296,58,28,night)
end
H.icon=icon
return H
