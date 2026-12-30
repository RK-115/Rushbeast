local T=require(game.ReplicatedStorage.Tour)
local E={}
local S=require(script.Parent.Season)
local M=require(game.ReplicatedStorage.Course)
function E.complete(p)
 local total=T.collection(p,M)
 if total==27 and not p.prism then
  p.prism=true
  p.eggs=bit32.bor(p.eggs,64)
  return true
 end
 return false
end
local function int(n,max)
 return type(n)=="number" and n%1==0 and n>=0 and n<=max
end
function E.init(p,now)
 for k,max in {speed=#T.speed,eggs=2047,pet=11,shells=63,wardrobe=31,wear=5,route=5,catches=31} do
  if not int(p[k],max) then p[k]=0 end
 end
 p.rebirths=if int(p.rebirths,100000) then p.rebirths else 0
 p.charm=if int(p.charm,p.rebirths) then p.charm else 0
 p.rebornAt=if int(p.rebornAt,p.finishes) then p.rebornAt else 0
 local gifts=if type(p.gifts)=="table" then p.gifts else {}
 p.gifts={}
 for i=3,6 do
  local id=tostring(i)
  p.gifts[id]=if int(gifts[id],p.rebirths) then gifts[id] else 0
 end
 p.known=if type(p.known)=="table" then p.known else {}
 p.shells=bit32.bor(p.shells,bit32.band(p.eggs,63))
 p.prism=p.prism==true
 p.eggs=if p.prism then bit32.bor(p.eggs,64) else bit32.band(p.eggs,1983)
 S.init(p)
 E.complete(p)
 local old=if type(p.training)=="table" then p.training else {}
 p.training={}
 for id=1,11 do
  local levels=old[tostring(id)]
  if type(levels)=="table" and bit32.band(p.eggs,2^(id-1))>0 then
   local saved=table.create(5,0)
   for i=1,5 do if int(levels[i],5) then saved[i]=levels[i] end end
   p.training[tostring(id)]=saved
  end
 end
 if not int(p.islands,5) or p.islands==0 then
  -- Carry forward islands earned by legacy players. New profiles start in the park.
  p.islands=1
  for i,w in T.worlds do if p.speed>=w[2] or p.finishes>=w[3] then p.islands=i end end
 end
 p.route=T.destination(p)
 if p.pet>0 and bit32.band(p.eggs,2^(p.pet-1))==0 then p.pet=0 end
 if p.pet==0 or (p.wear>0 and bit32.band(p.wardrobe,2^(p.wear-1))==0) then p.wear=0 end
 for k in T.cost do p[k]=p[k]==true end
 if type(p.claims)~="table" then p.claims={} end
 local grant=0
 if p.nest and int(p.restAt,now) then
  grant=math.min(480,math.floor((now-p.restAt)/60))*10*T.rateFor(p.rebirths)
  p.coins+=grant;p.lifetime+=grant
 end
 p.restAt=now
 return grant
end
function E.buy(p,k,index,now)
 if type(k)~="string" then return end
 if k=="rebirth" then
  if index~=p.rebirths or p.speed<12 or p.finishes-p.rebornAt<5 or p.rebirths>=100000 then return end
  p.rebirths+=1;p.charm=p.rebirths;p.speed=0;p.rebornAt=p.finishes
  if p.rebirths==10 then p.eggs=bit32.bor(p.eggs,1024);p.pet=11 end
  local gift=tostring(T.gift(p.rebirths))
  p.gifts[gift]+=1
  return "Rebirth "..p.rebirths.."   •   "..T.rateFor(p.rebirths).."x  +  free egg!"
 end
 if k=="charm" then
  if not int(index,p.rebirths) or p.charm==index then return end
  p.charm=index
  return if index==0 then "Charm removed" else T.charmNames[T.charm(index)].." equipped"
 end
 if k=="gift" then
  if not int(index,6) or index<3 then return end
  local key=tostring(index)
  if p.gifts[key]<1 then return end
  p.gifts[key]-=1
  local mask=2^(index-1)
  local repeatPet=bit32.band(p.eggs,mask)>0
  local alreadyReserved=bit32.band(p.shells,mask)>0
  p.shells=bit32.bor(p.shells,mask);p.eggs=bit32.bor(p.eggs,mask);p.pet=index
  if repeatPet or alreadyReserved then
   local amount=T.eggs[index][2]
   p.coins+=amount;p.lifetime+=amount
   return T.eggs[index][1].." hatched!   +"..amount.." cr"
  end
  return T.eggs[index][1].." hatched!"
 end
 if k=="train" then
  if not int(index,1154) then return end
  local id=math.floor(index/100)
  local i=math.floor(index/10)%10
  local prior=index%10
  if id>11 or id<1 or i<1 or i>5 or prior>4 or bit32.band(p.eggs,2^(id-1))==0 then return end
  if T.level(p,id,i)~=prior then return end
  local price=T.price(id,prior)
  if p.coins<price then return end
  local key=tostring(id)
  p.training[key]=p.training[key] or table.create(5,0)
  p.coins-=price
  p.training[key][i]+=1
  return T.spec(id)[1].."  •  "..T.stats[i].."  "..(prior+1).."/5"
 end
 if k=="reserve" then
  if not int(index,6) or index==0 then return end
  local mask=2^(index-1)
  if bit32.band(p.shells,mask)>0 or T.eggLock(index,p.finishes,p.catches) then return end
  local egg=T.eggs[index]
  if p.coins<egg[2] then return end
  p.coins-=egg[2];p.shells=bit32.bor(p.shells,mask)
  return egg[5].." added to bag"
 end
 local cost=T.cost[k]
 local result
 if k=="wear" then
  if p.pet==0 or not int(index,#T.wear) or p.wear==index then return end
  if index==0 then p.wear=0;return "Outfit removed" end
  local item=T.wear[index]
  local mask=2^(index-1)
  if bit32.band(p.wardrobe,mask)==0 then
   if index>3 or p.coins<item.price then return end
   p.coins-=item.price
   p.wardrobe=bit32.bor(p.wardrobe,mask)
  end
  p.wear=index
  return item.name.." equipped"
 end
 if k=="speed" then
  if index~=p.speed or not T.speed[p.speed+1] then return end
  cost=T.speed[p.speed+1];result="+2 SPEED   /   LV "..(p.speed+1)
 elseif k=="egg" then
  if not int(index,11) or index==0 or (index>7 and bit32.band(p.eggs,2^(index-1))==0) or (index==7 and not p.prism) then return end
  local mask=2^(index-1)
  local name=T.spec(index)[1]
  if bit32.band(p.eggs,mask)~=0 then
   if p.pet==index then return end
   p.pet=index;return name.." equipped"
  end
  if T.eggLock(index,p.finishes,p.catches) then return end
  cost=if bit32.band(p.shells,mask)==0 then T.eggs[index][2] else 0;result=name.." hatched!"
 elseif not cost or p[k] then return
 else result=({nest="Offline nest built",double="Double race credits!",magnet="Pickup range +3"})[k] end
 if p.coins<cost then return end
 p.coins-=cost
 if k=="speed" then p.speed+=1
 elseif k=="egg" then p.shells=bit32.bor(p.shells,2^(index-1));p.eggs=bit32.bor(p.eggs,2^(index-1));p.pet=index
 else p[k]=true;if k=="nest" then p.restAt=now end end
 return result
end
-- Bank pickups at once, with a durable one-claim key for each object per lap.
function E.pay(s,key,base)
 local p=s.profile
 if p.claims[key] then return 0 end
 p.claims[key]=true
 local n=math.floor(base*T.income(s.world,p.double,p.pet,s.lap-1,p.wear,p)*T.combo(s.combo or 0))
 S.progress(p,"race",n)
 p.coins+=n;p.lifetime+=n;s.earned+=n
 return n
end
function E.start(s)
 s.combo=0;s.peak=0;s.gold=false;s.bonusHits=0
 s.world=T.destination(s.profile)
 s.map=T.course(s.world,s.lap)
 s.gate=1;s.strikes=0;s.earned=0;s.rush=0;s.lastGate=0;s.raceSpeed=36
 s.jumpAt=-10;s.dashAt=-10;s.vault=false;s.flown=false;s.portal=0;s.kick=0
end
function E.targets(s)
 local g=s.map.gates[s.gate]
 if not g then return end
 local lead=g.d-s.d
 if lead>9 then return end
 local aligned=math.abs(s.x-g.x)<=10
 local valid=g.kind==3 or (g.kind==2 and (s.y>1 or s.time-s.jumpAt<.86))
  or (g.kind==1 and (s.time-s.dashAt<.85 or (s.a==1 and s.power>5.45)))
 if aligned and valid then
  s.strikes+=1;s.lastGate=s.gate
  S.hit(s,g)
  if g.kind==1 or g.kind==2 then
   s.portal=1.05
   s.kick=10*T.value(s.profile,s.profile.pet,5)
   s.slow=0
  end
  s.score+=500*s.strikes
  E.pay(s,"g"..s.gate,120)
  if s.strikes%3==0 then s.rush=2.1 end
  if s.strikes==T.worlds[s.world][6] then
   E.pay(s,"catch",550)
   local bit=2^(s.world-1)
   if bit32.band(s.profile.catches,bit)==0 then
    s.profile.catches=bit32.bor(s.profile.catches,bit)
    E.pay(s,"badge"..s.world,300)
   end
  end
  s.gate+=1
 elseif lead< -10 then s.combo=0;s.gate+=1 end
end
function E.test()
 local p={coins=0,lifetime=0,finishes=0}
 assert(E.init(p,100)==0 and not E.buy(p,"speed",0,100))
 local s={profile=p,lap=1}
 E.start(s)
 assert(not E.buy(p,"wear",1,100))
 assert(E.pay(s,"a",80)==80 and E.pay(s,"a",80)==0)
 assert(E.buy(p,"speed",0,100) and p.coins==0 and p.speed==1)
 E.pay(s,"b",20000)
 assert(not E.buy(p,"speed",0,100) and not E.buy(p,"route",2,100))
 assert(E.buy(p,"speed",1,100) and not E.buy(p,"route",2,100))
 assert(T.qualified(1,64) and not T.qualified(1,64.01) and not T.qualified(1,0))
 p.islands=2;p.route=2
 assert(not E.buy(p,"egg",0/0,100) and not E.buy(p,"egg",4,100))
 assert(E.buy(p,"egg",2,100) and not E.buy(p,"egg",2,100))
 assert(E.buy(p,"double",0,100) and not E.buy(p,"double",0,100))
 assert(E.buy(p,"nest",0,100) and E.init(p,160)==10 and E.init(p,160)==0)
 assert(E.init(p,40000)==4800 and p.lifetime>=p.coins)
 E.start(s);assert(s.world==2 and E.pay(s,"c",100)==330)
 for w=1,5 do
  for lap=1,20 do
   local r=T.course(w,lap)
   assert(#r.sparks==168 and #r.gates==12)
   assert(r.gates[5].x<=0 and r.gates[6].x<=0)
   for i,g in r.gates do
    assert(math.abs(g.x)<=21 and g.d<2520 and (i==1 or g.d-r.gates[i-1].d>=120))
   end
  end
 end
 s.d=149;s.x=0;s.y=0;s.time=3;s.a=0;s.score=0
 E.targets(s);assert(s.strikes==0)
 s.dashAt=2.7;E.targets(s);E.targets(s);assert(s.strikes==1)
 s.d=322;E.targets(s);assert(s.strikes==1 and s.gate==3)
 for i=2,12 do
  local gate=s.map.gates[i]
  s.x=gate.x;s.d=gate.d;s.dashAt=s.time;s.jumpAt=s.time
  E.targets(s)
 end
 assert(s.profile.catches==2 and s.strikes==11)
 assert(not E.buy(p,"wear",0/0,100) and not E.buy(p,"wear",4,100))
 local start=p.coins
 assert(E.buy(p,"wear",1,100) and not E.buy(p,"wear",1,100) and p.coins==start-450)
 assert(E.buy(p,"wear",0,100) and E.buy(p,"wear",1,100) and p.coins==start-450)
 assert(E.buy(p,"wear",2,100) and T.bonus(p.wear,"speed")==3)
 assert(E.buy(p,"wear",3,100) and E.pay(s,"crown",100)==360*T.combo(s.combo))
 local z={coins=300000,lifetime=300000,finishes=0}
 E.init(z,100)
 assert(not E.buy(z,"egg",6,100) and not E.buy(z,"egg",7,100) and not E.buy(z,"egg",4,100))
 z.finishes=3;z.catches=7
 assert(E.buy(z,"egg",4,100) and E.buy(z,"egg",5,100) and not E.buy(z,"egg",6,100))
 z.catches=31
 assert(E.buy(z,"egg",6,100) and z.coins==104000 and z.pet==6)
 assert(not E.buy(z,"egg",6,100) and E.buy(z,"egg",4,100) and z.coins==104000)
 local h={coins=400000,lifetime=400000,finishes=3}
 E.init(h,1)
 assert(E.buy(h,"reserve",1,1) and not E.buy(h,"reserve",1,1) and h.pet==0 and h.coins==399750)
 assert(E.buy(h,"egg",1,1) and h.pet==1 and h.coins==399750)
 assert(E.buy(h,"train",110,1) and not E.buy(h,"train",110,1) and not E.buy(h,"train",210,1))
 assert(E.buy(h,"egg",2,1) and T.level(h,1,1)==1 and T.level(h,2,1)==0)
 for i=1,5 do
  for level=0,4 do assert(E.buy(h,"train",200+i*10+level,1)) end
 end
 assert(T.value(h,2,1)==11 and T.value(h,2,2)==35 and T.value(h,2,3)==4.5)
 assert(math.abs(T.value(h,2,4)-.245)<.001 and math.abs(T.value(h,2,5)-1.62)<.001)
 assert(not E.buy(h,"train",255,1) and not E.buy(h,"egg",7,1))
 h.eggs=63;h.shells=63;h.wardrobe=7
 for _,name in M.forms do h.known[name]=true end
 for _,row in M.hybrids do for _,name in row do h.known[name]=true end end
 h.known[M.hybrids[3][3]]=nil;assert(not E.complete(h))
 h.known[M.hybrids[3][3]]=true;assert(E.complete(h) and not E.complete(h) and E.buy(h,"egg",7,1))
 assert(T.income(1,false,7,0,0,h)==2.625 and s.kick==10*1.12)
 local born={coins=300000,lifetime=300000,finishes=5,speed=12,eggs=1,pet=1,wardrobe=1,wear=1,known={Zipfin=true}}
 E.init(born,1)
 assert(E.buy(born,"rebirth",0,2) and not E.buy(born,"rebirth",0,2))
 assert(born.coins==300000 and born.speed==0 and born.wardrobe==1 and born.known.Zipfin and born.pet==1)
 assert(T.rateFor(born.rebirths)==2 and born.charm==1 and born.gifts["3"]==1 and T.value(born,1,1)==10)
 assert(E.buy(born,"gift",3,2) and not E.buy(born,"gift",3,2) and born.pet==3)
 born.speed=12;assert(not E.buy(born,"rebirth",1,2))
 born.finishes=10;assert(E.buy(born,"rebirth",1,2) and T.rateFor(born.rebirths)==2.5 and born.charm==2 and born.gifts["4"]==1)
 assert(not E.buy(born,"charm",3,2) and E.buy(born,"charm",1,2))
 print("Sprout rebirth, retained ownership, duplicate and gift assertions passed")
 print("Sprout inventory, 25 upgrades, locked pets, mastery and portal assertions passed")
 assert(T.destination({speed=16,finishes=1,route=0})==1)
 assert(math.abs(T.height(2453)-17)<.01 and T.height(2350)==0)
 assert(T.rate(1,10)==400 and T.rate(1,9)==100)
 return true
end
return E
