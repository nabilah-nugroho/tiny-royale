local Tween=game:GetService("TweenService")
local Art=require(game.ReplicatedStorage:WaitForChild("Tiny"):WaitForChild("Art"))
local U={ink=0x231832,paper=0xF7F1FF,white=0xFFFAFF,gold=0xFFC448,mint=0xB693FA,red=0xC53B67,teal=0x60419F,muted=0x62536F,blue=0x6459C7,ice=0xD7C6F5}
local col=Art.color
local function node(class,parent,values)
 local a=Instance.new(class)
 for k,x in pairs(values or {}) do a[k]=x end
 a.Parent=parent return a
end
U.node=node
function U.tween(a,time,props,back)
 local x=Tween:Create(a,TweenInfo.new(time,back and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 x:Play() return x
end
function U.stroke(a,n,c)
 return node("UIStroke",a,{Color=col(c or U.ink),Thickness=n,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,LineJoinMode=Enum.LineJoinMode.Round})
end
function U.frame(parent,x,y,w,h,c,r,edge)
 local a=node("Frame",parent,{Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y),BackgroundTransparency=c and 0 or 1,BackgroundColor3=col(c or 0),BorderSizePixel=0})
 if r then node("UICorner",a,{CornerRadius=UDim.new(0,r)}) end
 if edge then U.stroke(a,edge) end
 if c==U.paper and w>=150 and h>=46 and r then U.glass(a)
 elseif not c and parent:GetAttribute("Twilight") then a:SetAttribute("Twilight",true) end
 return a
end
function U.text(parent,s,x,y,w,h,size,c,align,edge)
 if parent:GetAttribute("Twilight") then
  if not c or c==U.ink then c=U.white elseif c==U.teal or c==U.muted then c=0xE1CDFF end
  if size>=24 then edge=edge or 1.6 end
 end
 local a=node("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,
  Font=size>=26 and Enum.Font.FredokaOne or Enum.Font.GothamBlack,Text=tostring(s),TextSize=size,TextColor3=col(c or U.ink),TextXAlignment=align or Enum.TextXAlignment.Center,
  TextWrapped=false,TextScaled=true})
 node("UITextSizeConstraint",a,{MaxTextSize=size,MinTextSize=8})
 if edge then node("UIStroke",a,{Color=col(U.ink),Thickness=edge,LineJoinMode=Enum.LineJoinMode.Round}) end
 return a
end
function U.scale(a,n)
 return node("UIScale",a,{Scale=n or 1})
end
-- Client-only voices. Trim the initial silence and cap overlapping tails.
local service=game:GetService("SoundService")
local output=node("AudioDeviceOutput",service,{Name="TinyMix"})
local sounds={}
local rng=Random.new()
local function bank(name,id,count,start)
 local b={cursor=0,offset=start or 0}
 sounds[name]=b
 for i=1,count do
  local a=node("AudioPlayer",output,{Name=name..i,Asset="rbxassetid://"..id})
  node("Wire",a,{SourceInstance=a,TargetInstance=output})
  b[i]=a
 end
end
bank("plasma",120123486243270,3)
bank("thump",132504023010884,3)
bank("button",88442833509532,2)
bank("snap",132948338000932,3)
bank("bounce",109359226723492,3,.029)
bank("drop",121434237134952,3,.058)
bank("swish",9126046540,2,.069)
bank("clear",99980076888596,1)
U.assist=true U.music=true
local loops={}
local function loop(name,id)
 local a=node("AudioPlayer",output,{Name=name,Asset="rbxassetid://"..id,Looping=true,Volume=0})
 node("Wire",a,{SourceInstance=a,TargetInstance=output})
 loops[name]=a
end
loop("Kedai",82153344295956)
loop("Kebun",9112831284)
loop("Tetes",9120590261)
loop("Warung",9119445699)
loop("Pagi",9112835068)
local ambience={"Kebun","Tetes","Warung","Pagi"}
local activeWorld=0
local plazaBed
function U.plazaBed(bed)
 if plazaBed==bed then return end plazaBed=bed U.scene()
end
function U.scene(world)
 activeWorld=world or activeWorld
 local bed=ambience[activeWorld] or plazaBed or "Kebun"
 for name,a in loops do
  local volume=if U.quietSound or not U.music then 0 elseif name=="Kedai" then (activeWorld==0 and .16 or .078) elseif name==bed then (activeWorld==3 and .04 or .068) else 0
  if volume>0 and not a.IsPlaying then a:Play() end
  local tween=U.tween(a,volume==0 and .42 or 1.3,{Volume=volume})
  if volume==0 then tween.Completed:Once(function(state)
   if state==Enum.PlaybackState.Completed and a.Volume<.001 then a:Stop() end
  end) end
 end
