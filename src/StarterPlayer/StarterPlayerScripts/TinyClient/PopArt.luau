-- A little enamel-and-glass companion for each map. Local front is +Z.
local RS=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local A=require(RS:WaitForChild("Art"))
local Rules=require(RS:WaitForChild("Rules"))
local P={}
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local b,d=A.ball,A.disc
local cream,ink,gold=0xFFF1CD,0x322038,0xFFB541
local palettes={
 {0x28B49C,0x116462,0xFF6650},
 {0x43C4F1,0x254E9B,0xFF90BD},
 {0xF65033,0x9A2338,0xFFCB46},
 {0x93CA41,0x20755D,0xFF9548}
}
local function enamel(p)
 p.Reflectance=.11
 return p
end
local function gild(p)
 p.Material=Enum.Material.Metal p.Reflectance=.09
 return p
end
function P.toy(parent,w,id,firstPerson)
 local m=A.model(parent,"PopBuddy")
 local root=A.box(m,cf(),.1,.1,.1,ink,false,"Anchor")
 root.Transparency=1 m.PrimaryPart=root
 local c=palettes[w]
 local hue=Rules.Worlds[w].hues[id]
 -- A rounded, two-tone shell with a contrasting seam and polished trim.
 b(m,cf(0,-.068,.055),.85,.64,1.38,c[2])
 enamel(b(m,cf(0,-.025,.063),.88,.64,1.39,cream))
 enamel(b(m,cf(0,.067,.075),.91,.59,1.395,c[1]))
 local front=cf(0,.083,.53)*rot(math.pi*.5,0,0)
 d(m,front,.362,.193,c[2])
 gild(d(m,front*cf(0,.11,0),.345,.071,gold))
 -- Short capsule, twin jets or long-barrel precision launcher.
 local length=({.95,.79,1.48})[id]
 local function tube(x,z,r,l,tint)
  return enamel(d(m,cf(x,.081,z)*rot(math.pi/2,0,0),r,l,tint))
 end
 if id==2 then
  for _,side in {-1,1} do
   tube(side*.192,.755,.178,.46,c[2])
   gild(tube(side*.192,.961,.17,.095,gold))
   tube(side*.192,1.016,.111,.06,hue)
  end
 elseif id==3 then
  tube(0,1,.248,.96,c[2]).Material=Enum.Material.Metal
  tube(0,1.33,.312,.28,c[1])
  gild(tube(0,1.51,.31,.086,gold))
  tube(0,1.56,.215,.058,ink)
 else
  tube(0,.742,.324,.274,c[1])
  gild(tube(0,.903,.307,.08,gold))
 end
 b(m,cf(0,.081,length),id==2 and .09 or .377,.31,.19,hue,"LightSeed").Material=Enum.Material.Neon
 local fins=({0x76BB43,0x7FE7FF,0xFF6643,0xFFC643})[w]
 for _,side in {-1,1} do
  local anchor=cf(.38*side,.23,.32)*rot(0,0,-side*.68)
  if w==2 then enamel(b(m,anchor,.225,.226,.231,fins)).Transparency=.3
  else b(m,anchor,.131,w==1 and .48 or .32,w==3 and .38 or .19,fins) end
 end
 -- Gold-rimmed porcelain face, looking back at the player.
 local face=cf(0,.042,-.531)*rot(-1.36,0,0)
 d(m,face,.347,.139,c[2])
 gild(d(m,face*cf(0,.075,0),.322,.055,gold))
 enamel(b(m,face*cf(0,.092,0),.59,.166,.59,cream))
 for _,sign in {-1,1} do
  local eye=face*cf(.108*sign,.172,.018)
  b(m,eye,.047,.037,.083,ink,"Eye")
  b(m,eye*cf(.006,.018,-.018),.016,.01,.019,0xFFFFFF)
  b(m,face*cf(.176*sign,.164,-.04),.074,.02,.039,0xFF9273)
  A.link(m,face,v(0,.18,-.073),v(.039*sign,.18,-.048),.012,ink)
  local wing=cf(.378*sign,.09,.02)*rot(0,sign*.24,-sign*.47)
  enamel(b(m,wing,.23,.336,.748,c[3]))
  gild(b(m,wing*cf(.1*sign,.043,.032),.045,.088,.484,gold))
  for j=0,2 do
   b(m,wing*cf(.102*sign,-.066,-.181+j*.119),.04,.066,.061,hue,"Pip"..j).Material=Enum.Material.Neon
  end
 end
 -- A collectible miniature in a gold setting, unique to each of the 12 items.
 local socket=cf(0,.323,.084)
 d(m,socket,.229,.111,c[2])
 gild(d(m,socket*cf(0,.065,0),.217,.054,gold))
 local charm=A.item(m,w,id)
 charm:ScaleTo(w==1 and .349 or .396)
 charm:PivotTo(socket*cf(0,.182,0)*rot(.14,math.pi-.11,.054))
 local light=b(m,cf(0,.37,-.249),.192,.143,.199,hue,"Pearl")
 light.Material=Enum.Material.Neon
 enamel(b(m,cf(0,.377,-.249),.235,.181,.238,0xD6FFFF)).Transparency=.66
 b(m,cf(.051,.44,-.31),.053,.031,.047,0xFFFFFF)
 if firstPerson then
  -- Continuous enamel casing across the bottom edge of the first-person view.
  local function trim(z,r,h,color)
   local piece=d(m,cf(0,-.057,z)*rot(math.pi/2,0,0),r,h,color)
   piece.Material=Enum.Material.Metal
   return piece
  end
  trim(-1.91,.374,2.54,c[2])
  trim(-.749,.392,.174,ink)
  gild(trim(-.848,.391,.053,gold))
  trim(-1.076,.385,.37,c[1])
  trim(-1.29,.414,.082,ink)
  for i=1,4 do trim(-1.32-i*.092,.412,.04,c[1]) end
  for i=-1,1,2 do
   enamel(b(m,cf(i*.311,.083,-1.22),.214,.315,1.17,c[2]))
   gild(b(m,cf(i*.301,.202,-1.137),.093,.071,.814,gold))
  end
  local jewel=b(m,cf(0,.338,-1.089),.124,.054,.267,hue)
  jewel.Material=Enum.Material.Neon
 end
 for _,part in m:GetDescendants() do
  if part:IsA("BasePart") then part.CastShadow=false end
 end
 return m
end
return P
