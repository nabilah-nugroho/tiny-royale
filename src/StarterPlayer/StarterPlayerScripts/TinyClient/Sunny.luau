-- Tiny Royale • Tropical collection. All dimensions use a 941-unit design height.
local Shared=game.ReplicatedStorage:WaitForChild("Tiny")
local Assets=require(Shared:WaitForChild("SunnyAssets"))
local A=require(Shared.Art)
local C=require(Shared.Collection)
local R=require(Shared.Rules)
local U=require(script.Parent.UI)
local Puppet=require(script.Parent.Puppet)
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Content=game:GetService("ContentProvider")
local Sunny={}
local f,new,col,off=U.frame,U.node,A.color,UDim2.fromOffset
local navy,cream,gold=0x171832,0xFFF7ED,0xFFD333
local function gradient(a,top,base) -- two-stop bevel
 a.BackgroundColor3=Color3.new(1,1,1)
 return new("UIGradient",a,{Rotation=90,Color=ColorSequence.new(col(top),col(base))})
end
local function typeLine(p,name,value,x,y,w,h,sz,color,alignment)
 local a=new("TextLabel",p,{Name=name,BackgroundTransparency=1,Position=off(x,y),Size=off(w,h),Font=Enum.Font.FredokaOne,
  Text=value,TextColor3=col(color or navy),TextXAlignment=alignment or Enum.TextXAlignment.Center,TextScaled=true,AutoLocalize=false})
 new("UITextSizeConstraint",a,{MaxTextSize=math.clamp(math.round(sz*U.screen.AbsoluteSize.Y/941*1.27),8,180),MinTextSize=6})
 return a
end
local function stroke(a,c,d)
 return new("UIStroke",a,{Thickness=d,Color=col(c),LineJoinMode=Enum.LineJoinMode.Round})
