-- Shared, deterministic course and shop data. All payouts and ownership run on the server.
local T={}
T.worlds={
 -- Name, speed level, completed laps, hundredths of normal income, rival, hit goal
 {"Petal Park",0,0,100,"Mochi",5},
 {"Frost Peak",2,1,150,"Flurry",6},
 {"Magma Mile",4,3,200,"Pepper",6},
 {"Jelly Reef",7,6,300,"Boba",7},
 {"Starfall",10,10,400,"Nova",8},
}
-- Permanent IDs. The displayed creature always hatches from its egg.
T.eggs={
 {"Pip",250,"+2 speed   +2.5 range","Common","Peach egg",1,{217,121,130}},
 {"Kiko",1800,"+2 range   +10% credits","Uncommon","Tangerine egg",3,{25,146,101}},
 {"Cosmo",7800,"+3 range   +25% credits","Rare","Orbit egg",5,{54,119,204}},
 {"Mallow",19000,"+6 range   +36% credits","Epic","Cloud egg",6,{131,73,203}},
 {"Saffron",52000,"+4 range   +40% credits","Legendary","Dragon egg",7,{195,104,17}},
 {"Luma",125000,"+5 range   +60% credits","Mythic","Aurora egg",8,{185,47,114}},
}
-- Speed, percent bonus credits, pickup studs, extra dash seconds, and gate multiplier.
T.base={
 {2,0,2.5,.06,1.20},
 {6,10,2,.12,1.12},
 {3,25,3,.08,1.55},
 {5,36,6,.10,1.28},
 {12,40,4,.22,1.52},
 {9,60,5,.17,2},
 {14,75,7,.28,2.25},
 {8,32,5,.24,1.4},{13,50,5,.22,1.95},{11,45,6,.16,1.65},{46,100,10,.4,3},
}
T.reward={"Prism",0,"Full collection","Secret","Rainbow egg",9,{165,74,190}}
T.stats={"Speed","Credits","Pickup","Dash time","Gate boost"}
T.steps={1,5,.5,.025,.10}
T.fees={300,950,2800,7600,19000}
T.special={
 [8]={"Fern",0,"Meadow Egg","Meadow","Meadow Egg",10,{31,146,101}},
 [9]={"Halo",0,"Rainbow Egg","Rainbow","Rainbow Egg",11,{157,73,203}},
 [10]={"Puddle",0,"Picnic quest","Quest","Star hunt",12,{44,119,204}},
 [11]={"Pogo",0,"Rebirth 10","Starlight","Rebirth 10",13,{218,82,106}},
}
function T.spec(id) return if id==7 then T.reward else T.eggs[id] or T.special[id] end
T.goals={0,3,6,9,0}
T.tiers={"GOOD!","VERY GOOD!","EXCELLENT!","BRILLIANT!","SUPERSTAR!"}
function T.combo(n) return 1+.5*math.min(6,math.floor(n/2)) end
T.tricks={"Flip","Twirl","Star hop"}
T.order={"Arcjaw","Roseflare","Groveback","Comet Fang","Sparkvine","Kiln King","Stormroot","Thunderwing","Bramblecoal"}
T.missions={
 {"First flight","Earn 150 race credits",150,"500 credits","race",500},
 {"Find your rhythm","Hit 4 gates in a row",4,"Twirl trick","streak",0},
 {"Sky surfer","Ride a pet at the plaza",1,"1,250 credits","ride",1250},
 {"Little explorer","Visit the 4 shop counters",4,"Meadow Egg","shops",0},
 {"Picnic trail","Collect 3 picnic stars in the plaza",3,"Puddle pet","stars",0},
 {"Meteor dancer","Dash through 10 red gates",10,"Star hop trick","dash",0},
 {"High flyer","Jump through 10 yellow gates",10,"3,000 credits","jump",3000},
 {"Golden ticket","Finish 5 laps",5,"Rainbow Egg","laps",0},
 {"Element expert","Discover all 9 hybrids",9,"Permanent +25% race income","forms",0},
 {"Sky chase","Catch 3 flying rivals",3,"5,000 credits","catch",5000},
}
T.timed={{"Meadow Egg",600,8,4,2500},{"Rainbow Egg",1800,9,5,12000}}
T.routes={"Ember • Smash walls","Volt • Surge ahead","Bloom • Pull in sparks"}
T.passives={"Ember • Stronger smashes","Volt • Faster dash recharge","Bloom • Wider pickup"}
function T.recipe(a,b)
 return ({"Ember","Volt","Bloom"})[a].." + "..({"Ember","Volt","Bloom"})[b]
