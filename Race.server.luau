local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local M=require(rs.Course)
local event=rs.Race
local Saves=require(script.Parent.Saves)
local states={}
local Ranks=require(script.Parent.Ranks)
rs.Standings.OnServerEvent:Connect(function(p)
 local s=states[p]
 if not s or not s.ready or os.clock()-(s.rankingAt or -20)<8 then return end
 s.rankingAt=os.clock()
 Ranks.ask(p,rs.Standings)
end)
local Plaza=require(script.Parent.Plaza)
local Clock=require(script.Parent.LapClock)
local L=require(script.Parent.Loadouts)
local Tour=require(rs.Tour)
local E=require(script.Parent.Economy)
local S=require(script.Parent.Season)
local Showcase=require(script.Parent.Showcase)
local Settings=require(rs.Settings)
local function initGear(s)
 local profile=s.profile
 for key,max in {theme=3,style=5,garden=31} do
  local n=profile[key]
  if type(n)~="number" or n%1~=0 or n<1 or n>max then profile[key]=nil end
 end
 if profile.style==5 and profile.garden~=31 then profile.style=1 end
 s.stats=L.stats(profile,profile.selection,M)
 profile.selection=s.stats.key
 if type(profile.records)~="table" then profile.records={Explorer=profile.best} end
 for _,key in {"Explorer","Collector","Sprinter"} do
  local record=profile.records[key]
  if type(record)~="number" or record%1~=0 or record<0 then profile.records[key]=0 end
 end
