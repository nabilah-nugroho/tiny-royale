-- Tiny Royale enamel badges. Coordinates are on a 64-unit drawing board.
local A=require(game.ReplicatedStorage.Tiny.Art)
local I={}
local ink,cream=0x221321,0xFFE7B9
local function box(p,x,y,w,h,c,r,angle,edge)
 local b=Instance.new("Frame")
 b.Name="Art" b.AnchorPoint=Vector2.new(.5,.5) b.Size=UDim2.fromOffset(w,h)
 b.Position=UDim2.fromOffset(x,y) b.BorderSizePixel=0 b.BackgroundTransparency=c and 0 or 1
 b.BackgroundColor3=A.color(c or 0) b.Rotation=angle or 0
 if r then Instance.new("UICorner",b).CornerRadius=UDim.new(0,r) end
 if edge then local s=Instance.new("UIStroke",b) s.Thickness=edge s.Color=A.color(ink) end
 b.Parent=p return b
end
local function shade(b,top,bot)
 local g=Instance.new("UIGradient",b)
 b.BackgroundColor3=Color3.new(1,1,1)
 g.Rotation=90 g.Color=ColorSequence.new(A.color(top),A.color(bot))
end
local function board(p,x,y,size)
 local base=box(p,x,y,64,64)
 Instance.new("UIScale",base).Scale=size/64
 return base
end
function I.draw(p,name,x,y,size)
 local a=board(p,x,y,size) a.Name=name
 local function f(...) return box(a,...) end
 if name=="heart" then
  a.Rotation=-13
  local function heart(c,k,dy)
   f(32,35+dy,32*k,32*k,c,8,45)
   for _,i in {-1,1} do f(32+i*11*k,25+dy,31*k,31*k,c,18) end
  end
  heart(ink,1.13,1) heart(0xB40945,1,1) heart(0xFF275A,.935,-1)
  f(20,26,14,19,0xFF5681,12,-34)
  f(45,16,10,5,0xFFF4E8,5,39) f(50,21,3,3,0xFFF4E8,2)
 elseif name=="bolt" then
  a.Rotation=9
  for j,c in {ink,0x1568E1,0x12C6FF} do
   local k=j==1 and 4 or 0 local dy=j==3 and -2 or 1
   f(28,22+dy,18+k,34+k,c,4,20)
   f(33,31+dy,32+k,11+k,c,3,-6)
   f(34,44+dy,13+k,33+k,c,4,31)
  end
  f(35,13,3,14,0xB4FBFF,2,20)
 elseif name=="coin" then
  a.Rotation=39
  f(33,35,46,57,0xDB680F,25,0,3)
  f(30,31,43,55,0xFFDB36,24)
  f(30,31,30,43,0xF18C0D,20)
  f(31,32,23,36,0xFFBA17,19)
  f(20,15,12,4,cream,3,-42)
  f(41,50,10,3,cream,2,-40)
 elseif name=="shop" then
  f(32,37,47,38,0xFFF2D6,5,0,3)
  f(32,40,34,22,0x47CFF5,2)
  f(27,42,4,17,0xB9F8FF,2,42)
  f(32,55,51,7,0xCA5934,2,0,2)
  f(32,19,55,24,0xE31A44,6,0,3)
  for i=-2,2 do f(32+i*10.5,21,10.8,24,i%2==0 and 0xFA3255 or 0xFFFFE9,4,i*-3) end
  f(32,10,47,4,cream,2).BackgroundTransparency=.64
 elseif name=="cup" then
  for _,i in {-1,1} do f(32+i*17,25,20,22,0xFF9914,9,0,3) f(32+i*17,25,11,12,ink,6) end
  f(32,44,10,18,0xFFC326,2,0,3)
  f(32,54,31,8,0xFFB01C,3,0,3)
  f(32,26,35,35,0xFF9014,15,0,3)
  f(30,24,26,31,0xFFCF20,12)
  f(32,10,43,10,0xFFCB22,3,0,3)
  f(22,25,4,13,cream,3)
 elseif name=="gift" then
  for _,i in {-1,1} do f(32+10*i,15,22,14,0xFFCF2E,7,-27*i,3) end
  f(32,40,46,37,0xCF1641,4,0,3)
  f(32,25,53,16,0xF52D56,4,0,3)
  f(32,38,11,40,0xFFCB2C,2) f(32,24,13,12,0xFFE660,2)
 elseif name=="crown" then
  for i=-1,1 do f(32+16*i,31,15,34-(math.abs(i)*6),0xFFAB0F,3,-i*25,3) end
  f(32,38,43,22,0xFFCA24,6)
  f(32,48,43,11,0xFF8D12,6,0,3)
  f(32,32,9,9,0xFFF4B9,2,45)
 else
  local function mark(c,dy)
   local function stroke(x0,y0,w,h,angle)
    f(x0,y0+dy,w,h,c,2,angle)
   end
   if name=="gear" then
    for j=0,3 do stroke(32,32,42,8,j*45) end
    f(32,32+dy,33,33,c,19)
    f(32,32+dy,15,15,0x694030,9)
   elseif name=="list" then
    for j=-1,1 do stroke(18,32+j*12,7,7) stroke(37,32+j*12,22,7) end
   elseif name=="close" then
    stroke(32,32,37,9,45) stroke(32,32,37,9,-45)
   elseif name=="check" then
    stroke(23,37,19,8,43) stroke(38,32,34,8,-45)
   elseif name=="play" then
    for j=0,8 do stroke(22+j*3,32,5,34-j*3.6) end
   elseif name=="back" or name=="next" then
    local i=name=="next" and 1 or -1
    stroke(32,25,26,8,i*40) stroke(32,39,26,8,-i*40)
   end
  end
  mark(0x412323,2.7) mark(cream,0)
 end
 return a
end
function I.cap(p,x,y,size,kind)
 local base=board(p,x,y,size) base.Name="ButtonCap"
 local foot=box(base,32,35,61,55,0x552A1F,24,0,2.8)
 shade(foot,0xDC9559,0x572416)
 local top=box(base,32,29,61,54,0x764631,24,0,2.2)
 shade(top,0xB36F44,0x63403C)
 local rim=box(base,32,29,58,51,nil,23)
 local edge=Instance.new("UIStroke",rim) edge.Color=A.color(0xF5C389) edge.Thickness=1.1 edge.Transparency=.25
 if kind then I.draw(base,kind,32,28,59) end
 return base
end
return I
