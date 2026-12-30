-- One book for non-racing decisions. No timed offers or random draws.
local rs=game.ReplicatedStorage
local U=require(rs.RaceHUD)
local T=require(rs.Tour)
local C=require(rs.Chase)
local box,ink,cream,gold,mint,pink,purple=U.box,U.ink,U.cream,U.honey,U.mint,U.pink,U.lilac
local rgb,cf,vec,rot=Color3.fromRGB,CFrame.new,Vector3.new,CFrame.Angles
local lavender=rgb(237,230,254)
local pale=rgb(255,235,223)
local players=game:GetService("Players")
local gui=game:GetService("GuiService")
local studio=game:GetService("RunService"):IsStudio()
local function text(parent,key,s,x,y,w,h,tint)
 local a=box(parent,key,x,y,w,h,nil,s)
 a.TextColor3=tint or ink
 return a
end
local function labelSize(o,n)
 o:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=n
 return o
end
local function tile(parent,name,txt,x,y,w,h,tint,fn)
 local b=box(parent,name,x,y,w,h,tint,txt,fn)
 U.round(b,14);U.pad(b,.06,.06,.17);b.TextWrapped=true
 return b
end
local function preview(parent,part,n,wear)
 local kind=T.spec(math.max(n,1))[6]
 local m=C.mascot(parent,part,kind,false,false,wear)
 m:PivotTo(cf())
 return m
end
local function shell(parent,part,id)
 local egg=Instance.new("Model")
 local color=rgb(table.unpack(T.eggs[id][7]))
 local function shape(x,y,z,w,h,d,c,angle)
  local p=part(cf(x,y,z)*rot(0,0,angle or 0),vec(w,h,d),c,false,false,egg)
  local mesh=Instance.new("SpecialMesh",p);mesh.MeshType=Enum.MeshType.Sphere
  return p
 end
 local white=rgb(255,251,227)
 egg.PrimaryPart=shape(0,0,0,4.2,5.25,4.15,color:Lerp(white,.38))
 shape(0,-.78,0,4.49,3.98,4.37,color)
 for j=-2,2 do
  local a=j*math.pi/6
  shape(1.95*math.sin(a),.21+.28*math.cos(j*3),1.98*math.cos(a),.56,.74,.57,white,math.pi/5)
 end
 if id==1 then
  for _,s in {-1,1} do shape(s*.65,2.38,0,1.58,.65,.82,if s==1 then mint else white,.43*s) end
 elseif id==2 then
  for _,s in {-1,1} do shape(s*1.35,1.73,0,.96,2.15,1.1,gold,-.64*s) end
 elseif id==3 then
  for j=0,19 do local a=j*math.pi*.1;shape(math.sin(a)*2.87,.81*math.sin(a),math.cos(a)*2.43,.95,.23,.9,gold,.3) end
 elseif id==4 then
  for j=0,9 do local a=j*math.pi*.2;shape(2*math.sin(a),-1.6,2*math.cos(a),1.57,1.43,1.49,white) end
 elseif id==5 then
  for _,s in {-1,1} do
   shape(s*1.35,1.91,0,.66,2.4,.74,gold,-s*.55)
   for j=1,3 do shape(s*2.08,.76-j*.44,-.15,1.75,.78,.67,if j==2 then gold else pink,-s*.65) end
  end
 else
  for _,s in {-1,1} do
   for j=1,4 do shape(s*2.22,1.01-j*.43,-.2,2.6-j*.21,.65,.7,if j%2==1 then mint else white,-s*.7) end
  end
  for i=0,11 do local a=i*math.pi/6;shape(math.sin(a)*1.5,2.79,math.cos(a)*1.5,.9,.22,.85,gold) end
 end
 egg.Name="Egg";egg.Parent=parent
 return egg
