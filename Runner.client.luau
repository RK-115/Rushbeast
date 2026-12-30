local rs=game:GetService("ReplicatedStorage")
local M=require(rs:WaitForChild("Course"))
local event=rs:WaitForChild("Race")
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local Tour=require(rs:WaitForChild("Tour"))
local player=game.Players.LocalPlayer
local ui=Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
ui.Name="RushHUD"
ui.ResetOnSpawn=false
ui.Enabled=false
local input=game:GetService("UserInputService")
local gui=game:GetService("GuiService")
local touch,gamepad
local function device()
 touch=input.PreferredInput==Enum.PreferredInput.Touch
 gamepad=input.PreferredInput==Enum.PreferredInput.Gamepad
end
device()
input:GetPropertyChangedSignal("PreferredInput"):Connect(device)
local inLobby=false
local Pack=require(rs:WaitForChild("Pack"))
local movement
local function modeControls()
 if movement then
  if inLobby then movement:Enable() else movement:Disable() end
 end
 if input.TouchEnabled then gui.TouchControlsEnabled=inLobby end
end
task.spawn(function()
 local scripts=player:WaitForChild("PlayerScripts")
 local playerModule=scripts:WaitForChild("PlayerModule",8)
 if playerModule then
  local ok,controls=pcall(function() return require(playerModule):GetControls() end)
  if ok and controls then
   local character=player.Character or player.CharacterAdded:Wait()
   character:WaitForChild("Humanoid",10)
   movement=controls;modeControls()
  end
 end
 modeControls()
end)
local world=Instance.new("Folder",workspace)
world.Name="Rushbeast"
local cf,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local coal=rgb(24,28,51)
local gold=rgb(255,230,62)
local function part(f,size,color,glow,ball,parent)
 local o=Instance.new("Part")
 o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CanQuery=false;o.CastShadow=false
 if ball then o.Shape=Enum.PartType.Ball end
 o.Size=size;o.CFrame=f;o.Color=color
 o.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 o.Parent=parent or world
 return o
end
local function label(txt,x,y,w,h,button)
 local o=Instance.new(if button then "TextButton" else "TextLabel")
 o.Position=UDim2.fromScale(x,y);o.Size=UDim2.fromScale(w,h)
 o.BackgroundColor3=coal;o.BackgroundTransparency=.12
 o.TextColor3=Color3.new(1,1,1);o.Font=Enum.Font.GothamBold;o.TextScaled=true;o.Text=txt
 Instance.new("UICorner",o)
 local pad=Instance.new("UIPadding",o)
 pad.PaddingTop=UDim.new(.15,0);pad.PaddingBottom=UDim.new(.15,0)
 pad.PaddingLeft=UDim.new(.06,0);pad.PaddingRight=UDim.new(.06,0)
 o.Parent=ui
 return o
end
local hud=label("RUSHBEAST",.014,.014,.39,.066)
local stats=label("",.588,.014,.398,.066)
local tip=label("STEER   A / D     •     SHIFT   DASH",.25,.12,.5,.055)
local dash=label("DASH",.8,.78,.17,.1,true)
local power=label("POWER",.61,.78,.17,.1,true)
local jump=label("JUMP",.8,.65,.17,.1,true)
local stop=label("II",.91,.13,.07,.06,true)
local buttons={[dash]="dash",[power]="power",[jump]="jump",[stop]="stop"}
for b,k in buttons do b.Activated:Connect(function() event:FireServer(k) end) end
local home=label("ISLAND",.76,.13,.14,.06,true)
home.Activated:Connect(function() event:FireServer("home") end)
local lobby=label("LOBBY   L",.76,.203,.22,.068,true)
lobby.Name="Lobby"
lobby.BackgroundColor3=rgb(72,231,192)
lobby.TextColor3=coal
lobby.Activated:Connect(function() event:FireServer("lobby") end)
local playEffect,renderEffects,muteEffects=require(rs:WaitForChild("Celebrations"))(world,M,ui,label)
local particles=true
local function effect(key,position,low,...)
 playEffect(key,position,low or not particles,...)
