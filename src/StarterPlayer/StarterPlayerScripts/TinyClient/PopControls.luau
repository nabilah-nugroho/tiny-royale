-- Bind actions only during the round. Device changes never require a new match.
local UIS=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local RS=game:GetService("ReplicatedStorage"):WaitForChild("Tiny")
local Controller={}
local function clear(s)
 s.peek=0 s.peekSent=0 s.peekOffset=Vector3.zero
 s.fire=false s.zoom=false s.pending=nil s.touch=nil s.drag=Vector2.zero
 s.heldKey=false s.sprint=false
end
Controller.clear=clear
function Controller.stop(s)
 clear(s)
 if s.inputs then s.inputs:Destroy() s.inputs=nil end
 for _,link in ipairs(s.connections or {}) do link:Disconnect() end
 s.connections={}
end
function Controller.start(s,fn)
 clear(s)
 s.connections={}
 local context=Instance.new("InputContext")
 context.Name="TinyActions" context.Priority=2000 context.Sink=false
 context.Enabled=false context.Parent=RS s.inputs=context
 local function listen(event,cb)
  table.insert(s.connections,event:Connect(cb))
 end
 local function allowed()
  return not s.out and not s.waiting and not Gui.MenuIsOpen and not UIS:GetFocusedTextBox()
 end
 local function bind(name,keys,down,up)
  local action=Instance.new("InputAction")
  action.Name=name action.Type=Enum.InputActionType.Bool action.Parent=context
  for _,key in ipairs(keys) do
   local input=Instance.new("InputBinding")
   input.KeyCode=key input.Name=key.Name input.Parent=action
  end
  listen(action.Pressed,function() if allowed() then down() end end)
  if up then listen(action.Released,up) end
 end
 local K=Enum.KeyCode
 local function press()
  s.fire=true
  local tm=workspace:GetServerTimeNow()
  -- Remember a short press between render steps, but never queue shots through a refill.
  if tm>=s.info.starts and tm+.095>=s.nextFire and tm>=s.bag.refill then s.pending=tm+.16 end
 end
 bind("Pop",{K.MouseLeftButton,K.F,K.ButtonR2},function()
  s.heldKey=true press()
 end,function() s.heldKey=false s.fire=s.touch~=nil end)
 bind("Focus",{K.MouseRightButton,K.Z,K.ButtonL2},function() s.zoom=true end,function() s.zoom=false end)
 bind("Sprint",{K.LeftShift,K.RightShift,K.ButtonL3},function() s.sprint=true end,function() s.sprint=false end)
 bind("Reload",{K.R,K.ButtonX},fn.reload)
 local function sideKey(side,normal)
  return function()
   if s.zoom and not s.riding then s.peek=side else normal() end
  end,function() if s.peek==side then s.peek=0 end end
 end
 bind("Ride",{K.E,K.ButtonR1},sideKey(1,fn.ride))
 bind("LeftBumper",{K.ButtonL1},sideKey(-1,function() end))
 bind("View",{K.V,K.DPadUp},fn.view)
 bind("Slide",{K.C,K.ButtonB},fn.slide)
 bind("Swap",{K.Q},sideKey(-1,fn.change))
 bind("PadSwap",{K.ButtonY},fn.change)
 bind("Slot1",{K.One},function() fn.slot(1) end)
 bind("Slot2",{K.Two},function() fn.slot(2) end)
 bind("ToggleHUD",{K.H,K.DPadLeft},fn.compact)
 bind("Leave",{K.M,K.DPadDown},fn.exit)
 -- Keep the original contact even when it drifts off the button or a second thumb moves.
 listen(s.pop.InputBegan,function(o)
  if o.UserInputType~=Enum.UserInputType.Touch or s.touch or not allowed() then return end
  s.touch=o s.lastPoint=o.Position press()
 end)
 listen(UIS.TouchMoved,function(o)
  if o~=s.touch then return end
  local delta=o.Position-s.lastPoint s.lastPoint=o.Position
  s.drag+=Vector2.new(delta.X,delta.Y)
 end)
 listen(UIS.TouchEnded,function(o)
  if o==s.touch then s.touch=nil s.fire=s.heldKey end
 end)
 local function cancel()
  if (s.peekSent or 0)~=0 then s.call("peek",0) end
  clear(s)
 end
 listen(Gui.MenuOpened,cancel)
 listen(UIS.TextBoxFocused,cancel)
 listen(UIS.WindowFocusReleased,cancel)
 listen(UIS.GamepadDisconnected,cancel)
 listen(UIS:GetPropertyChangedSignal("PreferredInput"),function()
  if UIS.PreferredInput~=Enum.PreferredInput.Touch and s.touch then cancel() end
  fn.layout(s)
 end)
 context.Enabled=true
end
function Controller.drag(s,cam)
 if s.touch and (s.touch.UserInputState==Enum.UserInputState.End or s.touch.UserInputState==Enum.UserInputState.Cancel) then
  s.touch=nil s.fire=s.heldKey
 end
 if s.drag.Magnitude==0 then return end
 local pitch,yaw=cam.CFrame:ToOrientation()
 local sensitivity=(s.zoom and 1.50 or 2.32)/math.max(1,cam.ViewportSize.Y)
 pitch=math.clamp(pitch-s.drag.Y*sensitivity,-1.38,1.38)
 cam.CFrame=CFrame.new(cam.CFrame.Position)*CFrame.fromOrientation(pitch,yaw-s.drag.X*sensitivity,0)
 s.drag=Vector2.zero
end
return Controller