end
local function photo(p,key,x,y,w,h)
 return new("ImageLabel",p,{Name=key,Image=Assets[key] or "",Position=off(x,y),Size=off(w,h),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
end
local function center(a,x,y)
 a.AnchorPoint=Vector2.new(.5,.5) a.Position=off(x,y)
 return a
end
local function focus(b)
 if Input.PreferredInput==Enum.PreferredInput.Gamepad then Gui.SelectedObject=b end
end
local function tap(p,name,x,y,w,h,fn)
 local b=new("TextButton",p,{Name=name,Text="",Size=off(w,h),BackgroundTransparency=1,AutoButtonColor=false,BorderSizePixel=0})
 center(b,x+w/2,y+h/2)
 local z=U.scale(b)
 local hover=false
 local function zoom(v)
  if not U.reduce then U.tween(z,.115,{Scale=v}) end
 end
 local function enter() hover=true zoom(1.032) end
 local function leave() hover=false zoom(1) end
 b.MouseEnter:Connect(enter) b.MouseLeave:Connect(leave)
 b.SelectionGained:Connect(enter) b.SelectionLost:Connect(leave)
 b.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch or i.KeyCode==Enum.KeyCode.ButtonA then zoom(.935) end
 end)
 b.InputEnded:Connect(function() zoom(hover and 1.032 or 1) end)
 b.Activated:Connect(function()
  if not b.Parent or not b.Interactable then return end
  U.sfx("button") zoom(1) fn()
 end)
 return b
end
local function button(p,name,x,y,w,h,fn,white,size)
 local b=tap(p,name,x,y,w,h,fn)
 local radius=h*.34
 f(b,0,h*.094,w,h,0x332037,radius).BackgroundTransparency=.8
 f(b,0,h*.055,w,h,white and 0xB6AFC9 or 0xD47A03,radius)
 local face=f(b,0,0,w,h,cream,radius)
 gradient(face,white and 0xFFFFFF or 0xFFE445,white and 0xEBE7F4 or 0xFFB608)
 U.stroke(face,1.6,white and 0xFFFFFF or 0xFFEF90)
 local height=math.min((size or h*.57)*1.26,h)
 local t=typeLine(b,"Label",name,w*.057,(h-height)*.5,w*.886,height,size or h*.57)
 return b,t
end
local function screen(p,key,draw)
 local mount=f(p,640,360,0,0) mount.Name=key
 local last
 -- Art extends under cutouts. Input remains inside the device safe area.
 local bleed=new("ScreenGui",U.screen.Parent,{Name="TropicalArt",ResetOnSpawn=false,DisplayOrder=U.screen.DisplayOrder-1,
  ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false,SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,
  ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 local function resize()
  if not mount.Parent then return end
  local size=U.screen.AbsoluteSize
  local scale=U.root:FindFirstChildOfClass("UIScale").Scale
  if size.Y<1 or size.X<1 or scale<=0 then return end
  local W=math.round(941*size.X/size.Y)
  local px=size.Y/941
  local top=math.max(0,Gui:GetGuiInset().Y)/px
  if last then last:Destroy() end
  local canvas=f(mount,-size.X/(2*scale),-size.Y/(2*scale),W,941)
  last=canvas canvas.Name="Canvas" U.scale(canvas,px/scale)
  bleed:ClearAllChildren()
  local start=U.screen.AbsolutePosition-bleed.AbsolutePosition
  local art=f(bleed,start.X,start.Y,W,941)
  U.scale(art,px)
  local extra=bleed.AbsoluteSize-size
  draw(canvas,W,px,top,art,math.max(2,extra.X/px/2+3),math.max(2,extra.Y/px+3))
 end
 local c=U.screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(resize) end)
 local watcher
 watcher=p.ChildRemoved:Connect(function(child)
  if child==mount then c:Disconnect() watcher:Disconnect() bleed:Destroy() end
 end)
 resize()
 return mount
end
local function frameLoop(p,fn)
 local conn
 conn=Run.RenderStepped:Connect(function(dt)
  if not p.Parent then conn:Disconnect() return end
  fn(dt)
 end)
end
local function preload(names,step)
 local list={}
 for _,n in names do if Assets[n] and Assets[n]~="" then table.insert(list,Assets[n]) end end
 local done=0
 if #list>0 then
  pcall(function()
   Content:PreloadAsync(list,function()
    done+=1
    if step then step(math.min(1,done/#list)) end
   end)
  end)
 end
end
function Sunny.splash(M)
 local loading=true
 local progress=0
 local refresh
 local mount=screen(U.content,"TropicalSplash",function(p,W,px,top,art,ex,ey)
  local H=941
  local bw=math.max(W+2*ex,(H+2*ey)*1672/941)*1.022
  local bh=bw*941/1672
  local dx=(W-bw)*(W<1530 and .29 or .5)
  local dy=math.min(-ey-6,(H-bh)*.38)
  local backdrop=photo(art,"Splash",dx,dy,bw,bh)
  local w=math.min(624,W*.36)
  local x=math.max(w*.51,math.min(W*.181,411))-math.min(36,ex*.26)
  local y=math.max(262,top+4+w/3)
  local logo=center(photo(p,"Logo",0,0,w,w/1.5),x,y)
  task.delay(3,function()
   if not logo.Parent or logo.IsLoaded then return end
   local fallback=U.logo(p,x-w*.38,y-w*.265,w/164)
   while logo.Parent and not logo.IsLoaded do task.wait(.1) end
   if fallback.Parent then fallback:Destroy() end
  end)
  local by=math.min(790,y+w*.34+75)
  local wide=math.min(388,W*.234)
  local b,t=button(p,"Mulai",x-wide*.5,by-wide*.156,wide,wide*.312,function()
   if M.starting or M.now~="load" or not M.readyToStart then return end
   M.starting=true
   local veil=f(p,0,0,W,H,0xFFF6DC) veil.BackgroundTransparency=1
   if not U.reduce then U.tween(veil,.21,{BackgroundTransparency=.04}) task.wait(.21) end
   if M.now=="load" then M.readyToStart() end
  end,false,wide*.204)
  t.Position=UDim2.fromScale(.375,0) t.Size=UDim2.fromScale(.47,.97)
  local icon=typeLine(b,"Play","▶",wide*.113,-wide*.016,wide*.277,wide*.335,wide*.29)
  icon.Font=Enum.Font.GothamBold stroke(icon,navy,math.max(1,px*3.8))
  local line=f(b,wide*.11,wide*.012,wide*.78,wide*.009,0xFFFFFF,5) line.BackgroundTransparency=.26
  local track=f(p,x-wide*.46,by-9,wide*.92,18,navy,10)
  local bar=f(track,3,3,0,12,gold,7)
  local msg=typeLine(p,"Status","Memuat…",x-wide*.7,by+13,wide*1.4,48,32,0xFFFFFF)
  stroke(msg,navy,math.max(1,px*2))
  local shown,current=false
  refresh=function()
   if not p.Parent then return end
   local ready=M.readyToStart~=nil and not loading
   b.Visible=ready track.Visible=loading msg.Visible=not ready
   bar.Size=off((wide*.92-6)*progress,12)
   msg.Text=loading and "Memuat…" or "Menghubungkan ke plaza…"
   if ready and not shown then
    shown=true focus(b)
    if not U.reduce then local z=b:FindFirstChildOfClass("UIScale") z.Scale=.72 U.tween(z,.36,{Scale=1},true) end
   end
  end
  refresh()
  if not U.reduce then
   local scale=U.scale(logo,.83) U.tween(scale,.58,{Scale=1},true)
   logo.ImageTransparency=1 U.tween(logo,.36,{ImageTransparency=0})
  end
  local shift=Vector2.zero
  frameLoop(p,function(dt)
   if U.reduce or M.starting or not backdrop.Parent then return end
   local target=Vector2.zero
   if Input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then
    local m=Input:GetMouseLocation()/U.screen.AbsoluteSize
    target=Vector2.new(math.clamp(m.X-.5,-.5,.5),math.clamp(m.Y-.5,-.5,.5))
   end
   shift=shift:Lerp(target,math.min(1,dt*5))
   backdrop.Position=off(dx-12*shift.X,dy-10*shift.Y)
   logo.Position=off(x+11*shift.X,y+8*shift.Y+math.sin(time()*1.52)*3)
  end)
 end)
 M.showStart=function(cb) M.readyToStart=cb refresh() end
 task.spawn(function()
  preload({"Splash","Logo"},function(fraction) progress=fraction refresh() end)
  loading=false refresh()
  if mount.Parent then task.defer(preload,{"Garden","Bathroom","Warteg","Sawah"}) end
 end)
end

local order={1,2,3,4,5,6,9,8,7,10,11,12}
local colors={0xFFC6CA,0xD5EDC0,0xE6C6F7,0xE7C6F4,0xBFECE4,0xACD3FF,0xFFD2C6,0xFFE2B1,0xFFC0C5,0xFFEBAB,0xCDEBBB,0xE7C3F5}
local function identity(id) return math.ceil(id/3),(id-1)%3+1 end
local function portrait(parent,id,x,y,width,height,look,hat)
 local w,k=identity(id)
 local vf=new("ViewportFrame",parent,{Name="Model"..id,Position=off(x,y),Size=off(width,height),BackgroundTransparency=1,
  Ambient=col(0xCFBED2),LightColor=col(0xFFF1D1),LightDirection=Vector3.new(.5,-.85,-.72)})
 local m=A.figure(vf,w,k)
 if look then
  C.paint(m,w,k,look)
  if not look.hat then A.dress(m,w,k,hat or 1) end
 end
 local cf,size=m:GetBoundingBox()
 local span=math.max(size.Y*(look and 1.14 or .90),size.X*height/width*(look and 1.12 or 1.045))
 local cy=cf.Y+(look and 0 or math.min(.17*size.Y,.36*size.Y+span*.5-size.Y*.5))
 if look then cy=cf.Y-size.Y/2+span*.428 end
 local distance=span/(2*math.tan(math.rad(9)))
 local at=Vector3.new(0,cy,0)
 local camera=new("Camera",vf,{FieldOfView=18,CFrame=CFrame.lookAt(at+Vector3.new(0,look and .52 or .35,distance),at)})
 vf.CurrentCamera=camera
 m:PivotTo(CFrame.Angles(0,-.13,0))
 return vf,m,camera
end
local function divider(p,mid,ex,ey)
 -- Two slightly angled edges give the paper its inward fold.
 f(p,-ex,-ey,mid+ex,941+2*ey,cream)
 for _,d in {-1,1} do
  local edge=f(p,0,0,196,660+ey*2,cream)
  edge.AnchorPoint=Vector2.new(1,.5)
  edge.Position=off(mid+50,470+d*285) edge.Rotation=-d*10
 end
end
function Sunny.book(M,options)
 local id=options.id
 if not R.index(id,12) then id=1 end
 local match=options.match
 local hat=options.hat or M.pref.accessory or 1
 local fx=options.fx or M.pref.fx or 1
 local fire=M.fire or (match and match.fire) or 6
 local locked=match and match.locked or false
 local function send(op)
  local w,k=identity(id)
  M.fire=fire
  M.call(op,{home=w,skin=k,fire=fire,hat=hat})
 end
 return screen(U.content,"SunnyRoster",function(p,W,px,top,art,ex,ey)
  local mid=math.min(W*.419,807)
  local centerX=(W+mid)/2
  local rw=W-mid
  local size=math.max(rw+2*ex,941*1.15+ey*2)
  local foot=571
  local margin=math.min(50,W*.029)
  local menuY=math.max(23,top+5,49/px)
  local headerH=math.clamp(193-menuY,57,84)
  local gridY=menuY+headerH+17
  local gap=math.max(8,4/px)
  local cw=(mid-margin-16-gap*2)/3
  local ch=(922-gridY-gap*3)/4
  local actionW=math.min(637,rw*.77)
  local l=centerX-actionW/2
  local bg=f(art,0,0,W,941,0x83CEEF)
  local shown
  local function arena(w)
   if w==shown then return end
   shown=w
   local key=R.Worlds[w].name
   local y=math.clamp(571-Assets.platform[key]*size,941+ey-size,-ey)
   foot=y+Assets.platform[key]*size
   for _,layer in bg:GetChildren() do if layer~=current then layer:Destroy() end end
   local a=photo(bg,key,centerX-size*.5,y,size,size)
   a.ImageTransparency=.96
   task.spawn(function()
    local t=time()
    local fallback
    while a.Parent and not a.IsLoaded do
     if time()-t>2 and not fallback then fallback=U.map(bg,w,mid-10,0,rw+10,941) end
     if time()-t>20 then return end
     task.wait(.04)
    end
    if not a.Parent then return end
    if fallback then fallback:Destroy() end
    local old=current
    current=a
    if U.reduce then a.ImageTransparency=0 else
     U.tween(a,.16,{ImageTransparency=0})
     task.wait(.18)
    end
    if old and old.Parent then old:Destroy() end
   end)
  end
  divider(art,mid,ex,ey)
  local titleW=math.min(551,rw*.77)
  local title=typeLine(p,"Nama","",centerX-titleW/2,17,titleW,124,111,0xFFF2BC)
  -- A fixed design-space font keeps large display type from shrinking on HD screens.
  title:FindFirstChildOfClass("UITextSizeConstraint"):Destroy()
  title.TextScaled=false title.TextSize=96
  title.AnchorPoint=Vector2.new(.5,.5) title.Position=off(centerX,79)
  U.scale(title,math.min(1.32,(titleW-32)/332))
  stroke(title,navy,8.6)
  local tagW=math.min(360,titleW*.83)
  local tag=f(p,centerX-tagW/2,143,tagW,52,gold,27)
  gradient(tag,0xFFE570,0xFFB417)
  local subtitle=typeLine(tag,"Julukan","",5,0,tagW-10,50,34)
  local portraitLayer=f(p,0,0,W,941)
  local camera
  local info=f(p,l,606,actionW,194,0x252443,37)
  info.BackgroundTransparency=.074
  U.stroke(info,1.7,0x827899)
  local icon=typeLine(info,"Pasif","ϟ",19,6,actionW*.16,82,78,gold)
  icon.Font=Enum.Font.GothamBlack icon.Rotation=10
  f(info,actionW*.19,19,3,60,0xFFECC5,2)
  local left=Enum.TextXAlignment.Left
  local skill=typeLine(info,"Kemampuan","",actionW*.225,8,actionW*.745,42,37,gold,left)
  local desc=typeLine(info,"Deskripsi","",actionW*.225,49,actionW*.74,45,24,0xFFF5FF,left)
  desc.TextWrapped=true
  f(info,28,100,actionW-56,1.6,0xCCC5DA)
  local level=typeLine(info,"Level","",32,105,actionW*.41,40,33,0xFFFFFF,left)
  local points=typeLine(info,"Mastery","",actionW*.39,105,actionW*.61-32,40,28,0xF7EFFF,Enum.TextXAlignment.Right)
  local track=f(info,31,150,actionW-62,23,0x3A3755,12)
  U.stroke(track,1,0xB9B0C8)
  local meter=f(track,0,0,0,23,gold,12) gradient(meter,0xFFED66,0xFFAF15)
  local grid=f(p,margin,gridY,mid-margin,922-gridY) grid.Name="BukuKarakter"
  local cards={}
  local popup,rig,birth
  local function close()
   if popup then popup:Destroy() popup=nil end
  end
  local function paint(i)
   local c=cards[i] local active=i==id
   c.container.BackgroundColor3=col(active and gold or colors[i])
   c.check.Visible=active c.halo.Visible=active
   c.edge.Thickness=active and math.max(px*4,2) or 1
   c.edge.Color=col(active and 0xF39800 or 0xFFFFFF)
   c.button.ZIndex=active and 2 or 1
  end
  local function update(i,clicked)
   if clicked and locked then return end
   close()
   local prev=id id=i
   paint(prev) paint(i)
   local w=identity(i)
   local c=R.Cast[i]
   local lv,xp,cap=R.mastery(M.pref,i)
   arena(w)
   title.Text=c[1]
   subtitle.Text="•   "..string.gsub(c[2]," (%l)",function(letter) return " "..string.upper(letter) end).."   •"
   skill.Text=c[4] desc.Text=c[5]
   level.Text="Lv. "..lv points.Text=cap and (xp.." / "..cap.." XP") or "MAX"
   local pct=cap and (xp-R.MasteryXP[lv])/(cap-R.MasteryXP[lv]) or 1
   local goal=off((actionW-62)*math.clamp(pct,0,1),23)
   if U.reduce then meter.Size=goal else U.tween(meter,.24,{Size=goal}) end
   portraitLayer:ClearAllChildren()
   local h=math.min(foot-161,458)
   local width=math.min(rw*.79,h*1.42)
   local base=foot-h*.915
   for j=1,3 do
    local d=h*(.72-.10*j)
    local shade=f(portraitLayer,centerX-d/2,foot-d*.055,d,d*.11,0x372916,d*.084)
    shade.BackgroundTransparency=.90
   end
   local vf,m,cam=portrait(portraitLayer,i,centerX-width/2,base,width,h,M.pref.wear or {},hat)
   vf.Name="HeroPreview" camera=cam
   rig=Puppet.rig(m) Puppet.style(rig,i,lv)
   birth=workspace:GetServerTimeNow()
   if clicked then
    U.accent(i,false)
    if match then send("previewSkin") end
    if options.changed then options.changed(i) end
   end
   if not U.reduce then
    vf.Position=off(centerX-width/2+32,base) vf.ImageTransparency=.34
    U.tween(vf,.215,{Position=off(centerX-width/2,base),ImageTransparency=0})
   end
  end
  for index,i in order do
   local cx=(index-1)%3*(cw+gap)
   local cy=math.floor((index-1)/3)*(ch+gap)
   local b=tap(grid,"Hero"..i,cx,cy,cw,ch,function() update(i,true) end)
   local r=math.min(cw,ch)*.2
   local inner=f(b,0,0,cw,ch,colors[i],r)
   local edge=U.stroke(inner,1,0xFFFFFF)
   local halo=f(inner,5,5,cw-10,ch*.745,0xFFF3C6,r-4)
   local tint=f(inner,0,0,cw,ch,0xFFFFFE,r)
   new("UIGradient",tint,{Rotation=65,Transparency=NumberSequence.new(.71,1)})
   portrait(inner,i,3,3,cw-6,ch*.773)
   typeLine(inner,"Karakter",R.Cast[i][1],3,ch*.765,cw-6,ch*.215,32)
   local d=math.min(ch,cw)*.236
   local tick=center(f(inner,0,0,d,d,gold,d/2),cw-d*.4,d*.42)
   U.stroke(tick,math.max(1,px*2.7),0xF29B00)
   local check=typeLine(tick,"Selected","✓",0,0,d,d,d*.8) check.Font=Enum.Font.GothamBlack
   cards[i]={button=b,container=inner,edge=edge,halo=halo,check=tick}
   paint(i)
  end
  local backW=math.min(102,mid*.16)
  local back,arr=button(p,"Kembali",margin,menuY,backW,headerH,options.back,false,headerH*.78)
  arr.Text="←" arr.Font=Enum.Font.GothamBlack
  f(p,margin+backW+22,menuY+13,4,headerH-26,0xB79F92,2)
  local tx=margin+backW+47
  typeLine(p,"Judul","Karakter",tx,menuY-4,mid-tx-(match and 121 or 23),headerH+5,77,navy,left)
  local timer
  if match then
   local chip=f(p,mid-118,menuY+5,114,headerH-9,navy,22)
   typeLine(chip,"Arena",R.Worlds[match.world].name,4,2,106,(headerH-9)*.42,22,0xFFFFFF)
   timer=typeLine(chip,"Waktu","",4,(headerH-9)*.39,106,(headerH-9)*.6,31,gold)
  end
  local function costume()
   if locked then return end
   if popup then close() return end
   popup=f(p,l,407,actionW,395,cream,36)
   U.stroke(popup,2,0xF4BA4B)
   typeLine(popup,"Heading","Kostum",25,9,actionW-105,55,40,navy,left)
   button(popup,"×",actionW-73,11,56,48,close,false,38)
   local function row(caption,items,active,y,callback)
    typeLine(popup,"Label",caption,25,y,actionW-50,34,25,navy,left)
    for j,label in items do
     local width=(actionW-56)/3
     local text=type(label)=="table" and label[4] or label
     button(popup,text,22+((j-1)%3)*(width+6),y+36+math.floor((j-1)/3)*53,width,45,function()
      if j==5 and items~=U.flames and not game.Players.LocalPlayer:GetAttribute("TinyVIP") then U.note("Khusus Royale Club") return end
      callback(j) update(id,true) costume()
     end,j~=active,20)
    end
   end
   row("Aksesori",R.Accessories,hat,67,function(j) hat=j end)
   row(match and "Efek tembakan" or "Efek",match and U.flames or R.Effects,match and fire or fx,214,function(j) if match then fire=j else fx=j end end)
   if options.store then button(popup,"Butik Royale",actionW-210,335,187,44,function() options.store(id) end,false,21) end
  end
  local outfit=button(p,"Kostum",l,820,actionW*.4,87,costume,true,41)
  local choose,caption
  choose,caption=button(p,"Pilih",l+actionW*.428,820,actionW*.572,87,function()
   if locked then return end
   close() locked=true
   if match then
    match.locked=true send("chooseSkin") caption.Text="Siap!" choose.Interactable=false outfit.Interactable=false
   else options.choose(id,hat,fx) end
  end,false,50)
  local gesture=tap(p,"Pose",centerX-rw*.22,205,rw*.44,382,function()
   if rig and not popup then rig.victory=workspace:GetServerTimeNow() U.accent(id,true) end
  end)
  gesture.ZIndex=1
  if locked then caption.Text="Siap!" end
  update(id,false) focus(cards[id].button)
  if options.customize then costume() options.customize=false end
  if match and not locked then send("previewSkin") end
  local elapsed=0
  frameLoop(p,function(dt)
   elapsed+=dt if elapsed<1/32 then return end
   local tm=workspace:GetServerTimeNow()
   if timer then timer.Text=math.max(0,math.ceil(match.stop-tm)).." dtk" end
   if rig.victory and tm-rig.victory>2.3 then rig.victory=nil end
   if not U.reduce then
    local target=rig.victory and 22 or 18
    camera.FieldOfView+=(target-camera.FieldOfView)*math.min(1,elapsed*12)
   end
   local yaw=U.reduce and -.15 or -.16+.14*math.sin(tm*1.56)-.53*math.max(0,1-(tm-birth)/.4)^2
   Puppet.pose(rig,CFrame.Angles(0,yaw,0),elapsed,tm,0,0,0,U.reduce)
   elapsed=0
  end)
 end)
end
Sunny.tap=tap
Sunny.text=typeLine
Sunny.screen=screen
Sunny.gradient=gradient
Sunny.portrait=portrait
return Sunny