end
local syncChase,flyPet,moveRival=require(rs:WaitForChild("Chase")).mount(world,M,part,effect)
local finish,finishKey=require(rs.FinishLine)(ui,part,event,effect)
local pit,pitKey,menu=require(rs:WaitForChild("PitStop"))(ui,label,event,part,effect)
local startIntro,showGuide=require(rs.Guide)(ui,part,event,menu,effect)
local Habitat=require(rs:WaitForChild("Habitat"))
local decorate,playHome=Habitat.mount(world,M,part)
local homeStyle=1
local themeButton=label("Theme",.828,.545,.157,.075,true)
themeButton.Name="HomeTheme";themeButton.Visible=false
themeButton.Activated:Connect(function() event:FireServer("theme",homeStyle%3+1) end)
local syncPets,renderPets=require(rs:WaitForChild("Companions"))(label,event,effect,menu)
local soundButton=label("SOUND",.83,.636,.15,.076,true)
soundButton.Name="Effects";soundButton.Visible=false
soundButton.Activated:Connect(function() event:FireServer("mute") end)
local dailyText=label("",.085,.745,.83,.063)
dailyText.TextColor3=gold;dailyText.Visible=false
local saveState=label("LOADING",.015,.13,.18,.05)
local collection=label("",.2,.64,.6,.1)
local banner=label("",.256,.181,.472,.05)
banner.TextColor3=gold
collection.Visible=false;banner.Visible=false
local showUntil=0
local bookOpen=false
local function flash(msg)
 banner.Text=msg;banner.Visible=true;showUntil=os.clock()+2
end
local shop={}
for i,item in M.trails do
 local button=label("",.18+.22*(i-1),.83,.2,.08,true)
 button.TextColor3=item[3];button.Visible=false
 button.Activated:Connect(function() event:FireServer("trail",i) end)
 shop[i]=button
end
local atHome=false
local axis=0
local held={}
local stick=0
local function direction()
 local x=0
 for _,a in held do x+=a end
 return if x~=0 then math.clamp(x,-1,1) else stick
end
local function steer(a)
 if axis~=a then axis=a;event:FireServer("axis",a) end
end
local function clearInput()
 table.clear(held);stick=0;steer(0)
end
local gearKeys={"Explorer","Collector","Sprinter"}
local gearInfo={"Standard","Pickup +2 | Dash +0.4s","Speed +3 | Pickup -1"}
local gearButtons={}
for i,key in gearKeys do
 local button=label("",.18+.22*(i-1),.92,.2,.072,true)
 button.Visible=false
 button.Activated:Connect(function() event:FireServer("gear",key) end)
 gearButtons[i]=button
end
local previous=label("< PREV",.02,.34,.15,.085,true)
local nextIsland=label("NEXT >",.83,.34,.15,.085,true)
local mine=label("MY ISLAND",.02,.46,.15,.085,true)
local eventBar=label("",.27,.825,.32,.067)
eventBar.TextColor3=gold
for _,o in {previous,nextIsland,mine,eventBar} do o.Visible=false end
previous.Activated:Connect(function() event:FireServer("visit",-1) end)
nextIsland.Activated:Connect(function() event:FireServer("visit",1) end)
mine.Activated:Connect(function() event:FireServer("visit",0) end)
local binds={DPadUp="home",Tab="home",H="home",A=-1,Left=-1,D=1,Right=1,LeftShift="dash",RightShift="dash",Space="jump",E="power",Q="stop",ButtonA="jump",ButtonX="dash",ButtonY="power",ButtonB="stop"}
input.InputBegan:Connect(function(t,blocked)
 if blocked and t.UserInputType==Enum.UserInputType.Keyboard then return end
 local key=t.KeyCode.Name
 if input:GetFocusedTextBox() then return end
 if finishKey(key) then return end
 if inLobby and (bookOpen or key=="I" or key=="J" or key=="B") and pitKey(key) then return end
 if not atHome and not inLobby and pitKey(key) then clearInput();return end
 if key=="M" then event:FireServer("mute");return end
 if key=="L" or key=="DPadDown" then
  event:FireServer(if inLobby then "resumeRace" else "lobby");return
 end
 if inLobby then
  if key=="E" or key=="ButtonY" then event:FireServer("cheer") end
  if key=="G" or key=="DPadRight" then menu("Looks") end
  if key=="R" or key=="ButtonB" then event:FireServer("cuddle") end
  if key=="V" or key=="DPadLeft" then event:FireServer("ride") end
  if key=="F" or key=="ButtonX" then event:FireServer("pet") end
  return
 end
 if atHome and (blocked or game:GetService("GuiService").SelectedObject~=nil) and key~="H" then return end
 if atHome and (key=="DPadLeft" or key=="DPadRight" or key=="Left" or key=="Right") then
  event:FireServer("visit",if key=="Left" or key=="DPadLeft" then -1 else 1);return
 end
 local k=binds[key]
 if atHome and k~="home" then return end
 if type(k)=="number" then held[key]=k;steer(direction()) elseif k then event:FireServer(k) end
end)
input.InputEnded:Connect(function(t)
 local key=t.KeyCode.Name
 if held[key] then held[key]=nil;steer(direction()) end
end)
input.InputChanged:Connect(function(t)
 if not inLobby and not atHome and t.KeyCode==Enum.KeyCode.Thumbstick1 then
  stick=if math.abs(t.Position.X)<.14 then 0 else math.round(t.Position.X*8)/8
  steer(direction())
 end
end)
input.GamepadDisconnected:Connect(clearInput)
local timer=label("--:--",.414,.014,.164,.066)
timer.Name="LapClock"
local function stamp(seconds)
 if not seconds or seconds<=0 then return "--:--" end
 local tenths=math.floor(seconds*10)
 return string.format("%02d:%02d.%d",math.floor(tenths/600),math.floor(tenths/10)%60,tenths%10)
