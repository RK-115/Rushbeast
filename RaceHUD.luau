-- Shared rounded UI components and responsive race controls.
local U={}
local c=Color3.fromRGB
local ink=c(55,43,86)
local cream=c(255,251,238)
local honey=c(255,209,94)
local mint=c(111,235,200)
local pink=c(255,155,183)
local lilac=c(204,186,255)
local rs=game.ReplicatedStorage
local T=require(rs.Tour)
local C=require(rs.Chase)
U.ink=ink;U.cream=cream;U.honey=honey;U.mint=mint;U.pink=pink;U.lilac=lilac
function U.round(o,r)
 local curve=o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",o)
 curve.CornerRadius=if r then UDim.new(0,r) else UDim.new(.5,0)
end
function U.stroke(o,color,w)
 local st=Instance.new("UIStroke")
 st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 st.Color=color;st.Thickness=w or 2;st.Parent=o
 return st
end
function U.box(parent,name,x,y,w,h,tint,txt,press,z)
 local obj=Instance.new(if press then "TextButton" elseif txt then "TextLabel" else "Frame")
 obj.Name=name;obj.BorderSizePixel=0;obj.BackgroundColor3=tint or cream
 obj.BackgroundTransparency=if tint then 0 else 1
 obj.Size=UDim2.fromScale(w,h);obj.Position=UDim2.fromScale(x,y)
 obj.ZIndex=z or parent.ZIndex+1
 if txt then
  obj.Text=txt;obj.TextScaled=true;obj.TextColor3=ink;obj.Font=Enum.Font.FredokaOne
  local limit=Instance.new("UITextSizeConstraint",obj);limit.MaxTextSize=22
 end
 if tint then U.round(obj) end
 if press then obj.Activated:Connect(press) end
 obj.Parent=parent
 return obj
end
function U.fix(o,px,py,w,h,ax,ay)
 o.AnchorPoint=Vector2.new(ax or 0,ay or 0)
 o.Position=UDim2.fromOffset(math.round(px),math.round(py))
 o.Size=UDim2.fromOffset(math.round(w),math.round(h))
end
function U.pad(o,l,r,v)
 local p=o:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding",o)
 p.PaddingTop=UDim.new(v,0);p.PaddingBottom=UDim.new(v,0)
 p.PaddingLeft=UDim.new(l,0);p.PaddingRight=UDim.new(r,0)
end
function U.port(parent,x,y,w,h,z)
 local port=Instance.new("ViewportFrame")
 port.Name="Portrait";port.BackgroundTransparency=1
 port.Position=UDim2.fromScale(x,y);port.Size=UDim2.fromScale(w,h);port.ZIndex=z or parent.ZIndex+1
 port.Ambient=c(215,217,246);port.LightDirection=Vector3.new(-.38,-.88,-1)
 local cam=Instance.new("Camera",port)
 cam.FieldOfView=39;cam.CFrame=CFrame.new(0,.35,10);port.CurrentCamera=cam
 port.Parent=parent
 return port
