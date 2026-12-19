-- Local animation controller for our custom, anchored miniatures. Store rest poses once.
local cf,rot= CFrame.new,CFrame.Angles
local v=Vector3.new
local abs,sin,cos=math.abs,math.sin,math.cos
local P={}
local shared=game.ReplicatedStorage:WaitForChild("Tiny")
local R=require(shared.Rules)
local A=require(shared.Art)
-- Rhythm, spring, sway, tilt, spin, left/right reach, victory lean and raised foot.
local moves={
 {4.9,.34,.05,.04,0,1,1,.02,1},
 {3.1,.08,.2,.16,-1,1,.17,.29,-1},
 {2.4,.14,.1,.08,0,.79,.79,-.08,0},
 {5.1,.17,.11,.09,1,.1,1,-.25,1},
 {4,.08,.13,.19,-1,.34,.76,.18,-1},
 {6.8,.13,.19,.04,0,1,.5,-.24,-1},
 {3.8,.17,.15,.1,1,1,.12,.25,1},
 {3.6,.06,.04,.18,0,.42,.42,.03,0},
 {2.9,.15,.04,.05,0,.05,.87,.13,0},
 {4.6,.4,.09,.11,1,.64,1,-.14,1},
 {2.6,.16,.18,.08,-1,.92,.48,.25,-1},
 {5.6,.29,.13,.07,0,.27,1,-.27,1}
}
function P.style(r,id,level)
 r.id=id r.level=level or 1
 local color=R.Cast[id][6]
 local k=r.scale
 local function loop(y,radius,thick,c)
  local p=shared.KedaiShapes.Rim:Clone()
  p.Size=v(thick*k,radius*k,radius*k)
  p.Color=A.color(c) p.Material=Enum.Material.Neon p.CastShadow=false
  p.CFrame=r.model:GetPivot()*cf(0,y*k,0)*rot(0,0,math.pi/2)
  p.Parent=r.model
 end
 if r.level>=2 then loop(.09,3.47,.057,color) end
 if r.level>=3 then loop(.12,3.9,.053,0xFFE880) end
 if r.level>=4 then
  r.sat={}
  for j=1,(r.level==5 and 4 or 2) do
   local p=A.ball(r.model,r.model:GetPivot(),.179*k,.28*k,.179*k,j%2==1 and color or 0xFFE180,"Mote")
   p.Material=Enum.Material.Neon p.CastShadow=false r.sat[j]=p
  end
 end
end
function P.rig(model)
 local rest=model:GetPivot()
 local rig={model=model,scale=model:GetScale(),parts={},step=0,speed=0,seed=math.random()*6}
 for _,p in model:GetChildren() do
  if p:IsA("BasePart") and p~=model.PrimaryPart then
   local c=rest:ToObjectSpace(p.CFrame)
   local name=p.Name
   local kind=(name=="FootR" or name=="FootL") and "foot" or (name=="ArmR" or name=="ArmL") and "arm"
   if kind or c.Y>1.34 or name=="Brow" or name=="Smile" or name=="Mouth" then
    table.insert(rig.parts,{part=p,c=c,kind=kind,sign=c.X>0 and 1 or -1,size=p.Size,alpha=p.Transparency})
   end
  end
 end
 return rig