end
local updateHUD=require(rs.RaceHUD).mount(ui,part,menu,event,dash,jump,power,tip,stop,hud,stats,timer,home,eventBar,banner)
local items={}
local starParts={}
local updateTrack,moveTrack=require(rs:WaitForChild("Tracks"))(world,M,part,items,starParts)
local function baseBeast(a,b)
 local model=Instance.new("Model",world)
 local col=M.colors[a] or rgb(142,140,215)
 local accent=M.colors[b] or gold
 local function bit(x,y,z,w,h,l,c,g)
  return part(cf(x,y,z),v(w,h,l),c,g,true,model)
 end
 model.PrimaryPart=bit(0,0,0,4,3.8,4,col)
 for _,x in {-1,1} do
  bit(x*1.3,1.6,0,.8,1.65,1,accent,true)
  bit(x*.8,.45,-1.7,.65,.85,.45,coal)
  bit(x*.8,.6,-1.93,.22,.24,.1,gold,true)
  bit(x*1.3,-1.4,.35,1.25,1.2,2,coal)
  if a>0 then bit(x*2,.4,.4,1+a*.6,1,2,accent,true).CFrame*=CFrame.Angles(0,0,x*.55) end
 end
 bit(0,0,2,1.3,1.3,1.7,accent,true)
 for i=1,b do bit(0,2,-2+i,1,1.4,1,accent,true) end
 model:ScaleTo(if b>0 then 2 elseif a>0 then 1.45 else 1)
 return model
end
local generate=require(rs:WaitForChild("Detailed"))
local function beast(a,b)
 local ok,model=pcall(generate,world,M,a,b)
 if ok and model and model.PrimaryPart then return model end
 warn("Fallback creature",a,b,model)
 return baseBeast(a,b)
end
local galleryCenter=cf(0,125,0)
local islands={}
for i=1,8 do
 local angle=i*math.pi/4
 local f=cf(math.cos(angle)*155,325+i*92,math.sin(angle)*155)
 islands[i]=f
 part(f*cf(0,-10,0),v(62,16,40),rgb(38,40,67))
 part(f*cf(0,-20,0),v(39,10,26),coal)
 part(f*cf(0,-27,0),v(18,6,13),M.colors[(i-1)%3+1],true)
