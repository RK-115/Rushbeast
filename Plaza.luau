-- Shared physical hangout in the lagoon. All coordinates relative to the plaza floor.
local Plaza={}
local S=require(script.Parent.Season)
local T=require(game.ReplicatedStorage.Tour)
local sessions={}
local cf,ang,v,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local base=cf(0,144,0)
local ink=rgb(33,38,72)
local mint=rgb(52,219,196)
local pool=rgb(34,162,183)
local tile=rgb(223,223,195)
local white=rgb(255,244,206)
local gold=rgb(255,184,47)
local red=rgb(255,91,76)
local grape=rgb(130,92,208)
local leaf=rgb(75,195,119)
local lime=rgb(173,226,76)
local pi=math.pi
local root=Instance.new("Model")
root.Name="SunburstPlaza"
local function block(f,size,color,solid,kind,mat)
 local o=Instance.new("Part")
 o.Anchored=true;o.CanCollide=solid==true;o.CanQuery=o.CanCollide;o.CanTouch=false
 o.Size=size;o.CFrame=base*f;o.Color=color
 o.Material=mat or Enum.Material.SmoothPlastic
 if kind then o.Shape=kind end
 o.Parent=root
 return o
end
local function disc(f,r,h,c,solid)
 return block(f*ang(0,0,pi/2),v(h,r*2,r*2),c,solid,Enum.PartType.Cylinder)
end
local function orb(f,x,y,z,c)
 return block(f,v(x,y,z),c,false,Enum.PartType.Ball)
end
local function sign(f,width,title,color)
 block(f*cf(0,-.28,-.24),v(width+.55,3.8,.75),color)
 local p=block(f,v(width,3.65,.8),ink)
 local surface=Instance.new("SurfaceGui")
 surface.Face=Enum.NormalId.Back;surface.CanvasSize=Vector2.new(width*42,154)
 surface.LightInfluence=0;surface.Parent=p
 local text=Instance.new("TextLabel")
 text.Size=UDim2.fromScale(.92,.8);text.Position=UDim2.fromScale(.04,.1)
 text.Text=title;text.Font=Enum.Font.FredokaOne;text.TextScaled=true
 text.BackgroundTransparency=1;text.TextColor3=white;text.Parent=surface
end
-- Stepped basalt hull and radial boardwalk
disc(cf(0,-12,0),43,11,ink,true)
disc(cf(0,-6,0),55,7,grape,true)
disc(cf(0,-4,0),59,5,ink,true)
disc(cf(0,-2.7,0),59.3,.7,mint)
disc(cf(0,-.85,0),58,1.7,leaf,true).Name="Ground"
disc(cf(0,.01,0),48,.04,pool)
disc(cf(0,.04,0),46.7,.04,mint)
disc(cf(0,.07,0),45.9,.04,tile)
disc(cf(0,.1,0),38.5,.04,white)
disc(cf(0,.13,0),22,.04,rgb(241,201,136))
disc(cf(0,.16,0),21,.04,tile)
for i=0,31 do
 local f=ang(0,i*pi/16,0)
 block(f*cf(0,.115,42),v(.26,.06,7.5),rgb(184,180,158))
 block(f*cf(0,1.05,56.6),v(11.25,2.1,1.7),pool,true)
 block(f*cf(0,2.19,56.6),v(11.25,.25,1.8),mint)
 if i%2==0 then
  block(f*cf(0,0,57),v(2.4,6,2.4),ink,true)
  orb(f*cf(0,3.5,57),1.85,1.85,1.85,gold)
 end
end
for i=0,7 do
 local f=ang(0,(i+.5)*pi/4,0)*cf(0,0,51.5)
 local h=if i%2==0 then 11 else 8
 disc(f*cf(0,.75,0),4.6,1.5,pool,true)
 disc(f*cf(0,1.5,0),4.9,.4,lime)
 block(f*cf(0,h/2+1,0)*ang(0,0,.1),v(1.7,h,1.65),rgb(131,73,71),true)
 local top=f*cf(-.5,h+1,0)
 for j=0,4 do
  local p=top*ang(0,j*2*pi/5,0)*cf(0,0,2.8)*ang(.32,0,0)
  orb(p,4,2.25,8.5,if j%2==0 then leaf else lime)
 end
 orb(top*cf(0,1,0),5,4,5,lime)
 for j=-1,1 do orb(top*cf(j*1.6,-1.1,-1.7),1.75,2,1.75,if i%2==0 then gold else red) end
 for j=0,3 do
  local bush=f*ang(0,j*pi/2,0)*cf(3,2,0)
  orb(bush,3,2.9,3,leaf);orb(bush*cf(.45,1.1,-.5),1.15,1.15,1.15,white)
 end
