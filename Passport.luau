local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local C=require(script.Parent.Chase)
local M=require(script.Parent.Course)
local cf,rot,v,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local fog=rgb(237,230,254)
local leaf=rgb(126,219,168)
local function btn(parent,name,x,y,w,h,tint,txt,fn)
 local b=U.box(parent,name,x,y,w,h,tint,txt,fn)
 U.round(b,14)
 if txt and txt~="" then U.pad(b,.045,.045,.12) end
 if txt then b.TextWrapped=true;b:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=19 end
 return b
end
local function egg(parent,part,n)
 local m=Instance.new("Model",parent)
 local function pearl(x,y,z,w,h,d,c,a)
  local o=part(cf(x,y,z)*rot(0,0,a or 0),v(w,h,d),c,false,false,m)
  Instance.new("SpecialMesh",o).MeshType=Enum.MeshType.Sphere
  return o
 end
 local milk=U.cream
 m.PrimaryPart=pearl(0,0,0,4.7,5.55,4.55,if n==2 then rgb(236,215,255) else rgb(188,250,197))
 for j=0,5 do
  local tint=if n==1 then (if j%2==1 then leaf else rgb(62,183,146)) else Color3.fromHSV((.93-j*.14)%1,.57,1)
  local y=1.02-j*.53
  local w=math.sqrt(1-(y/2.83)^2)*4.81
  pearl(0,y,0,w,.92,w*.97,tint)
 end
 for _,a in {-1,1} do
  if n==1 then
   pearl(a*.74,2.77,0,2.34,.9,1,leaf,a*.47)
   for j=0,4 do local ang=j*1.257;pearl(a*1.34+.42*math.cos(ang),.93+.42*math.sin(ang),1.81,.61,.61,.46,milk) end
   pearl(a*1.34,.93,2.09,.54,.54,.32,U.honey)
  else
   for j=1,3 do pearl(a*(2.5+.2*j),.84-j*.45,-.08,2.9-j*.42,.63,.79,if j==2 then U.honey else milk,a*(1.1-.27*j)) end
   pearl(a*1.44,2.12,0,.58,2,.77,U.honey,-a*.45)
  end
  pearl(a*.73,.04,2.26,.49,.69,.32,U.ink)
  pearl(a*.73-.06,.16,2.41,.2,.24,.1,milk)
  pearl(a*1.24,-.44,1.98,.54,.29,.26,U.pink)
  pearl(a*.14,-.38,2.32,.37,.11,.14,U.ink,.46*a)
 end
 if n==2 then for j=1,14 do local a=j*math.pi/7;pearl(1.51*math.cos(a),3.12,1.51*math.sin(a),.84,.24,.83,U.honey) end end
 return m
