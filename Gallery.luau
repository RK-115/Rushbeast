-- One shared stage follows the island currently being viewed.
local cf,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local coal=rgb(24,28,51)
local gold=rgb(255,230,62)
local dim=rgb(209,189,241)
return function(world,M,part,label,beast,event)
 local stage=Instance.new("Model")
 stage.Name="TrophyGrove"
 stage.Parent=world
 local function block(f,size,color,glow,ball)
  local obj=part(f,size,color,glow,false,stage)
  if ball then Instance.new("SpecialMesh",obj).MeshType=Enum.MeshType.Sphere end
  return obj
 end
 local origin=block(cf(),v(1,1,1),coal)
 origin.Transparency=1;stage.PrimaryPart=origin
 local slots,forms,fruits={},{},{}
 for a,row in M.hybrids do
  for b,name in row do forms[name]={a,b} end
 end
 for i=1,3 do
  local base=cf((i-2)*20,1,2)
  block(base,v(16,1.3,12),rgb(255,246,218),false,true)
  local pad=block(base*cf(0,.8,0),v(15,.72,11),dim,false,true)
  block(base*cf(0,1.05,0),v(13,.45,9),rgb(255,245,225),false,true)
  local card=label("",.18+.22*(i-1),.594,.2,.067,true)
   card.Font=Enum.Font.FredokaOne
   card.BackgroundColor3=rgb(69,49,98)
   local limit=Instance.new("UITextSizeConstraint",card);limit.MaxTextSize=21
  card.Name="Plinth"..i
  card.Visible=false
  card.Activated:Connect(function()
   if card.Visible and card.Active then event:FireServer("plinth",i) end
  end)
  slots[i]={base=base,pad=pad,card=card}
 end
 -- Three tiers of branches. Each earned hybrid lights a matching crystal.
 local tree=cf(0,0,-15)
 block(tree*cf(0,1,0),v(10,2,8),rgb(165,90,113),false,true)
 block(tree*cf(0,2,0),v(9,.3,7),gold,false)
 local trunk=block(tree,v(2,2,2),rgb(79,56,94))
 for i=1,9 do
  local tier=math.floor((i-1)/3)
  local x=((i-1)%3-1)*(10-2*tier)
  local y=6+tier*3.5
  local p=v(x,y,0)
  local foot=v(0,y-3,0)
  local branch=block(tree*CFrame.lookAt((foot+p)/2,p,v(0,0,1)),v(.85,.85,(p-foot).Magnitude),rgb(111,77,111))
  local gem=block(tree*cf(p)*CFrame.Angles(.5,.4,.78),v(2.1,2.1,2.1),gold,true)
  gem.Name="Crystal"..i
  fruits[i]={branch,gem}
  branch.Transparency=1;gem.Transparency=1
 end
 local lastCount=-1
 local function grow(catalog)
  local count=0
  for _,row in M.hybrids do
   for b,name in row do
    if catalog[name]==true then
     count+=1
     fruits[count][2].Color=M.colors[b]
    end
   end
  end
  if count~=lastCount then
   lastCount=count
   local h=if count==0 then 1 else 4+math.floor((count-1)/3)*3.5
   trunk.Size=v(2,h,2);trunk.CFrame=origin.CFrame*tree*cf(0,2+h/2,0)
   for i,pair in fruits do
    for _,piece in pair do piece.Transparency=if i<=count then 0 else 1 end
   end
  end
  return count
 end
 return function(gallery,center,canEdit)
  if not gallery then
   for _,slot in slots do slot.card.Visible=false end
   return 0
  end
  if origin.CFrame~=center then stage:PivotTo(center) end
  local count=grow(gallery[3])
  for i,slot in slots do
   local name=gallery[6][i]
   local pair=forms[name]
   if slot.name~=name then
    slot.name=name
    if slot.model then slot.model:Destroy();slot.model=nil end
    if pair then
     local model=beast(pair[1],pair[2])
     model:ScaleTo(1.65)
     model:PivotTo(center*slot.base*cf(0,4.6,0)*CFrame.Angles(0,math.pi,0))
     model.Parent=stage;slot.model=model
    end
    slot.pad.Color=if pair then M.colors[pair[2]] else dim
    slot.pad.Material=Enum.Material.SmoothPlastic
   end
   local active=canEdit and count>1 and pair~=nil
   local card=slot.card
   card.Visible=pair~=nil;card.Active=active;card.Selectable=active;card.AutoButtonColor=active
   card.TextColor3=if pair then M.colors[pair[2]] else rgb(167,181,209)
   card.Text=if not pair then "UNDISCOVERED" elseif active then name.."  >" else name
  end
  return count
 end
end
