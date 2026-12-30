local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local C=require(script.Parent.Chase)
local fog=Color3.fromRGB(237,230,254)
return function(root,part,buy,bag)
 local function tile(id,x,y,w,h,tint,txt,fn)
  local o=U.box(root,id,x,y,w,h,tint,txt,fn)
  U.round(o,14);U.pad(o,.046,.046,.15);o.TextWrapped=true
  o:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=19
  return o
 end
 local current,chosen,key,pending,model
 local portrait=U.port(root,.06,.02,.29,.49)
 portrait.CurrentCamera.CFrame=CFrame.new(0,.5,12.7)
 local function step(n)
  if current and current.rebirths>0 then chosen=(chosen-1+n)%current.rebirths+1 end
  pending=nil
 end
 local prev=tile("Previous",0,.14,.066,.23,fog,"‹",function() step(-1) end)
 local nxt=tile("Next",.346,.14,.066,.23,fog,"›",function() step(1) end)
 local name=tile("Name",0,.51,.415,.238,fog,"")
 local equip=tile("Equip",0,.785,.415,.2,U.lilac,"",function()
  if chosen>current.rebirths then bag();return end
  buy("charm",if chosen==current.charm then 0 else chosen)
 end)
 local heading=tile("Rate",.447,.014,.553,.202,U.honey,"")
 local gifts=tile("Preview",.447,.25,.553,.26,fog,"")
 local need=tile("Requires",.447,.52,.553,.18,nil,"")
 local confirm=tile("Confirm",.447,.737,.553,.25,U.mint,"",function()
  if current.speed<12 or current.finishes-current.rebornAt<5 then return end
  if pending==current.rebirths then buy("rebirth",pending);pending=nil else pending=current.rebirths end
 end)
 local function reset()
  pending=nil;chosen=nil
 end
 return function(p)
  if not current or p.rebirths~=current.rebirths then reset() end
  current=p;chosen=chosen or math.max(1,p.charm>0 and p.charm or p.rebirths)
  local n=p.rebirths+1
  local attr=T.charm(chosen)
  local id=chosen.."/"..p.pet.."/"..p.wear
  if key~=id then
   key=id
   if model then model:Destroy() end
   model=C.mascot(portrait,part,T.spec(math.max(p.pet,1))[6],false,false,p.wear,chosen)
   model:PivotTo(CFrame.new())
  end
  prev.Visible=p.rebirths>1;nxt.Visible=prev.Visible
  name.Text=T.charmNames[attr].."  #"..chosen.."\n"..T.charmText[attr]
  equip.Text=if p.rebirths==0 then "My pets" elseif p.charm==chosen then "Remove charm" else "Equip charm"
  heading.Text="Rebirth "..n.."     "..T.rateFor(n-1).."x  ›  "..T.rateFor(n).."x"
  gifts.Text=T.eggs[T.gift(n)][5].."   +   "..T.charmNames[T.charm(n)].." #"..n.."\n"..T.charmText[T.charm(n)]
  local laps=p.finishes-p.rebornAt
  local ready=p.speed>=12 and laps>=5
  need.Text="Speed "..math.min(12,p.speed).."/12     •     Laps "..math.min(5,laps).."/5"
  confirm.BackgroundColor3=if pending then U.pink elseif ready then U.mint else fog
  confirm.Text=if pending then "Confirm speed reset" elseif ready then "Rebirth" else "Keep racing"
  return if pending then "Speed level resets to 0. Keep credits, islands, pets, training and gear." else (if n<=10 then "Rebirth 10 unlocks Pogo   •   Fly in the plaza and reach 216 speed!" else "Faster races & credits   •   Only speed level resets   •   Free eggs in Bag")
 end,reset
end