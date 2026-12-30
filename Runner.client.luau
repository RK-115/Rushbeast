local rs=game:GetService("ReplicatedStorage")
local M=require(rs:WaitForChild("Course"))
local event=rs:WaitForChild("Race")
local player=game.Players.LocalPlayer
local ui=Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
ui.Name="RushHUD"
ui.ResetOnSpawn=false
local input=game:GetService("UserInputService")
local world=Instance.new("Folder",workspace)
world.Name="Rushbeast"
local cf,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local coal=rgb(24,28,51)
local gold=rgb(255,230,62)
local function part(f,size,color,glow,ball,parent)
 local o=Instance.new("Part")
 o.Anchored=true;o.CanCollide=false;o.CanTouch=false;o.CastShadow=false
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
local hud=label("RUSHBEAST",.02,.02,.4,.072)
local stats=label("",.59,.02,.39,.072)
local tip=label("STEER   A / D     •     SHIFT   DASH",.25,.12,.5,.055)
local dash=label("DASH",.8,.78,.17,.1,true)
local power=label("POWER",.61,.78,.17,.1,true)
local jump=label("JUMP",.8,.65,.17,.1,true)
local stop=label("II",.91,.13,.07,.06,true)
local buttons={[dash]="dash",[power]="power",[jump]="jump",[stop]="stop"}
for b,k in buttons do b.Activated:Connect(function() event:FireServer(k) end) end
local home=label("ISLAND",.76,.13,.14,.06,true)
home.Activated:Connect(function() event:FireServer("home") end)
local collection=label("",.2,.64,.6,.1)
local banner=label("",.29,.21,.42,.072)
collection.Visible=false;banner.Visible=false
local showUntil=0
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
local steering={}
local axis=0
local function steer(a)
 if axis~=a then axis=a;event:FireServer("axis",a) end
end
for i,a in {-1,1} do
 local b=label(if a<0 then "<" else ">",.03+(i-1)*.14,.76,.13,.13,true)
 table.insert(steering,b)
 b.InputBegan:Connect(function(t) if t.UserInputType==Enum.UserInputType.Touch or t.UserInputType==Enum.UserInputType.MouseButton1 then steer(a) end end)
 b.InputEnded:Connect(function(t) if axis==a and t.UserInputType~=Enum.UserInputType.MouseMovement then steer(0) end end)
end
local binds={Tab="home",H="home",A=-1,Left=-1,D=1,Right=1,LeftShift="dash",RightShift="dash",Space="jump",E="power",Q="stop",ButtonA="jump",ButtonX="dash",ButtonY="power",ButtonB="stop"}
input.InputBegan:Connect(function(t,blocked)
 if blocked and t.UserInputType==Enum.UserInputType.Keyboard then return end
 local k=binds[t.KeyCode.Name]
 if type(k)=="number" then steer(k) elseif k then event:FireServer(k) end
end)
input.InputEnded:Connect(function(t) if binds[t.KeyCode.Name]==axis then steer(0) end end)
input.InputChanged:Connect(function(t) if t.KeyCode==Enum.KeyCode.Thumbstick1 then steer(math.round(t.Position.X*10)/10) end end)
local items={}
for i=0,167 do
 local d=i*15
 local c=M.colors[math.floor(i/28)%3+1]
 part(M.frame(d,0,-2),v(72,4,16.7),if i%2==0 then rgb(46,52,80) else rgb(49,56,86))
 for _,x in {-35,35} do
  part(M.frame(d,x,.35),v(1,.7,16.6),c,true)
  if i%7==0 then
   local h=12+i%23
   local f=M.frame(d,x*1.65,-8)
   part(f,v(17,h+12,17),coal)
   part(f*cf(0,h/2+6,0),v(18,2,18),c,true)
  end
 end
 local sd,x=M.spark(i+1)
 items[i+1]=part(M.frame(sd,x,2.4),v(2.4,2.4,2.4),gold,true,true)
end
for i,pos in M.crates do
 local armored=pos[1]>1320 and pos[2]~=0
 items[200+i]=part(M.frame(pos[1],pos[2],2),v(12,4,3),if armored then rgb(172,99,255) else rgb(255,105,66))
