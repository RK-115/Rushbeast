-- Pogo's entrance runs before ready, so no lap time is consumed.
local rs=game.ReplicatedStorage
local U=require(rs.RaceHUD)
local T=require(rs.Tour)
local C=require(rs.Chase)
local rgb=Color3.fromRGB
local box=U.box
return function(ui,part,event,menu,effect)
 local intro=Instance.new("ScreenGui")
 intro.DisplayOrder=20;intro.IgnoreGuiInset=true;intro.Name="MeetPogo";intro.ResetOnSpawn=false
 local skip=false
 local bg=box(intro,"Dawn",0,0,1,1,rgb(214,200,255),"",function() skip=true end,1)
 U.round(bg,0)
 local sky=Instance.new("UIGradient",bg)
 sky.Rotation=85;sky.Color=ColorSequence.new(rgb(200,218,255),rgb(255,201,218));bg.BackgroundColor3=Color3.new(1,1,1)
 for i=0,12 do
  local h=.07+.02*(i%4)
  local puff=box(bg,"Cloud",i*.087-.05,.94-.035*(i%3),.15,h*2,U.cream)
  puff.BackgroundTransparency=.24
  local dot=box(bg,"Spark",.055+((i*37)%85)/100,.04+((i*53)%75)/100,.035,.035,nil,"✦")
  dot.TextColor3=U.cream
 end
 local sun=box(bg,"Morning",.5,.355,.49,.49,U.honey)
 sun.AnchorPoint=Vector2.new(.5,.5)
 Instance.new("UIAspectRatioConstraint",sun)
 U.stroke(sun,U.cream,5)
 local port=U.port(bg,.16,.054,.68,.59,4)
 local model=C.mascot(port,part,13)
 local title=box(bg,"Title",.12,.567,.76,.14,nil,"RUSHBEAST",nil,5)
 title:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=82
 local outline=Instance.new("UIStroke",title);outline.Color=U.cream;outline.Thickness=3
 box(bg,"Welcome",.17,.716,.66,.054,nil,"Pogo’s ready to race!")
 local bar=box(bg,"Trail",.345,.814,.31,.022,U.cream)
 local fill=box(bar,"Sunbeam",0,0,0,1,U.ink)
 box(bg,"Skip",.35,.86,.3,.04,nil,"Tap to skip")
 local function start()
  intro.Parent=ui.Parent
  local begin=os.clock()
  repeat
   local t=math.clamp((os.clock()-begin)/2.45,0,1)
   local hop=math.sin(t*math.pi*3)
   model:PivotTo(CFrame.new(0,.35*hop-5*(1-math.min(1,t*3))^3,0)*CFrame.Angles(0,hop*.32,hop*.1))
   fill.Size=UDim2.fromScale(1-(1-t)^2,1)
   game:GetService("RunService").RenderStepped:Wait()
  until skip or os.clock()-begin>2.45
  intro:Destroy()
 end
 local ready=false
 local guide=box(ui,"PogoGuide",.016,.31,.231,.142,U.cream,"",function()
  if ready then event:FireServer("buy","mission",1) else menu("Help") end
 end,8)
 guide.Visible=false;U.round(guide,14)
 local head=U.port(guide,-.04,-.23,.38,1.43)
 local buddy=C.mascot(head,part,13);buddy:PivotTo(CFrame.new())
 local taskLine=box(guide,"Goal",.314,.09,.636,.81,nil,"")
 taskLine.TextWrapped=true
 local pop=box(ui,"Combo",.5,.27,.31,.098,U.honey,nil,nil,10)
 pop.AnchorPoint=Vector2.new(.5,.5);pop.Visible=false
 U.stroke(pop,U.cream,2)
 local praise=box(pop,"Praise",.031,.055,.938,.5,nil,"")
 local sub=box(pop,"Joy",.05,.55,.9,.36,nil,"")
 local last,untilTime,lap,oldBonus=0,0,0,0
 local scale=Instance.new("UIScale",pop)
 local function show(t,l,d,hidden,low)
  local q=t[39]
  local n=t[40]
  if l~=lap then lap=l;last=0;untilTime=0;oldBonus=0 end
  local now=os.clock()
  if n>last or t[43]>oldBonus then
   local bell=t[43]>oldBonus
   untilTime=now+1.18
   praise.Text=if bell then "SKY BELL!   +1,200" else T.tiers[math.min(n,5)].."   ×"..n
   sub.Text=({"Yay!","Hehe!","Woohoo!","Zoom!","We did it!"})[1+(n+4)%5].."   •   "..T.combo(n).."x credits"
   pop.BackgroundColor3=if bell then U.lilac elseif n>3 then U.pink elseif n%2==0 then U.mint else U.honey
   if not hidden and n>0 and n%2==0 then task.delay(.112,effect,"Pet",nil,true) end
  elseif n<last then untilTime=0 end
  last=n;oldBonus=t[43]
  pop.Visible=not hidden and now<untilTime
  pop.Position=UDim2.fromScale(.5,if ui.AbsoluteSize.Y<405 then .297 else .257)
  scale.Scale=if low then 1 else 1+.115*math.max(0,(untilTime-now-.86)/.32)
  local done=bit32.band(q.done,1)==1
  ready=not done and q.counts[1]>=150
  guide.Visible=not hidden and not ui.Race.SteeringTip.Visible and not q.taught and (not done or (l==1 and d<2260))
  if not guide.Visible then return end
  local narrow=ui.AbsoluteSize.Y<405
  -- Leave open space for thumb movement below the tutorial.
  local side=if narrow and t[20].leftHand then .751 else .016
  guide.Position=UDim2.fromScale(side,if narrow then .445 else .31)
  guide.BackgroundColor3=if ready then U.mint else U.cream
  if ready then taskLine.Text="Tap to claim\n+500 cr!"
  elseif not done then taskLine.Text="Hi, I’m Pogo!\n"..q.counts[1].." / 150 cr"
  elseif d<720 then taskLine.Text="Chain gates for extra credits!"
  elseif d<1240 then taskLine.Text="Train your pet in Bag › Pets"
  elseif d<1730 then taskLine.Text="Wear a bow to reach farther!"
  else taskLine.Text="Rebirth for 2x! Tap for tips" end
 end
 return start,show
end