end
return function(ui,label,event,part,effect)
 local t,coins,mode,pause,away,pad,score,energy,timer,social
 local overlay=Instance.new("ScreenGui",ui.Parent);overlay.Name="FieldBook";overlay.DisplayOrder=8;overlay.ResetOnSpawn=false;ui=overlay
 local page,wasPaused,selectPet,selectWear,opened,serial,receiptUntil,selected,previewKey
 local hatchTime,pet,egg,worldRows,lastRequest,first
 local shroud=box(ui,"PitStop",0,0,1,1,ink,"",function() end,30)
 shroud.Visible=false;shroud.BackgroundTransparency=.36;shroud.Selectable=false;shroud.AutoButtonColor=false
 shroud:FindFirstChildOfClass("UICorner"):Destroy()
 local card=box(shroud,"Book",.5,.5,.95,.945,cream)
 card.AnchorPoint=Vector2.new(.5,.5)
 U.round(card,24);U.stroke(card,ink,3)
 local max=Instance.new("UISizeConstraint",card);max.MaxSize=Vector2.new(835,525)
 local title=labelSize(text(card,"Title","",.037,.028,.44,.103),32)
 title.TextXAlignment=Enum.TextXAlignment.Left
 local wallet=box(card,"Balance",.502,.033,.266,.093,gold,"")
 U.pad(wallet,.07,.07,.14)
 local close,open
 local exit=tile(card,"Back","Race  ›",.783,.03,.188,.102,mint,function() close() end)
 local tabs,pages={},{}
 local names={"Menu","Pets","Bag","Boosts","Quests","Scores"}
 local titles={"Race break","Egg garden","My bag","Power shop","Quests","Best lap scores"}
 local function buy(k,n,nonce)
  if away or mode=="PRACTICE" then return end
  event:FireServer("buy",k,if k=="speed" then t[8] else n,nonce)
 end
 for i,name in names do
  local tab=tile(card,name,if name=="Pets" then "Eggs" else name,.028+.158*(i-1),.16,.15,.109,lavender,function() open(name) end)
  labelSize(tab,18);tabs[name]=tab
  pages[name]=box(card,name.."Page",.029,.30,.941,.589,nil)
  pages[name].Visible=false
 end
 for _,name in {"Wear","Rebirth","Gifts","Help","Tricks","Worlds"} do
  pages[name]=box(card,name.."Page",.029,.30,.941,.589,nil)
  pages[name].Visible=false
 end
 local renderBag,pickBag=require(rs.Inventory)(pages.Bag,part,buy,function(name,id) open(name,id) end,shell)
 local renderRebirth,resetRebirth=require(rs.Rebirth)(pages.Rebirth,part,buy,function() open("Bag") end)
 local foot=text(card,"Note","",.04,.905,.92,.07)
 labelSize(foot,18)
 local summary=box(pages.Menu,"Summary",0,.01,.657,.305,lavender,"")
 tile(pages.Menu,"WorldMap","Islands",.677,.01,.323,.305,pink,function() open("Worlds") end)
 U.round(summary,16);U.pad(summary,.03,.03,.19)
 local function go(action)
  close()
  event:FireServer(action)
 end
 local homeBtn=tile(pages.Menu,"Home","My island",0,.38,.485,.265,purple,function() if social then open("Help") else go("home") end end)
 local lobbyBtn=tile(pages.Menu,"Lobby","Pet plaza",.515,.38,.485,.265,pink,function() if social then open("Gifts") else go("lobby") end end)
 local resumeBtn=tile(pages.Menu,"Race","Continue",0,.70,.485,.265,mint,function() close(true) end)
 local pass=require(rs.Passport)(pages,part,buy,function(name,id) open(name,id) end,go)
 local rebirth=tile(pages.Menu,"Rebirth","Rebirth",.515,.70,.485,.265,gold,function() open("Rebirth") end)
 local collection,clothes={},{}
 local function collectible(parent,id,wear)
  local data=if wear then T.wear[id] else T.eggs[id]
  local name=if wear then data.name else data[1]
  local tone=if wear then ({pink,mint,gold,purple,rgb(120,196,255)})[id] else rgb(table.unpack(data[7]))
  local col=(id-1)%3
  local row=math.floor((id-1)/3)
  local b=tile(parent,(if wear then "Wear" else "Pet")..id,"",col*.193,.005+.507*row,.18, .473,tone:Lerp(cream,.81),function()
   if wear then selectWear=id else selectPet=id end
   hatchTime=nil;previewKey=nil
  end)
  b.AutoButtonColor=false;U.pad(b,0,0,0)
  local line=U.stroke(b,tone,2)
  local port=U.port(b,.015,.04,.97,if wear then .63 else .65)
  local m=preview(port,part,if wear then 1 else id,if wear then id else 0)
  port.CurrentCamera.CFrame=cf(0,.35,if wear then 11 else 9.6)
  local title=labelSize(text(b,"Name",name,.025,if wear then .65 else .631,.95,.163),17)
  local tag=labelSize(text(b,"Rarity",if wear then " " else data[4],.035,if wear then .817 else .801,.93,.153,if wear then ink else tone:Lerp(ink,.3)),15)
  return {button=b,outline=line,tint=tone,tag=tag,model=m,port=port}
 end
 for id in T.eggs do collection[id]=collectible(pages.Pets,id,false) end
 for id in T.wear do clothes[id]=collectible(pages.Wear,id,true) end
 tile(pages.Wear,"Tricks","Tricks  ›",.386,.512,.18,.473,purple,function() open("Tricks") end)
 local details=box(pages.Pets,"Detail",.59,.004,.41,.979,lavender)
 U.round(details,16)
 local portrait=U.port(details,0,.098,1,.532)
 local kind=labelSize(text(details,"Title","",.03,.024,.94,.13),20)
 local perk=labelSize(text(details,"Attribute","",.025,.61,.95,.112),17)
 local hatch=tile(details,"Hatch","",.045,.76,.91,.20,mint,function()
  if page=="Pets" then
   if hatchTime and os.clock()-hatchTime<1.6 then return end
   if (t[35][tostring(selectPet)] or 0)>0 then buy("gift",selectPet)
   elseif bit32.band(t[27],2^(selectPet-1))>0 then buy("egg",selectPet)
   else buy("reserve",selectPet) end
  elseif page=="Wear" then buy("wear",if t[26]==selectWear then 0 else selectWear) end
 end)
 local function showPet(now)
  local wear=page=="Wear"
  local idx=if wear then selectWear else selectPet
  local info=if wear then T.wear[idx] else T.eggs[idx]
  local cost=if wear then info.price else info[2]
  local have=bit32.band(if wear then t[25] else t[9],2^(idx-1))>0
  local equipped=if wear then t[26]==idx else t[10]==idx
  local group=if wear then clothes else collection
  local gift=not wear and (t[35][tostring(idx)] or 0)>0
  local reserved=not wear and bit32.band(t[27],2^(idx-1))>0
  local lock
  if wear and idx>3 and not have then lock=if idx==4 then "Meadow Egg" else "Rainbow Egg" end
  if wear and t[10]==0 then lock="Hatch a pet first" end
  if not wear and not have and not gift and not reserved then lock=T.eggLock(idx,t[22],t[21]) end
  details.Parent=pages[page]
  local key=page..idx.."/"..t[10].."/"..t[26].."/"..t[9].."/"..t[16]
  if previewKey~=key then
   previewKey=key
   for i,x in group do
    x.outline.Thickness=if idx==i then 3 else 1
    x.outline.Color=if idx==i then ink else x.tint:Lerp(cream,.35)
    x.button.BackgroundColor3=x.tint:Lerp(cream,if i==idx then .48 else .84)
    if wear then
     x.tag.Text=if i==t[26] then "On" elseif bit32.band(t[25],2^(i-1))>0 then "Owned" elseif i>3 then "Gift" else U.num(T.wear[i].price).." cr"
     x.model:Destroy()
     x.model=preview(x.port,part,t[10],i)
    end
   end
   local tone=group[idx].tint
   details.BackgroundColor3=tone:Lerp(cream,.755)
   kind.Text=if wear then info.name elseif have and not gift then info[1].."  •  "..info[4] else info[5].."  •  "..info[4]
   perk.Text=if wear then info.perk else info[3]
   if pet then pet:Destroy() end
   if egg then egg:Destroy() end
   pet=preview(portrait,part,if wear then t[10] else idx,if wear then idx else t[26])
   egg=if not wear then shell(portrait,part,idx) else nil
  end
  local age=if hatchTime and not wear and equipped then now-hatchTime else 10
  local motion=not t[20].motion
  local showEgg=not wear and ((gift and age>1.5) or not have or (motion and age<.61))
  pet.Parent=if showEgg then nil else portrait
  if egg then egg.Parent=if showEgg then portrait else nil end
  local pose=if motion then math.sin(now*2)*.14 else 0
  if showEgg then
   local shake=if age<.61 then math.sin(age*34)*(.14+age*.3) else pose*.44
   egg:PivotTo(cf(0,pose,0)*rot(0,pose,shake))
  else
   local hop=if motion then math.sin(math.pi*math.clamp((age-.61)/.7,0,1)) else 0
   pet:PivotTo(cf(0,pose+.50*hop,0)*rot(0,1.6*pose,hop*.14))
  end
  hatch.Text=lock or (if gift and age>1.5 then "Free hatch" elseif reserved and not have then "Hatch now" elseif equipped then (if wear then "Take off" else "Equipped") elseif have then "Equip" else (if wear then "Get   " else "Get egg   ")..U.num(cost).." cr")
  hatch.BackgroundColor3=if lock or (not reserved and not gift and not have and coins<cost) then lavender elseif equipped then gold else mint
  if gift then return if reserved then "Duplicate gift returns "..U.num(cost).." credits" else "Free rebirth gift   •   Hatches "..info[1] end
  if reserved and not have then return "In your bag   •   Hatches "..info[1].." for free" end
  if lock and wear and idx>3 then return "Choose this look at the plaza Gift nest" end
  if lock then return U.num(cost).." cr   •   "..(if wear then info.name else info[1]) end
  if not have and coins<cost then return U.num(cost-coins).." more credits for "..(if wear then info.name else info[1]) end
  if wear then return "One accessory at a time   •   Follows your wing pet into the plaza" end
  return if have then "Choose a pet to race together" else "This egg always hatches "..info[1]
 end
 local boosts={}
 for i,row in {{"speed","Speed","Gain 2 speed"}, {"magnet","Magnet","Collect from 3 studs farther"}, {"double","Double credits","Earn 2x from racing"}, {"nest","Cozy nest","10 cr / min × rebirth rate"}} do
  local b=tile(pages.Boosts,row[1],"",((i-1)%2)*.513,.015+math.floor((i-1)/2)*.5,.484,.45,({mint,pink,gold,purple})[i],function() buy(row[1],0) end)
  U.pad(b,0,0,0)
  text(b,"Title",row[2],.04,.1,.92,.28)
  labelSize(text(b,"Hint",row[3],.04,.41,.92,.205),16)
  boosts[i]=labelSize(text(b,"Cost","",.04,.682,.92,.21),17)
 end
 local worlds={}
 for i=0,5 do
  local data=T.worlds[i]
  local b=tile(pages.Worlds,"Route"..i,"",i%3*.337,.015+math.floor(i/3)*.5,.32,.45,({lavender,pink,mint,gold,purple,rgb(175,213,253)})[i+1],if i==0 then function() open("Rebirth") end else nil)
  U.pad(b,0,0,0)
  local title=text(b,"Name",if data then data[1] else "Rebirth  ›",.03,.15,.94,.33)
  local tag=labelSize(text(b,"Info","",.03,.588,.94,.24),16)
  worlds[i]={line=U.stroke(b,ink,2),tag=tag,label=title}
 end
 local global=false
 local scope=tile(pages.Scores,"Scope","",.295,0,.41,.18,lavender,function()
  if studio then return end
  global=not global
  if global then rs.Standings:FireServer() end
 end)
 rs.Standings.OnClientEvent:Connect(function(rows) worldRows=rows end)
 local scores={}
 for i=1,8 do
  local b=box(pages.Scores,"Rank"..i,math.floor((i-1)/4)*.509,.208+(i-1)%4*.196,.49,.174,lavender)
  U.round(b,10)
  local num=box(b,"Position",.021,.12,.113,.76,if i==1 then gold else cream,tostring(i))
  local name=text(b,"Player","",.162,.17,.48,.66)
  name.TextXAlignment=Enum.TextXAlignment.Left
  local value=text(b,"Best","",.653,.17,.311,.66)
  value.TextXAlignment=Enum.TextXAlignment.Right
  scores[i]={b,name,value}
 end
 local function drawRanks()
  local data={}
  if global then data=worldRows or {}
  else
   for _,p in players:GetPlayers() do
    local stats=p:FindFirstChild("leaderstats")
    local best=stats and stats:FindFirstChild("Best lap")
    if best then table.insert(data,{p.UserId,best.Value,p.Name}) end
   end
   table.sort(data,function(a,b) if a[2]~=b[2] then return a[2]>b[2] end return a[1]<b[1] end)
  end
  scope.Text=if studio then "In this server" elseif global then "Worldwide  ›" else "This server  ›"
  scope.Active=not studio;scope.AutoButtonColor=not studio
  for i,row in scores do
   local entry=data[i]
   row[1].Visible=entry~=nil
   if entry then
    row[1].BackgroundColor3=if entry[1]==players.LocalPlayer.UserId then mint else lavender
    row[2].Text=entry[3]
    row[3].Text=if entry[2]>0 then U.num(entry[2]) else "—"
   end
  end
  if global and not worldRows then return "Finding best scores…" end
  if #data==0 then return "No saved laps to show yet" end
  return "Highest points in one finished lap   •   Credits don't affect rank"
 end
 close=function(resume)
  if not shroud.Visible then return end
  shroud.Visible=false;gui.SelectedObject=nil
  if not social and (resume or not wasPaused) then event:FireServer("resume") end
 end
 open=function(name,idx)
  if away or not t then return end
  if name=="Looks" then name="Bag";idx="Looks" end
  if name=="Quick" then buy("speed",0);return end
  if not shroud.Visible then
   wasPaused=pause
   if not social and not pause then event:FireServer("pause") end
   shroud.Visible=true
  end
  if name=="Bag" then pickBag(if type(idx)=="string" then idx elseif page=="Wear" then "Looks" else "Pets", t[10]) end
  page=name;hatchTime=nil;previewKey=nil
  selectPet=if name=="Pets" and idx then idx else math.clamp(t[10],1,6)
  selectWear=if name=="Wear" and idx then idx else math.max(1,t[26])
  resetRebirth()
  local sub={Wear="Dress up",Rebirth="Rebirth",Gifts="Gift nest",Help="Pogo’s guide",Tricks="Trick studio",Worlds="Island map"}
  for k in sub do pages[k].Visible=name==k end
  for i,k in names do
   pages[k].Visible=k==name;tabs[k].BackgroundColor3=if name==k then ink else lavender
   tabs[k].TextColor3=if name==k then cream else ink
   if name==k then title.Text=titles[i] end
  end
  local parent=if name=="Wear" then "Bag" elseif name=="Rebirth" or name=="Worlds" then "Menu" elseif sub[name] then "Quests" else name
  if name~=parent then
   tabs[parent].BackgroundColor3=ink;tabs[parent].TextColor3=cream
   title.Text=sub[name]
  end
  if pad then gui.SelectedObject=tabs[parent] end
 end
 local function keys(key)
  if shroud.Visible then
   if key=="J" or key=="B" or key=="I" or key=="U" or key=="Q" or key=="ButtonB" or key=="Tab" or key=="DPadRight" then close() end
   return true
  end
  local opt=({J="Quests",B="Pets",I="Bag",U="Rebirth",DPadRight="Pets",Tab="Scores",R="Quick"})[key]
  if opt then open(opt);return true end
  return false
 end
 local note=box(ui,"Receipt",.5,.185,.35,.056,cream,"",nil,6)
 note.AnchorPoint=Vector2.new(.5,0);note.Visible=false;U.pad(note,.06,.06,.17)
 local function refresh(info,n,m,paused,hidden,touch,controller,points,en,clock,known,inLobby,goals)
  if social~=inLobby then shroud.Visible=false;gui.SelectedObject=nil end
  social=inLobby
  t=info;coins=n;mode=m;pause=paused;away=hidden;pad=controller
  local now=os.clock();first=first or now
  if hidden then shroud.Visible=false;note.Visible=false;return false end
  if serial and serial~=t[16] then
   receiptUntil=now+1.9
   local hatched=t[17]:find("hatched")
   if hatched and page=="Pets" then hatchTime=now;selectPet=t[10] end
   effect(if hatched then "Evolve" else "Pet",nil,true)
  end
  serial=t[16]
  local message=if now<(receiptUntil or 0) then t[17] elseif t[18]>0 and now-first<4 then "Nest  +"..U.num(t[18]).." credits" else ""
  note.Visible=not shroud.Visible and message~=""
  if note.Visible then note.Text=message end
  if not shroud.Visible then return false end
  wallet.Text=U.num(coins).." cr"
  exit.Text=if social then "Close" elseif wasPaused then "Back" else "Race  ›"
  local hint=""
  local profile={eggs=t[9],pet=t[10],wear=t[26],wardrobe=t[25],shells=t[27],training=t[28],prism=t[29],known=known,rebirths=t[32],rebornAt=t[33],charm=t[34],gifts=t[35],finishes=t[22],speed=t[8],receipt=t[16],q=t[39],social=social}
  local gifts=0
  for _,n in t[35] do gifts+=n end
  tabs.Bag.Text=if gifts>0 then "Bag  ★" else "Bag"
  if page=="Quests" or page=="Help" or page=="Gifts" or page=="Tricks" then hint=pass(page,t,social)
  elseif page=="Bag" then hint=renderBag(profile,coins,t[20].motion)
  elseif page=="Rebirth" then hint=renderRebirth(profile)
  elseif page=="Pets" or page=="Wear" then hint=showPet(now)
  elseif page=="Menu" then
   homeBtn.Text=if social then "Guide" else "My island"
   lobbyBtn.Text=if social then "Gift nest" else "Pet plaza"
   resumeBtn.Text=if social then "Close" else "Continue"
   rebirth.Text="Rebirth   •   "..T.rateFor(t[32]).."x"
   summary.Text=U.num(points).." pts     •     "..en.." energy     •     "..clock.."     •     "..math.floor(t[6]).." speed"
   hint=if gifts>0 then gifts.." free egg(s)   •   Bag  ›  Eggs" else "Quests for Pogo’s guide   •   Bag for pets, looks and forms"
  elseif page=="Boosts" then
   for i,cost in {T.speed[t[8]+1] or 0,T.cost.magnet,T.cost.double,T.cost.nest} do
    local owned=if i==1 then cost==0 else t[({0,13,11,12})[i]]
    boosts[i].Text=if owned then (if i==1 then "Max level" else "Owned") else U.num(cost).." credits"
   end
   hint="Speed level "..t[8].." / "..#T.speed.."   •   The nest stores up to 8 hours"
  elseif page=="Worlds" then
   for i,o in worlds do
    local w=T.worlds[i]
    o.line.Enabled=t[14]==i
    o.tag.Text=if i==0 then T.rateFor(t[32]).."x speed & credits" else T.targets[i].."s   •   Exit Lv "..T.goals[i].."   •   "..(T.rate(i,t[22])/100).."x"
    if i>0 then o.label.Text=(if bit32.band(t[21],2^(i-1))>0 then "★ " else "")..w[1] end
   end
   hint=if t[21]==31 then "All rivals caught   •   Pet halo earned" else "Beat the clock to travel   •   Catch five rivals for a pet halo"
  elseif page=="Scores" then hint=drawRanks() end
  foot.Text=if mode=="PRACTICE" then "Practice only   •   Purchases unavailable" elseif message~="" then message else hint
  return true
 end
 return refresh,keys,open
end