end
for i,pos in M.cores do
 items[300+i]=part(M.frame(pos[1],pos[2],3)*CFrame.Angles(.7,.7,.7),v(4,4,4),gold,true)
end
for _,pos in M.boosts do
 local f=M.frame(pos[1],pos[2],.2)
 part(f,v(15,.25,25),coal)
 for j=-1,1 do
  for _,side in {-1,1} do
   part(f*cf(side*2.7,.2,j*7)*CFrame.Angles(0,-side*.5,0),v(6,.25,1.8),M.colors[2],true)
  end
 end
end
for _,pos in M.hurdles do
 local f=M.frame(pos[1],pos[2],1.3)
 part(f,v(15,2.6,2),coal)
 for i=-2,2 do part(f*cf(i*3,0,1.1)*CFrame.Angles(0,0,-.35),v(1.2,2.5,.4),gold,true) end
end
for _,d in {360,1320,2520} do
 for i=-1,1 do
  local c=if d==2520 then gold else M.colors[i+2]
  local f=M.frame(d,i*24,0)
  for _,x in {-11.7,11.7} do part(f*cf(x,8,0),v(.65,16,2),c,true) end
  part(f*cf(0,16,0),v(24,1.5,2),c,true)
  part(f*cf(0,.1,0),v(23,.2,9),c,true)
 end
end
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
local generate=require(rs:WaitForChild(if input.TouchEnabled and not input.KeyboardEnabled then "Creatures" else "Detailed"))
local function beast(a,b)
 local ok,model=pcall(generate,world,M,a,b)
 if ok and model and model.PrimaryPart then return model end
 warn("Fallback creature",a,b,model)
 return baseBeast(a,b)
end
local island=cf(0,125,0)
part(island*cf(0,-4,0),v(85,7,55),coal)
part(island*cf(0,-.4,0),v(86,1,56),M.colors[2],true)
part(island*cf(0,.1,0),v(84,.6,54),rgb(33,48,74))
local stands={}
for a=1,3 do
 for b=1,3 do
  local base=island*cf((b-2)*18,1,(a-2)*12)
  part(base,v(12,1.3,9),coal)
  local pad=part(base*cf(0,.8,0),v(10,.3,7),rgb(70,80,100))
  stands[M.hybrids[a][b]]={base=base,a=a,b=b,pad=pad}
 end
