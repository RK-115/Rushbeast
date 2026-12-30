-- Server-owned playtime, milestone rewards and hybrid mastery.
local T=require(game.ReplicatedStorage.Tour)
local M=require(game.ReplicatedStorage.Course)
local S={}
local function num(value,limit)
 return if type(value)=="number" and value%1==0 and value>=0 and value<=limit then value else 0
end
local function award(p,id)
 p.eggs=bit32.bor(p.eggs,2^(id-1))
end
local function has(bits,i) return bit32.band(bits,2^(i-1))~=0 end
local function cash(p,n)
 p.coins+=n;p.lifetime+=n
end
function S.init(p)
 local src=if type(p.passport)=="table" then p.passport else {}
 local q={play=num(src.play,1e10),done=num(src.done,1023),trick=num(src.trick,3),shops=num(src.shops,15),stars=num(src.stars,7),
  gold=num(src.gold,511),taught=src.taught==true,counts={},made={},bonus={},used={},level=num(src.level,1e6),meter=num(src.meter,29)}
 for i,job in T.missions do
  q.counts[i]=if type(src.counts)=="table" then num(src.counts[i],job[3]) else 0
 end
 for i=1,9 do q.made[i]=if type(src.made)=="table" then num(src.made[i],1e8) else 0 end
 for i,row in T.timed do
  q.bonus[i]=if type(src.bonus)=="table" then num(src.bonus[i],1e6) else 0
  q.used[i]=if type(src.used)=="table" then num(src.used[i],1e9) else 0
 end
 q.trick=math.max(1,q.trick)
 p.passport=q
 p.expert=has(q.done,9)
 if p.rebirths>=10 then award(p,11) end
 if has(q.done,5) then award(p,10) end
 q.counts[8]=math.min(5,p.finishes)
 q.counts[9]=0
 for _,row in M.hybrids do
  for _,name in row do if p.known[name] then q.counts[9]+=1 end end
 end
end
function S.receipt(s,text)
 s.receipt=(s.receipt or 0)+1;s.message=text
end
function S.progress(p,key,value)
 local q=p.passport
 if not q then return end
 for i,j in T.missions do
  if key==j[5] then
   local add=if key=="streak" then math.max(value,q.counts[i]) else value+q.counts[i]
   q.counts[i]=math.min(j[3],add)
  end
 end
 if key=="gate" then
  q.meter+=1
  if q.meter>=30 then
   q.meter=0;q.level+=1;q.bonus[if q.level%3==0 then 2 else 1]+=1
  end
 end
end
function S.hit(s,g)
 s.combo+=1;s.peak=math.max(s.peak,s.combo)
 S.progress(s.profile,"streak",s.combo)
 S.progress(s.profile,"gate",1)
 S.progress(s.profile,({"dash","jump","steer"})[g.kind],1)
 if s.strikes==T.worlds[s.world][6] then S.progress(s.profile,"catch",1) end
end
function S.hybrid(s)
 local q=s.profile.passport
 local a,b=s.a,s.b
 local i=(a-1)*3+b
 q.made[i]+=1
 local n=0
 for _,row in M.hybrids do for _,name in row do if s.profile.known[name] then n+=1 end end end
 q.counts[9]=n
 if q.made[i]>=T.need(a,b) and not has(q.gold,i) then
  q.gold=bit32.bor(q.gold,2^(i-1))
  S.receipt(s,"Gold "..M.hybrids[a][b].." unlocked!")
 end
 s.gold=has(q.gold,i)
end
function S.available(q,i)
 return math.max(0,math.floor(q.play/T.timed[i][2])+q.bonus[i]-q.used[i])
end
function S.act(s,key,i,serial)
 local p=s.profile
 local q=p.passport
 if key=="guideDone" and not q.taught then q.taught=true;return "Guide saved" end
 if key=="trick" and num(i,3)>0 and (i==1 or has(q.done,if i==2 then 2 else 6)) then
  q.trick=i;return T.tricks[i].." ready"
 end
 if key=="mission" and num(i,#T.missions)>0 then
  local info=T.missions[i]
  if has(q.done,i) or q.counts[i]<info[3] then return end
  q.done=bit32.bor(q.done,2^(i-1))
  if info[6]>0 then cash(p,info[6])
  elseif i==4 then q.bonus[1]+=1
  elseif i==5 then award(p,10);p.pet=10
  elseif i==8 then q.bonus[2]+=1
  elseif i==9 then p.expert=true end
  return "Earned  •  "..info[4]
 end
 if key=="present" and s.lobby and num(i,23)>0 then
  local egg=math.floor(i/10);local choice=i%10
  if egg<1 or choice<1 or choice>3 or serial~=q.used[egg] or S.available(q,egg)<1 then return end
  local row=T.timed[egg]
  local pet,wear=row[3],row[4]
  if choice==1 and has(p.eggs,pet) or choice==2 and has(p.wardrobe,wear) then return end
  q.used[egg]+=1
  if choice==1 then award(p,pet);p.pet=pet;return T.spec(pet)[1].." joined you!"
  elseif choice==2 then
   p.wardrobe=bit32.bor(p.wardrobe,2^(wear-1))
   if p.pet>0 then p.wear=wear end
   return T.wear[wear].name.." unlocked!"
  else cash(p,row[5]);return "+"..row[5].." credits!" end
 end
end
function S.test()
 local p={known={},coins=0,lifetime=0,eggs=0,shells=0,wardrobe=0,rebirths=0,finishes=0}
 S.init(p)
 local q=p.passport;local s={profile=p}
 q.play=599;assert(not S.act(s,"present",11,0))
 q.play=600;assert(not S.act(s,"present",11,0))
 s.lobby=true;assert(S.act(s,"present",11,0) and p.pet==8)
 q.play=1799;assert(S.available(q,1)==1 and S.available(q,2)==0)
 q.play=1800;assert(S.available(q,1)==2 and S.available(q,2)==1)
 assert(not S.act(s,"present",11,1) and not S.act(s,"present",23,2))
 assert(S.act(s,"present",12,1) and S.act(s,"present",23,0) and not S.act(s,"present",23,0))
 assert(p.coins==12000 and p.wardrobe==8 and not S.act(s,"mission",1))
 S.progress(p,"race",150);assert(S.act(s,"mission",1) and not S.act(s,"mission",1))
 for i=1,90 do S.progress(p,"gate",1) end
 s.a=3;s.b=1
 for i=1,5 do S.hybrid(s) end
 assert(s.gold and q.level==3 and S.available(q,2)==1)
 S.init(p);assert(p.passport.used[1]==2 and S.available(p.passport,2)==1 and p.passport.gold==64)
 p.rebirths=10;S.init(p);assert(has(p.eggs,11))
 assert(T.combo(0)==1 and T.combo(2)==1.5 and T.combo(12)==4)
 print("Pogo gifts, quests, combos, gold hybrids and mastery passed")
 return true
end
return S