end
for _,island in islands do
part(island*cf(0,-4,0),v(85,7,55),coal)
part(island*cf(0,-.4,0),v(86,1,56),rgb(255,224,174),false)
part(island*cf(0,.1,0),v(84,.6,54),rgb(33,48,74))
end
local showGallery=require(rs:WaitForChild("Gallery"))(world,M,part,label,beast,event)
local settings=require(rs:WaitForChild("Settings")).menu(ui,label,event)
local function ribbon(model,index)
 if index==0 then return end
 local root=model.PrimaryPart
 local t=Instance.new("Trail")
 for i=0,1 do
  local point=Instance.new("Attachment",root)
  point.Position=v((i-.5)*2,-.6,1.8)*model:GetScale()
  if i==0 then t.Attachment0=point else t.Attachment1=point end
 end
 t.Lifetime=.32;t.LightEmission=1;t.MinLength=.1;t.MaxLength=12
 t.Color=ColorSequence.new(M.trails[index][3],Color3.new(1,1,1))
 t.Transparency=NumberSequence.new(.15,1);t.WidthScale=NumberSequence.new(1,0)
 t.Parent=root
end
-- Stride in model space so the animation stays aligned with all three creature scales.
local poses={Foot=true,Toe=true,Paw=true,Pad=true,Tail=true,Ear=true}
local function rig(model)
 local root=model:GetPivot()
 local scale=model:GetScale()
 local result={}
 for _,o in model:GetChildren() do
  if o:IsA("BasePart") and poses[o.Name] then
   local p=root:ToObjectSpace(o.CFrame)
   table.insert(result,{o,math.sign(p.X),p.Position/scale,p.Rotation})
  end
 end
 return result
end
local function run(r,d,x,y,scale,low,dt)
 local f=M.frame(d,x,y+scale*2)
 if low then
  r.model:PivotTo(f)
  if not r.still then
   for _,piece in r.rig do piece[1].CFrame=f*cf(piece[3]*scale)*piece[4] end
  end
  r.still=true;return
 end
 r.still=false
 local goal=math.clamp((x-(r.prevX or x))/math.max(dt,.001)/45,-1,1)
 r.lean+= (goal-r.lean)*(1-math.exp(-11*dt))
 r.prevX=x
 local stride=math.sin(d*.39)
 local lift=math.clamp(y/4,0,1)
 local angle=if r.t[6]>0 then -.24 else -.05*math.cos(d*.78)
 local root=f*cf(0,.15*math.abs(stride)*scale,0)*CFrame.Angles(angle,-r.lean*.18,-r.lean*.17)
 if r.joy then
  local t=math.clamp((os.clock()-r.joy)/.72,0,1)
  if t==1 then r.joy=nil end
  local hop=math.sin(t*math.pi)
  root*=cf(0,.64*hop,0)*CFrame.Angles(-.12*hop,if r.t[24]>=4 then math.pi*2*t else 0,.19*math.sin(4*math.pi*t))
 end
 r.model:PivotTo(root)
 for _,piece in r.rig do
  local o,side=piece[1],piece[2]
  local pose=cf(piece[3]*scale)*piece[4]
  local step=stride*side
  if o.Name=="Foot" or o.Name=="Toe" then
   pose=cf(0,(.33*math.max(step,0)+lift*.36)*scale,step*.54*scale)*pose*CFrame.Angles(-step*.53,0,0)
  elseif o.Name=="Tail" then
   pose=CFrame.Angles(.08*stride,.23*math.sin(d*.23)+r.lean*.23,0)*pose
  elseif o.Name=="Ear" then
   pose*=CFrame.Angles(.15*math.abs(stride)+.18*lift,0,.1*step)
  else
   pose=cf(side*lift*.37*scale,.18*lift*scale,-.3*step*scale)*pose
  end
  o.CFrame=root*pose
 end
end
local racers={}
local pin={}
local journal=require(rs:WaitForChild("Journal"))(label,M,pin)
local reduced=false
local motion=label("MOTION",.83,.455,.15,.075,true)
motion.Visible=false
motion.Activated:Connect(function() event:FireServer("motion",not reduced) end)
local oldPrism
local oldHit,oldWorld,oldBadges=0,0,0
local priorVault=false
local sector=label("",.325,.913,.343,.056)
local meter=Instance.new("Frame",ui)
meter.BorderSizePixel=0;meter.BackgroundColor3=gold;meter.Position=UDim2.fromScale(.014,.081)
local latest=0
local retryPanel=require(rs:WaitForChild("RetryPanel"))(label,event)
local wasRestored=false
local priorKnown=nil
local previousA,previousB,lastDash,lastTrick=0,0,0,0
local wasShower=false
local lap=0
local paused=false
local island=require(rs.IslandUI)(ui,home,themeButton,soundButton,shop,gearButtons,previous,nextIsland,mine)

