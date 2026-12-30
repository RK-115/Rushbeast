local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local M=require(script.Parent.Course)
local C=require(script.Parent.Chase)
local make=require(script.Parent.Detailed)
local box,ink,cream,gold,mint,pink,purple=U.box,U.ink,U.cream,U.honey,U.mint,U.pink,U.lilac
local cf,rgb=CFrame.new,Color3.fromRGB
local fog=rgb(237,230,251)
local function btn(p,name,txt,x,y,w,h,tint,fn)
 local b=box(p,name,x,y,w,h,tint,txt,fn)
 if tint then U.round(b,12) end
 if txt then
  U.pad(b,.04,.04,.15)
  b:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=17
 end
 return b
end
local forms={}
for a,name in M.forms do table.insert(forms,{a,0,name}) end
for a,row in M.hybrids do for b,name in row do table.insert(forms,{a,b,name}) end end
return function(root,part,buy,showPage,shell)
 local group="Pets"
 local choice=1
 local tabs={}
 local refresh,selectTab
 local track=btn(root,"Track",nil,0,-.013,1,.057,fog)
 local fill=btn(track,"Fill",nil,0,0,.2,1,mint)
 local count=btn(root,"Count","",.652,.068,.348,.162,ink)
 count.TextColor3=cream
 local stat=btn(root,"Stats",nil,0,.27,1,.73,nil)
 local tiles=btn(root,"Tiles",nil,0,.27,1,.73,nil)
 local summary=btn(root,"Reward",nil,0,.27,1,.73,nil)
 local rewardView=U.port(summary,0,0,.36,1)
 local prism=C.mascot(rewardView,part,9,false,true)
 prism:PivotTo(cf());rewardView.CurrentCamera.CFrame=cf(0,.52,11.8)
 local prize=btn(summary,"Prize","",.38,.05,.611,.42,fog)
 prize.TextWrapped=true
 local claim=btn(summary,"Use","",.38,.55,.611,.32,mint,function()
  if refresh and refresh.prism then buy("egg",7) end
 end)
 for i,name in {"Eggs","Pets","Looks","Forms"} do
  tabs[name]=btn(root,name,name,(i-1)*.162,.068,.153,.162,fog,function() selectTab(name) end)
 end
 count.Active=true
 local toggle=box(root,"Collection",.652,.068,.348,.162,nil,"",function() selectTab("Reward") end,46)
 local models={}
 local focused
 local thumb=U.port(stat,.008,.01,.284,.618)
 local heading=btn(stat,"Heading","",0,.59,.299,.172,nil)
 local equipping=btn(stat,"Equip","",0,.774,.292,.222,mint,function()
  if not refresh then return end
  if bit32.band(refresh.eggs,2^(choice-1))>0 then buy("egg",choice)
  elseif choice>=8 then showPage(if choice==11 then "Rebirth" elseif choice==10 then "Quests" else "Gifts")
  elseif choice==7 then selectTab("Reward") else showPage("Pets",choice) end
 end)
 local arrows={}
 for i,side in {-1,1} do
  local ar=btn(stat,"Cycle"..i,if side==-1 then "‹" else "›",if side==-1 then 0 else .244,.18,.052,.25,fog,function()
   choice=(choice-1+side)%11+1;focused=nil
  end)
  table.insert(arrows,ar)
 end
 local rows={}
 for i,name in T.stats do
  local y=(i-1)*.202
  local title=btn(stat,"Attribute"..i,name,.313,y,.172,.177,nil)
  title.TextXAlignment=Enum.TextXAlignment.Left
  local back=btn(stat,"Track"..i,nil,.49,y+.061,.153,.062,fog)
  local bar=btn(back,"Value",nil,0,0,.5,1,({pink,gold,mint,purple,rgb(110,185,246)})[i])
  local value=btn(stat,"Value"..i,"",.643,y,.154,.177,nil)
  local action=btn(stat,"Train"..i,"",.805,y,.194,.18,mint,function()
   if refresh then buy("train",choice*100+i*10+T.level(refresh,choice,i)) end
  end)
  rows[i]={bar,value,action,title,back}
 end
 local compact
 local legend=btn(stat,"UpgradeHint","Tap to train\n5 levels each",.777,.506,.214,.461,fog)
 legend.TextWrapped=true
 local function rect(obj,x,y,w,h)
  obj.Position=UDim2.fromScale(x,y);obj.Size=UDim2.fromScale(w,h)
 end
 local function layout()
  local small=stat.AbsoluteSize.Y<178
  if compact==small then return end
  compact=small;legend.Visible=small
  for i,r in rows do
   local amount,button,title,back=r[2],r[3],r[4],r[5]
   if small then
    local x=.313+(i-1)%3*.232
    local y=math.floor((i-1)/3)*.505
    rect(button,x,y,.219,.46)
    U.pad(button,0,0,0)
    button.Text=""
    local cost=btn(button,"Cost","",.015,.56,.97,.429,nil)
    r[6]=cost
    title.Parent=button;amount.Parent=button;back.Parent=button
    title.ZIndex=button.ZIndex+1;amount.ZIndex=button.ZIndex+1;back.ZIndex=button.ZIndex+1
    r[1].ZIndex=back.ZIndex+1
    rect(title,.034,.025,.53,.42)
    rect(amount,.57,.025,.403,.42)
    rect(back,.062,.448,.876,.095)
   else
    if r[6] then r[6]:Destroy();r[6]=nil end
    U.pad(button,.04,.04,.15)
    title.Parent=stat;amount.Parent=stat;back.Parent=stat
    local y=(i-1)*.202
    rect(title,.313,y,.172,.177)
    rect(back,.49,y+.061,.153,.062)
    rect(amount,.643,y,.154,.177)
    rect(button,.805,y,.194,.18)
   end
  end
 end
 local prevKey
 local function cleanup()
  for _,o in models do o:Destroy() end;table.clear(models)
 end
 local function list(p)
  local max=if group=="Eggs" then 6 elseif group=="Looks" then 6 else 12
  local columns=6
  local height=if group=="Forms" then .476 else .997
  cleanup()
  for i=1,max do
   local have,title,tint,kind
   if group=="Eggs" then
    have=bit32.band(p.shells,2^(i-1))>0
    local gifts=p.gifts[tostring(i)] or 0
    have=have or gifts>0
    title=if gifts>0 then "Free x"..gifts elseif have then (if bit32.band(p.eggs,2^(i-1))==0 then "Hatch!" else "Shell") else "Find"
    tint=rgb(table.unpack(T.eggs[i][7])):Lerp(cream,.68)
    kind=T.eggs[i][4]
   elseif group=="Looks" and i==6 then
    have=p.rebirths>0
    kind="Rebirth charms";tint=purple
    title=if have then p.rebirths.." owned" else "Preview"
   elseif group=="Looks" then
    have=bit32.band(p.wardrobe,2^(i-1))>0
    title=if p.wear==i then "Equipped" elseif have then "Owned" elseif i>3 then "Gift nest" else U.num(T.wear[i].price).." cr"
    kind=T.wear[i].name;tint=({pink,mint,gold,mint,purple})[i]:Lerp(cream,.32)
   else
    have=p.known[forms[i][3]]==true
    local form=forms[i]
    local shiny=i>3 and bit32.band(p.q.gold,2^(i-4))>0
    title=if have then (if shiny then "★ " else "")..form[3] else "?"
    if i>3 then kind=if shiny then "Gold" else T.rarity(form[1],form[2]) end
    tint=M.colors[forms[i][1]]:Lerp(cream,.6)
   end
   local tile=btn(tiles,group..i,"",((i-1)%columns)/columns,math.floor((i-1)/columns)*.52,1/columns-.011,height,if have then tint else fog,function()
    if group=="Looks" then showPage(if i==6 then "Rebirth" else "Wear",i)
    elseif group=="Forms" and have and p.social then game.ReplicatedStorage.Race:FireServer("form",i+1)
    elseif group=="Eggs" then showPage("Pets",i) end
   end)
   tile.AutoButtonColor=false;table.insert(models,tile);U.pad(tile,0,0,0)
   if group=="Forms" then tile.Selectable=have end
   local port=U.port(tile,0,0,1,if group=="Forms" and kind then .55 else .68)
   if group=="Forms" then
    if have then
     local m=make(port,M,forms[i][1],forms[i][2])
     if kind=="Gold" then for _,o in m:GetChildren() do if o:IsA("BasePart") and o.Color.R>.2 then o.Color=o.Color:Lerp(gold,.76) end end end
     m:ScaleTo(.95);m:PivotTo(cf()*CFrame.Angles(0,math.pi,0))
    else btn(tile,"Missing","Locked",0,.18,1,.36,nil) end
   elseif group=="Eggs" then
    port.CurrentCamera.CFrame=cf(0,.35,14)
    shell(port,part,i):PivotTo(cf())
   else
    local charm=if i==6 then math.max(1,p.charm>0 and p.charm or p.rebirths) else 0
    C.mascot(port,part,T.spec(math.max(p.pet,1))[6],false,false,if i==6 then 0 else i,charm):PivotTo(cf())
   end
   if kind then btn(tile,"Item",kind,0,.61,1,.175,nil) end
   btn(tile,"State",title,0,if kind then .785 else .66,1,if kind then .187 else .32,nil)
  end
 end
 selectTab=function(name)
  group=name;prevKey=nil;focused=nil
  for k,o in tabs do o.BackgroundColor3=if name==k then mint else fog end
  stat.Visible=name=="Pets";summary.Visible=name=="Reward";tiles.Visible=not stat.Visible and not summary.Visible
 end
 selectTab("Pets")
 local function setRoute(pick,i)
  if pick=="Pets" and i then choice=math.max(1,i) end
  selectTab(pick)
 end
 local function render(p,n,low)
  refresh=p
  local total,found=T.collection(p,M)
  count.Text=math.floor(total*100/27).."%    "..total.."/27    ★"
  fill.Size=UDim2.fromScale(total/27,1)
  local key=group.."/"..total.."/"..p.pet.."/"..p.wear.."/"..p.eggs.."/"..p.charm.."/"..p.receipt
  if summary.Visible then
   prism:PivotTo(cf()*CFrame.Angles(0,if low then 0 else math.sin(os.clock()*2)*.24,0))
   prize.Text="Prism   +   permanent 1.5x race credits\n"..T.count(p.shells,6).."/6 eggs    "..T.count(p.eggs,6).."/6 pets    "..T.count(p.wardrobe,3).."/3 looks    "..found.."/12 forms"
   claim.Text=if p.prism then (if p.pet==7 then "Prism equipped" else "Equip Prism") else "Collect all 27 to unlock"
   return "Your reward is granted automatically at 100%"
  elseif tiles.Visible then
   if prevKey~=key then list(p);prevKey=key end
   return if group=="Eggs" then "Tap an egg to hatch it. Its shell stays in your collection." elseif group=="Looks" then "Tap an accessory to see its perk and equip it" elseif p.social then "Tap a discovered form to take it for a ride. Gold comes from quests." else "Mix elements in races. Gold recipes are in Quests."
  end
  layout()
  local owned=bit32.band(p.eggs,2^(choice-1))~=0
  local spec=T.spec(choice)
  if focused~=choice or prevKey~=key then
   focused=choice;prevKey=key
   for _,m in thumb:GetChildren() do if m:IsA("Model") then m:Destroy() end end
   local model=C.mascot(thumb,part,spec[6],false,p.prism,if p.pet==choice then p.wear else 0,if p.pet==choice then p.charm else 0)
   model:PivotTo(cf());thumb.CurrentCamera.CFrame=cf(0,.42,11)
  end
  heading.Text=spec[1].."  •  "..spec[4]
  equipping.Text=if p.pet==choice then "Equipped" elseif owned then "Equip" elseif choice==7 then "See reward" elseif choice>=8 then spec[3] else "View egg"
  for i,entry in rows do
   local lv=T.level(p,choice,i)
   local amount=T.value(p,choice,i)
   local cap=T.base[if choice==11 then 11 else 7][i]+T.steps[i]*5
   entry[1].Size=UDim2.fromScale(math.clamp(amount/cap,.027,1),1)
   entry[2].Text=T.display(i,amount)
   local price=T.price(choice,lv)
   entry[3].BackgroundColor3=if owned and price and n>=price then (if compact then mint:Lerp(cream,.59) else mint) else fog
   entry[5].BackgroundColor3=if compact then cream else fog
   local label=entry[6] or entry[3]
   label.Text=if not owned then "Locked" elseif not price then "Max 5/5" else lv.."/5  ·  "..U.num(price).." cr"
  end
  return if owned then "Upgrades stay with "..spec[1]..". Tap a price to train.    ★  Collection reward" else "Use the arrows to compare pets   •   Tap the star for your collection reward"
 end
 return render,setRoute
end