end
function P.pose(r,base,dt,time,speed,vertical,turn,quiet)
 local damp=quiet and .27 or 1
 local tm=time+r.seed
 local amt=math.min(1,dt*13)
 r.speed+=(speed-r.speed)*amt
 local move=math.clamp(r.speed/9,0,1)
 local run=math.clamp((r.speed-11)/15,0,1)
 r.step+=dt*(8+math.min(12,r.speed*.42))*move
 local wave=sin(r.step)
 local bounce=math.abs(cos(r.step))
 local jump=math.clamp(abs(vertical)/16,0,1)
 if r.riding then move=0 run=0 end
 if vertical< -8 then r.fall=true elseif r.fall and abs(vertical)<4 then r.fall=false r.land=time end
 local land=math.clamp(1-(time-(r.land or 0))/.23,0,1)
 local pop=math.clamp(1-(time-(r.pop or 0))/.24,0,1)
 local hurt=math.clamp(1-(time-(r.hurt or 0))/.39,0,1)
 local joy=math.clamp(1-(time-(r.joy or 0))/.94,0,1)
 local cheer=sin(joy*math.pi)
 local idle=(1-move)*sin(tm*3.1)
 local roll=move*wave*.079+turn*.18+idle*.023-hurt*.24
 local k=r.scale
 local hop=k*(bounce*(.16+run*.184)*move+idle*.058+.394*cheer-land*.18+.07*jump)*damp
 local m=moves[r.id]
 local salute,twist=0,0
 if m then
  local beat=tm*m[1]
  local standing=(1-move)*(1-jump)*(r.riding and 0 or 1)
  local pulse=math.max(0,cos(beat*.5))^6*standing
  if r.victory then
   salute=math.clamp((time-r.victory)*2.3,0,1)
   local spin=math.clamp((time-r.victory)*1.48,0,1)
   twist=quiet and 0 or m[5]*math.pi*2*spin*spin*(3-2*spin)
   hop+=math.sin(spin*math.pi)*k*m[2]*2.4*damp
   roll+=m[8]*salute
  else
   salute=pulse*.63
  end
  hop+=k*m[2]*pulse*damp
  roll+=m[3]*sin(beat)*standing
  twist+=m[4]*sin(beat*.53)*standing*damp
 end
 local root=base*cf(0,hop,0)*rot(damp*(.11*move+.202*run-.223*pop-.22*hurt+.23*land),twist,roll*damp)
 r.model:PivotTo(root)
 if r.sat then
  for j,p in r.sat do
   local a=(quiet and 0 or time*1.8)+j*math.pi*2/#r.sat
   p.CFrame=root*cf(1.97*k*cos(a),(.41+.18*sin(3*a))*k,1.97*k*sin(a))*rot(0,a,.4)
  end
 end
 local neck=root*cf(0,1.55*k,0)*rot(damp*(idle*.083+.155*pop-.157*jump+land*.33),damp*(wave*move*.155+sin(tm*1.51)*.115-turn*.41),damp*(-roll*.46+.086*sin(tm*1.83)*(1-move)))*cf(0,-1.55*k,0)
 local blink=tm%3.63<.125 or (tm%7.26>3.88 and tm%7.26<3.98) or hurt>.59
 local open=salute>.48 or pop>.33 or jump>.35 or hurt>.23 or cheer>.25 or run>.47
 for _,t in ipairs(r.parts) do
  local p,c,i=t.part,t.c,t.sign
  if t.kind=="foot" then
   local z=wave*move*i
   local lift=math.max(0,-cos(r.step)*i)*move
   local rise=r.riding and .143 or lift*(.417+.291*run)+jump*(.177+.107*i)
   if m and r.victory and i==m[9] then rise+=salute*.37 end
   p.CFrame=base*rot(0,twist,0)*cf(0,rise*k+hop*(1-move*.62),k*(r.riding and .417 or z*(.46+.34*run)+jump*i*.23))*c*rot(-z*.58-.34*jump,0,-i*jump*.22)
  elseif t.kind=="arm" then
   local swing=r.riding and .87 or -i*wave*move
   local raised=math.max(jump, cheer*(r.wave and (i==1 and 1+.22*sin(tm*24) or .14) or 1))
   if m then raised=math.max(raised,salute*m[i==-1 and 6 or 7]) end
   if i==-1 then raised=math.max(raised,pop) end
   p.CFrame=root*cf(k*i*(.104*move+raised*.232),k*(.13*run+raised*.69+idle*.066),k*(swing*(.352+run*.152)+.111*run))*c*rot(-swing*1.04-.36*run,0,i*(raised*1.43+.18*move+idle*.09))
  else
   local q=neck*c
   if p.Name=="Eye" then
    local y=blink and .12 or 1-.17*run+.2*jump+.21*pop
    p.Size=v(t.size.X,t.size.Y*y,t.size.Z)
    q=q*rot(0,0,-i*hurt*.43)
   elseif p.Name=="Glint" then p.Transparency=blink and 1 or 0
   elseif p.Name=="Brow" then
    q=neck*cf(0,.056*idle+.094*jump+.071*pop-.055*run,.005)*c*rot(0,0,i*(run*.39+move*.11-hurt*.56))
   elseif p.Name=="Smile" then p.Transparency=open and 1 or 0
   elseif p.Name=="Mouth" then p.Transparency=open and 0 or 1
   end
   p.CFrame=q
  end
 end
 return root
end
return P
