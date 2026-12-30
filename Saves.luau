-- Server-only single-writer profiles. Studio uses isolated in-memory records.
local S={}
local Ranks=require(script.Parent.Ranks)
local studio=game:GetService("RunService"):IsStudio()
local http=game:GetService("HttpService")
local store
local sessions={}
local stopping=false
local pending=0
function S.retryStatus(s)
 if s.mode~="PRACTICE" then return "" end
 if sessions[s] then return "AUTO" end
 if stopping or s.retryBusy then return "BUSY" end
 local waitSeconds=math.ceil((s.nextRetry or 0)-os.clock())
 return if waitSeconds>0 then "WAIT:"..waitSeconds else "READY"
end
local memory={}
local failNext=0
local function stored(value) return http:JSONDecode(http:JSONEncode(value)) end
local function update(key,transform)
 if studio then
  if failNext>0 and key=="probe" then failNext-=1;error("test transient store error") end
  local result=transform(memory[key] and stored(memory[key]))
  if result then memory[key]=stored(result) end
  return result
 end
 store=store or game:GetService("DataStoreService"):GetDataStore("RushbeastProfiles_v1")
 return store:UpdateAsync(key,transform)
end
local function retry(key,fn)
 for attempt=1,3 do
  local ok,value=pcall(update,key,fn)
  if ok then return value end
  if attempt<3 then task.wait(if studio then .02 else 2^(attempt-1)) end
 end
 return nil
end
local function number(n)
 return type(n)=="number" and n>=0 and n%1==0 and n<1e14
end
local function copy(t)
 local out={}
 for k,value in pairs(t) do
  out[k]=if type(value)=="table" then copy(value) else value
 end
 return out
end
local function valid(data)
 if type(data)~="table" or data.version~=1 then return false end
 local p=data.profile
 if type(p)~="table" or not number(p.coins) or not number(p.lifetime) or p.coins>p.lifetime
  or not number(p.finishes) or not number(p.best) or type(p.known)~="table" then return false end
 if type(data.owned)~="table" or not number(data.trail) or data.trail>3 then return false end
 if data.trail>0 and data.owned[tostring(data.trail)]~=true then return false end
 if data.lock and (type(data.lock)~="string" or not number(data.expiry)) then return false end
 return true
end
local function snapshot(s)
 return {version=1,profile=copy(s.profile),owned=copy(s.owned),trail=s.trail,daily=copy(s.daily)}
end
function S.open(key,s)
 if stopping then return false end
 pending+=1
 local id=http:GenerateGUID(false)
 local data=retry(key,function(old)
  if old==nil then old=snapshot(s) end
  if not valid(old) or (old.lock and old.lock~=id and old.expiry>os.time()) then return nil end
  local out=copy(old)
  out.lock=id;out.expiry=os.time()+180
  return out
 end)
 pending-=1
 if not data or data.lock~=id then s.mode="PRACTICE";return false end
 s.profile=copy(data.profile);s.owned=copy(data.owned);s.trail=data.trail
 s.daily=if type(data.daily)=="table" then copy(data.daily) else s.daily
 s.mode=if studio then "STUDIO" else "LIVE"
 sessions[s]={key=key,id=id,nextSave=os.clock()+50+math.random(0,10)}
 return true
end
function S.save(s,closing)
 local session=sessions[s]
 if not session then return false end
 if closing then
  if session.closing then return false end
  session.closing=true
  while session.busy do task.wait(.1) end
 elseif session.busy or session.closing then return false end
 session.busy=true
 session.nextSave=math.huge
 if s.profile.nest then s.profile.restAt=os.time() end
 local record=snapshot(s)
 if not valid(record) then session.busy=false;s.mode="PRACTICE";session.nextSave=os.clock()+15;if closing then sessions[s]=nil end;return false end
 local saved=retry(session.key,function(old)
  if not valid(old) or old.lock~=session.id then return nil end
  if not closing then record.lock=session.id;record.expiry=os.time()+180 end
  return record
 end)
 if saved and record.profile.best>(session.published or 0) then
  if Ranks.commit(session.key,record.profile.best) then session.published=record.profile.best end
 end
 session.busy=false
 if closing then sessions[s]=nil
 elseif not saved then
  s.mode="PRACTICE";session.nextSave=os.clock()+15
 else
  s.mode=if studio then "STUDIO" else "LIVE"
  session.nextSave=math.min(session.nextSave,os.clock()+55)
 end
 return saved~=nil
end
function S.queue(s,urgent)
 local session=sessions[s]
 if session then session.nextSave=math.min(session.nextSave,os.clock()+(if urgent then 0 else 10)) end
end
function S.pump()
 for s,session in sessions do
  if not session.closing and not session.busy and os.clock()>=session.nextSave then task.spawn(S.save,s,false) end
 end
end
function S.shutdown()
 stopping=true
 local deadline=os.clock()+24
 for s in sessions do task.spawn(S.save,s,true) end
 while (pending>0 or next(sessions)) and os.clock()<deadline do
  for s,session in sessions do if not session.closing then task.spawn(S.save,s,true) end end
  task.wait(.1)
 end
