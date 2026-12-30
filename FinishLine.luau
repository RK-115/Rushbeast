local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local C=require(script.Parent.Chase)
local gui=game:GetService("GuiService")
local fog=Color3.fromRGB(239,231,251)
return function(ui,part,event,effect)
 local box=U.box
 local curtain=box(ui,"Results",0,0,1,1,U.ink,"",function() end,65)
 curtain.BackgroundTransparency=.45;curtain.Visible=false;curtain.Selectable=false;curtain.AutoButtonColor=false
 curtain:FindFirstChildOfClass("UICorner"):Destroy()
 local card=box(curtain,"Card",.5,.5,.89,.87,U.cream)
 card.AnchorPoint=Vector2.new(.5,.5);U.round(card,26);U.stroke(card,U.ink,3)
 local max=Instance.new("UISizeConstraint",card);max.MaxSize=Vector2.new(640,415)
 local function item(id,x,y,w,h,col,press,size)
  local o=box(card,id,x,y,w,h,col,"",press)
  U.round(o,16);U.pad(o,.052,.052,.15);o.TextWrapped=true
  o:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=size or 22
  return o
 end
 local port=U.port(card,.006,.003,.257,.324)
 port.CurrentCamera.CFrame=CFrame.new(0,.55,10.8)
 local header=item("Title",.242,.045,.72,.16,nil,nil,34)
 local route=item("Route",.222,.2,.74,.1,nil,nil,19)
 local time=item("Time",.04,.337,.44,.227,fog,nil,26)
 local credits=item("Credits",.516,.337,.444,.227,U.honey,nil,26)
 local detail=item("Stats",.04,.585,.92,.123,nil,nil,19)
 local active,lap,mascot,level,goal
 local function pick(key)
  if active then
   if key=="next" and level<goal then event:FireServer("buy","speed",level)
   else event:FireServer("finishChoice",key,lap) end
  end
 end
 local back=item("Lobby",.04,.753,.234,.18,U.lilac,function() pick("lobby") end)
 back.Text="Lobby"
 local stay=item("Stay",.296,.753,.237,.18,fog,function() pick(if active[1] then "stay" else "retry") end)
 local nextWorld=item("Next",.555,.753,.405,.18,U.mint,function() pick("next") end)
 local function render(t,l,pad,coins)
  if not t[38] then
   if active then active=nil;curtain.Visible=false;gui.SelectedObject=nil end
   return false
  end
  level=t[8];goal=T.goals[t[1]]
  if active then
   if active[1] then
    nextWorld.Text=if level>=goal then "Next  ›  "..T.worlds[active[6]][1] else "Speed "..level.."/"..goal.."  •  "..(if coins>=T.speed[level+1] then "Buy "..U.num(T.speed[level+1]).." cr" else "Need "..U.num(T.speed[level+1]-coins).." cr")
    nextWorld.BackgroundColor3=if level>=goal then U.mint else U.honey
   end
   return true
  end
  active=t[38];lap=l
  local success,sec,cr,score,hits,nextId=table.unpack(active)
  local island=T.worlds[t[1]]
  local pet=if t[10]==0 then t[1] else T.spec(t[10])[6]
  if mascot then mascot:Destroy() end
  mascot=C.mascot(port,part,pet,t[10]==0,t[21]==31,t[26],t[34]);mascot:PivotTo(CFrame.new())
  header.Text=if success then (if t[1]==5 then "Tour complete!" else "Time beaten!") else "Lap complete"
  route.Text=island[1].."    •    Lap "..l.."    •    Target "..T.targets[t[1]].."s"
  time.Text=string.format("Your time\n%.2fs",sec)
  credits.Text="Credits earned\n+"..U.num(cr)
  detail.Text=U.num(score).." points   •   "..hits.."/12 gates  •  "..T.combo(active[7]).."x best  •  "..(if success then string.format("%.2fs to spare",T.targets[t[1]]-sec) else string.format("%.2fs over target",sec-T.targets[t[1]]))
  stay.Text=if success then "Stay" else "Try again"
  stay.BackgroundColor3=if success then fog else U.mint
  stay.Size=UDim2.fromScale(if success then .237 else .455,.18)
  stay.Position=UDim2.fromScale(if success then .296 else .505,.753)
  back.Size=UDim2.fromScale(if success then .234 else .436,.18)
  nextWorld.Visible=success;nextWorld.Text="Next  ›  "..T.worlds[nextId][1]
  curtain.Visible=true
  if pad then gui.SelectedObject=if success then nextWorld else stay end
  effect("Finish",nil,true)
  return true
 end
 return render,function(k)
  if not active then return false end
  if k=="L" then pick("lobby") elseif k=="R" then pick(if active[1] then "stay" else "retry") elseif k=="N" and active[1] then pick("next") end
  return true
 end
end