end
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
local racers={}
local atHome=false
local lastCoins=0
local sector=label("",.36,.91,.28,.055)
local meter=Instance.new("Frame",ui)
meter.BorderSizePixel=0;meter.BackgroundColor3=gold;meter.Position=UDim2.fromScale(.02,.096)
local latest=0
local lap=0
local paused=false
input.WindowFocusReleased:Connect(function() steer(0);if not paused then event:FireServer("stop") end end)
event.OnClientEvent:Connect(function(pack,hits,e,chain,l,coins,cd,pd,pause,score,best,visiting,known,payout,growth,owned)
 if lap>0 and lap~=l then flash("FINISH   +"..(payout or 0).."    /    BEST "..best) end
 atHome=visiting
 home.Text=if visiting then "RACE  H" else "ISLAND  H"
 collection.Visible=visiting
 for _,b in steering do b.Visible=not visiting end
 for i,b in shop do
  b.Visible=visiting
  if visiting then
   local equipped=pack[player.Name][10]==i
   local text=if equipped then "ON" elseif owned[tostring(i)] then "EQUIP" else tostring(M.trails[i][2]).." coins"
   b.Text=M.trails[i][1].."  /  "..text
  end
 end
 for b in buttons do b.Visible=not visiting end
 if visiting then
  local count=0
  for key,slot in stands do
   if known[key] then
    count+=1
    if not slot.m then
     slot.m=beast(slot.a,slot.b)
     slot.m:ScaleTo(1.25)
     slot.m:PivotTo(slot.base*cf(0,3.5,0)*CFrame.Angles(0,math.pi,0))
     slot.pad.Color=M.colors[slot.b];slot.pad.Material=Enum.Material.Neon
    end
   end
  end
  collection.Text="HYBRIDS   "..count.." / 9     •     BEST SCORE   "..best
 end
 if lap~=l then print("Lap",l); for _,o in items do o.Transparency=0 end;lap=l end
 for _,i in hits do
  if items[i].Transparency==0 and i>=300 then flash("CORE   +8") end
  items[i].Transparency=1
 end
 for name,r in racers do if not pack[name] then r.model:Destroy();racers[name]=nil end end
 for name,t in pack do
  local r=racers[name]
  if not r or r.t[4]~=t[4] or r.t[5]~=t[5] or r.t[10]~=t[10] then
   if r then r.model:Destroy() end
   r={model=beast(t[4],t[5]),pos=v(t[1],t[2],t[3])}
   ribbon(r.model,t[10])
   racers[name]=r
  end
  r.t=t
 end
 local t=pack[player.Name]
 if not t then return end
 local d,a,b=t[1],t[4],t[5]
 local zone=math.min(6,math.floor(d/420)+1)
 sector.Text=M.sectors[zone]
 sector.TextColor3=M.colors[(zone-1)%3+1];sector.Visible=not visiting
 meter.Size=UDim2.fromScale(.4*math.min(1,growth/(if a==0 then 16 else 65)),.006)
 if e>latest then hud.TextColor3=gold end
 latest=e
 if coins>lastCoins and lap==l and coins-lastCoins==20 then flash("NEW FORM   +20") end
 lastCoins=coins
 local form=if b>0 then M.hybrids[a][b] else M.forms[a] or "Peb"
 hud.Text=form.."   /   "..growth.." energy   •   "..score.." pts"
 stats.Text="LAP "..l.."   "..math.floor(d/25.2).."%    "..coins.." coins"
 paused=pause;stop.Text=if pause then "GO" else "II"
 dash.Text=if cd>0 then string.format("%.1f",cd) else "DASH  SHIFT"
 power.Text=if a==0 then "LOCKED" elseif pd>0 then string.format("%.1f",pd) else ({"ROAR","SURGE","PULL"})[a].."  E"
 tip.Text=if pause then "PAUSED   •   Q TO RESUME" elseif d<155 then "STEER   A / D     •     DASH THROUGH CORAL" elseif d<360 or (d>1100 and d<1320) then "EMBER    /    VOLT    /    BLOOM" elseif d>2310 then "FINISH   •   BANK YOUR SPARKS" else "CHAIN   "..chain.."     •     "..form
 if t[9]>0 then tip.Text="JUMP OR DASH" elseif t[8]>0 then tip.Text="BOOST" end
 if visiting then tip.Text="YOUR ISLAND   /   H TO RETURN" end
end)
game:GetService("RunService"):BindToRenderStep("RushCam",Enum.RenderPriority.Camera.Value+1,function(dt)
 hud.TextColor3=hud.TextColor3:Lerp(Color3.new(1,1,1),math.min(1,dt*6))
 banner.Visible=not atHome and os.clock()<showUntil
 for name,r in racers do
  local t=r.t
  local target=v(t[1],t[2],t[3])
  if r.pos.X-target.X>100 then r.pos=target end
  r.pos=r.pos:Lerp(target,1-math.exp(-22*dt))
  local d,x,y=r.pos.X,r.pos.Y,r.pos.Z
  local scale=r.model:GetScale()
  if t[7] then r.model:PivotTo(cf(0,-500,0)) else r.model:PivotTo(M.frame(d,x,y+scale*(2+.16*math.sin(d*.5)))) end
  if name==player.Name then
   local cam=workspace.CurrentCamera
   cam.CameraType=Enum.CameraType.Scriptable
   if atHome then
    cam.CFrame=CFrame.lookAt(v(0,162,36),v(0,125,0));cam.FieldOfView=59
    continue
   end
   cam.CFrame=CFrame.lookAt(M.frame(d-16-5*scale,x,9+4*scale+y*.4).Position,M.frame(d+25,x*.8,3).Position)
   cam.FieldOfView+=((if t[6]>0 then 80 else 72)-cam.FieldOfView)*math.min(1,dt*9)
  end
 end
end)
local scenery=require(rs:WaitForChild("Scenery"))
task.defer(function()
 scenery(world,M)
 print("Rushbeast scenery ready")
end)
print("Rushbeast client ready")
event:FireServer("ready")