end
local generation=0
function U.sound(on)
 U.quietSound=not on U.scene()
 if on then return end
 generation+=1
 for _,pool in pairs(sounds) do
  for _,p in ipairs(pool) do p:Stop() end
 end
end
local function voice(name,pitch,gain)
 if U.quietSound then return end
 local pool=sounds[name]
 pool.cursor=pool.cursor%#pool+1
 local a=pool[pool.cursor]
 if not a.IsReady then return end
 if a.IsPlaying then a:Stop() end
 a.PlaybackSpeed=pitch a.Volume=gain a.TimePosition=pool.offset
 a:Play()
end
local function after(t,name,pitch,gain)
 local stamp=generation
 task.delay(t,function() if generation==stamp then voice(name,pitch,gain) end end)
end
function U.cue(speed,vol)
 voice("button",(speed or 1)*rng:NextNumber(.77,.82),(vol or .16)*2.15)
end
local cast=require(game.ReplicatedStorage.Tiny.Rules).Cast
function U.accent(id,win)
 local c=cast[id] if not c or U.quietSound then return end
 voice(c[9],c[8],.18)
 after(.092,c[7],c[8]*1.25,.16)
 if win then after(.21,"clear",c[8]*1.14,.24) end
end
function U.walk(r,t,speed,grounded)
 local c=cast[r.id]
 if not c or not grounded or speed<3 or t<(r.nextStep or 0) or U.quietSound then return end
 r.nextStep=t+math.clamp(5.8/speed,.19,.42)
 r.left=not r.left
 voice(c[7],c[8]*(r.left and 1 or 1.078),math.clamp(speed/340,.031,.078))
end
function U.sfx(kind,index,world)
 if U.quietSound then return end
 local variation=rng:NextNumber(.961,1.039)
 if kind=="cast" then
  local tone=({.92,1.19,.729})[index]*({1,1.12,.93,1.04})[world]*variation
  voice("thump",tone*1.35,index==2 and .204 or .31)
  voice("plasma",tone*1.49,index==2 and .29 or .425)
  voice("snap",tone*.97,.156)
  if world==2 then voice("drop",tone,.131) end
  if index==3 then voice("swish",1.73,.21) end
 elseif kind=="camera" then
  voice("swish",index and 1.87 or 1.34,.38)
  after(.108,"button",index and 1.45 or .92,.32)
 elseif kind=="hit" then
  voice("drop",1.21*2^(math.min(index-1,5)/12),.365)
  voice("button",1.54,.44)
 elseif kind=="ko" or kind=="win" then
  voice("drop",.72,.33)
  after(.061,"clear",kind=="win" and 1 or 1.27,.35)
 elseif kind=="empty" then
  voice("button",.695,.38) voice("swish",.805,.26)
 elseif kind=="ready" then
  voice("bounce",1.14,.33) after(.066,"drop",1.51,.246)
 elseif kind=="hurt" then
  voice("bounce",.636,.286)
 elseif kind=="slide" or kind=="ride" then
  voice("swish",kind=="ride" and 1.15 or 1.5,.36)
 elseif kind=="focus" then
  voice("button",.858,.324) voice("swish",2.41,.137)
 elseif kind=="jump" then
  voice("bounce",1.41*variation,.23)
 elseif kind=="pickup" then
  voice("drop",1.17,.317) after(.073,"drop",1.568,.241)
 end
end
U.icons=require(script.Parent:WaitForChild("Badges"))
function U.slashes(p,x,y,l,w,n,c,step)
 for j=0,n-1 do U.frame(p,x+j*step,y,w,l,c,2).Rotation=23 end
end
function U.cut(p,x,y,w,h,c)
 local a=U.frame(p,x,y,w,h)
 local inset=h*.41
 U.frame(a,inset,0,w-2*inset,h,c,3)
 for _,u in {inset,w-inset} do
  U.frame(a,u-h*.245,h*.041,h*.49,h*.918,c,5).Rotation=21
 end
 return a
end
function U.glass(a,bright)
 a:SetAttribute("Twilight",true)
 a.BackgroundColor3=col(0xFFFFFF)
 a.BackgroundTransparency=.09
 local e=a:FindFirstChildOfClass("UIStroke") or U.stroke(a,2)
 e.Color=col(bright and U.gold or 0xBE99E2) e.Thickness=bright and 3 or 1.7
 node("UIGradient",a,{Rotation=75,Color=ColorSequence.new(col(bright and 0xA76394 or 0x59436F),col(bright and 0x523166 or 0x291F43))})
 return a
