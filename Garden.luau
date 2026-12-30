-- Ambient companions and festival decor are local. Only lamps on the server grant stamps.
local rs=game:GetService("ReplicatedStorage")
local make=require(rs.Detailed)
local C=require(rs.Charms)
local M=require(rs.Course)
local v,cf,rot,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local sin,cos,pi=math.sin,math.cos,math.pi
local palette={rgb(255,137,166),rgb(255,182,79),rgb(103,206,255),rgb(174,151,248),rgb(79,237,180)}
return function()
 local root=Instance.new("Folder")
 root.Name="LanternGarden"
 local friends,flies,petals={},{},{}
 local function piece(size,color,ball)
  local o=Instance.new("Part")
  o.Anchored=true;o.CanCollide=false;o.CanQuery=false;o.CanTouch=false;o.CastShadow=false
  o.Size=size;o.Color=color
  if ball then o.Shape=Enum.PartType.Ball end
  o.Parent=root
  return o
 end
 local function build()
  for i,patrol in {{0,-21,23,6},{1,24,-14,6.6},{2,14,24,7},{3,-20,-22,5.5}} do
   local m=make(root,M,patrol[1],0)
   m.Name="Plaza friend "..i;m:ScaleTo(.59)
   C.dress(m,if i==1 then 2 elseif i==4 then 3 else 1)
   friends[i]={model=m,rig=C.bind(m,patrol[1],i*.42),path=patrol}
  end
  for i=1,16 do
   local c=palette[i%5+1]
   flies[i]={piece(v(.63,.12,1),c,true),piece(v(.63,.12,1),c,true)}
  end
  for i=1,42 do petals[i]=piece(v(.32,.54,.11),palette[i%5+1]) end
  -- Soft floating balloons over the benches.
  for _,x in { -32,32 } do
   for i=-1,1 do
    local h=15+2*math.cos(i*1.9)
    piece(v(.06,h,.06),rgb(111,88,148)).CFrame=cf(x+i*1.6,144+h/2,-31)
    piece(v(3.2,4,3.2),palette[(i+2+(if x>0 then 1 else 0))],true).CFrame=cf(x+i*1.6,144+h,-31)
   end
  end
 end
 local function update(visible,now,dt,reduced)
  if not visible then root.Parent=nil;return end
  if not friends[1] then build() end
  root.Parent=workspace
  local plaza=workspace:FindFirstChild("SunburstPlaza")
  local festival=plaza and plaza:GetAttribute("Festival")
  local t=now%720
  for i,f in friends do
   local path=f.path
   local a=(t+i*6)*pi/12
   local angle=a+.73*sin(a*2)
   local x=path[2]+path[4]*cos(angle)
   local z=path[3]+path[4]*.68*sin(angle)
   local speed=math.clamp(.56+.78*cos(a*2),0,1)
   local face=v(-sin(angle),0,.68*cos(angle))
   if speed<.12 then face=v(0,0,1) end
   local goal=CFrame.lookAt(Vector3.zero,face)
   f.turn=if f.turn then f.turn:Lerp(goal,1-math.exp(-7*dt)) else goal
   f.pos=v(x,145.32,z)
   C.animate(f.rig,f.pos,f.turn,speed,now,dt,reduced)
  end
  for i,pair in flies do
   local a=(if reduced then i else t*.33+i*2.35)
   local x=cos(i*2.4)*34+5.5*sin(a)
   local z=sin(i*2.4)*34+6*cos(a)
   local f=cf(x,147.45+1.6*sin(a*2),z)*rot(.26,-a,0)
   local flap=if reduced then .4 else .8*sin(t*12+i)
   for j,w in pair do
    local side=if j==1 then -1 else 1
    w.CFrame=f*rot(0,0,flap*side)*cf(.29*side,0,0)
   end
  end
  for i,o in petals do
   local time=if reduced then .5 else (t*.18+i*.314)%1
   local r=if festival then 10+i%27 else 39+i%9
   local a=i*2.4+.12*sin(time*4)
   o.CFrame=cf(r*cos(a),145+19*(1-time),r*sin(a))*rot(i+time*5,time*9,i+time*3)
  end
 end
 return update,friends
end
