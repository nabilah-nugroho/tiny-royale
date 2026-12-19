local RS=game.ReplicatedStorage:WaitForChild("Tiny")
local C=require(RS.Collection)
local R=require(RS.Rules)
local Market=game:GetService("MarketplaceService")
local Players=game:GetService("Players")
local Studio=game:GetService("RunService"):IsStudio()
local Store={}
local db
local memory={}
local function ledger(previous)
 local a=previous or {gems=0,receipts={},owned={},milestone=0,day=0,seq=0}
 return a
end
-- Receipt marker and credit commit in one update on the same player key.
function Store.apply(previous,op,id)
 local a=ledger(previous)
 if op=="receipt" then
  if not a.receipts[id] then a.receipts[id]=true a.gems+=100 end
 elseif op=="spend" then
  local item=C.items[id]
  if item and item.gems and not a.owned[tostring(id)] and a.gems>=item.gems then
   a.gems-=item.gems a.owned[tostring(id)]=true
  end
 elseif op=="milestone" and id>a.milestone then
  a.gems+=5*(id-a.milestone) a.milestone=id
 elseif op=="daily" and id>a.day then
  a.gems+=5 a.day=id
 end
 a.seq+=1
 return a
end
local function update(uid,op,id)
 local key="u"..uid
 if Studio then
  memory[key]=Store.apply(memory[key],op,id)
  return memory[key]
 end
 local ok,record=pcall(function()
  db=db or game:GetService("DataStoreService"):GetDataStore("TinyRoyale_CosmeticWallet_v1")
  return db:UpdateAsync(key,function(old)
   return Store.apply(old,op,id),{uid}
  end)
 end)
 if ok then return record end
 warn("Royale wallet save pending",uid)
end
function Store.bind(profiles,ready,changed,inside,remote,profile,notify)
 local function publish(p)
  local a=profiles[p] if not a then return end
  local look=C.look(a,p)
  p:SetAttribute("TRStyle",game:GetService("HttpService"):JSONEncode(look))
  profile(p)
 end
 local function sync(p,record)
  local a=profiles[p] if not a or not record or (a.seq or 0)>record.seq then return end
  a.gems=record.gems a.seq=record.seq a.walletReady=true a.clubDay=record.day
  for i in record.owned do a.owned[i]=true end
  publish(p)
 end
 function Store.milestone(p)
  local a=profiles[p]
  if not a or ready[p]~=true then return end
  local rec=update(p.UserId,"milestone",a.passClaim)
  if rec then sync(p,rec) else notify(p,"Dompet Gems belum tersambung. Coba lagi.") end
 end
 function Store.enter(p)
  local a=profiles[p]
  if not a then return end
  publish(p)
  task.spawn(Store.milestone,p)
  task.spawn(function()
   for i,item in C.items do
    if item.pass and item.pass>0 then
     if not profiles[p] then return end
     local ok,own=pcall(Market.UserOwnsGamePassAsync,Market,p.UserId,item.pass)
     if ok and own and profiles[p] then
      profiles[p].owned[tostring(i)]=true
      if i==9 then p:SetAttribute("TinyVIP",true) end
      publish(p)
     end
    end
   end
  end)
 end
 Market.ProcessReceipt=function(info)
  local retry=Enum.ProductPurchaseDecision.NotProcessedYet
  if info.ProductId~=C.items[17].product or not info.PurchaseId or not info.PlayerId then return retry end
  local record=update(info.PlayerId,"receipt",tostring(info.PurchaseId))
  if not record or not record.receipts[tostring(info.PurchaseId)] then return retry end
  local player=Players:GetPlayerByUserId(info.PlayerId)
  if player and profiles[player] and ready[player] then
   sync(player,record)
   remote:FireClient(player,"unlocked",17)
  end
  return Enum.ProductPurchaseDecision.PurchaseGranted
 end
 Market.PromptGamePassPurchaseFinished:Connect(function(p,id,bought)
  if not bought or not profiles[p] then return end
  for i,item in C.items do
   if item.pass==id and id>0 then
    for attempt=1,4 do
     local ok,owned=pcall(Market.UserOwnsGamePassAsync,Market,p.UserId,id)
     if not profiles[p] then return end
     if ok and owned then
      profiles[p].owned[tostring(i)]=true
      if i==9 then p:SetAttribute("TinyVIP",true) end
      publish(p) remote:FireClient(p,"unlocked",i) return
     end
     task.wait(attempt)
    end
    notify(p,"Menunggu verifikasi Roblox. Cek koleksi lagi nanti.")
   end
  end
 end)
 local busy={}
 function Store.request(p,op,i)
  local a=profiles[p]
  if not a or ready[p]~=true or inside[p] or busy[p] then return end
  local item=type(i)=="number" and C.items[i]
  local club=p:GetAttribute("TinyVIP")==true
  if op=="wallet" then
   busy[p]=true Store.milestone(p) busy[p]=nil return
  end
  if op=="clubGift" and club then
   local day=math.floor(os.time()/86400)
   if not a.walletReady or a.clubDay>=day then return end
   busy[p]=true local rec=update(p.UserId,"daily",day) busy[p]=nil
   if rec then sync(p,rec) notify(p,"Hadiah harian  •  5 Royale Gems") else notify(p,"Coba lagi nanti") end
   return
  end
  if (op=="saveStyle" or op=="loadStyle") and R.index(i,club and 3 or 1) then
   if op=="saveStyle" then
    a.presets[tostring(i)]={wear=C.clean(a.wear),skins=table.clone(a.skins),world=a.world,fx=a.fx,accessory=a.accessory}
   else
    local snap=a.presets[tostring(i)]
    if not snap then return end
    local clean=R.profile(snap)
    a.wear=C.clean(snap.wear) a.skins=clean.skins a.world=clean.world
    a.fx=(clean.fx~=5 or club) and clean.fx or 1
    a.accessory=(clean.accessory~=5 or club) and clean.accessory or 1
    p:SetAttribute("Exhibit",nil)
    p:SetAttribute("TRMini",a.world*100+a.skins[a.world]*10+a.accessory)
   end
   changed[p]=true publish(p) notify(p,"Preset "..i..(op=="saveStyle" and " disimpan" or " dipakai")) return
  end
  if not item then return end
  local owned=C.owns(i,a.owned,club,p:GetAttribute("TRTier"))
  if op=="wear" and owned and item.kind~="club" then
   local k=item.kind
   if a.wear[k]==i then a.wear[k]=nil
   else
    a.wear[k]=i
    if k=="skin" then
     a.world=math.ceil(item.actor/3) a.skins[a.world]=(item.actor-1)%3+1
     p:SetAttribute("Exhibit",nil)
     p:SetAttribute("TRMini",a.world*100+a.skins[a.world]*10+a.accessory)
    end
   end
   changed[p]=true publish(p) return
  end
  if op~="redeem" or owned then return end
  if item.coins then
   if a.coins<item.coins then notify(p,"Tiny Coins belum cukup") return end
   a.coins-=item.coins a.owned[tostring(i)]=true changed[p]=true publish(p)
  elseif item.gems and a.walletReady then
   if a.gems<item.gems then notify(p,"Royale Gems belum cukup") return end
   busy[p]=true local rec=update(p.UserId,"spend",i) busy[p]=nil
   if not rec or not rec.owned[tostring(i)] then notify(p,"Gems belum terpotong. Periksa dompet.") return end
   sync(p,rec)
  else return end
  remote:FireClient(p,"unlocked",i)
 end
end
return Store
