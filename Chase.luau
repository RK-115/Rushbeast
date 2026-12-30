local T=require(script.Parent.Tour)
local cf,v,c,r=CFrame.new,Vector3.new,Color3.fromRGB,CFrame.Angles
local ink=c(36,30,65)
local milk=c(255,244,218)
local gold=c(255,194,44)
local rose=c(255,119,145)
local colors={c(253,137,166),c(102,202,248),c(255,113,57),c(180,113,250),c(84,69,166),c(133,222,210),c(243,95,58),c(136,181,255),c(191,138,248),c(103,206,132),c(198,144,248),c(89,199,225),c(255,144,82)}
local C={}
-- Little winged racers. Local +Z faces the following camera.
function C.mascot(parent,part,n,rival,champion,wear,charm)
 local m=Instance.new("Model")
 local color=colors[n]
 local function b(x,y,z,w,h,d,tint,angle,lit)
  local p=part(cf(x,y,z)*r(0,0,angle or 0),v(w,h,d),tint,lit,false,m)
  local mesh=Instance.new("SpecialMesh",p)
  mesh.MeshType=Enum.MeshType.Sphere
  return p
 end
 m.PrimaryPart=b(0,0,0,4.4,3.8,3.9,color)
 b(0,-.52,.98,3.75,2.52,2.39,milk)
 local wings={}
 for _,side in {-1,1} do
  local a=side
  local length=if n==1 then 2.45 elseif n==2 or n==3 then 1.7 else 1.15
  b(a*1.25,1.52,0,1.1,length,1.05,color,-a*.45)
  b(a*1.32,1.6,.38,.54,length*.72,.46,if n==1 then milk else rose,-a*.45)
  b(a*1.13,-1.47,.5,1.13,1.12,1.5,milk)
  b(a*1.71,-.61,1.12,.87,1.17,.85,color,a*.38)
  if rival then
   b(a*.9,.27,1.67,1.7,1.67,.75,ink)
   b(a*.9,.27,1.82,1.55,1.5,.75,gold)
   b(a*.9,.27,1.93,1.3,1.33,.75,c(88,64,127))
  end
  local z=if rival then 2.28 else 2
  b(a*.87,.18,z,.76,1.06,.43,ink)
  b(a*.84-.11,.4,z+.2,.29,.35,.13,milk,0,true)
  b(a*.84+.12,.02,z+.19,.14,.15,.13,c(110,235,255),0,true)
  b(a*1.17,-.55,2.01,.62,.31,.2,rose)
  b(a*.18,-.42,2.145,.43,.115,.11,ink,a*.47)
  local wing=b(a*2.35,.04,-.35,2.52,1.18,.74,milk,-a*.55)
  wings[side]=wing
  if n==13 then
   -- Pogo's strawberry ear tufts, freckles and comet wings.
   b(a*1.17,2.1,0,1.1,2.34,1.05,color,-a*.39)
   b(a*1.22,2.4,.4,.6,1.38,.49,rose,-a*.39)
   b(a*1.58,2.98,.11,.69,.76,.83,milk)
   for j=0,2 do b(a*(2.44+.25*j),.51-j*.49,-.48,2.68-.45*j,.86,.75,if j==0 then c(95,232,215) else milk,-a*(.84-j*.35)) end
   b(a*1.5,-.51,1.96,.125,.125,.15,milk)
   b(a*1.32,-.4,2.06,.12,.12,.15,milk)
  elseif n==10 then
   for j=0,2 do b(a*(1.9+.3*j),1.37-j*.44,0,1.49,.6,.84,if j==1 then gold else c(72,162,94),-a*(1-j*.5)) end
   b(a*.57,2.19,0,1.8,.87,1.1,c(52,147,81),a*.46)
  elseif n==11 then
   for j=1,5 do b(a*(2.28+.22*j),1.85-j*.51,-.24,2.88-.28*j,.82,.95,Color3.fromHSV((j*.17+.92)%1,.52,1),-a*(1.09-j*.2)) end
   b(a*1.1,2.01,.36,.78,2.53,.89,c(255,207,250),-a*.39,true)
  elseif n==12 then
   for j=-1,1 do
    b(a*2.15,.42+j*.64,.21,1.75,.48,.54,rose,a*j*.62)
    b(a*(if j==0 then 3 else 2.82),.42+j*1.06,.21,.76,.76,.82,c(244,127,190))
   end
  elseif n==9 then
   for j=0,4 do
    local tint=Color3.fromHSV((j*.165+.83)%1,.57,1)
    b(a*(2.18+.16*j),1.16-j*.51,-.14,3.2-.22*j,.74,.72,tint,-a*(1-j*.25),true)
   end
   b(a*1.14,2.05,.34,.61,2.33,.75,gold,-a*.45,true)
   b(a*1.69,3.11,.34,.63,.64,.65,c(97,238,238),0,true)
  elseif n==6 then
   for j=0,3 do
    local angle=j*.72
    b(a*1.94*math.cos(angle),1.85*math.sin(angle),-.05,1.52,1.55,1.78,if j%2==0 then milk else c(220,254,247))
   end
   b(a*1.95,1.19,.67,1.19,1.2,.92,c(99,74,130))
   b(a*1.95,1.19,1.03,.82,.86,.54,gold)
   b(a*1.95,1.19,1.28,.47,.47,.23,c(99,74,130))
  elseif n==7 then
   for j=0,2 do b(a*(1.84+j*.19),.83-j*.52,.14,2.4-j*.28,.69,.76,if j==1 then milk else gold,-a*(.74-j*.4)) end
   b(a*1.24,2.09,.03,.52,2.68,.64,gold,-a*.55)
   b(a*1.97,3.07,.03,.4,.69,.5,milk,-a*.58)
   b(a*1.96,-.63,1.98,2.17,.145,.2,gold,-a*.21)
  elseif n==8 then
   b(a*1.67,1.56,0,1.08,2.48,1.13,c(237,246,255),-a*.89)
   b(a*1,2.36,.06,.36,2.31,.44,gold,-a*.34,true)
   b(a*1.58,2.78,.06,.36,1.42,.38,gold,-a*.96,true)
   for i=1,3 do
    b(a*(1.1+i*.36),2.86+i*.17,.19,.3,.36,.33,if i==2 then rose else milk,0,true)
    b(a*(2.03+i*.22),.6-i*.35,-.68,3.01-i*.17,.62,.71,if i==2 then c(155,255,255) else c(246,219,255),-a*(1-i*.25),true)
   end
  end
  if n==4 or n==5 then
   b(a*1.97,1.31,0,.65,.65,.65,gold,0,true)
   b(a*1.87,1.07,.2,.39,.39,.39,milk,0,true)
  end
 end
 b(0,-.16,2.19,.47,.29,.26,ink)
 if rival then
  b(0,.35,1.89,1.3,.27,.25,gold)
  for j=-1,1 do
   local y=if j==0 then 2.4 else 2.23
   part(cf(j*.46,y,0)*r(0,0,-j*.3),v(.48,1.02,.57),gold,false,false,m)
   b(j*.58,y+.45,0,.46,.46,.46,milk,0,true)
  end
 elseif n==13 then
  b(0,1.42,1.43,1.46,1.18,.5,milk)
  for j=0,4 do local a=j*2*math.pi/5;b(.3*math.sin(a),1.47+.3*math.cos(a),1.82,.32,.71,.22,gold,-a) end
  b(0,1.47,1.86,.52,.52,.17,gold)
  b(0,-.595,2.151,.36,.206,.15,rose)
 elseif n==9 then
  b(0,1.29,1.54,.66,1.11,.58,c(83,244,232),0,true)
  b(0,1.34,1.87,.32,.49,.21,milk,0,true)
 elseif n==6 then
  b(0,1.82,.77,1.55,1.37,1.28,milk)
 elseif n==7 then
  b(0,1.58,1.31,.8,1.41,.84,gold)
 elseif n==8 then
  b(0,1.38,1.53,.61,.8,.58,milk,0,true)
 elseif n==1 then
  b(.2,2.1,0,1.5,.6,.77,c(123,222,104),.5)
 elseif n==3 then
  b(0,1.74,0,1.3,1.1,1.29,milk)
 else
  b(0,2.23,0,1.27,1.27,1.27,gold,0,true)
 end
 if wear==1 then
  for _,side in {-1,1} do
   b(-1.07+.56*side,1.58,1.33,1.37,1.04,.59,c(239,53,115),side*.37)
   b(-1.07+.71*side,1.83,1.62,.26,.23,.09,milk)
  end
  b(-1.07,1.58,1.69,.75,.73,.49,c(255,176,175))
 elseif wear==2 then
  b(0,-1.3,1.3,3.8,.66,1.04,c(50,201,235))
  b(1.38,-1.62,1.63,.98,1.5,.51,c(57,146,238),.58)
  b(1,-1.14,1.81,.89,.86,.54,gold)
  b(1,-1.05,2.1,.42,.34,.12,milk)
 elseif wear==4 then
  for i=-2,2 do
   local x,y=i*.71,1.87-.127*i*i
   for j=1,5 do local a=j*1.2566;b(x+.34*math.sin(a),y+.34*math.cos(a),1.49,.46,.53,.42,if i%2==0 then milk else rose) end
   b(x,y,1.72,.47,.47,.27,gold)
  end
 elseif wear==5 then
  for _,a in {-1,1} do
   for i=0,4 do
    b(a*(2.3+i*.14),1.51-.54*i,.1,3.55-i*.42,.89,.75,Color3.fromHSV((i*.13+.31)%1,.53,1),-a*(1.1-i*.28),true)
   end
  end
 elseif wear==3 then
  b(0,1.73,1.18,2.36,.63,1.21,gold)
  for j=-1,1 do
   b(j*.79,2.18-.13*math.abs(j),1.2,.65,1.27,.65,gold,-j*.42)
   b(j*.98,2.74-.19*math.abs(j),1.2,.42,.43,.42,if j==0 then rose else milk)
  end
  b(0,1.91,1.74,.61,.65,.31,rose)
 end
 if charm and charm>0 then
  local kind=T.charm(charm)
  local glow=Color3.fromHSV((charm*.618)%1,.74,1)
  b(-2.39,1.81,.16,1.23,1.23,1.23,glow,0,true)
  for j=1,kind+3 do
   local a=j*2*math.pi/(kind+3)
   b(-2.39+.68*math.cos(a),1.81+.68*math.sin(a),.16,.41,.42,.41,if j%2==0 then gold else milk,0,true)
  end
  b(-2.39,1.81,.77,.48,.65,.26,milk,0,true)
 end
 if champion then
  for i=1,10 do
   local a=i*math.pi/5
   part(cf(1.81*math.sin(a),3.22,1.81*math.cos(a))*r(0,a,0),v(1.18,.21,.23),if i%2==0 then gold else milk,true,false,m)
  end
 end
 m.Name=if rival then T.worlds[n][5] else "WingPet"
 m.Parent=parent
 return m,wings
