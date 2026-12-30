local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local rgb=Color3.fromRGB
return function(ui,event,menu)
 local root=U.box(ui,"Village",0,0,1,1,nil,nil,nil,2)
 local function b(key,txt,col,fn)
  local o=U.box(root,key,0,0,0,0,col,txt,fn)
  U.pad(o,.075,.075,.19);U.stroke(o,U.cream,2.2)
  o:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=19
  return o
 end
 local wallet=b("Wallet","",U.honey,function() menu("Boosts") end)
 local bag=b("Bag","Bag",U.cream,function() menu("Bag") end)
 local quests=b("Quests","Quests",U.lilac,function() menu("Quests") end)
 local gifts=b("Gifts","Gifts",U.pink,function() menu("Gifts") end)
 local race=b("Return","Race  ›",U.mint,function() event:FireServer("resumeRace") end)
 local pet=b("Pet","",U.cream,function() event:FireServer("pet") end)
 local ride=b("Ride","Ride",U.mint,function() event:FireServer("ride") end)
 local trick=b("Trick","Trick",U.honey,function() event:FireServer("cheer") end)
 local love=b("Cuddle","Cuddle",U.pink,function() event:FireServer("cuddle") end)
 local notice=b("Picnic","",U.ink);notice.TextColor3=U.cream
 local w,h
 local function place()
  w=ui.AbsoluteSize.X;h=ui.AbsoluteSize.Y
  local unit=math.min(w/760,math.clamp(h/490,.84,1.25))
  local pad=12*unit
  local high=math.clamp(h*.13,36,49)
  U.fix(wallet,pad,pad,147*unit,high)
  local x=w-pad
  for i,obj in {race,gifts,quests,bag} do
   local bw=({101,100,104,86})[i]*unit
   U.fix(obj,x,pad,bw,high,1);x-=bw+pad
  end
  local scale=math.min(unit,w/862)
  local cursor=w*.5-230*scale
  for i,obj in {pet,ride,trick,love} do
   local bw=({144,91,92,102})[i]*scale
   U.fix(obj,cursor,h-pad,bw,high,0,1)
   cursor+=bw+10*scale
  end
  U.fix(notice,w*.5,h-2*pad-high,298*scale,high*.81,.5,1)
 end
 local lastOpen=0
 return function(own,t,coins,open)
  if not own then lastOpen=0;root.Visible=false;return end
  if own[11]~=lastOpen then
   lastOpen=own[11]
   if lastOpen>0 then menu(own[12]);open=true end
  end
  root.Visible=not open
  if w~=ui.AbsoluteSize.X or h~=ui.AbsoluteSize.Y then place() end
  wallet.Text="★  "..U.num(coins).." cr"
  local q=t[39]
  local bank=0
  for i,row in T.timed do bank+=math.floor(q.play/row[2])+q.bonus[i]-q.used[i] end
  gifts.Text=if bank>0 then "Gifts  "..bank else "Gifts"
  local ready=false
  for i,j in T.missions do if q.counts[i]>=j[3] and bit32.band(q.done,2^(i-1))==0 then ready=true end end
  quests.Text=if ready then "Quests ★" else "Quests"
  notice.Visible=own[13]
  notice.Text="Tea garden   +"..math.floor(3*T.rateFor(t[32])).." cr / second"
  ride.Text=if own[10] then (if own[14] then "Land" else "Hop off") elseif t[10]==11 then "Fly" else "Ride"
  trick.Text=if own[8]==1 then "Trick" else T.tricks[own[8]]
  pet.Text=if own[14] then "Pogo" else (if own[9] then "★ " else "")..own[3].."  ›"
 end
end