end
function T.rarity(a,b)
 return if a~=2 and b~=2 and a~=b then "Epic" elseif a==2 and b==2 then "Common" else "Rare"
end
function T.need(a,b)
 return if T.rarity(a,b)=="Epic" then 5 elseif a==2 and b==2 then 8 else 4
end
function T.level(p,id,i)
 local track=p.training and p.training[tostring(id)]
 return if track then track[i] or 0 else 0
end
T.charmNames={"Comet","Honeybee","Clover","Lightning","Seashell"}
T.charmBoost={8,30,4,.18,.65}
T.charmText={"+8 speed","+30% credits","+4 pickup range","+0.18s dash","+0.65x gate boost"}
function T.charm(rank)
 return (rank-1)%5+1
end
function T.gift(rank)
 return 3+(rank-1)%4
end
function T.rateFor(rank)
 return if rank==0 then 1 else 1.5+rank*.5
end
function T.value(p,id,i)
 if not id or id==0 then return if i==5 then 1 else 0 end
 local equipped=p.charm or 0
 local boost=if id==p.pet and equipped>0 and T.charm(equipped)==i then T.charmBoost[i] else 0
 return T.base[id][i]+T.level(p,id,i)*T.steps[i]+boost
end
function T.price(id,level)
 return if level<5 then math.floor(T.fees[level+1]*(1+(id-1)*.25)) else nil
end
function T.display(i,num)
 if i==1 then return "+"..num end
 if i==2 then return "+"..num.."%" end
 if i==3 then return "+"..num.." studs" end
 if i==4 then return string.format("%.3fs",.30+num) end
 return string.format("%.2fx",num)
end
function T.count(mask,n)
 local total=0
 for i=0,n-1 do if bit32.band(mask,2^i)~=0 then total+=1 end end
 return total
end
function T.collection(p,M)
 local forms=0
 for _,n in M.forms do if p.known[n] then forms+=1 end end
 for _,row in M.hybrids do for _,n in row do if p.known[n] then forms+=1 end end end
 return T.count(p.shells,6)+T.count(p.eggs,6)+T.count(p.wardrobe,3)+forms,forms
end
function T.eggLock(index,finishes,catches)
 local n=0
 for i=0,4 do if bit32.band(catches,2^i)~=0 then n+=1 end end
 if index==4 and finishes<3 then return "Finish 3 laps   ("..finishes.."/3)" end
 if index==5 and n<3 then return "Catch 3 different rivals   ("..n.."/3)" end
 if index==6 and n<5 then return "Catch all 5 rivals   ("..n.."/5)" end
 return nil
end
-- Cosmetic IDs remain stable across releases. Zero means no paid product has been configured.
T.wear={
 {name="Berry bow",price=450,perk="+2 pickup range",range=2,passId=0},
 {name="Sky scarf",price=1600,perk="+3 speed",speed=3,passId=0},
 {name="Honey crown",price=4200,perk="+10% race credits",credits=10,passId=0},
 {name="Daisy chain",price=0,perk="+4 pickup range",range=4},
 {name="Aurora wings",price=0,perk="+25% race credits",credits=25},
}
function T.bonus(id,attribute)
 local wearable=T.wear[id]
 return if wearable then wearable[attribute] or 0 else 0