end
function U.logo(parent,x,y,scale)
 local a=U.frame(parent,x,y,126,78) U.scale(a,scale)
 U.icons.draw(a,"crown",63,13,38)
 for i,s in {"TINY","Royale"} do
  local l=U.text(a,s,0,i==1 and 16 or 31,126,i==1 and 25 or 47,i==1 and 24 or 45,0xFFFFFF,nil,3)
  l.Font=Enum.Font.FredokaOne l.Rotation=-5
  node("UIGradient",l,{Rotation=90,Color=ColorSequence.new(col(0xFFFBB0),col(0xFF920A))})
 end
 return a
end
function U.sky(parent)
 local sky=U.frame(parent,-1400,-1100,4080,2920,0xFFFFFF)
 node("UIGradient",sky,{Rotation=38,Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,col(0x201B41)),ColorSequenceKeypoint.new(.38,col(0x3B3165)),ColorSequenceKeypoint.new(.57,col(0x935680)),ColorSequenceKeypoint.new(.68,col(0x3D2951)),ColorSequenceKeypoint.new(1,col(0x1E1936))})})
 for j=1,24 do
  local d=j%4==0 and 89 or 4+j%7
  local orb=U.frame(parent,((j*313)%1560)-130,(j*117)%730,d,d,j%2==0 and 0xEEC3FF or U.gold,d)
  orb.BackgroundTransparency=d>12 and .966 or .69
 end
end
function U.plan(p,i,x,y,d)
 local box=U.frame(p,x,y,d,d,0x2C2240,16)
 U.stroke(box,2.4,0xEEE4FF)
 local vp=U.map(box,i,1,1,d-2,d-2)
 for _,a in vp:GetDescendants() do
  if a:IsA("BasePart") and (a.Position.Y>43 or a.Transparency>=.95) then a:Destroy() end
 end
 vp.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,820,0),Vector3.zero,Vector3.new(0,0,-1))
 vp.CurrentCamera.FieldOfView=26.7
 U.frame(box,1,1,d-2,d-2,0x342046,14).BackgroundTransparency=.67
 return box
end
local function backdrop(p)
 local a=U.frame(p,0,0,1280,720) U.sky(a)
 local b=U.frame(a,0,0,1280,720) U.stage=b
 local floor=U.frame(b,742,488,370,68,0x211533,40)
 U.stroke(floor,3,0xDDA5FF)
 U.frame(floor,17,6,336,46,0x8B64AD,27)
 local vp=node("ViewportFrame",b,{Name="Mini",Position=UDim2.fromOffset(628,21),Size=UDim2.fromOffset(604,591),BackgroundTransparency=1,Ambient=col(0xEDD8DA),LightColor=col(0xFFF4D2),LightDirection=Vector3.new(1,-1,-.55)})
 vp.CurrentCamera=node("Camera",vp,{CFrame=CFrame.lookAt(Vector3.new(0,2.64,11.85),Vector3.new(0,2.04,0)),FieldOfView=31})
 U.hero=vp
 return a
end
function U.button(parent,s,x,y,w,h,c,cb,size)
 local a=node("TextButton",parent,{Text="",Name=s=="" and "Option" or s,AutoButtonColor=false,BackgroundColor3=col(c or U.gold),Position=UDim2.fromOffset(x+w/2,y+h/2),
  AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(w,h),BorderSizePixel=0})
 node("UICorner",a,{CornerRadius=UDim.new(0,math.min(16,h*.25))})
 U.stroke(a,2,c==U.gold and 0xFFE692 or 0xB599D8)
 local scale=U.scale(a)
 local label=U.text(a,s,8,1,w-16,h-2,size or 29,c==U.red and U.white or U.ink)
 local cap=({["×"]="close",["<"]="back",[">"]="next"})[s]
 if cap then a.BackgroundTransparency=1 a.UIStroke.Enabled=false label.Visible=false U.icons.cap(a,w/2,h/2,math.min(w,h),cap) end
 if not cap and c==U.paper then U.glass(a) label.TextColor3=col(U.white) elseif not cap then
  node("UIGradient",a,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,col(0xFFFFFF)),ColorSequenceKeypoint.new(.86,col(0xF5E6FA)),ColorSequenceKeypoint.new(.88,col(0xD6BCD9)),ColorSequenceKeypoint.new(1,col(0xC5A4D1))}),Rotation=90})
 end
 a.MouseButton1Down:Connect(function() if not U.reduce then U.tween(scale,.07,{Scale=.955}) end end)
 a.MouseButton1Up:Connect(function() U.tween(scale,.11,{Scale=1}) end)
 a.MouseEnter:Connect(function()
  if not U.reduce then U.tween(scale,.138,{Scale=1.045},true) end
 end)
 a.MouseLeave:Connect(function() U.tween(scale,.126,{Scale=1}) end)
 a.Activated:Connect(function()
  U.cue(1.43,.125)
  if cb then cb() end
 end)
 return a,label