end
return function(pages,part,buy,go,leave)
 local index=1
 local t,q,plaza
 local function have(mask,id) return bit32.band(mask,2^(id-1))>0 end
 local function available(i) return math.floor(q.play/T.timed[i][2])+q.bonus[i]-q.used[i] end
 local quest=pages.Quests
 local header=btn(quest,"Book",0,0,.23,.184,fog,"Guide",function() go("Help") end)
 btn(quest,"Gifts",.24,0,.23,.184,U.pink,"Gift nest",function() go("Gifts") end)
 btn(quest,"Tricks",.48,0,.23,.184,U.honey,"Tricks",function() go("Tricks") end)
 local more=btn(quest,"More",.72,0,.28,.184,U.lilac,"More",function() index=index%5+1 end)
 local rows={}
 for i=1,4 do
  local b=btn(quest,"Task"..i,(i-1)%2*.51,.223+math.floor((i-1)/2)*.4,.49,.37,fog,"",function()
   local id=(index-1)*4+i
   if id<=10 then buy("mission",id)
   elseif id<20 then go("Bag","Forms") end
  end)
  local name=btn(b,"Name",.036,.075,.928,.241,nil,"")
  local reward=btn(b,"Reward",.036,.62,.928,.295,nil,"")
  local bar=btn(b,"Progress",.043,.416,.914,.094,U.cream)
  local fill=btn(bar,"Fill",0,0,0,1,U.lilac)
  rows[i]={b,name,reward,fill}
 end
 local gift=pages.Gifts
 local selected=1
 local tickets={}
 for i,g in T.timed do
  local b=btn(gift,"Nest"..i,0,(i-1)*.512,.42,.481,fog,"",function() selected=i end)
  local view=U.port(b,.013,.01,.389,.94)
  view.CurrentCamera.CFrame=cf(0,.27,12.2)
  local model=egg(view,part,i);model:PivotTo(cf())
  local name=btn(b,"Name",.41,.111,.56,.247,nil,g[1])
  local info=btn(b,"Status",.408,.414,.562,.488,nil,"")
  tickets[i]={b,model,info}
 end
 local actions={}
 for i=1,3 do
  local b=btn(gift,"Choose"..i,.452,(i-1)*.337,.547,.31,U.mint,"",function()
   if not plaza then leave("lobby");return end
   if available(selected)>0 then buy("present",selected*10+i,q.used[selected]) end
  end)
  local view=U.port(b,0,0,.29,1)
  local info=btn(b,"Reward",.264,.098,.69,.804,nil,"")
  actions[i]={b,info,view}
 end
 local lastGift
 local tricks={}
 for i,name in T.tricks do
  local b=btn(pages.Tricks,"Trick"..i,(i-1)*.337,.01,.323,.973,fog,"",function() buy("trick",i) end)
  local view=U.port(b,.01,0,.98,.69)
  view.CurrentCamera.CFrame=cf(0,.72,13)
  local m=C.mascot(view,part,({1,10,13})[i])
  local text=btn(b,"Label",.03,.684,.94,.29,nil,"")
  tricks[i]={b,m,text}
 end
 local talk=pages.Help
 local portrait=U.port(talk,.005,.01,.32,.82)
 portrait.CurrentCamera.CFrame=cf(0,.48,12.1)
 local pogo=C.mascot(portrait,part,13)
 btn(talk,"Pogo",.034,.794,.263,.165,U.honey,"Pogo")
 local step=1
 local line=btn(talk,"Say",.347,.008,.65,.638,fog,"...")
 local guide={
 "Hi, I’m Pogo! Follow the spark trail. Earn 150 credits and tap me to claim 500 more, or collect them in Quests.",
 "Dash through red gates, jump through yellow and steer through green. Every two in a row add 0.5x race credits.",
 "Look for gold bells off the main route. Jump or dash through one for 1,200 points, credits and a short rush!",
 "First arch? Ember smashes walls, Volt surges and Bloom pulls in sparks. The second arch adds a passive power.",
 "Try Ember on the left, then Bloom on the right. Make Bramblecoal five times for a gold version!",
 "Open Bag › Pets. Train speed, credits, pickup, dash time or gate boost. Training stays with that pet.",
 "Looks give perks too! A bow reaches more sparks. A scarf boosts speed. Wear a charm with either one.",
 "Finish five laps and reach speed level 12. Rebirth resets speed but keeps your stuff. Get 2x pace and income, a charm and an egg!",
 "Each later rebirth adds 0.5x. At rebirth 10 you can equip me, fly in the plaza and zoom through races!"
 }
 local skip=btn(talk,"Skip",.347,.697,.23,.264,fog,"Skip",function() buy("guideDone",0);step=1;go("Quests") end)
 local advance=btn(talk,"Next",.6,.697,.397,.264,U.mint,"Next",function()
  if step==#guide then buy("guideDone",0);step=1;go("Quests") else step+=1 end
 end)
 return function(page,info,social)
  t=info;q=t[39];plaza=social
  local now=if t[20].motion then 0 else os.clock()
  if page=="Help" then
   pogo:PivotTo(cf(0,.21*math.sin(now*3),0)*rot(0,.23*math.sin(now*2),0))
   line.Text=guide[step];advance.Text=if step==#guide then "See quests" else "Next   "..step.." / "..#guide
   return "Pogo’s field guide   •   Replay anytime in Quests"
  elseif page=="Tricks" then
   for i,x in tricks do
    local ready=i==1 or have(q.done,if i==2 then 2 else 6)
    x[1].BackgroundColor3=if q.trick==i then U.mint else fog
    local a=now%2*math.pi
    x[2]:PivotTo(cf(0,math.abs(math.sin(a))*(if i==3 then 1.65 else .53),0)*rot(if i==1 then a else 0,if i~=1 then a else 0,if i==3 then .4*math.sin(a) else 0))
    x[3].Text=T.tricks[i].."\n"..(if q.trick==i then "Equipped" elseif ready then "Equip" elseif i==2 then "4-gate combo" else "10 red gates")
   end
   return "Claim trick rewards in Quests, then show them off in the plaza"
  elseif page=="Gifts" then
   for i,x in tickets do
    local g=T.timed[i];local left=g[2]-q.play%g[2]
    x[1].BackgroundColor3=if selected==i then (if i==1 then U.mint else U.lilac) else fog
    x[2]:PivotTo(cf(0,.14*math.sin(now*2),0)*rot(0,math.sin(now)*.27,0))
    x[3].Text=available(i).." ready\nNext "..string.format("%d:%02d",math.floor(left/60),left%60)
   end
   local g=T.timed[selected]
   for i,x in actions do
    local owned=if i==1 then have(t[9],g[3]) elseif i==2 then have(t[25],g[4]) else false
    local name=if i==1 then T.spec(g[3])[1].."  •  pet" elseif i==2 then T.wear[g[4]].name else U.num(g[5]).." credits"
    x[2].Text=name.."\n"..(if owned then "Owned" elseif not plaza then "Go to plaza" elseif available(selected)>0 then "Choose" elseif i==2 then T.wear[g[4]].perk else "Preview")
    x[1].BackgroundColor3=if owned then fog elseif i==3 then U.honey else U.mint
    if lastGift~=selected and i<3 then
     for _,m in x[3]:GetChildren() do if m:IsA("Model") then m:Destroy() end end
     local m=C.mascot(x[3],part,if i==1 then T.spec(g[3])[6] else 1,false,false,if i==2 then g[4] else 0)
     m:PivotTo(cf());x[3].CurrentCamera.CFrame=cf(0,.5,12)
    elseif i==3 and not x[3].Parent:FindFirstChild("Coin") then btn(x[3].Parent,"Coin",.06,.14,.16,.71,U.cream,"★") end
   end
   lastGift=selected
   return if plaza then "Pick one reward per egg   •   Playtime carries over between visits" else "Claim at the plaza   •   Meadow every 10 min   •   Rainbow every 30 min"
  end
  more.Text=index.." / 5    Next  ›"
  for i,x in rows do
   local id=(index-1)*4+i
   local name,bonus,n,cap,done
   if id<=10 then
    local task=T.missions[id]
    name=task[2];bonus=task[4];n=q.counts[id];cap=task[3];done=have(q.done,id)
   elseif id<20 then
    local j=id-10
    local a,b=math.ceil(j/3),(j-1)%3+1
    name=T.recipe(a,b).."   •   "..T.rarity(a,b)
    bonus="Gold "..M.hybrids[a][b];n=q.made[j];cap=T.need(a,b);done=have(q.gold,j)
   else name="Every 30 gates   •   Round "..(q.level+1);bonus=if q.level%3==2 then "Rainbow Egg" else "Meadow Egg";n=q.meter;cap=30;done=false end
   local ready=not done and n>=cap
   x[1].BackgroundColor3=if ready then U.honey elseif done then U.mint:Lerp(U.cream,.45) else fog
   x[2].Text=name
   x[3].Text=(if ready then "Claim   ›   " elseif done then "✓  " else n.."/"..cap.."  •  ")..bonus
   x[4].Size=UDim2.fromScale(math.min(n/cap,1),1)
  end
  return "Tap a gold card to claim   •   Gold forms and gate eggs unlock automatically"
 end
end