end
-- A short promenade of four shops, an egg stand, and the tea garden.
local peach=rgb(255,154,166)
local cloud=rgb(255,247,232)
local colors={peach,mint,gold,grape,pool}
local function open(s,page)
 s.openIndex=(s.openIndex or 0)+1;s.openPage=page
end
local function prompt(f,title,action,callback)
 local post=block(f,v(.5,.5,.5),white);post.Transparency=1
 local q=Instance.new("ProximityPrompt")
 q.ObjectText=title;q.ActionText=action;q.KeyboardKeyCode=Enum.KeyCode.Q
 q.GamepadKeyCode=Enum.KeyCode.ButtonR1;q.RequiresLineOfSight=false
 q.MaxActivationDistance=10;q.HoldDuration=0;q.Parent=post
 q.Triggered:Connect(function(player)
  local s=sessions[player]
  local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not s or not s.lobby or not r or (r.Position-post.Position).Magnitude>12 or os.clock()-(s.usedAt or -2)<.3 then return end
  s.usedAt=os.clock()
  callback(s,player)
 end)
end
local stalls={{"Egg garden","Pets",.84},{"Training","Boosts",-.84},{"Boutique","Wear",1.77},{"Closet","Looks",-1.77},{"Gift nest","Gifts",math.pi}}
for i,row in stalls do
 local f=ang(0,row[3],0)*cf(0,0,-41)
 local color=colors[i]
 disc(f*cf(0,.29,1),9.2,.52,color,true)
 disc(f*cf(0,.62,1),8.65,.21,cloud,true)
 block(f*cf(0,4,-3.6),v(15,8,1),color,true)
 for _,x in {-7,7} do block(f*cf(x,5,0),v(.65,10,.65),ink,true) end
 for j=-4,4 do
  local tint=if j%2==0 then color else cloud
  block(f*cf(j*1.95,9.3,.8)*ang(.15,0,0),v(1.95,.6,10),tint)
  orb(f*cf(j*1.95,8.35,5.7),2.15,1.63,1.03,tint)
 end
 block(f*cf(0,1.7,2.4),v(14,3,3),color,true)
 block(f*cf(0,3.19,2.4),v(14.4,.45,3.35),cloud)
 for j=-1,1 do
  local x=j*4
  if i==1 or i==5 then
   orb(f*cf(x,4.89,2.35),2.64,3.41,2.62,colors[(i+j+1)%5+1])
   orb(f*cf(x,4.86,3.54),.87,.98,.44,white)
   if i==5 then disc(f*cf(x,6.73,2.35),1.25,.25,gold) end
  elseif i==2 then
   block(f*cf(x,4.51,2.4),v(3.12,.34,.52),ink)
   for _,side in {-1,1} do orb(f*cf(x+1.15*side,4.51,2.4),.84,1.85,1.8,pool) end
  elseif i==3 then
   for _,side in {-1,1} do orb(f*cf(x+side*.8,4.8,2.4)*ang(0,0,.4*side),1.9,1.6,1.6,peach) end
   orb(f*cf(x,4.8,3),1.15,1.15,1.15,gold)
  else
   block(f*cf(x,5.28,2.4),v(3.15,3.65,1.44),rgb(159,133,227))
   for _,side in {-1,1} do orb(f*cf(x+side*.42,5.1,3.2),.42,.42,.42,gold) end
  end
 end
 sign(f*cf(0,11.27,5.75),16,row[1],color)
 prompt(f*cf(0,3.65,6),row[1],"Browse",function(s)
  if i<=4 then
   local q=s.profile.passport
   q.shops=bit32.bor(q.shops,2^(i-1));q.counts[4]=T.count(q.shops,4)
  end
  open(s,row[2])
 end)
 for j=0,3 do disc(f*cf(0,.23,11+j*3.5),1.15,.095,color) end
