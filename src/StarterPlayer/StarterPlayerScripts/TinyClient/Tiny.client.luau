local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local self=Players.LocalPlayer
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local Rules=require(Shared:WaitForChild("Rules"))
local U=require(script.Parent:WaitForChild("UI"))
local Menu=require(script.Parent:WaitForChild("Menu"))
local Battle=require(script.Parent:WaitForChild("Battle"))
local remote=Shared:WaitForChild("Play")
local Social=require(script.Parent:WaitForChild("Social"))
local Album=require(script.Parent:WaitForChild("Album"))
local playing=false
local controls
local function call(...) remote:FireServer(...) end
Menu.call=call
U.init()
local gui=game:GetService("StarterGui")
pcall(function()
 gui:SetCoreGuiEnabled(Enum.CoreGuiType.Health,false)
 gui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
 gui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
end)
pcall(function() self.PlayerGui.ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor end)
local function movement(on)
 Album.dismiss()
 Battle.stop()
 Social.stop()
 Social.controls=controls
 playing=on
 if controls then if on then controls:Enable() else controls:Disable() end end
 if not on then
  local cam=workspace.CurrentCamera
  cam.CameraType=Enum.CameraType.Scriptable
  Input.MouseIconEnabled=true Input.MouseBehavior=Enum.MouseBehavior.Default
  game:GetService("Lighting").FogColor=Color3.fromRGB(255,235,208)
 end
end
task.spawn(function()
 local module=self:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
 if module then
  local character=self.Character or self.CharacterAdded:Wait()
  character:WaitForChild("Humanoid",5)
  local ok,c=pcall(function() return require(module):GetControls() end)
  if ok and c then controls=c Social.controls=c if not playing then c:Disable() end end
 end
end)
movement(false)
Menu.draw("load")
local function surprise(sender)
 if not Menu.pref.pranks then return end
 local layer=U.frame(U.root,0,0,1280,720)
 layer.Name="Kejutan" layer.ZIndex=22
 local banner=U.frame(layer,405,143,470,50,0x17234D,19,2)
 U.text(banner,"Kejutan dari "..sender.."!",12,0,446,49,26,U.gold)
 if not U.reduce then
  for i=1,6 do
   local size=112+17*(i%3)
   local left=i<=3
   local side=left and -1 or 1
   local row=(i-1)%3
   local x=left and -size or 1280
   local vf=U.view(layer,(i-1)%4+1,(i-1)%3+1,x,145+row*136,size)
   vf.Rotation=side*27
   task.delay(row*.23,function()
    if not layer.Parent then return end
    U.tween(vf,.43,{Position=UDim2.fromOffset(left and 23 or 1257-size,145+row*136),Rotation=-side*16},true)
   end)
   task.delay(4.49,function()
    if layer.Parent then U.tween(vf,.39,{Position=UDim2.fromOffset(x,145+row*136)}) end
   end)
  end
 end
 task.delay(5,function() layer:Destroy() end)
end
remote.OnClientEvent:Connect(function(op,data)
 if op=="unlocked" then require(script.Parent.Boutique).unlock(Menu,data) return end
 if op=="surprise" then surprise(data) return end
 if op=="earned" then
  Menu.pref.coins=data.coins Menu.pref.level=data.level
  if data.item then table.insert(Menu.pref.book,data.item) Album.reveal(data.item)
  else U.note("+"..data.value.." koin") U.sfx("pickup") end
  return
 end
 if op=="profile" then
  Menu.received=true Menu.pref=Rules.profile(data) Battle.gear(Menu.pref)
  U.sound(Menu.pref.sound) U.reduce=Menu.pref.quiet
  if Menu.now=="load" and not Menu.entering then
   Menu.entering=true
   Menu.showStart(function()
    if Menu.now~="load" then return end
    task.spawn(function()
     while Menu.now=="load" do
      if self.Character and self.Character:FindFirstChild("HumanoidRootPart") then call("street") end
      task.wait(1.5)
     end
    end)
   end)
  end
  if Social.root then Social.refresh() end
  if not playing and Menu.now=="atelier" then Menu.draw("atelier") end
  if not playing and Menu.now=="album" then Menu.draw("album",Menu.mode) end
  if not playing and Menu.now=="home" then Menu.draw("home",1) end
 elseif op=="note" then U.note(data)
 elseif op=="home" then
  if data or Menu.now~="load" then movement(false) Menu.draw("home") end
 elseif op=="street" then
  movement(true) Social.start(Menu,call)
 elseif op=="friends" then
  movement(false) Menu.draw("play")
 elseif op=="room" then
  if not Social.wait then movement(true) end
  Social.waiting(data,Menu,call)
 elseif op=="pick" then
  movement(false) Menu.pick(data)
 elseif op=="round" then
  Menu.remove() movement(true) Battle.begin(data,call,function() if controls then controls:Disable() end end,Menu.pref)
 elseif op=="result" then
  movement(false) Menu.result=data Menu.draw("result")
  U.sfx(data.won and "win" or "hurt")
 else Battle.message(op,data) end
end)
Run:BindToRenderStep("TinyRoyaleFrame",Enum.RenderPriority.Camera.Value+2,function(dt)
 if Social.root then Social.render(dt) elseif playing then Battle.render(dt) else Menu.render(dt) end
end)
call("hello")
