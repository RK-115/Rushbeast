-- Pool decorative pieces. They have no collision or score impact.
local cf,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local palette={rgb(255,106,144),rgb(255,218,87),rgb(105,231,214),rgb(189,140,251)}
local make=require(script.Parent.Detailed)
local C=require(script.Parent.Charms)
-- Engine-provided cues, referenced in place. Swap paths for approved rbxassetid URLs when available.
local assets={
 Pickup={"volume_slider.ogg",.105,1.52},Smash={"impact_explosion_03.mp3",.105,1.65},
 Finish={"volume_slider.ogg",.23,1.12},Dash={"action_get_up.mp3",.23,1.46},
 Evolve={"impact_water.mp3",.17,1.74},Meteor={"action_jump.mp3",.19,1.21},
 Pet={"action_jump_land.mp3",.23,1.73},Lantern={"volume_slider.ogg",.22,1.36}
}
return function(world,M,ui,label)
 local pool={}
 local index=0
 local card=label("",.025,.48,.246,.18)
 card.Name="DiscoveryCard";card.Visible=false;card.BackgroundTransparency=.03;card.BackgroundColor3=rgb(49,39,85)
 local pad=card:FindFirstChildOfClass("UIPadding");pad.PaddingLeft=UDim.new(.41,0)
 local pic=Instance.new("ViewportFrame",card)
 pic.Position=UDim2.fromScale(-.73,-.17);pic.Size=UDim2.fromScale(.72,1.34)
 pic.BackgroundTransparency=1;pic.Ambient=rgb(228,223,246);pic.LightColor=rgb(255,248,225)
 local camera=Instance.new("Camera",pic);pic.CurrentCamera=camera
 camera.CFrame=CFrame.lookAt(v(0,.7,-10),v(0,.5,0));camera.FieldOfView=45
 local cardUntil,portrait=0,nil
 local muted=false
 local output
 local clips,stamps={},{}
 for key,asset in assets do

  output=output or Instance.new("AudioDeviceOutput",game:GetService("SoundService"))
  local player=Instance.new("AudioPlayer",output);player.Name="Bloom"..key
  player.Asset=if asset[1]:find("://",1,true) then asset[1] else "rbxasset://sounds/"..asset[1]
  player.Volume=asset[2]
  local wire=Instance.new("Wire",output);wire.SourceInstance=player;wire.TargetInstance=output
  clips[key]=player
 end
 local function effect(key,position,reduced,form,chain)
  local now=os.clock()
  local sound=clips[key]
  if not muted and sound and sound.IsReady and now-(stamps[key] or -2)>.12 then
   stamps[key]=now
   sound.PlaybackSpeed=assets[key][3]+(if key=="Pickup" then math.min(8,chain or 0)*.075 else 0)
   sound.TimePosition=0;sound:Play()
  end
  if form then
   if portrait then portrait:Destroy() end
   portrait=make(pic,M,form[1],form[2]);portrait:ScaleTo(.95)
   portrait:PivotTo(cf())
   card.Text="NEW FRIEND\n"..portrait.Name.."\n"..C.traits[form[1]].."   +20"
   card.TextColor3=rgb(255,233,163);card.Visible=true;cardUntil=now+2.55
  end
  if reduced or not position then return end
  local n=if key=="Pickup" then 5 elseif key=="Smash" then 13 elseif key=="Finish" then 36 else 21
  for i=1,n do
   index=index%56+1
   local item=pool[index]
   if not item then
    local p=Instance.new("Part")
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
    p.Name="Confetti";p.Parent=world
    item={part=p};pool[index]=item
   end
   local p=item.part
   p.Transparency=0;p.Color=if key=="Pickup" then palette[2] else palette[i%4+1]
   p.Size=if key=="Smash" then v(1.2,.9,.72) elseif key=="Pickup" then v(.27,.47,.27) else v(.45,1.22,.14)
   local a=i*math.pi*2/n
   item.start=now;item.origin=position;item.life=if n==5 then .32 else .82
   item.speed=v(math.cos(a)*(if n==5 then 5 else 15),7+i%6*3,math.sin(a)*(if n==5 then 5 else 15))
  end
 end
 local function render()
  local now=os.clock()
  if now>cardUntil then card.Visible=false end
  for i,item in pool do
   local t=now-item.start
   if t>item.life then
    if item.part.Transparency~=1 then item.part.Transparency=1 end
   else
    item.part.CFrame=cf(item.origin+item.speed*t-v(0,21*t*t,0))*CFrame.Angles(t*7,i+t*9,t*8)
    item.part.Transparency=(t/item.life)^2
   end
  end
 end
 return effect,render,function(value)
  if muted==value then return end
  muted=value
  if muted then for _,sound in clips do sound:Stop() end end
 end
end