end
-- Self-paced picnic. No participation or group minimum.
local lounge=cf(20,0,25)*ang(0,math.pi+.55,0)
disc(lounge*cf(0,.28,0),10,.23,peach)
disc(lounge*cf(0,.42,0),9.4,.12,cloud)
disc(lounge*cf(0,1.35,0),3.7,1.9,rgb(220,154,96),true)
disc(lounge*cf(0,2.48,0),4.3,.49,white)
orb(lounge*cf(0,3.45,0),2.39,2.25,2.31,peach)
for i=1,5 do
 local seat=lounge*ang(0,i*math.pi*.4,0)
 local c=colors[i]
 disc(seat*cf(0,.94,6.5),1.99,1.35,c,true)
 disc(seat*cf(0,1.68,6.5),1.84,.18,white)
 disc(seat*cf(0,3.1,2.9),.51,.92,c)
end
sign(lounge*cf(0,6.8,-6.8),15,"Tea garden",peach)
for i,pos in {{-17,21},{21,18},{0,-21}} do
 local f=cf(pos[1],0,pos[2])
 disc(f*cf(0,.38,0),3.2,.28,colors[i])
 disc(f*cf(0,.54,0),2.8,.14,cloud)
 local gem=orb(f*cf(0,3,0),2.48,2.5,2.48,gold)
 gem.Name="PicnicStar"..i
 for j=0,4 do orb(f*cf(0,3,0)*ang(0,0,2*j*pi/5)*cf(0,1.1,0),1.24,2.05,1.17,gold) end
 prompt(f*cf(0,3,0),"Picnic star","Collect",function(s)
  local q=s.profile.passport
  local before=q.stars
  q.stars=bit32.bor(before,2^(i-1))
  q.counts[5]=T.count(q.stars,3)
  S.receipt(s,if before==q.stars then "Star already found" elseif q.stars==7 then "Claim Puddle in Quests!" else "Picnic stars  "..q.counts[5].." / 3")
 end)
end
-- Finish ring is a walk-through shortcut back into the current lap.
local gate=cf(0,0,-42)
for i=0,23 do
 local f=gate*cf(0,9,0)*ang(0,0,i*pi/12)
 block(f*cf(0,10,0),v(2.95,2.7,3),ink)
 block(f*cf(0,10,1.6),v(2.45,1.55,.4),if i%3==0 then gold else mint)
 block(f*cf(0,8.66,.25),v(2.4,.38,2.5),mint,false,nil,Enum.Material.Neon)
end
sign(gate*cf(0,19.1,1.85),19,"BACK TO RACE",gold)
for i=0,3 do
 for _,x in {-1,1} do
  block(gate*cf(x*1.18,.24,5+i*4)*ang(0,-x*.5,0),v(3,.09,1.12),pool)
 end
end
-- Centerpiece, a crowned Peb on a floating coin
local f=cf(8,0,-5)
disc(f*cf(0,.45,0),9,.9,pool,true)
disc(f*cf(0,.98,0),8.35,.22,mint)
disc(f*cf(0,1.45,0),5.4,1.25,ink,true)
disc(f*cf(0,2.25,0),5.8,.55,gold)
local peb=require(game.ReplicatedStorage.Detailed)(root,require(game.ReplicatedStorage.Course),0,0)
peb.Name="SunburstMascot"
peb:ScaleTo(2.15);peb:PivotTo(base*f*cf(0,6.83,0)*ang(0,pi,0))
for _,p in peb:GetDescendants() do
 if p:IsA("BasePart") and p.Material==Enum.Material.Neon then p.Material=Enum.Material.SmoothPlastic;p.Color=gold end
end
disc(f*cf(0,10.96,0),2.74,1.03,gold)
for i=0,5 do
 local tip=f*ang(0,pi*i/3,0)*cf(0,11.82,2.04)
 block(tip*ang(.36,0,0),v(1.23,1.95,.8),gold)
 orb(tip*cf(0,1,.42),.94,.94,.94,red)