end
local maps=game.ReplicatedStorage.Tiny:WaitForChild("MapViews")
function U.map(parent,i,x,y,w,h)
 local vp=node("ViewportFrame",parent,{Name="ArenaPreview",Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y),
 BackgroundColor3=col(0xA0E6F8),BorderSizePixel=0,Ambient=col(0xD3CED5),LightColor=col(0xFFF1CE),LightDirection=Vector3.new(.52,-.84,-.43)})
 node("UICorner",vp,{CornerRadius=UDim.new(0,13)})
 local obj=maps[tostring(i)]:Clone() obj.Parent=vp
 vp.CurrentCamera=node("Camera",vp,{CFrame=obj:GetAttribute("Shot"),FieldOfView=46})
 return vp
end
function U.view(parent,w,k,x,y,size,accessory)
 local vf=node("ViewportFrame",parent,{Size=UDim2.fromOffset(size,size),Position=UDim2.fromOffset(x,y),BackgroundTransparency=1,
  Ambient=col(0xC4ACCD),LightColor=col(0xFFF4D8),LightDirection=Vector3.new(.72,-1,-.65)})
 local camera=node("Camera",vf,{CFrame=CFrame.lookAt(Vector3.new(0,2.49,9.21),Vector3.new(0,2.014,0)),FieldOfView=28})
 vf.CurrentCamera=camera
 if accessory and accessory>1 then camera.CFrame=CFrame.lookAt(Vector3.new(0,3.03,10.6),Vector3.new(0,2.24,0)) end
 local avatar=Art.dress(Art.figure(vf,w,k),w,k,accessory) avatar:PivotTo(CFrame.Angles(0,-.18,0))
 return vf
end
-- Api Rasa. Shared vector artwork at menu and world scale.
U.flames={
 {0x686AD7,0x64DDFF,0xD7FFFF,"Es"},
 {0xFF9025,0xFFDC39,0xFFF9B1,"Madu"},
 {0x44B849,0xBAF637,0xF1FFB7,"Pandan"},
 {0xD22979,0xFF798C,0xFFE1E4,"Sirup"},
 {0x7738D4,0xD381FF,0xFAE0FF,"Ubi"},
 {0xD3371C,0xFF7E13,0xFFEA70,"Sambal"}}
function U.flame(p,i)
 local palette=U.flames[i]
 local art=U.frame(p,0,0,1,1) art.Size=UDim2.fromScale(1,1)
 local function shape(x,y,w,h,c,deg,alpha,r)
  local q=U.frame(art,0,0,1,1,c)
  q.Size=UDim2.fromScale(w/100,h/100) q.AnchorPoint=Vector2.new(.5,.5)
  q.Position=UDim2.fromScale(x/100,y/100) q.Rotation=deg or 0
  node("UICorner",q,{CornerRadius=UDim.new(r or .5,0)})
  q.BackgroundTransparency=alpha or 0
  return q
 end
 for j=1,3 do shape(50,60,70+j*9,64+j*9,palette[2],0,.88) end
 for j=1,3 do
  local c=palette[j]
  local k=({1,.81,.57})[j]
  local y=90-25*k
  shape(50,y,66*k,53*k,c)
  shape(51,y-18*k,38*k,38*k,c,45,0,.24)
  shape(49,y-32*k,18*k,37*k,c,-18,0,.38)
  shape(51,y-47*k,10*k,21*k,c,22)
  shape(27+4*j,y-5*k,15*k,42*k,c,-24)
  shape(72-3*j,y-9*k,13*k,38*k,c,22)
 end
 shape(46,66,17,26,0xFFFFF2,25,.15)
 shape(57,74,6,11,0xFFFFF2,28,.12)
 for _,pos in {{16,29},{81,21},{89,72}} do
  for _,rot in {0,90} do shape(pos[1],pos[2],3,13,palette[3],rot) end
 end
 return art