end
function C.mount(parent,M,part,effect)
 local rival,wings,index,lap,step,hit,done,shot,from,impact,lane
 local view,guide,muted
 local friends={}
 local danced,prior=0,0
 local function sync(info,l,g,pack,low)
  if index~=info[1] or lap~=l then
   if rival then rival:Destroy() end
   if shot then shot:Destroy();shot=nil end
   index=info[1];lap=l;step=0;lane=16;hit=-10;done=false
   rival,wings=C.mascot(parent,part,index,true);rival:ScaleTo(2.7)
   rival:PivotTo(M.frame(56,15,12))
  end
  view=info;guide=g;muted=low
  if info[40]>prior then danced=os.clock() end;prior=info[40]
  if info[3]>step then
   step=info[3];hit=os.clock()
   if shot then shot:Destroy();shot=nil end
   if done then return end
   local t=pack[game.Players.LocalPlayer.Name]
   from=M.frame(t[1]+4,t[2],5+t[3]).Position;impact=false
   if not low then shot=part(cf(from),v(3,3,3),gold,true,true,parent) end
   done=step>=T.worlds[index][6]
   if not done then effect("Pet",nil,true) end
  end
  for name,p in friends do
   if not pack[name] or pack[name][14]~=p.id or p.charm~=pack[name][19] or p.wear~=pack[name][17] or p.champion~=(pack[name][16]==31) then p.model:Destroy();friends[name]=nil end
  end
  for name,t in pack do
   if t[14]>0 and not friends[name] then
    local m,plumes=C.mascot(parent,part,T.spec(t[14])[6],false,t[16]==31,t[17],t[19])
    m:ScaleTo(.64)
    friends[name]={model=m,wings=plumes,id=t[14],wear=t[17],charm=t[19],champion=t[16]==31}
   end
  end
 end
 local function animate(m,plumes,f,now)
  m:PivotTo(f)
  if muted then return end
  local scale=m:GetScale()
  for a,o in plumes do
   local flap=math.sin(now*12)
   o.CFrame=f*cf(a*2.6*scale,(.3+.49*flap)*scale,-.45*scale)*r(0,0,a*(.4+.55*flap))
  end
 end
 local function friend(name,f,social,hide)
  local p=friends[name]
  if not p then return end
  if hide then p.model.Parent=nil;return end
  local now=os.clock()
  local z=if muted then 0 else math.sin(now*3+p.id)*.34
  local root
  if social then
   local player=game.Players:FindFirstChild(name)
   root=player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  end
  if social and not root then p.model.Parent=nil;return end
  p.model.Parent=parent
  local flying=social and social[14]
  if p.flying~=flying then p.flying=flying;p.model:ScaleTo(if flying then 1.41 else .64);p.pos=nil end
  local goal=if flying and root then root.CFrame*cf(0,-3.15+z,-.8)*r(0,math.pi,0) elseif root then root.CFrame*cf(-3,1.35+z,1.3) else f*cf(-5.4,1.2+z,1)
  if p.pos and (p.pos.Position-goal.Position).Magnitude<13 then goal=p.pos:Lerp(goal,.48) end
  p.pos=goal
  if name==game.Players.LocalPlayer.Name and not social and not muted and now-danced<1.04 then
   local t=(now-danced)/1.04
   local hop=math.sin(t*math.pi)
   goal=goal*cf(-1.5*hop,hop*(1.5+math.abs(math.sin(7*t))*2),0)*r(0,if prior>=4 then t*math.pi*2 else 0,.51*math.sin(t*math.pi*4))
  end
  animate(p.model,p.wings,goal,now)
 end
 local function tick(d,x,hidden)
  if not rival then return end
  local now=os.clock()
  local elapsed=now-hit
  if hidden or (done and elapsed>1.3) then
   rival.Parent=nil
   if shot then shot:Destroy();shot=nil end
   return
  end
  rival.Parent=parent
  local u=math.clamp((elapsed-.24)/.54,0,1)
  local rock=if muted then 0 else math.sin(u*math.pi)
  local side=if guide and guide.x>0 then -1 else 1
  local desired=side*17
  lane+=(desired-lane)*.085
  local rise=if done then math.max(0,elapsed-.29)^2*49 else 0
  local hover=if muted then 0 else math.sin(now*3)*1.15
  local f=M.frame(d+55+rock*6,lane,13+hover+rise+rock*4)*r(0,-.28,hover*.09+rock*1.2)
  animate(rival,wings,f,now)
  if shot then
   local progress=math.min(1,elapsed/.24)
   shot.CFrame=cf(from:Lerp(f.Position,progress)+v(0,7*math.sin(progress*math.pi),0))
   if progress>=1 then shot:Destroy();shot=nil end
  end
  if not impact and elapsed>=.24 and elapsed<1.3 then
   impact=true
   effect(if done then "Finish" else "Smash",f.Position,muted)
  end
 end
 return sync,friend,tick
end
return C