end
-- Candy-striped canopies, flower beds and garlands sit outside the walking paths.
for i=0,7 do
 local a=(i+.5)*pi/4
 local f=ang(0,a,0)
 for j=-2,2 do
  local sprout=f*cf(j*2.7,.3,46.6-math.abs(j)*.42)
  orb(sprout,3.8,1.86,3.5,if j%2==0 then lime else leaf)
  for k=0,4 do
   orb(sprout*ang(0,k*2*pi/5,0)*cf(.64,1,0),1.06,1.03,1.06,if i%2==0 then white else rgb(255,157,187))
  end
  orb(sprout*cf(0,1.52,0),.95,.86,.95,gold)
 end
end
for _,x in {-1,1} do
 local left=v(x*10,15,-42)
 local right=v(x*34,10,-29)
 for j=0,10 do
  local t=j/11
  local a=left:Lerp(right,t)-v(0,2.4*math.sin(pi*t),0)
  local b=left:Lerp(right,t+1/11)-v(0,2.4*math.sin(pi*(t+1/11)),0)
  block(CFrame.lookAt((a+b)/2,b),v(.12,.12,(b-a).Magnitude+.08),ink)
  block(cf(a)*cf(0,-.8,0)*ang(0,-x*.42,pi/4),v(1.23,1.23,.18),colors[j%5+1])
 end
end
root.Parent=workspace
local M=require(game.ReplicatedStorage.Course)
local group="RushbeastVisitors"
local function register(world)
 world:RegisterCollisionGroup(group)
 world:CollisionGroupSetCollidable(group,group,false)
end
if not pcall(register,workspace) then register(game:GetService("PhysicsService")) end
local function spawnAt(p)
 local i=p:GetAttribute("PlazaSlot") or 1
 if i>8 then
  local a=i*2.39996323
  local radius=10+2*(i%4)
  return base*cf(math.sin(a)*radius,4,math.cos(a)*radius)
 end
 return base*cf(({-6,3,-15,12,21,-10,8,-1})[i],4,if i<=5 then 23 else 31)
end
function Plaza.place(p,visiting)
 local c=p.Character
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if not r then return end
 r.Anchored=true
 r.AssemblyLinearVelocity=Vector3.zero
 r.AssemblyAngularVelocity=Vector3.zero
 r.CFrame=if visiting then spawnAt(p) else M.frame(0,0,-18)
 if visiting then r.Anchored=false end
end
function Plaza.bind(p,slot,getState)
 p:SetAttribute("PlazaSlot",slot or 1)
 local function character(c)
  local function tag(o)
   if o:IsA("BasePart") then o.CollisionGroup=group end
  end
  c.DescendantAdded:Connect(tag)
  for _,o in c:GetDescendants() do tag(o) end
  c:WaitForChild("HumanoidRootPart",10)
  local s=getState()
  if s and c==p.Character then Plaza.place(p,s.lobby) end
 end
 p.CharacterAdded:Connect(character)
 if p.Character then task.spawn(character,p.Character) end
end
local forms={{0,0,"Peb"}}
for i,name in M.forms do table.insert(forms,{i,0,name}) end
for i,row in M.hybrids do
 for j,name in row do table.insert(forms,{i,j,name}) end
end
local function unmount(p,s)
 s.ride=false;s.flying=false
 local char=p.Character
 local h=char and char:FindFirstChildOfClass("Humanoid")
 local r=char and char:FindFirstChild("HumanoidRootPart")
 if r then
  for _,o in r:GetChildren() do if o.Name=="PogoLift" or o.Name=="PogoAnchor" then o:Destroy() end end
 end
 if h and s.rider==h then h.WalkSpeed=s.walk;h.HipHeight=s.hip end
 s.rider=nil