end
T.speed={80,250,650,1200,2200,3600,6000,9500,14500,21000,32000,48000,70000,110000,180000,260000}
T.cost={double=12500,nest=900,magnet=3400}
T.actions={"DASH","JUMP","STEER"}

T.targets={64,53,46,40,35}
function T.unlocked(p)
 return p.islands or 1
end
function T.destination(p)
 return math.clamp(p.route,1,T.unlocked(p))
end
function T.qualified(world,seconds)
 return seconds>0 and seconds<=T.targets[world]
end
function T.rate(world,laps)
 return if laps>=10 then math.max(400,T.worlds[world][4]) else T.worlds[world][4]
end
function T.income(world,double,pet,laps,wear,p)
 local bonus=T.value(p or {},pet,2)+T.bonus(wear,"credits")
 return T.rate(world,laps or 0)*(if double then 2 else 1)*(100+bonus)*(if p and p.prism then 1.5 else 1)*(if p and p.expert then 1.25 else 1)*T.rateFor(if p then p.rebirths or 0 else 0)/10000
end
-- First target always faces the starting lane. Later laps move the gates and the pickups with them.
local patterns={
 {0,-1,1,0,-1,0,1,-1,0,1,0,-1},
 {0,1,-1,1,0,-1,0,1,-1,0,1,0},
 {0,-1,0,1,-1,1,0,1,-1,1,0,-1},
 {0,1,0,-1,1,-1,1,0,-1,0,1,-1},
 {0,-1,1,-1,0,1,-1,0,1,-1,1,0},
}
local actions={1,2,3,1,2,3,1,2,3,1,2,1}
function T.height(d)
 local t=math.clamp((d-2390)/126,0,1)
 return 17*math.sin(math.pi*t)^2
end
function T.course(world,lap)
 local map={bells={},gates={},sparks={},boxes={},pads={},hurdles={},clusters={},cores={}}
 local lanes=patterns[world]
 local sign=if lap%2==1 then 1 else -1
 for i=1,12 do
  local sector=math.floor((i-1)/2)
  local d=sector*420+(if i%2==1 then 150 else 308)
  if i==12 then d=2372 end
  local x=lanes[i]*sign*21
  if i==5 and x>0 then x=0 end -- avoid pointing into the optional gap
  local kind=if i<=2 then actions[i] else actions[3+(i-3+world-1+math.floor((lap-1)/2))%10]
  if kind==3 and x==0 then x=if i==5 then -21 else 21*sign end
  if (i==5 or i==6) and x>0 then x=if kind==3 then -21 else 0 end
  local last=map.gates[i-1]
  if last and last.kind==1 and kind==1 then kind=2 end
  if kind==1 then table.insert(map.boxes,{d,x}) end
  if kind==2 then table.insert(map.hurdles,{d,x}) end
  if kind==3 then table.insert(map.pads,{d,x}) end
  map.gates[i]={d=d,x=x,kind=kind}
  if i==3 or i==7 or i==9 then
   table.insert(map.bells,{d+81,if x==0 then -21*sign else -x})
  end
  if i%2==0 then
   -- Alternate side route with energy cores for steering away from the rival.
   local side=if x==0 then -sign*21 else -x
   table.insert(map.cores,{d-8,side})
   for j=1,4 do table.insert(map.clusters,{d-54+j*9,side}) end
  end
 end
 local j=1
 for i=1,168 do
  local d=12+(i-1)*15
  while j<=12 and d>map.gates[j].d do j+=1 end
  local before=map.gates[j-1] or {d=0,x=0}
  local after=map.gates[j] or {d=2520,x=0}
  local u=math.clamp((d-before.d-14)/(after.d-before.d-46),0,1)
  local x=before.x+(after.x-before.x)*u*u*(3-2*u)
  table.insert(map.sparks,{d,x})
 end
 return map
end
return T