local function suspend()
 clearInput()
 if not atHome and not inLobby then event:FireServer("pause") end
end
input.WindowFocusReleased:Connect(suspend)
gui.MenuOpened:Connect(suspend)
input.TextBoxFocused:Connect(suspend)
event.OnClientEvent:Connect(function(pack,hits,e,chain,l,coins,cd,pd,pause,score,best,visiting,known,payout,growth,owned,mode,goals,retry,restored,gallery,sky,gear,currentGear,hostLeft,timing,tour)
 local social=pack[player.Name][11]~=false
 if lap==0 then ui.Enabled=not social end
 if social~=inLobby then
  clearInput()
  inLobby=social
  ui.Enabled=not social
  modeControls()
 end
 reduced=timing[6]
 particles=tour[20].effects
 muteEffects(timing[7])
 local guide=updateTrack(tour[1],l,tour[2],social or visiting,tour[3]>=Tour.worlds[tour[1]][6],tour[24],pack[player.Name][1])
 syncChase(tour,l,guide,pack,reduced)
 local result=finish(tour,l,gamepad,coins)
 local bonusProfile={expert=tour[42],training=tour[28],prism=tour[29],pet=tour[10],charm=tour[34],rebirths=tour[32]}
 local open=pit(tour,coins,mode,pause,visiting or result,touch,gamepad,score,e,stamp(tour[37]),known,social,goals) or result
 if oldPrism==false and tour[29] then flash("100%   •   PRISM + 1.5x CREDITS!") end
 oldPrism=tour[29]
 bookOpen=open
 if oldWorld~=tour[1] then
  if oldWorld~=0 then flash("WELCOME TO   "..string.upper(Tour.worlds[tour[1]][1])) end
  oldWorld=tour[1]
 end
 if tour[3]>oldHit then
  local info=Tour.worlds[tour[1]]
  local msg="CAUGHT "..string.upper(info[5]).."!   +"..math.floor(550*Tour.income(tour[1],tour[11],tour[10],tour[22],tour[26],bonusProfile)*Tour.combo(tour[40])).." CR"
  if tour[21]~=oldBadges then msg=if tour[21]==31 then "ALL FIVE CAUGHT!   PET HALO" else string.upper(info[5]).." STAR   /   FIRST WIN!" end
  if tour[3]==info[6] or tour[21]~=oldBadges then flash(msg);showUntil=os.clock()+1.18 end
 end
 oldHit=tour[3];oldBadges=tour[21]
 syncPets(pack,touch,gamepad,reduced,timing[7],tour,coins,open)
 lobby.Visible=false
 lobby.Text=if touch then "LOBBY" elseif gamepad then "LOBBY   DOWN" else "LOBBY    L"
 local guest=gallery~=nil and gallery[1]~=player.Name
 local owner=visiting and not guest
 local countText="0 / 9"
 local catalog=if gallery then gallery[3] else known
 soundButton.Visible=owner
 soundButton.Text=if timing[7] then "SOUND OFF" else "SOUND ON"
 motion.Visible=owner
 motion.Text=if reduced then 'MOTION  LOW' else 'MOTION  FULL'
 retryPanel(owner,mode,retry)
 journal(visiting,catalog)
 for i,b in gearButtons do
  b.Visible=owner and gear~=nil and mode~="PRACTICE"
  if b.Visible then
   local key=gearKeys[i]
   local selected=gear[1]==key
   local unlocked=i==1 or gear[i]
   local hint=if unlocked then gearInfo[i] else (if i==2 then "Finish 3 laps" else "Find 5 hybrids")
   b.TextColor3=if selected then gold elseif unlocked then Color3.new(1,1,1) else rgb(164,172,196)
   b.Text=(if selected then "NEXT: " else "")..key.."  /  "..hint
  end
 end
 local many=#game.Players:GetPlayers()>1
 previous.Visible=visiting and many;nextIsland.Visible=visiting and many;mine.Visible=guest
 if gallery and galleryCenter~=islands[gallery[2]] then
  galleryCenter=islands[gallery[2]]
 end
 local count=showGallery(gallery,galleryCenter,owner and mode~="PRACTICE")
 settings(owner,tour[20])
 decorate(gallery,galleryCenter)
 themeButton.Visible=owner
 if owner then
  homeStyle=gallery[5]
  themeButton.Text="Theme   ›\n"..Habitat.names[homeStyle]
 end
 if sky and not wasShower then effect("Meteor",nil,true) end
 wasShower=sky~=nil
 eventBar.Visible=not open and not visiting and sky~=nil
 if sky then
  eventBar.Text=if sky[1] then "METEORS IN "..sky[2].."s" elseif sky[6] then "TEAM WIN  +"..math.floor(25*Tour.rateFor(tour[32])).." CR" else "STARS  "..sky[3].."/"..sky[4].."   "..sky[2].."s"
 end
 for i,parts in starParts do
  local visible=sky and not sky[1] and not table.find(sky[5],i)
  for _,o in parts do o.Transparency=if visible then 0 else 1 end
 end
 if restored and not wasRestored then
  wasRestored=true
  lap=0;lastCoins=coins;showUntil=0
 end
 saveState.Visible=visiting
 saveState.Text=if mode=="PRACTICE" then "PRACTICE / NO SAVE" elseif mode=="STUDIO" then "TEST SESSION" else "SAVE ENABLED"
 dailyText.Visible=owner
 if visiting then dailyText.Text="DAILY +"..math.floor(35*Tour.rateFor(tour[32])).." EACH    "..goals end
 timer.Text=if visiting then "PB "..stamp(timing[2]) else stamp(timing[1])
 timer.TextColor3=if timing[5] and not visiting then rgb(255,154,100) else gold
 if atHome~=visiting or pause~=paused then clearInput() end
 atHome=visiting
 home.Text=(if visiting then "RACE" else "ISLAND")..(if touch then "" elseif gamepad then "  UP" else "  H")
 collection.Visible=visiting
 for i,b in shop do
  b.Visible=owner and mode~="PRACTICE"
  if visiting then
   local equipped=pack[player.Name][10]==i
   local text=if equipped then "ON" elseif owned[tostring(i)] then "EQUIP" else tostring(M.trails[i][2]).." CR"
   b.Text=M.trails[i][1].."  /  "..text
  end
 end
 for b in buttons do b.Visible=not visiting end
 if visiting then
  countText=tostring(count).." / 9"
  collection.Text="HYBRIDS   "..count.." / 9     •     BEST SCORE   "..(if gallery then gallery[4] else best)
 end
 if lap~=l then print("Lap",l); for _,o in items do o.Transparency=0 end;lap=l end
 for _,i in hits do
  if items[i] and items[i].Transparency==0 then
   if i>=300 and i<400 then flash("CORE   +8") end
   effect(if i>=200 and i<300 then "Smash" else "Pickup",items[i].Position,reduced,nil,chain)
  end
  if items[i] then items[i].Transparency=1 end
 end
 Pack.prepare(pack,tour,ui.Race.Lap.Rail,social or visiting or result)
 for name,r in racers do if not pack[name] then r.model:Destroy();racers[name]=nil end end
 for name,t in pack do
  local r=racers[name]
  if not r or r.t[4]~=t[4] or r.t[5]~=t[5] or r.t[10]~=t[10] or r.t[23]~=t[23] then
   if r then r.model:Destroy() end
   r={model=beast(t[4],t[5]),pos=v(t[1],t[2],t[3])}
   if t[23] then
    for _,obj in r.model:GetDescendants() do
     if obj:IsA("BasePart") and obj.Color.R+obj.Color.G+obj.Color.B>.62 then
      obj.Color=obj.Color:Lerp(rgb(255,195,46),.76);obj.Material=Enum.Material.Metal
     end
    end
   end
   r.rig=rig(r.model);r.lean=0
   ribbon(r.model,t[10])
   racers[name]=r
  end
  local size=if t[12]>=65 then 2 elseif t[12]>=16 then 1.45 else 1
  if t[15]>0 then size*=1.13 end
  if r.size~=size then r.model:ScaleTo(size);r.size=size end
  if (t[24] or 0)>(r.t and r.t[24] or 0) then r.joy=os.clock() end
  r.t=t
  Pack.label(r,name,t,tour[20].racerNames)
 end
 local t=pack[player.Name]
 if not t then return end
 local d,a,b=t[1],t[4],t[5]
 if (a~=previousA or b~=previousB) and a~=0 and not social and not visiting then
  local name=if b>0 then M.hybrids[a][b] else M.forms[a]
  flash(if b>0 then Tour.rarity(a,b).."  •  "..Tour.passives[b] else Tour.routes[a])
  local found=priorKnown and not priorKnown[name] and known[name]
  effect("Evolve",M.frame(d,t[2],4).Position,reduced,if found then {a,b} else nil)
 end
 if t[6]>0 and lastDash==0 then effect("Dash",nil,true) end
 if t[11] and t[11][4]>lastTrick then lastTrick=t[11][4];effect("Pet",nil,true) end
 previousA,previousB,priorKnown,lastDash=a,b,known,t[6]
 local w=Tour.worlds[tour[1]]
 local form=if b>0 then M.hybrids[a][b] else M.forms[a] or "Peb"
 sector.TextColor3=rgb(123,255,225);sector.Visible=false;meter.Visible=false
 meter.Size=UDim2.fromScale(.39*math.min(1,d/2520),.006)
 if e>latest and not reduced then hud.TextColor3=gold end
 latest=e
 hud.Text=if visiting then form.."     /     LEVEL  "..tour[8] else form.."   /   "..growth.." EN   /   "..score.." PTS"
 stats.Text="LAP "..l.."   "..math.floor(d/25.2).."%    "..coins.." CR"
 stats.TextColor3=gold
 paused=pause;stop.Text=if pause then "GO" else "II"
 dash.Text=if cd>0 then string.format("Dash %.1f",cd) else (if touch then "Dash" elseif gamepad then "Dash  X" else "Dash  ⇧")
 jump.Text=if touch then "Jump" elseif gamepad then "Jump  A" else "Jump  Space"
 power.Text=if a==0 then "POWER  /  GATE 1" elseif pd>0 then string.format("Wait %.1f",pd) else ({"ROAR","SURGE","PULL"})[a]..(if touch then "" elseif gamepad then "  Y" else "  E")
 local won=tour[3]>=w[6]
 
 local action=if d>2320 then "FINISH   /   +"..tour[7].." CR" else "CHAIN   x"..chain
 local accent=Color3.new(1,1,1)
 local hot=0
 if guide and guide.d-d<180 then
  local delta=guide.x-t[2]
  local dist=math.max(0,math.ceil(guide.d-d))
  local lined=math.abs(delta)<=9
  local atMark=dist<=(if guide.kind==2 then 25 elseif guide.kind==1 then 34 else 22)
  local move=if lined then "" elseif delta<0 then (if touch or gamepad then "< LEFT   " else "< A   ") else (if touch or gamepad then "RIGHT >   " else "D >   ")
  local key=if touch or not tour[20].hints then "" elseif gamepad then ({" X"," A",""})[guide.kind] else ({" SHIFT"," SPACE",""})[guide.kind]
  local what=if guide.kind==3 then (if lined then "BOOST" else "STEER") else Tour.actions[guide.kind]..key
  action=move..what..(if atMark then "  NOW!" else "  "..dist)
  accent=({rgb(255,154,124),gold,rgb(89,255,204)})[guide.kind]
  if atMark then hot=guide.kind end
 end
 if won and d>2379 and d<2458 then
  action=if math.abs(t[2])<=12 then "SKY VAULT   •   HOLD CENTER" elseif t[2]>0 then "BONUS   <   STEER LEFT" else "BONUS   STEER RIGHT   >"
  accent=gold
 end
 if tour[24] and not priorVault then
  effect("Finish",M.frame(2453,0,21).Position,reduced)
  flash("SKY VAULT    +"..math.floor(400*Tour.income(tour[1],tour[11],tour[10],tour[22],tour[26],bonusProfile)*Tour.combo(tour[40])).." CR")
 end
 priorVault=tour[24]
 if not guide or guide.d-d>=180 then
  action=if d>=2390 then "Finish    +"..tour[7].." cr" elseif tour[5]>0 then "Super rush!" else ""
 end
 if won and d>2379 and d<2458 then action=if math.abs(t[2])<=12 then "Hold the middle!" elseif t[2]>0 then "‹  Left for bonus" else "Right for bonus  ›" end
 if (d>=310 and d<360) or (d>=1200 and d<1320) then
  action="EMBER   /   VOLT   /   BLOOM"
  if pin.a and b==0 and (a==0 or pin.a==a) then
   local target=if a==0 then pin.a else pin.b
   action="PIN   "..M.names[target].."   "..({"< LEFT","CENTER","RIGHT >"})[target]
  end
 end
 if not touch and l==1 and d<79 and tour[20].hints then
  action=if gamepad then "Steer   •   X to dash" else "A / D to steer   •   Shift to dash"
 end
 tip.Text=action;tip.TextColor3=accent
 if t[13]>0 then tip.Text="RESCUED   /   ENERGY KEPT"
 elseif d>944 and d<1060 and t[2]>11 then tip.Text="JUMP THE GAP   /   OR STEER LEFT" end
 if not tour[20].contrast then
  for i,button in {dash,jump} do
   button.BackgroundColor3=if hot==i then accent else coal
   button.TextColor3=if hot==i then coal else (if i==1 then rgb(255,160,139) else gold)
  end
 end
 if pause then tip.Text=if touch then "PAUSED  /  TAP GO" elseif gamepad then "PAUSED  /  B TO RESUME" else "PAUSED  /  Q TO RESUME" end
 updateHUD(tour,l,d,coins,tour[3],pause,visiting or social,touch,gamepad,hot,open,t[2])
 if visiting then tip.TextColor3=Color3.new(1,1,1) end
 if visiting then
  for _,o in {hud,stats,timer,tip,dailyText,motion,collection,banner} do o.Visible=false end
  saveState.Visible=mode=="PRACTICE"
 end
 island(visiting,owner,gallery,count,coins,mode)
 showGuide(tour,l,d,visiting or social or pause or open,reduced)
end)
game:GetService("RunService"):BindToRenderStep("RushCam",Enum.RenderPriority.Camera.Value+1,function(dt)
 renderPets(dt)
 renderEffects()
 if not atHome and not inLobby and not reduced then moveTrack(os.clock()) end
 if atHome then playHome(dt,reduced) end
 hud.TextColor3=hud.TextColor3:Lerp(Color3.new(1,1,1),math.min(1,dt*6))
 banner.Visible=not bookOpen and not atHome and os.clock()<showUntil
 for name,r in racers do
  local t=r.t
  local target=v(t[1],t[2]+(t.offset or 0),t[3])
  if r.pos.X-target.X>30 then r.pos=target end
  r.pos=r.pos:Lerp(target,1-math.exp(-22*dt))
  local d,x,y=r.pos.X,r.pos.Y,r.pos.Z
  local scale=r.model:GetScale()
  flyPet(name,M.frame(d,x,y+2*scale),t[11],t[7] or (t.off and not inLobby) or (inLobby~=(t[11]~=false)))
  if name==player.Name then moveRival(d,x,atHome or inLobby) end
  if t[11] or t.off then r.model:PivotTo(cf(0,-500,0));continue end
  if t[7] then r.model:PivotTo(cf(0,-500,0))
  elseif name==player.Name or math.abs(d-racers[player.Name].t[1])<120 then run(r,d,x,y,scale,reduced,dt)
  else r.model:PivotTo(M.frame(d,x,y+scale*2)) end
  if name==player.Name then
   local cam=workspace.CurrentCamera
   cam.CameraType=Enum.CameraType.Scriptable
   if atHome then
    cam.CFrame=CFrame.lookAt(galleryCenter.Position+v(0,28,44),galleryCenter.Position+v(0,2.4,0));cam.FieldOfView=56
    continue
   end
   local fly=if d>2389 and y>0 then math.min(y,Tour.height(d)) else 0
   cam.CFrame=CFrame.lookAt(M.frame(d-17-5*scale,x*.92,10+4*scale+y*.35+fly*.67).Position,M.frame(d+32,x*.74,3.8+fly*.78).Position)
   cam.FieldOfView+=((if not reduced and (t[6]>0 or t[15]>0 or t[18]>0) then 82 else 72)-cam.FieldOfView)*math.min(1,dt*9)
  end
 end
end)
print("Rushbeast Rally client ready")
startIntro()
repeat
 event:FireServer("ready")
 task.wait(1)
until lap>0 or not player.Parent