end
local function ride(p,s)
 if s.ride then unmount(p,s);return end
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if not h or h.Health<=0 or not r then return end
 s.rider=h;s.walk=h.WalkSpeed;s.hip=h.HipHeight
 s.ride=true;h.HipHeight+=2.95;h.WalkSpeed=29
 S.progress(s.profile,"ride",1)
 if s.profile.pet==11 and s.profile.rebirths>=10 then
  s.flying=true
  local a=Instance.new("Attachment",r);a.Name="PogoAnchor"
  local lift=Instance.new("LinearVelocity")
  lift.Name="PogoLift";lift.Attachment0=a
  lift.VelocityConstraintMode=Enum.VelocityConstraintMode.Line
  lift.LineDirection=v(0,1,0);lift.LineVelocity=13;lift.MaxForce=80000;lift.Parent=r
  h.WalkSpeed=45
 end
end
function Plaza.enter(p,s)
 sessions[p]=s
 s.lobby=true;s.axis=0;s.lateral=0;s.aim=nil
 s.cheer=0;s.launch=0;s.hug=0;s.relax=false;s.ride=false;s.flying=false
 s.pet=if s.b>0 then 4+3*(s.a-1)+s.b else 1+s.a
 s.openPage="";s.openIndex=0
 Plaza.place(p,true)
end
function Plaza.leave(p,s)
 sessions[p]=nil
 unmount(p,s)
 s.lobby=false;s.paused=false;s.axis=0
 Plaza.place(p,false)
end
function Plaza.clear(p) sessions[p]=nil end
function Plaza.action(p,s,key,n)
 if key=="resumeRace" then Plaza.leave(p,s);return end
 local now=workspace:GetServerTimeNow()
 if key=="cheer" and now-s.cheer>=1.55 then s.cheer=now end
 if key=="cuddle" and now-s.hug>=1.9 then s.hug=now end
 if key=="ride" and now-(s.lastRide or 0)>.4 then
  s.lastRide=now;ride(p,s);return true
 end
 if key=="form" and type(n)=="number" and n%1==0 and forms[n] and (n==1 or s.profile.known[forms[n][3]]) then
  s.pet=n;return true
 end
 if key=="pet" and now-(s.lastPet or 0)>.28 then
  s.lastPet=now
  repeat s.pet=s.pet%#forms+1 until s.pet==1 or s.profile.known[forms[s.pet][3]]==true
 end
end
function Plaza.packet(s)
 if not s.lobby then return false end
 local form=forms[s.pet]
 local q=s.profile.passport
 local gold=s.pet>4 and bit32.band(q.gold,2^(s.pet-5))>0
 return {form[1],form[2],form[3],s.cheer,s.launch,next(s.profile.known)~=nil,s.hug,q.trick,gold,s.ride,s.openIndex,s.openPage,s.relax,s.flying}
end
function Plaza.step(p,s)
 local c=p.Character
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if not r then s.relax=false;return end
 if s.ride and (not s.rider or s.rider.Parent~=c or s.rider.Health<=0 or (s.flying and s.profile.pet~=11)) then unmount(p,s) end
 local pt=base:PointToObjectSpace(r.Position)
 if pt.Y< -5 or pt.Y>85 or pt.X^2+pt.Z^2>62^2 then
  s.relax=false;unmount(p,s);Plaza.place(p,true);return
 end
 if s.flying then
  local lift=r:FindFirstChild("PogoLift")
  if lift then lift.LineVelocity=math.clamp((15-pt.Y)*3,-10,14) end
 end
 if math.abs(pt.X)<7.8 and math.abs(pt.Z+42)<2.8 and pt.Y<19 then Plaza.leave(p,s);return end
 s.relax=(pt.X-20)^2+(pt.Z-25)^2<=100 and pt.Y<10
end
function Plaza.test()
 local a={a=3,b=1,profile={known={Budhorn=true,Roseflare=true},passport={trick=1,gold=64}}}
 local p={}
 Plaza.enter(p,a)
 assert(Plaza.packet(a)[3]=="Roseflare" and Plaza.packet(a)[9])
 Plaza.action(p,a,"form",2);assert(a.pet==11)
 Plaza.action(p,a,"pet");assert(Plaza.packet(a)[3]=="Peb")
 Plaza.action(p,a,"form",4);assert(Plaza.packet(a)[3]=="Budhorn")
 Plaza.leave(p,a);assert(not Plaza.packet(a))
 return true
end
return Plaza