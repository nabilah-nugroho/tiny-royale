local R=require(game.ReplicatedStorage.Tiny.Rules)
local A=require(game.ReplicatedStorage.Tiny.Art)
local D={}
local rng=Random.new()
function D.pick(weights,n)
 for i,w in weights do n-=w if n<=0 then return i end end
 error("Invalid weights")
end
local function roll(t) return D.pick(t,rng:NextInteger(1,10000)) end
function D.draw(w)
 local tier=roll(R.Odds)
 return {w=w,tier=tier,mutation=roll(R.MOdds),size=roll(R.SOdds),date=os.time(),
 id=game.HttpService:GenerateGUID(false),value=8+4*tier*tier}
end
function D.upgrade(a)
 local cost=R.Cost[a.level+1]
 if not cost or a.coins<cost then return false end
 a.coins-=cost a.level+=1 return true
end
function D.plant(r)
 r.seeds={}
 for i,pos in r.arena.spawns do
  local at=pos-Vector3.new(pos.X-r.arena.center.X,0,pos.Z-r.arena.center.Z).Unit*19
  local floor=workspace:Raycast(at+Vector3.yAxis*45,-Vector3.yAxis*60,r.params)
  if floor then
   local p=floor.Position+Vector3.yAxis*3.7
   local m=A.model(r.arena.root,"Benih"..i)
   local c=CFrame.new(p)
   local shell=A.ball(m,c,4.31,4.31,4.31,0x60FBE1)
   shell.CanQuery=true shell.Material=Enum.Material.Glass shell.Transparency=.78
   A.ball(m,c,2.44,2.88,2.45,0xFFF2B2)
   A.sprout(m,c*CFrame.new(0,1.39,0),1.8)
   for j=-1,1,2 do
    A.face(m,c*CFrame.Angles(0,j==1 and 0 or math.pi,0)*CFrame.new(0,0,1.112),.96)
   end
   A.disc(m,c*CFrame.new(0,-2.53,0),1.33,.98,0xBB643B)
   A.disc(m,c*CFrame.new(0,-2.04,0),1.55,.32,0xFFAB61)
   shell:SetAttribute("TinySeed",true)
   table.insert(r.seeds,{p=p,m=m})
  end
 end
end
function D.find(r,origin,dir,length)
 local result
 for _,s in r.seeds do
  if not s.used then
   local delta=s.p-origin local n=delta:Dot(dir)
   local d=(delta-dir*n).Magnitude
   if n>0 and d<2.16 then
    local edge=math.max(.02,n-math.sqrt(2.16^2-d^2))
    if edge<length then length=edge result=s end
   end
  end
 end
 return result,length
end
function D.take(r,s,pl)
 if s.used then return end
 local item=D.draw(r.world)
 if not r.credit(pl,item.value,item) then return end
 s.used=true s.m:Destroy()
end
function D.routes(r)
 local w=r.world r.routes={}
 local function site(x,y,z,title,k)
  local pos=r.arena.center+Vector3.new(x,y,z)
  local m=A.model(r.arena.root,k)
  local c=CFrame.new(pos)
  local b=A.disc(m,c,4.6,.16,k=="soap" and 0x997456 or 0x207E73)
  local g=Instance.new("BillboardGui",b)
  g.Size=UDim2.fromOffset(175,30) g.MaxDistance=95 g.StudsOffsetWorldSpace=Vector3.yAxis*5
  local l=Instance.new("TextLabel",g)
  l.BackgroundColor3=A.color(0x192442) l.Size=UDim2.fromScale(1,1)
  l.Text=title l.TextColor3=A.color(0xFFE167) l.Font=Enum.Font.FredokaOne l.TextSize=14
  Instance.new("UICorner",l).CornerRadius=UDim.new(0,12)
  if k=="food" then
   A.ball(m,c*CFrame.new(0,1.16,0),4.12,2.41,4.12,0xFFF9DE)
   A.ball(m,c*CFrame.new(0,2.3,0),2.19,.87,2.11,0xFFAD19)
  elseif k=="soap" then
   for j=1,6 do A.ball(m,c*CFrame.new(math.sin(j)*4,0,math.cos(j)*4),3.64,.31,2.82,0x997456) end
  elseif k=="nectar" then A.flower(m,c*CFrame.new(0,1.91,0),1.33,0xFFABE0)
  else for j=1,8 do A.ball(m,c*CFrame.new(4*math.sin(j*.785),.4,4*math.cos(j*.785)),.65,.82,.65,0xFFE27D) end end
  table.insert(r.routes,{m=m,p=pos,k=k})
 end
 if w==3 then site(-8,.24,25,"Antar ke kasir • +30","delivery") end
 for _,j in {-1,1} do
  if w==3 then site(j*94,18.64,97,"Curi nasi • sentuh","food")
  elseif w==2 then site(37*j,.21,15,"Slide untuk bersihkan","soap") site(102*j,.21,57,"Slide untuk bersihkan","soap")
  elseif w==1 then site(112*j,.26,0,"Panen nektar • +12","nectar") site(0,.26,112*j,"Panen nektar • +12","nectar")
  else for _,k in {-1,1} do site(j*67,.32,k*79,"Lewati dengan perahu","row") end end
 end
end
function D.touch(r,f,now)
 for _,a in r.routes do
  if a.used or (f.p-a.p).Magnitude>6.35 then continue end
  local k=a.k
  if k=="delivery" then
   if f.carry and now>=f.carry+1.1 then
    f.carry=nil r.credit(f.player,30)
    r.remote:FireClient(f.player,"route",{p=a.p,msg="Nasi diantar!"})
   end
   continue
  end
  if k=="food" then
   if f.carry then continue end
   f.carry=now
  elseif k=="row" and not f.riding then continue
  elseif k=="soap" and (now-f.slide>.72 or f.riding) then continue
  else r.credit(f.player,12) end
  a.used=true a.m:Destroy()
  r.remote:FireClient(f.player,"route",{p=a.p,msg=k=="food" and "Antar nasi ke kasir" or k=="soap" and "Bersih!" or k=="row" and "Lintasan selesai!" or "Nektar dipanen!"})
 end
end
return D
