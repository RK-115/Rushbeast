local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local M=require(rs.Course)
local event=rs.Race
local states={}
local P=require(rs.Progression)
if game:GetService("RunService"):IsStudio() then
 local p=P.new()
 assert(P.discover(p,"Volt")==20 and P.discover(p,"Volt")==0)
 assert(P.discover(p,"Arcjaw")==20 and P.finish(p,140,600,1)==75 and p.coins==115)
 assert(P.finish(p,140,600,1)==0 and P.finish(p,40,1,3)==0)
 assert(P.finish(p,500,2,2)==90 and p.best==600)
 assert(P.finish(P.new(),0,0,1)==60)
 assert(P.mult(9)==1 and P.mult(10)==1.5 and P.mult(25)==2)
 print("Rushbeast economy tests passed")
end
local function reset(s)
 s.d,s.x,s.y,s.v,s.e,s.a,s.b,s.dash,s.power,s.time,s.chain=0,0,0,0,0,0,0,0,0,0,0
 s.seen={}
 s.boost=0;s.slow=0;s.score=0;s.growth=0;s.burst=0
 s.last=-10
end
local function join(p)
 local s={trail=0,owned={},axis=0,paused=false,lap=1,profile=P.new(),home=false,ready=false,rate=0}
 reset(s)
 states[p]=s
 local function anchor(c)
  local r=c:WaitForChild("HumanoidRootPart",10)
  if r then r.Anchored=true;r.CFrame=M.frame(0,0,-18) end
 end
 p.CharacterAdded:Connect(anchor)
 if p.Character then task.spawn(anchor,p.Character) end
end
players.PlayerAdded:Connect(join)
for _,p in players:GetPlayers() do join(p) end
players.PlayerRemoving:Connect(function(p) states[p]=nil end)
event.OnServerEvent:Connect(function(p,k,n)
 local s=states[p]
 if not s or s.rate>50 then return end
 s.rate+=1
 if k=="ready" then s.ready=true
 elseif k=="trail" and s.home and type(n)=="number" and n>=1 and n<=3 and n%1==0 then
  local id=tostring(n)
  local price=M.trails[n][2]
  if not s.owned[id] and s.profile.coins>=price then
   s.profile.coins-=price
   s.owned[id]=true
  end
  if s.owned[id] then s.trail=n end
 elseif k=="home" then
  s.home=not s.home;s.axis=0;s.paused=false
 elseif k=="axis" and type(n)=="number" and n==n then s.axis=math.clamp(n,-1,1)
 elseif k=="stop" then s.paused=not s.paused
 elseif not s.paused and not s.home then
  if k=="dash" and s.dash<=0 then s.dash=if s.b==2 then 1.8 else 2.4;s.burst=.3
  elseif k=="jump" and s.y==0 then s.v=39
  elseif k=="power" and s.a>0 and s.power<=0 then s.power=6 end
 end
end)
local function tickRace(s,dt)
 s.rate=math.max(0,s.rate-dt*35)
 if not s.ready or s.paused or s.home then return end
 s.time+=dt
 s.dash=math.max(0,s.dash-dt)
 s.power=math.max(0,s.power-dt)
 s.burst=math.max(0,(s.burst or 0)-dt)
 local speed=if s.b>0 then 48 elseif s.a>0 then 42 else 36
 s.boost=math.max(0,s.boost-dt);s.slow=math.max(0,s.slow-dt)
 if (s.a==2 and s.power>4.8) or s.boost>0 then speed=54 end
 if s.slow>0 then speed*=.58 end
 local old=s.d
 s.d+=(speed+(if s.burst>0 then 36 else 0))*dt
 s.x=math.clamp(s.x+32*s.axis*dt,-32,32)
 s.v-=135*dt
 s.y=math.max(0,s.y+s.v*dt)
 if s.y==0 then s.v=0 end
 if s.time-s.last>2.5 then s.chain=0 end
 local function take(i,value)
  if s.seen[i] then return end
  s.seen[i]=true
  s.e+=value;s.chain+=1;s.last=s.time
  s.score+=10*(if i>=200 and i<300 then 4 else value)*P.mult(s.chain)
  s.growth+=value
 end
 local radius=if s.a==3 and s.power>4 then 16 elseif s.b==3 then 8 else 5
 local center=math.floor(s.d/15)+1
 for i=math.max(1,center-2),math.min(168,center+2) do
  local d,x=M.spark(i)
  if (s.d-d)^2+(s.x-x)^2<=radius^2 then take(i,1) end
 end
 for i,pos in M.crates do
  local gap=pos[1]-s.d
  if math.abs(s.x-pos[2])<7 and not s.seen[200+i] then
   local armored=pos[1]>1320 and pos[2]~=0
   if gap>=-3 and ((s.burst>0 and gap<8) or (not armored and s.a==1 and s.power>5.6 and gap<36)) then
    take(200+i,if s.b==1 then 6 else 4)
   elseif gap<=0 and old<pos[1] and s.y<2.8 then
    s.x=math.clamp(pos[2]+(if s.x>=pos[2] then 9 else -9),-32,32)
    s.slow=.28
   end
  end
 end
 for i,pos in M.cores do
  if math.abs(s.d-pos[1])<6 and math.abs(s.x-pos[2])<radius+2 then take(300+i,8) end
 end
 local function crosses(pos)
  return old<pos[1] and s.d>=pos[1] and math.abs(s.x-pos[2])<8
 end
 for _,pos in M.boosts do if crosses(pos) then s.boost=1.5 end end
 for _,pos in M.hurdles do if crosses(pos) and s.y<2.8 then s.slow=.5 end end
 if old<360 and s.d>=360 then
  s.a=M.element(s.x);s.growth=math.max(16,s.growth)
  P.discover(s.profile,M.forms[s.a])
 end
 if old<1320 and s.d>=1320 then
  s.b=M.element(s.x);s.growth=math.max(65,s.growth)
  P.discover(s.profile,M.hybrids[s.a][s.b])
 end
 if s.d>=2520 then
  s.payout=P.finish(s.profile,s.e,s.score,s.lap)
  print("Finish",s.lap,s.e,s.score,s.payout,s.profile.coins)
  s.lap+=1;s.burst=0;reset(s)
 end
end
local acc=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
 acc+=dt
 for _,s in states do tickRace(s,math.min(dt,.1)) end
 if acc<1/20 then return end
 acc=0
 local pack={}
 for p,s in states do
  if s.ready then pack[p.Name]={s.d,s.x,s.y,s.a,s.b,s.burst,s.home,s.boost,s.slow,s.trail} end
 end
 for p,s in states do
  if s.ready then
   local hits={}
   for id in s.seen do table.insert(hits,id) end
   event:FireClient(p,pack,hits,s.e,s.chain,s.lap,s.profile.coins,s.dash,s.power,s.paused,s.score,s.profile.best,s.home,s.profile.known,s.payout,s.growth,s.owned)
  end
 end
end)
print("Rushbeast race server ready")