end
function S.test()
 assert(studio)
 local function fresh()
  return {profile={coins=0,lifetime=0,best=0,finishes=0,known={}},daily={},trail=0,owned={}}
 end
 local a,b=fresh(),fresh()
 assert(S.open("test",a))
 assert(not S.open("test",b) and not S.save(b,true))
 assert(S.retryStatus(b)=="READY")
 b.retryBusy=true;assert(S.retryStatus(b)=="BUSY")
 b.retryBusy=false;b.nextRetry=os.clock()+15
 assert(S.retryStatus(b):sub(1,5)=="WAIT:")
 a.mode="PRACTICE";assert(S.retryStatus(a)=="AUTO")
 a.profile.coins=18;a.profile.lifetime=78;a.trail=1;a.owned["1"]=true
 a.profile.style=5;a.profile.garden=31;a.profile.theme=2;a.profile.baby=true;a.profile.mute=true
 a.profile.eggs=5;a.profile.pet=3;a.profile.speed=6;a.profile.double=true;a.profile.nest=true;a.profile.claims={g1=true}
 a.daily.day=123;a.profile.known.Arcjaw=true
 assert(S.save(a,false) and S.save(a,true))
 assert(S.open("test",b) and b.profile.coins==18 and b.profile.known.Arcjaw and b.trail==1 and b.daily.day==123)
 assert(b.profile.style==5 and b.profile.garden==31 and b.profile.theme==2 and b.profile.baby and b.profile.mute)
 assert(b.profile.eggs==5 and b.profile.speed==6 and b.profile.pet==3 and b.profile.double and b.profile.nest and b.profile.restAt>0 and b.profile.claims.g1)
 memory.test.lock="new-owner"
 b.profile.coins=7
 assert(not S.save(b,true) and memory.test.profile.coins==18)
 memory.test={version=2}
 assert(not S.open("test",fresh()) and memory.test.version==2)
 memory.test=nil
 local v=fresh()
 assert(S.open("probe",v))
 v.profile.coins=250;v.profile.lifetime=250
 failNext=2
 assert(S.save(v,false) and memory.probe.profile.coins==250)
 v.profile.coins=61
 failNext=3
 assert(not S.save(v,false) and v.mode=="PRACTICE" and memory.probe.profile.coins==250)
 assert(S.save(v,false) and memory.probe.profile.coins==61 and v.mode=="STUDIO")
 memory.probe.expiry=os.time()-1
 local second=fresh()
 assert(S.open("probe",second) and second.profile.coins==61)
 v.profile.coins=0;assert(not S.save(v,true) and memory.probe.profile.coins==61)
 second.profile.coins=-1
 assert(not S.save(second,false) and memory.probe.profile.coins==61)
 second.profile.coins=61;assert(S.save(second,true))
 memory.probe=nil
 local E=require(script.Parent.Economy)
 local x=fresh()
 assert(S.open("probe",x))
 local p=x.profile
 p.speed=12;p.finishes=5;p.coins=30000;p.lifetime=30000;p.eggs=1;p.pet=1;p.wear=1;p.wardrobe=1
 E.init(p,os.time())
 assert(S.save(x,false) and E.buy(p,"rebirth",0,1))
 failNext=3
 assert(not S.save(x,false) and memory.probe.profile.rebirths==0 and memory.probe.profile.speed==12 and memory.probe.profile.gifts["3"]==0)
 assert(S.save(x,true) and S.open("probe",x))
 p=x.profile;E.init(p,os.time())
 assert(p.coins==30000 and p.pet==1 and p.wear==1 and p.speed==0 and p.rebirths==1 and p.gifts["3"]==1)
 assert(not E.buy(p,"rebirth",0,1) and E.buy(p,"gift",3,1) and S.save(x,true) and S.open("probe",x))
 E.init(x.profile,os.time())
 assert(x.profile.pet==3 and x.profile.charm==1 and not E.buy(x.profile,"gift",3,1) and S.save(x,true))
 memory.probe=nil
 print("Sprout interrupted rebirth, retry and single claim passed")
 print("Sprout retry, interruption, expired lease, stale writer and corrupt output checks passed")
end

-- Isolated synthetic Studio-only import/export for a cold restart test.
function S.transfer(blob)
 assert(studio)
 local E=require(script.Parent.Economy)
 local s={profile={coins=300000,lifetime=300000,best=65050,finishes=12,known={Zipfin=true},catches=31},owned={},daily={},trail=0}
 if blob then memory.fixture=http:JSONDecode(blob) else memory.fixture=nil end
 assert(S.open("fixture",s))
 local p=s.profile
 if not blob then
  E.init(p,os.time())
  for _,k in {{"egg",6},{"wear",3},{"reserve",1},{"train",650},{"speed",0},{"nest",0},{"double",0}} do assert(E.buy(p,k[1],k[2],os.time())) end
  p.passport.play=1800
  local Season=require(script.Parent.Season)
  s.lobby=true
  assert(Season.act(s,"present",12,0));p.wear=3
  p.route=4;p.prefs={motion=true,racerNames=false};p.claims.g1=true
  s.trail=2;s.owned["2"]=true
  assert(S.save(s,true))
  memory.fixture.profile.restAt=os.time()-86400
  return http:JSONEncode(memory.fixture)
 end
 local grant=E.init(p,os.time())
 assert(p.passport.play==1800 and p.passport.used[1]==1 and p.passport.used[2]==0)
 assert(grant==4800 and p.coins==161195 and p.lifetime==304800 and p.best==65050)
 assert(p.speed==1 and p.double and p.nest and p.wear==3 and p.pet==6 and p.wardrobe==12 and p.eggs==32)
 assert(p.shells==33 and p.training["6"][5]==1 and p.route==4 and p.catches==31 and p.known.Zipfin and p.prefs.motion and not p.prefs.racerNames)
 assert(s.trail==2 and s.owned["2"] and E.pay({profile=p},"g1",120)==0)
 assert(S.save(s,true) and S.open("fixture",s))
 assert(E.init(s.profile,os.time())==0 and s.profile.coins==161195)
 assert(S.save(s,true))
 return "Recovered saved profile, nest paid once, replay blocked"
end
return S