end
function U.num(v)
 local a=tostring(v)
 return (a:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
-- Relative touch steering. The finger's starting point has no track position.
local function mountTouchSteering(race,event)
 local input=game:GetService("UserInputService")
 local enabled=false
 local lap,owner,origin,units,anchor,goal,sent
 local last=-math.huge
 local function cancel()
  owner=nil;goal=nil;sent=nil
 end
 local function send(final)
  if not enabled or not owner or not goal then return end
  local target=math.round(goal*4)/4
  if target==sent then return end
  local now=os.clock()
  if not final and now-last<1/24 then return end
  sent=target;last=now
  event:FireServer("steerTo",target,lap)
 end
 local function move(t)
  local dx=t.Position.X-origin
  if not goal and math.abs(dx)<3 then return end
  -- Accumulate subpixel motion. Reversing at an edge takes effect immediately.
  origin=t.Position.X
  goal=math.clamp((goal or anchor)+dx*units,-32,32)
  anchor=goal
 end
 input.TouchStarted:Connect(function(t,processed)
  if processed or owner or not enabled or not race.Visible then return end
  owner=t;origin=t.Position.X
  units=21/math.clamp(race.AbsoluteSize.X*.11,68,98)
 end)
 input.TouchMoved:Connect(function(t)
  if t==owner then move(t);send(false) end
 end)
 game:GetService("RunService").Heartbeat:Connect(function()
  if owner then send(false) end
 end)
 input.TouchEnded:Connect(function(t)
  if t~=owner then return end
  if t.UserInputState~=Enum.UserInputState.Cancel then move(t);send(true) end
  cancel()
 end)
 input.WindowFocusReleased:Connect(cancel)
 game:GetService("GuiService").MenuOpened:Connect(cancel)
 local tip=U.box(race,"SteeringTip",0,0,0,0,ink,nil,nil,6)
 tip.Visible=false;U.round(tip,16);U.stroke(tip,cream,2)
 local instruction=U.box(tip,"Instruction",.035,.035,.93,.385,nil,"Drag to steer • Lift to stay")
 instruction.TextColor3=cream
 local disabledLap
 local off=U.box(tip,"Disable",.028,.45,.944,.49,mint,"Don't show again",function()
  if not enabled or not tip.Visible then return end
  disabledLap=lap;tip.Visible=false
  event:FireServer("hideSteeringTip",lap)
 end)
 U.pad(off,.04,.04,.13)
 local function place(w,h,pad,flip,top)
  -- Keep the opt-out clear of the lower corners where thumbs land.
  local width=math.min(w*.305,255)
  local height=math.clamp(h*.28,75,92)
  U.fix(tip,if flip then w-pad else pad,top,width,height,if flip then 1 else 0,0)
  cancel()
 end
 local function update(active,currentLap,x,aim,prefs,elapsed)
  if not active or lap~=currentLap then cancel();last=-math.huge end
  lap=currentLap;enabled=active
  if not owner and os.clock()-last>.22 then anchor=aim or x end
  tip.Visible=active and elapsed<6 and prefs.steeringTip and disabledLap~=lap
 end
 return place,update
end
function U.mount(ui,part,menu,event,dash,jump,power,tip,stop,hud,stats,time,home,bar,banner)
 local race=U.box(ui,"Race",0,0,1,1,nil,nil,nil,2)
 local placeTouch,updateTouch=mountTouchSteering(race,event)
 local function button(name,text,color,fn)
  local o=U.box(race,name,0,0,0,0,color,text,fn)
  U.pad(o,.13,.13,.18);U.stroke(o,cream,2.4)
  return o
 end
 local wallet=button("Wallet","",cream,function() menu("Boosts") end)
 local coin=U.box(wallet,"Coin",-.09,-.04,.23,1.08,honey)
 U.stroke(coin,c(223,143,41),2)
 local star=U.box(coin,"Star",.08,.04,.84,.88,nil,"★")
 star.TextColor3=c(158,90,35)
 local balance=U.box(wallet,"Balance",.19,-.04,.89,1.08,nil,"0")
 local rank=button("Scores","",lilac,function() menu("Scores") end)
 -- A small enamel cup instead of another word on the HUD.
 local function icon(parent)
  local a=U.box(parent,"Bowl",.2,.03,.60,.6,ink)
  U.round(a,5)
  U.box(parent,"Stem",.43,.44,.14,.42,ink)
  U.box(parent,"Foot",.24,.82,.52,.13,ink)
  for _,x in {0,.69} do
   local ring=U.box(parent,"Handle",x,.08,.31,.4,ink);ring.BackgroundTransparency=1
   U.stroke(ring,ink,2)
  end
 end
 icon(rank)
 local shop=button("Shop","Shop",mint,function() menu("Pets") end)
 local pause=button("Pause","",cream,function() menu("Menu") end)
 for _,x in {.235,.585} do U.box(pause,"Bar",x,.07,.18,.86,ink) end
 local header=U.box(race,"Lap",0,0,0,0,cream)
 U.stroke(header,cream,2)
 local route=U.box(header,"World",.08,.08,.84,.52,nil,"")
 local rail=U.box(header,"Rail",.079,.69,.842,.151,c(223,218,237))
 local meter=U.box(rail,"Progress",0,0,0,1,c(104,207,181))
 local dot=U.box(rail,"Marker",0,.5,0,1,honey)
 dot.AnchorPoint=Vector2.new(.5,.5);U.stroke(dot,ink,1.4)
 local target=U.box(race,"Rival",0,0,0,0,ink)
 target.BackgroundTransparency=.05;U.stroke(target,cream,2)
 local portrait=U.port(target,-.065,-.25,.39,1.45)
 local goal=U.box(target,"Goal",.30,.16,.63,.66,nil,"")
 goal.TextColor3=cream
 local perk=button("SpeedUp","+2 speed",honey,function() menu("Quick") end)
 local portraitModel,index
 local padding=U.pad
 for _,o in {dash,jump,power,tip,stop,hud,stats,time,home,bar,banner} do
  U.round(o);o.Font=Enum.Font.FredokaOne
  local lim=Instance.new("UITextSizeConstraint",o);lim.MaxTextSize=if o==tip or o==banner then 21 else 19
 end
 for i,o in {dash,jump,power} do
  o.Name=({"Dash","Jump","Power"})[i]
  o.TextColor3=ink;o.BackgroundTransparency=.02
  o.BackgroundColor3=({pink,honey,mint})[i]
  U.stroke(o,cream,2.5)
 end
 tip.TextColor3=cream;tip.BackgroundColor3=ink;tip.BackgroundTransparency=.04
 banner.BackgroundColor3=cream;banner.BackgroundTransparency=.02;banner.TextColor3=ink
 bar.BackgroundColor3=ink;bar.TextColor3=honey
 stop.BackgroundColor3=mint;stop.TextColor3=ink;stop.BackgroundTransparency=0
 local lastW,lastH,mobile,swap
 local function place(w,h,touch,flip)
  local k=math.clamp(math.min(w/900,h/510),.78,1.32)
  local small=w<600
  local pad=math.max(7,12*k)
  local row=if touch then math.clamp(h*.14,41,52) else 38*k
  if small then row=math.min(row,34) end
  local nw=math.min(w*.23,154*k)
  local ww=math.min(w*.23,134*k)
  U.fix(wallet,pad,pad,ww,row)
  U.fix(coin,-4*k,(row*.64-ww*.175)/2,ww*.175,ww*.175)
  U.fix(perk,pad,pad+row+9*k,ww,if touch then row*.97 else row*.77)
  U.fix(pause,w-pad,pad,row,row,1,0)
  U.fix(rank,w-pad-row-10*k,pad,row,row,1,0)
  U.fix(shop,w-pad-2*row-20*k,pad,math.min(w*.13,83*k),row,1,0)
  U.fix(header,w*.487,pad,math.min(w*.313,276*k),row+3*k,.5,0)
  if small then U.fix(header,w*.42,pad,math.min(w*.28,142),row,.5,0) end
  if h<405 then U.fix(target,w-pad,pad+row+12*k,nw,row*.76,1,0)
  else U.fix(target,w*.49,pad+row+12*k,nw,row*.76,.5,0) end
  U.fix(tip,w*(if touch then .5 else .423),h-pad,math.min(w*(if touch then .38 else .35),320*k),row*1.03,.5,1)
  U.fix(banner,w*.5,h-pad-row*1.25,math.min(w*.425,360*k),row*.87,.5,1)
  U.fix(bar,w*.5,pad+row*2.35,math.min(w*.40,310*k),row*.75,.5,0)
  U.fix(stop,w*.5,h*.57,142*k,row*1.27,.5,.5)
  local size=math.min(w*.097,h*.21,84)
  local function at(o,x,y,width,height)
   if flip then x=w-x-width end
   U.fix(o,x,y,width,height)
  end
  if touch then
   local edge=math.max(pad,size*.28)
   placeTouch(w,h,pad,flip,pad+row*2+10*k+10)
   local left=pad+math.min(w*.335,285)+10
   local right=w-edge-size*2.22-10
   local center=(left+right)*.5
   U.fix(tip,if flip then w-center else center,h-pad,math.max(1,math.min(right-left,320*k)),row*1.03,.5,1)
   at(jump,w-edge-size*1.17,h-edge-size*1.17,size*1.17,size*1.17)
   at(dash,w-edge-size*2.22,h-edge-size*1.03,size*.96,size*.96)
   at(power,w-edge-size*1.43,h-edge-size*2.205,size*.90,size*.90)
   for _,o in {jump,dash,power} do padding(o,.09,.09,.27) end
  else
   local bw=math.min(w*.115,104*k)
   for i,o in {power,dash,jump} do
    U.fix(o,w-pad-(3-i)*(bw+10*k),h-pad,bw,row*.93,1,1)
    padding(o,.08,.08,.19)
   end
  end
 end
 return function(t,l,d,coins,hits,paused,away,touch,pad,hot,open,x)
  local flip=t[20].leftHand and touch
  local w,h=ui.AbsoluteSize.X,ui.AbsoluteSize.Y
  if w~=lastW or h~=lastH or mobile~=touch or swap~=flip then
   place(w,h,touch,flip);lastW=w;lastH=h;mobile=touch;swap=flip
  end
  race.Visible=not away and not open
  hud.Visible=away;stats.Visible=away;time.Visible=away;home.Visible=away
  stop.Visible=paused and not away and not open;stop.Text="Resume"
  local enabled=race.Visible and not paused
  updateTouch(enabled and touch,l,x,t[44],t[20],t[37])
  for _,b in {jump,dash} do b.Visible=enabled end
  power.Visible=enabled and d>=360
  tip.Visible=away or (enabled and tip.Text~="")
  if away then
   tip.AnchorPoint=Vector2.zero;tip.Position=UDim2.fromScale(.216,.11);tip.Size=UDim2.fromScale(.52,.066)
   lastW=nil;return
  end
  balance.Text=U.num(coins)..(if t[40]>=2 then "  •  "..T.combo(t[40]).."x" else "")
  local info=T.worlds[t[1]]
  route.Text=info[1].."   "..math.floor(t[37]).." / "..T.targets[t[1]].."s"
  local progress=math.clamp(d/2520,0,1)
  meter.Size=UDim2.fromScale(progress,1)
  dot.Position=UDim2.fromScale(progress,.5);dot.Size=UDim2.fromOffset(11,11)
  if index~=t[1] then
   if portraitModel then portraitModel:Destroy() end
   index=t[1]
   portraitModel=C.mascot(portrait,part,index,true);portraitModel:PivotTo(CFrame.new())
  end
  goal.Text=if hits>=info[6] then "Caught!" else info[5].."  "..hits.."/"..info[6]
  goal.TextColor3=if hits>=info[6] then honey else cream
  local cost=T.speed[t[8]+1]
  perk.Visible=cost~=nil and coins>=cost
  if cost then perk.Text="+2 speed  "..(if cost<10000 then tostring(cost) else tostring(cost/1000).."k") end
  if t[20].contrast then
   for _,o in {jump,dash,power} do o.BackgroundColor3=ink;o.TextColor3=cream end
   for _,o in {wallet,shop,pause,rank,perk,header} do o.BackgroundColor3=cream;if o:IsA("TextButton") then o.TextColor3=ink end end
   tip.BackgroundColor3=ink;tip.TextColor3=cream
  else
   for i,o in {dash,jump,power} do
    o.TextColor3=ink;o.BackgroundColor3=({pink,honey,mint})[i]
   end
   if hot==1 then dash.BackgroundColor3=cream elseif hot==2 then jump.BackgroundColor3=cream end
  end
 end
end
return U