end
function U.spark(parent,id)
 local shades=U.flames[id]
 local root=U.frame(parent,0,0,1,1)
 root.Size=UDim2.fromScale(1,1) root.AnchorPoint=Vector2.new(.5,.5) root.Position=UDim2.fromScale(.5,.5)
 local function mark(x,y,w,h,c,a,t,r)
  local o=U.frame(root,0,0,1,1,c)
  o.Size=UDim2.fromScale(w,h) o.Position=UDim2.fromScale(x,y)
  o.AnchorPoint=Vector2.new(.5,.5) o.Rotation=a or 0 o.BackgroundTransparency=t or 0
  node("UICorner",o,{CornerRadius=UDim.new(r or .5,0)})
 end
 local light=0xFFFEF1
 for k=1,3 do local d=1.17-.19*k mark(.5,.5,d,d,shades[2],0,.82) end
 if id==1 or id==6 then
  for a=0,(id==6 and 135 or 90),(id==6 and 45 or 90) do
   mark(.5,.5,.19,.93,shades[2],a)
   mark(.5,.5,.075,.72,light,a)
  end
  mark(.5,.5,.36,.36,light,45,0,.1)
 elseif id==2 then
  mark(.5,.5,.72,.72,shades[3]) mark(.5,.5,.58,.58,shades[1])
  mark(.51,.48,.48,.48,shades[2]) mark(.38,.34,.19,.14,light,-28)
 elseif id==3 then
  for _,a in {0,90} do mark(.5,.5,.27,.86,shades[2],a,0,.18) end
  for _,a in {0,90} do mark(.5,.5,.13,.65,light,a,0,.15) end
 elseif id==4 then
  for k=7,1,-1 do local d=.38-k*.041 mark(.32+k*.082,.35+k*k*.011,d,d,shades[2],0,k*.077) end
  mark(.32,.35,.33,.33,light)
 else
  for k=0,13 do
   local theta=k*.52 local d=.4-k*.025
   mark(.5+math.cos(theta)*d,.5+math.sin(theta)*d,.18,.23,k>9 and shades[3] or shades[2],math.deg(theta))
  end
  mark(.5,.5,.29,.29,light)
 end
 return root
end
-- The caller supplies only a server-owned tier index.
function U.rankPin(gui,index,y,small)
 local tier=require(game.ReplicatedStorage.Tiny.Rules).Tiers[index] or RANK_RULE.Tiers[1]
 local w=small and 90 or 108
 local x=(gui.Size.X.Offset-w)/2
 local badge=U.frame(gui,x,y,w,small and 19 or 22,tier[3],10)
 badge.Name="RankPin"
 U.stroke(badge,1.25,0xFFDC87)
 local h=small and 19 or 22
 U.text(badge,"★",4,0,16,h,small and 12 or 15,U.gold)
 U.text(badge,tier[1],21,0,w-27,h,small and 12 or 14,U.white)
 return badge
end
function U.init()
 local pl=game.Players.LocalPlayer
 local screen=node("ScreenGui",pl:WaitForChild("PlayerGui"),{Name="TinyRoyale",ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets,ResetOnSpawn=false,DisplayOrder=12,
  ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 U.screen=screen U.scene(0)
 local root=U.frame(screen,0,0,1280,720)
 root.AnchorPoint=Vector2.new(.5,.5) root.Position=UDim2.fromScale(.5,.5)
 local scale=U.scale(root)
 local function resize()
  local s=screen.AbsoluteSize
  scale.Scale=math.max(.012,math.min(s.X/1280,s.Y/720))
 end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
 U.root=root U.fade=backdrop(root) U.content=U.frame(root,0,0,1280,720)
 U.notice=U.text(root,"",245,477,790,50,24,U.white,nil,3.5) U.notice.ZIndex=30
 local tip=U.text(screen,"Putar HP ke posisi mendatar untuk bermain",0,0,10,10,23,U.gold,nil,2)
 tip.AnchorPoint=Vector2.new(.5,.5) tip.Position=UDim2.fromScale(.5,.88) tip.Size=UDim2.fromScale(.94,.055)
 local function orient() tip.Visible=screen.AbsoluteSize.Y>screen.AbsoluteSize.X end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(orient) orient()
end
function U.note(s)
 U.notice.Text=s U.notice.TextTransparency=0
 local generation=(U.generation or 0)+1 U.generation=generation
 task.delay(2.4,function() if U.generation==generation then U.notice.Text="" end end)
end
function U.clear()
 U.content:ClearAllChildren() U.notice.Text="" U.fade.Visible=true
end
return U