end
local Slots=require(script.Parent.IslandSlots)
local capacity=math.max(Slots.MAX_SLOTS,players.MaxPlayers)
local slots=Slots.new(capacity)
local Meteor=require(script.Parent.Meteor)
local shower=Meteor.new(os.clock())
local starters={}
local function retireStarter(id)
 if shower.phase~="active" or not starters[id] then return end
 starters[id]=nil
 local remaining=0
 for _ in starters do remaining+=1 end
 -- Only reduce a target that the remaining team can no longer reach.
 local capacity=shower.total
 for racer in starters do
  local entry=shower.users[tostring(racer)]
  capacity+=10-(if entry then #entry.stars else 0)
 end
 if remaining>0 and capacity<shower.goal then
  shower.goal=math.min(shower.goal,math.max(remaining*5,shower.total))
 end
end
local function owns(p,s)
 return s.home and slots:target(p.UserId)==p.UserId
end
local function selectGear(p,s,key)
 if not owns(p,s) or s.mode=="PRACTICE" or not L.unlocked(s.profile,key,M) then return end
 if s.profile.selection~=key then
  s.profile.selection=key
  Saves.queue(s)
 end
end
local function display(p,s)
 local id=slots:target(p.UserId)
 local host=if id and id~=p.UserId then players:GetPlayerByUserId(id) else nil
 local other=if host then states[host] else nil
 if not other or not other.ready then return p,s end
 return host,other
end
local function visit(p,s,step)
 if not s.home or s.retryBusy or (step~=1 and step~=-1 and step~=0) then return end
 if step==0 then slots:visit(p.UserId,p.UserId);return end
 local current=slots:slot(slots:target(p.UserId))
 if not current then return end
 local bySlot={}
 for peer,data in states do
  local index=slots:slot(peer.UserId)
  if index and data.ready then bySlot[index]=peer.UserId end
 end
 for i=1,capacity do
  local nextId=bySlot[(current-1+i*step)%capacity+1]
  if nextId then slots:visit(p.UserId,nextId);return end
 end
end
local function shop(p,s,n)
 if not owns(p,s) or s.mode=="PRACTICE" or type(n)~="number" or not M.trails[n] then return end
 local id=tostring(n)
 local price=M.trails[n][2]
 if not s.owned[id] and s.profile.coins>=price then
  s.profile.coins-=price;s.owned[id]=true
 end
 if s.owned[id] then s.trail=n;Saves.queue(s) end
end
local C=require(script.Parent.Contracts)
local function today() return math.floor(os.time()/86400) end
local P=require(rs.Progression)
local function extra(s,amount,paid)
 amount=math.floor(amount*Tour.rateFor(s.profile.rebirths))
 local diff=amount-(paid or 0)
 s.profile.coins+=diff;s.profile.lifetime+=diff
 if not s.result then s.earned+=amount;S.progress(s.profile,"race",amount) end
end
local function discover(s,name)
 local amount=P.discover(s.profile,name)
 if amount>0 then
  extra(s,amount,amount)
  E.complete(s.profile);Saves.queue(s)
 end
end
local function daily(s,kind,value)
 local day=today()
 if day~=s.daily.day then s.daily=C.normalize(nil,day) end
 local reward=C.record(s.daily,kind,value)
 if reward>0 then
  extra(s,reward)
  Saves.queue(s)
 end
end
if game:GetService("RunService"):IsStudio() then
 assert(S.test() and E.test() and Showcase.test(M) and Ranks.test())
 print("Sprout shop, income, 100 routes, skill gates and trophy tests passed")
 assert(Clock.test())
 assert(Plaza.test())
 print('Rushbeast two-visitor state tests passed')
 assert(C.test())
 Saves.test()
 print("Rushbeast contracts and save tests passed")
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
 s.clock=nil;s.aim=nil;s.invalid=false;s.result=nil;s.elapsed=0
 s.d,s.x,s.y,s.v,s.e,s.a,s.b,s.dash,s.power,s.time,s.chain=0,0,0,0,0,0,0,0,0,0,0
 initGear(s)
 E.start(s)
 s.seen={};s.newHits={}
 s.boost=0;s.slow=0;s.score=0;s.growth=0;s.burst=0
 s.last=-10;s.lateral=0;s.fall=nil;s.safety=false;s.rescue=0;s.jumpBuffer=0
end
local function loaded(s)
 s.offline=E.init(s.profile,os.time())
 s.lap=s.profile.finishes+1
 local prefs=Settings.normalize(s.profile.prefs)
 if s.profile.reduced~=nil then prefs.motion=s.profile.reduced==true end
 s.profile.prefs=prefs;s.profile.reduced=prefs.motion
 reset(s)
end
local function fresh()
 local s={daily=C.normalize(nil,today()),mode="LOADING",trail=0,owned={},axis=0,paused=false,lap=1,profile=P.new(),home=false,ready=false,rate=0}
 loaded(s)
 return s
end
local function retryProfile(p,s,open,release)
 if not s.home or Saves.retryStatus(s)~="READY" then return end
 s.retryBusy=true
 local island=s.islandVersion
 local freshState=fresh()
 local ok=open("u_"..p.UserId,freshState)
 s.nextRetry=os.clock()+20
 if ok and states[p]==s and s.home and island==s.islandVersion then
  freshState.daily=C.normalize(freshState.daily,today())
  loaded(freshState)
  freshState.home=true;freshState.loaded=true;freshState.requested=true;freshState.ready=true
  freshState.rate=s.rate;freshState.restored=true
  states[p]=freshState
 elseif ok then
  release(freshState,true)
 end
 s.retryBusy=false
end
if game:GetService("RunService"):IsStudio() then
 local p={UserId=-777}
 local s=fresh();s.mode="PRACTICE";s.home=true;s.profile.coins=500
 states[p]=s
 local released=false
 retryProfile(p,s,function(_,candidate)
  assert(candidate.profile.coins==0)
  s.islandVersion=1
  return true
 end,function() released=true end)
 assert(released and states[p]==s and s.profile.coins==500)
 s.nextRetry=0
 retryProfile(p,s,function() return false end,function() error("Unexpected release") end)
 assert(states[p]==s and s.profile.coins==500 and s.nextRetry>os.clock())
 s.nextRetry=0
 retryProfile(p,s,function(_,candidate)
  candidate.profile.finishes=4;candidate.profile.coins=75;candidate.mode="STUDIO"
  return true
 end,function() error("Unexpected release") end)
 assert(states[p].lap==5 and states[p].profile.coins==75 and states[p].home and states[p].ready)
 states[p]=nil
 print("Rushbeast profile retry tests passed")
end
if game:GetService("RunService"):IsStudio() then
 assert(Slots.test() and Meteor.test() and L.test(M))
 local a,b={UserId=-51},{UserId=-52}
 local x,y=fresh(),fresh()
 x.ready=true;x.home=true;y.ready=true;x.profile.coins=100;y.profile.coins=300
 states[a]=x;states[b]=y;slots:join(a.UserId);slots:join(b.UserId)
 visit(a,x,1);assert(slots:target(a.UserId)==b.UserId and not owns(a,x))
 x.profile.finishes=3
 selectGear(a,x,"Collector");assert(x.profile.selection=="Explorer")
 shop(a,x,1);assert(x.profile.coins==100 and y.profile.coins==300 and not x.owned["1"])
 slots:leave(b.UserId);assert(owns(a,x));shop(a,x,1);assert(x.profile.coins==40)
 selectGear(a,x,"Sprinter");assert(x.profile.selection=="Explorer")
 selectGear(a,x,"Collector");assert(x.stats.key=="Explorer" and x.profile.selection=="Collector")
 reset(x);assert(x.stats.key=="Collector" and x.stats.radiusBonus==2)
 print("Rushbeast loadout assertions passed")
 slots:leave(a.UserId);states[a]=nil;states[b]=nil
 print("Rushbeast guest, shop and meteor assertions passed")
end
local function join(p)
 if states[p] or p.Parent~=players then return end
 local s=fresh()
 states[p]=s
 slots:join(p.UserId)
 Plaza.bind(p,slots:slot(p.UserId),function() return states[p] end)
 Saves.open("u_"..p.UserId,s)
 if states[p]~=s then Saves.save(s,true);return end
 s.daily=C.normalize(s.daily,today())
 loaded(s)
 s.loaded=true
 s.ready=s.requested==true
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(function(p)
 local s=states[p];states[p]=nil
 Plaza.clear(p);retireStarter(p.UserId)
 for _,id in slots:leave(p.UserId) do
  local peer=players:GetPlayerByUserId(id)
  if peer and states[peer] then states[peer].leftUntil=os.clock()+2.5 end
 end
 if s and s.loaded then Saves.save(s,true) end
end)
game:BindToClose(Saves.shutdown)
local function choose(p,s,action,lap)
 if not s.result or lap~=s.lap then return false end
 local won=s.result[1]
 if action=="next" and won and s.profile.speed>=Tour.goals[s.world] then s.profile.route=s.world%#Tour.worlds+1;s.profile.islands=math.max(s.profile.islands,s.profile.route)
 elseif action=="lobby" or (won and action=="stay") or (not won and action=="retry") then s.profile.route=s.world
 else return false end
 if action=="lobby" then Plaza.enter(p,s) end
 s.lap+=1;s.paused=false;s.axis=0;reset(s)
 Saves.queue(s)
 return true
end
if game:GetService("RunService"):IsStudio() then
 local z=fresh()
 z.result={false};assert(not choose(nil,z,"next",1) and not choose(nil,z,"stay",1))
 assert(choose(nil,z,"retry",1) and z.world==1 and not choose(nil,z,"retry",1))
 z.result={true};z.profile.islands=2
 assert(choose(nil,z,"stay",2) and z.world==1 and z.lap==3)
 z.result={true}
 assert(not choose(nil,z,"next",2) and choose(nil,z,"next",3) and z.world==2)
 z.result={true}
 assert(not choose(nil,z,"next",4))
 z.profile.speed=2
 assert(not choose(nil,z,"next",4))
 z.profile.speed=3
 assert(choose(nil,z,"next",4) and z.world==3)
 print("Pogo finish choices, speed gate, time lock and duplicate responses passed")
end
event.OnServerEvent:Connect(function(p,k,n,index,serial)
 local s=states[p]
 if not s or s.rate>50 then return end
 s.rate+=1
 if k=="ready" then
  if not s.requested then s.requested=true;s.ready=s.loaded==true
  elseif s.ready and os.clock()-(s.resyncAt or -3)>2 then
   s.resyncAt=os.clock();table.clear(s.newHits)
   for id in s.seen do table.insert(s.newHits,id) end
  end
 elseif not s.loaded or not s.ready then return
 elseif s.result then
  if k=="buy" and n=="speed" and s.result[1] and s.mode~="PRACTICE" and s.profile.speed<Tour.goals[s.world] then
   if E.buy(s.profile,n,index,os.time()) then
    if s.profile.speed>=Tour.goals[s.world] then s.profile.islands=math.max(s.profile.islands,s.result[6]) end
    Saves.queue(s)
   end
  elseif k=="finishChoice" then choose(p,s,n,index) end
 elseif k=="buy" then
  if s.mode=="PRACTICE" or s.retryBusy or (s.home and not owns(p,s)) or os.clock()-(s.lastBuy or -1)<.22 then return end
  s.lastBuy=os.clock()
  local receipt=E.buy(s.profile,n,index,os.time()) or S.act(s,n,index,serial)
  if receipt then
   s.receipt=(s.receipt or 0)+1;s.message=receipt
   E.complete(s.profile)
   if n=="rebirth" and s.clock then s.invalid=true;Clock.invalidate(s.clock) end
   Saves.queue(s,n=="rebirth" or n=="gift" or n=="mission" or n=="present")
  end
 elseif k=="plinth" and owns(p,s) and s.mode~="PRACTICE" and os.clock()-(s.lastSwap or -1)>.25 then
  s.lastSwap=os.clock()
  if Showcase.cycle(s.profile,M,n) then Saves.queue(s) end
 elseif k=="hideSteeringTip" and not s.home and not s.lobby and n==s.lap then
  -- Repeated taps or delayed requests must never turn the hint back on.
  if s.profile.prefs.steeringTip then
   s.profile.prefs.steeringTip=false
   Saves.queue(s,true)
  end
 elseif k=="option" and owns(p,s) and Settings.toggle(s.profile.prefs,n) then
  s.profile.reduced=s.profile.prefs.motion;Saves.queue(s)
 elseif k=="mute" and os.clock()-(s.lastMute or -1)>.25 then
  s.lastMute=os.clock();s.profile.mute=not s.profile.mute;Saves.queue(s)
 elseif s.lobby then if Plaza.action(p,s,k,n) then Saves.queue(s) end
 elseif k=="lobby" and not s.retryBusy then
  slots:visit(p.UserId,p.UserId)
  s.islandVersion=(s.islandVersion or 0)+1
  s.home=false
  if s.clock then s.invalid=true;Clock.invalidate(s.clock) end
  Plaza.enter(p,s)
 elseif k=="visit" then visit(p,s,n)
 elseif k=="retry" and owns(p,s) then retryProfile(p,s,Saves.open,Saves.save)
 elseif k=="theme" and owns(p,s) and type(n)=="number" and n%1==0 and n>=1 and n<=3 then
  s.profile.theme=n;Saves.queue(s)
 elseif k=="motion" and owns(p,s) and type(n)=="boolean" then s.profile.reduced=n;s.profile.prefs.motion=n;Saves.queue(s)
 elseif k=="gear" then selectGear(p,s,n)
 elseif k=="trail" then shop(p,s,n)
 elseif k=="home" then
  slots:visit(p.UserId,p.UserId)
  s.islandVersion=(s.islandVersion or 0)+1
  s.home=not s.home;s.axis=0;s.aim=nil;s.lateral=0
  if s.clock then s.invalid=true;Clock.invalidate(s.clock) end
 elseif k=="steerTo" and not s.paused and not s.home and index==s.lap and s.rescue<=0 then
  if type(n)=="number" and n>=-32 and n<=32 then
   s.aim=n;s.axis=0;s.lateral=0
  end
 elseif k=="axis" and not s.paused and not s.home and type(n)=="number" and n==n then s.aim=nil;s.axis=math.clamp(n,-1,1)
 elseif k=="resume" and not s.home then s.paused=false;s.axis=0
 elseif (k=="stop" or k=="pause") and not s.home then
  s.paused=k=="pause" or not s.paused
  s.axis=0;s.aim=nil;s.lateral=0
  if s.paused and s.clock then s.invalid=true;Clock.invalidate(s.clock) end
 elseif not s.paused and not s.home then
  if k=="dash" and s.dash<=0 then s.dash=(if s.b==2 then 1.8 else 2.4)+s.stats.dashPenalty;s.burst=.3+Tour.value(s.profile,s.profile.pet,4);s.dashAt=s.time
  elseif k=="jump" then s.jumpBuffer=.12
  elseif k=="power" and s.a>0 and s.power<=0 then s.power=6;daily(s,"power") end
 end
end)
for _,p in players:GetPlayers() do task.spawn(join,p) end
local function topSpeed(s)
 return if s.profile.pet==11 and s.profile.rebirths>=10 then 216 else 144
end
local function tickRace(s,dt)
 if not s.ready or s.paused or s.home or s.lobby then return end
 if not s.clock then s.clock=Clock.new(os.clock()-dt/s.pace) end
 s.elapsed+=dt/s.pace
 s.time+=dt
 if s.rescue>0 then
  s.rescue=math.max(0,s.rescue-dt)
  s.y=math.max(-14,s.y-32*dt)
  if s.rescue==0 then
   s.d=M.gap.checkpoint;s.safety=true;s.x=0;s.aim=nil;s.lateral=0;s.y=0;s.v=0;s.fall=nil
  end
  return
 end
 if s.jumpBuffer>0 and s.y==0 then s.v=46;s.jumpAt=s.time;s.jumpBuffer=0;s.fall=nil end
 s.jumpBuffer=math.max(0,s.jumpBuffer-dt)

 s.dash=math.max(0,s.dash-dt)
 s.power=math.max(0,s.power-dt)
 s.burst=math.max(0,(s.burst or 0)-dt)
 local speed=if s.growth>=65 then 48 elseif s.growth>=16 then 42 else 36
 s.boost=math.max(0,s.boost-dt);s.slow=math.max(0,s.slow-dt)
 speed=math.min(54,speed+s.stats.speedBonus)
 if (s.a==2 and s.power>4.8) or s.boost>0 then speed=54 end
 s.rush=math.max(0,s.rush-dt)
 s.portal=math.max(0,s.portal-dt)
 if s.portal>0 then speed+=s.kick end
 speed+=2*s.profile.speed+Tour.value(s.profile,s.profile.pet,1)+Tour.bonus(s.profile.wear,"speed")
 if s.rush>0 then speed+=18 end
 if s.slow>0 then speed*=.68 end
 s.raceSpeed=speed+(if s.burst>0 then 36 else 0)
 local old,x0=s.d,s.x
 s.d+=math.min(s.raceSpeed,topSpeed(s)/s.pace)*dt
 local sideSpeed=math.max(36+s.profile.speed,s.raceSpeed*.59)
 if s.aim then
  -- A short drag can finish within a fraction of a second. Never overshoot.
  local step=math.max(sideSpeed,70)*dt
  s.x+=math.clamp(s.aim-s.x,-step,step)
 else
  s.lateral+=(sideSpeed*s.axis-s.lateral)*(1-math.exp(-22*dt))
  s.x=math.clamp(s.x+s.lateral*dt,-32,32)
 end
 s.y=math.max(0,s.y+s.v*dt-67.5*dt*dt)
 s.v-=135*dt
 local gap=M.gap
 if s.safety and s.d<gap.finish then s.x=math.min(s.x,gap.edge-3) else s.safety=false end
 if s.d>=gap.start and s.d<gap.finish and s.x>gap.edge and s.y==0 then
  if s.v< -14 then s.fall=.11 else s.fall=(s.fall or 0)+dt end
  if s.fall>.10 then
   s.invalid=true;Clock.invalidate(s.clock);s.rescue=.48;s.burst=0;s.boost=0;s.jumpBuffer=0
   return
  end
 else s.fall=nil end
 if s.y==0 then s.v=0 end
 E.targets(s)
 for i,bonus in s.map.bells do
  if old<bonus[1] and s.d>=bonus[1] and math.abs(s.x-bonus[2])<8 and (s.y>1.3 or s.burst>0) then
   local gain=E.pay(s,"bell"..i,220)
   if gain>0 then s.bonusHits+=1;s.score+=1200;s.rush=math.max(s.rush,1.35);S.receipt(s,"Sky bell!   +"..gain.." cr") end
  end
 end
 if s.d>=2390 and s.strikes>=Tour.worlds[s.world][6] then
  s.flown=true
  s.y=math.max(s.y,Tour.height(s.d))
  if not s.vault and math.abs(s.d-2453)<=9 and math.abs(s.x)<=12 then
   s.vault=true
   s.score+=5000
   E.pay(s,"vault",400)
  end
 end
 if s.time-s.last>2.5 then s.chain=0 end
 local function take(i,value)
  if s.seen[i] then return end
  s.seen[i]=true;table.insert(s.newHits,i)
  s.e+=value;s.chain+=1;s.last=s.time
  s.score+=100*(if i>=200 and i<300 then 4 else value)*P.mult(s.chain)
  E.pay(s,tostring(i),value*10)
  s.growth+=value
  daily(s,if i>=500 then "spark" elseif i>=300 then "core" elseif i>=200 then "smash" else "spark")
 end
 local radius=if s.a==3 and s.power>4 then 16 elseif s.b==3 then 8 else 5
 radius+=s.stats.radiusBonus+Tour.value(s.profile,s.profile.pet,3)+Tour.bonus(s.profile.wear,"range")+(if s.profile.magnet then 3 else 0)+(if s.rush>0 then 8 else 0)
 local center=math.floor(s.d/15)+1
 for i=math.max(1,center-2),math.min(168,center+2) do
  local d,x=table.unpack(s.map.sparks[i])
  if (s.d-d)^2+(s.x-x)^2<=radius^2 then take(i,1) end
 end
 for i,pos in s.map.clusters do
  if (s.d-pos[1])^2+(s.x-pos[2])^2<=radius^2 then take(500+i,1) end
 end
 for i,pos in s.map.boxes do
  local gap=pos[1]-s.d
  if math.abs(s.x-pos[2])<7 and not s.seen[200+i] then
   local armored=pos[1]>1320 and pos[2]~=0
   if gap>=-3 and ((s.time-s.dashAt<.85 and gap<8) or (not armored and s.a==1 and s.power>5.6 and gap<36)) then
    take(200+i,if s.b==1 then 6 else 4)
   elseif gap<=0 and old<pos[1] and s.y<2.8 then
    s.slow=.28
   end
  end
 end
 for i,pos in s.map.cores do
  if math.abs(s.d-pos[1])<6 and math.abs(s.x-pos[2])<radius+2 then take(300+i,8) end
 end
 local function crosses(pos)
  return old<pos[1] and s.d>=pos[1] and math.abs(s.x-pos[2])<8
 end
 for _,pos in s.map.pads do if crosses(pos) then s.boost=1.5 end end
 for _,pos in s.map.hurdles do if crosses(pos) and s.y<2.8 and s.time-s.jumpAt>.86 then s.slow=.5 end end
 if old<360 and s.d>=360 then
  s.a=M.element(s.x);s.growth=math.max(16,s.growth)
  discover(s,M.forms[s.a])
 end
 if old<1320 and s.d>=1320 then
  s.b=M.element(s.x);s.growth=math.max(65,s.growth)
  discover(s,M.hybrids[s.a][s.b])
  S.hybrid(s)
  local rarity=Tour.rarity(s.a,s.b)
  E.pay(s,"fusion",if rarity=="Epic" then 190 elseif rarity=="Rare" then 90 else 30)
 end
 if s.d>=2520 then
  s.profile.records[s.stats.key]=math.max(s.profile.records[s.stats.key],s.score)
  s.lastLap,s.newBest=Clock.finish(s.clock,os.clock(),s.profile,s.stats.key)
  local base=P.finish(s.profile,s.e,s.score,s.lap)
  if base>0 then
   E.pay(s,"finish",450+math.min(250,s.e))
   extra(s,base,base)
   s.lastStrikes=s.strikes
   s.profile.claims={}
  end
  daily(s,"finish",M.hybrids[s.a][s.b])
  s.d=2520;s.axis=0;s.burst=0;s.paused=true
  S.progress(s.profile,"laps",1)
  s.payout=s.earned
  local seconds=math.ceil(s.elapsed*100-1e-6)/100
  local won=Tour.qualified(s.world,seconds)
  if won and s.profile.speed>=Tour.goals[s.world] then s.profile.islands=math.max(s.profile.islands,math.min(s.world+1,#Tour.worlds)) end
  s.result={won,seconds,s.payout,s.score,s.strikes,s.world%#Tour.worlds+1,s.peak}
  Saves.queue(s,true)
  print("Finish",s.lap,seconds,s.payout,s.score,won)
 end
end
local function updateShower(now)
 local active=0
 for _,s in states do if s.ready and not s.home and not s.lobby and not s.paused then active+=1 end end
 if Meteor.update(shower,now,active)=="start" then
  starters={}
  for p,s in states do if s.ready and not s.home and not s.lobby and not s.paused then starters[p.UserId]=true end end
 end
 if shower.phase~="active" then return end
 for p,s in states do
  if s.ready and not s.home and not s.lobby and not s.paused then
   for i,pos in M.stars do
    if math.abs(s.d-pos[1])<7 and math.abs(s.x-pos[2])<7 then Meteor.collect(shower,p.UserId,i) end
   end
  end
 end
 for p,s in states do
  if s.ready then
   local reward=Meteor.claim(shower,p.UserId)
   if reward>0 then
    extra(s,reward);Saves.queue(s)
   end
  end
 end
end
local function eventView(p)
 if shower.phase=="idle" then return nil end
 local user=shower.users[tostring(p.UserId)]
 local warning=shower.phase=="warn"
 local left=math.ceil((if warning then shower.startAt else shower.endsAt)-os.clock())
 return {warning,left,shower.total,shower.goal,if user then user.stars else {},user~=nil and user.claimed}
end
local acc=0
local last=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
 acc+=dt
 if os.clock()>last then
  last=os.clock()+1
  Saves.pump()
  for _,s in states do if s.loaded and s.daily.day~=today() then s.daily=C.normalize(nil,today()) end end
 end
 for p,s in states do
  if s.ready and p.Presence==Enum.PlayerPresence.Connected then
   if s.mode~="PRACTICE" then
    s.playCarry=(s.playCarry or 0)+math.min(dt,1)
    if s.playCarry>=1 then
     s.playCarry-=1
     local q=s.profile.passport
     q.play+=1
     if s.lobby and s.relax then local n=math.floor(3*Tour.rateFor(s.profile.rebirths));s.profile.coins+=n;s.profile.lifetime+=n end
     if q.play%600==0 then S.receipt(s,"Egg ready in the plaza!");Saves.queue(s,true) end
    end
   end
   if s.lobby then Plaza.step(p,s) end
  end
  s.rate=math.max(0,s.rate-dt*35)
  -- Scale the whole simulation so lateral reach and jump distances stay consistent.
  local pace=Tour.rateFor(s.profile.rebirths)
  local cruise=math.min(pace,math.max(1,topSpeed(s)/math.max(36,s.raceSpeed)))
  s.pace=cruise
  local remaining=math.min(dt,.25)*cruise
  while remaining>0 do
   local step=math.min(remaining,1/60)
   tickRace(s,step)
   remaining-=step
  end
 end
 if acc<1/20 then return end
 acc=0
 updateShower(os.clock())
 local pack={}
 for p,s in states do
  if s.ready then Ranks.update(p,s);pack[p.Name]={s.d,s.x,s.y,s.a,s.b,s.burst,s.home,s.boost,s.slow,s.trail,Plaza.packet(s),s.growth,s.rescue,s.profile.pet,s.rush,s.profile.catches,s.profile.wear,s.portal,s.profile.charm,s.world,s.result~=nil,s.paused,s.gold,s.combo} end
 end
 for p,s in states do
  if s.ready then
   -- Race is a reliable, ordered RemoteEvent. Send each collected ID once.
   local hits=s.newHits
   s.newHits={}
   local host,shown=display(p,s)
   local gallery=if s.home then {host.Name,((slots:slot(host.UserId) or 1)-1)%8+1,shown.profile.known,shown.profile.best,shown.profile.theme or 1,Showcase.view(shown.profile,M)} else nil
   local gear=if s.home and host==p then {s.profile.selection,L.unlocked(s.profile,"Collector",M),L.unlocked(s.profile,"Sprinter",M),s.profile.records} else nil
   local timing={Clock.elapsed(s.clock,os.clock()),Clock.best(s.profile,if gear then gear[1] else s.stats.key),s.lastLap or 0,s.newBest==true,s.invalid,s.profile.reduced==true,s.profile.mute==true}
   local pf=s.profile
   local tour={s.world,s.gate,s.strikes,s.lastGate,s.rush,math.min(topSpeed(s),s.raceSpeed*(s.pace or 1)),s.earned,pf.speed,pf.eggs,pf.pet,
    pf.double,pf.nest,pf.magnet,pf.route,Tour.unlocked(pf),s.receipt or 0,s.message or "",s.offline or 0,s.lastStrikes or 0,pf.prefs,pf.catches,pf.finishes,s.flown,s.vault,pf.wardrobe,pf.wear,pf.shells,pf.training,pf.prism,s.portal,s.kick,pf.rebirths,pf.rebornAt,pf.charm,pf.gifts,s.pace or 1,s.elapsed,s.result or false,pf.passport,s.combo,s.peak,pf.expert,s.bonusHits,s.aim or false}
   event:FireClient(p,pack,hits,s.e,s.chain,s.lap,s.profile.coins,s.dash/(s.pace or 1),s.power/(s.pace or 1),s.paused,s.score,s.profile.best,s.home,s.profile.known,s.payout,s.growth,s.owned,s.mode,if s.home then C.summary(s.daily) else "",Saves.retryStatus(s),s.restored==true,gallery,eventView(p),gear,s.stats.key,(s.leftUntil or 0)>os.clock(),timing,tour)
  end
 end
end)
print("Rushbeast Rally race server ready")
