-- Per-client companion renderer. Form IDs and trick timestamps come from the server.
local players=game:GetService("Players")
local rs=game:GetService("ReplicatedStorage")
local me=players.LocalPlayer
local make=require(rs:WaitForChild("Detailed"))
local M=require(rs:WaitForChild("Course"))
local cf,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local ang=CFrame.Angles
local ink=rgb(23,31,64)
local mint=rgb(78,232,193)
local gold=rgb(255,200,76)
local white=rgb(255,250,231)
local C=require(rs:WaitForChild("Charms"))
local garden,friends=require(rs:WaitForChild("Garden"))()

return function(label,event,effect,menu)
 local gui=Instance.new("ScreenGui")
 gui.Name="PlazaHUD";gui.ResetOnSpawn=false;gui.Enabled=false
 gui.Parent=me:WaitForChild("PlayerGui")
 local village=require(rs.Village)(gui,event,menu)
 local lastCheer=0
 local folder=Instance.new("Folder",workspace)
 folder.Name="LobbyCompanions"
 local pets={}
 local lastLaunch=0
 local lastCharacter
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Include
 local function create(name,data)
  local model=make(folder,M,data[1],data[2])
  model.Name=name
  local scale=if data[10] then 1.21 else .84
  model:ScaleTo(scale)
  if data[9] then
   for _,o in model:GetChildren() do if o:IsA("BasePart") and o.Color.R>.2 then o.Color=o.Color:Lerp(gold,.75) end end
  end
  local pet=C.bind(model,data[1],(#name%7)*.6)
  pet.form=data[3];pet.style=data[8];pet.ride=data[10];pet.gold=data[9];pet.trickKind=data[8];pet.flying=data[14]
  return pet
 end
 local function camera(character)
  local human=character and character:FindFirstChildOfClass("Humanoid")
  local root=character and character:FindFirstChild("HumanoidRootPart")
  if not human or not root or root.Anchored then return end
  local cam=workspace.CurrentCamera
  if not cam then return end
  if character~=lastCharacter then
   cam.CameraSubject=human
   cam.CameraType=Enum.CameraType.Custom
   cam.FieldOfView=67
   cam.CFrame=CFrame.lookAt(root.Position+v(0,6.6,15),root.Position+v(0,.6,-1))
   lastCharacter=character
  end
 end
 local reduced=false
 local function sync(pack,touch,pad,lowMotion,muted,t,coins,open)
  reduced=lowMotion
  local own=pack[me.Name][11]
  gui.Enabled=own~=false
  village(own,t,coins,open)
  if not own then lastCharacter=nil end
  for name,p in pets do
   if not own or not pack[name] or not pack[name][11] or pack[name][11][3]~=p.form or pack[name][11][8]~=p.style or pack[name][11][10]~=p.ride or pack[name][11][9]~=p.gold or pack[name][11][14]~=p.flying then
    p.model:Destroy();pets[name]=nil
   end
  end
  if not own then return end
  for name,entry in pack do
   local data=entry[11]
   if data then
    if not pets[name] then pets[name]=create(name,data) end
    local p=pets[name];p.cheer=data[4];p.hug=data[7]
    if name==me.Name and p.cheer>lastCheer then lastCheer=p.cheer;effect("Pet",nil,true) end
   end
  end
  if own then camera(me.Character) end
 end
 local function render(dt)
  garden(gui.Enabled,workspace:GetServerTimeNow(),dt,reduced)
  if not gui.Enabled or not next(pets) then return end
  local now=workspace:GetServerTimeNow()
  local plaza=workspace:FindFirstChild("SunburstPlaza")
  if plaza then params.FilterDescendantsInstances={plaza} end
  for name,p in pets do
   local player=players:FindFirstChild(name)
   local char=player and player.Character
   local r=char and char:FindFirstChild("HumanoidRootPart")
   if not r or r.Anchored then p.model.Parent=nil;continue end
   p.model.Parent=folder
   local look=r.CFrame.LookVector*Vector3.new(1,0,1)
   if look.Magnitude<.01 then continue end
   local facing=CFrame.lookAt(r.Position,r.Position+look)
   if p.flying then p.model.Parent=nil;continue end
   if p.ride then
    p.pos=(facing*cf(0,-3.18,-.78)).Position
    C.animate(p,p.pos,facing.Rotation,math.min(1,r.AssemblyLinearVelocity.Magnitude/28),now,dt,reduced)
    continue
   end
   local scale=p.scale
   local hug=math.clamp((now-p.hug)/1.85,0,1)
   local close=math.min(1,math.sin(hug*math.pi)*2)
   local target=(facing*cf(3.35-1.42*close,0,1.1-.4*close)).Position
   if (target*Vector3.new(1,0,1)).Magnitude>54 then target=(facing*cf(-3.35,0,1.3)).Position end
   local floor=plaza and workspace:Raycast(v(target.X,150,target.Z),v(0,-10,0),params)
   local y=if floor then floor.Position.Y else 144.15
   target=v(target.X,y+2*scale+math.max(0,r.Position.Y-147.7)*.75,target.Z)
   if not p.pos or (target-p.pos).Magnitude>19 then p.pos=target end
   local delta=target-p.pos
   local speed=math.clamp((delta*v(1,0,1)).Magnitude/1.1,0,1)
   p.pos=p.pos:Lerp(target,1-math.exp(-11*dt))
   local idle=if name==me.Name then workspace.CurrentCamera.CFrame.Position-p.pos else r.Position-p.pos
   idle*=v(1,0,1)
   local direction=if speed<.13 and idle.Magnitude>.01 then idle else look
   if close>.15 then direction=(r.Position-p.pos)*v(1,0,1)
   elseif not p.hello or now-p.hello>10 then
    local function greet(other)
     if not other.pos or other==p or (other.pos-p.pos).Magnitude>6 then return false end
     p.hello=now;p.friend=other
     other.hello=now;other.friend=p
     return true
    end
    for _,other in pets do if greet(other) then break end end
    if not p.hello or now-p.hello>10 then
     for _,other in friends do
      if other.pos then other.rig.pos=other.pos;if greet(other.rig) then break end end
     end
    end
   end
   if p.friend and p.hello and now-p.hello<1.2 then
    direction=(p.friend.pos-p.pos)*v(1,0,1)
   else p.friend=nil end
   if direction.Magnitude<.01 then direction=look end
   local desired=CFrame.lookAt(Vector3.zero,direction)
   p.turn=if p.turn then p.turn:Lerp(desired,1-math.exp(-9*dt)) else desired
   C.animate(p,p.pos,p.turn,speed,now,dt,reduced)
  end
 end
 return sync,render
end
