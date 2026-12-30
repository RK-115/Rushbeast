local T=require(script.Parent.Tour)
local scenery=require(script.Parent.Scenery)
local light=game:GetService("Lighting")
local cf,v,c,r=CFrame.new,Vector3.new,Color3.fromRGB,CFrame.Angles
local gold=c(255,195,39)
local ink=c(32,34,65)
local palette={
 {c(83,101,142),c(52,70,111),c(74,255,194),c(255,103,158),14,c(178,224,255)},
 {c(111,154,199),c(58,85,155),c(140,249,255),c(160,139,255),9,c(199,226,255)},
 {c(77,51,79),c(57,36,64),c(255,99,36),c(255,195,70),17.85,c(255,152,112)},
 {c(32,115,157),c(35,51,104),c(87,254,214),c(255,132,215),7,c(98,198,236)},
 {c(53,45,103),c(33,28,69),c(201,126,255),c(83,242,255),.3,c(75,61,155)},
}
local actions={c(255,102,72),c(255,203,48),c(29,240,185)}
local function sign(parent,txt,color)
 local b=Instance.new("BillboardGui")
 b.Size=UDim2.fromScale(16,3.8);b.MaxDistance=145;b.LightInfluence=0;b.AlwaysOnTop=false
 b.Parent=parent
 local l=Instance.new("TextLabel")
 l.BackgroundColor3=ink;l.Size=UDim2.fromScale(1,1);l.TextScaled=true;l.TextColor3=color
 l.Font=Enum.Font.GothamBlack;l.Text=txt;l.Parent=b;Instance.new("UICorner",l)
end
return function(world,M,part,items,stars)
 local root,dynamic,active,lap,route,motion
 local gates={}
 local arch
 local hoops={}
 local oldAway=nil
 local function build(w)
  M.world(w)
  if root then root:Destroy() end
  root=Instance.new("Folder");root.Name=T.worlds[w][1]
  local pal=palette[w]
  local function add(f,size,color,glow,ball) return part(f,size,color,glow,ball,root) end
  for i=0,167 do
   local d=i*15
   local road=pal[1]:Lerp(pal[2],if i%2==0 then .04 else .12)
   if d==1065 then
    add(M.frame(d,-12,-2),v(48,4,19),road)
    for _,side in {-1,1} do
     local f=M.frame(d+side*7.5,24,0)
     add(f*cf(0,-2,0),v(24,4,3),road)
     add(f*cf(0,.12,0),v(24,.24,2.6),if side<0 then actions[1] else actions[3],true)
    end
    for j=-2,2 do
     add(M.frame(d-13,24+j*4,.14)*r(0,.45,0),v(1,.28,6),gold,true)
    end
   else
    add(M.frame(d,0,-2),v(72,4,19.5),road)
   end
   for _,side in {-1,1} do
    local f=M.frame(d,36*side,0)
    add(f*cf(0,-.8,0),v(2.5,4,19.6),pal[2])
    add(f*cf(0,1.3,0),v(2.5,.4,19.6),if i%5==0 then pal[4] else pal[3],false)
    if i%2==0 then add(M.frame(d,side*11,.07),v(.65,.12,10),pal[1]:Lerp(Color3.new(1,1,1),.43)) end
    if i%4==0 then
     add(f*cf(0,2.2,0),v(2,5,1.4),pal[2])
     add(f*cf(0,5,0),v(2.4,1,2),pal[4],true)
    end
   end
  end
  table.clear(hoops)
  for _,d in {360,1320,2520} do
   local pieces={};hoops[d]=pieces
   local function rail(...)
    local p=add(...);table.insert(pieces,p);return p
   end
   for i=-1,1 do
    local color=if d==2520 then gold else M.colors[i+2]
    local f=M.frame(d,i*24,0)
    for _,x in {-11.7,11.7} do rail(f*cf(x,8,0),v(.65,16,2),color,false) end
    rail(f*cf(0,16,0),v(24,1.5,2),color,false)
    add(f*cf(0,.1,0),v(23,.2,9),color,false)
    local p=rail(f*cf(0,19,0),v(1,1,1),ink);p.Transparency=1
    if d~=2520 or i==0 then sign(p,if d==2520 then "FINISH" else M.names[i+2],color) end
   end
  end
  for i=-11,11 do
   for j=0,1 do add(M.frame(2512+j*3,i*3,.16),v(3,.23,3.1),if (i+j)%2==0 then ink else Color3.new(1,1,1)) end
  end
  for i,pos in M.stars do
   local f=M.frame(pos[1],pos[2],4)
   local star={}
   for j=0,3 do
    local spike=add(f*r(0,0,j*math.pi/4),v(.9,6,.9),gold,true)
    spike.Transparency=1;table.insert(star,spike)
   end
   stars[i]=star
  end
  motion=scenery(M,w,pal,add)
  root.Parent=world;active=w
 end
 local function update(w,l,step,away,won,vault,distance)
  if active~=w then build(w);lap=nil end
  local pal=palette[active]
  if lap~=l or away~=oldAway then
  oldAway=away
  local hour=if away then 14 else pal[5]
  if math.abs(light.ClockTime-hour)>.001 then light.ClockTime=hour end
  light.FogColor=if away then palette[1][6] else pal[6]
  light.FogStart=if away then 230 else 80;light.FogEnd=if away then 650 else 395
  light.OutdoorAmbient=if w==5 and not away then c(138,131,196) else c(145,148,167)
  end
  if lap~=l then
   if arch then arch:Destroy() end
   if dynamic then dynamic:Destroy() end
   dynamic=Instance.new("Folder");dynamic.Name="Skill gates"
   lap=l;route=T.course(w,l);table.clear(items);table.clear(gates)
   local function add(f,size,color,glow,ball) return part(f,size,color,glow,ball,dynamic) end
   for i,pos in route.sparks do
    local p=add(M.frame(pos[1],pos[2],2.65)*r(0,.25,.78),v(1.98,1.98,1.98),c(235,163,38),true)
    items[i]=p
   end
   for i,pos in route.clusters do
    items[500+i]=add(M.frame(pos[1],pos[2],2.4),v(2.2,2.2,2.2),c(154,250,116),true,true)
   end
   for i,pos in route.cores do
    items[300+i]=add(M.frame(pos[1],pos[2],3)*r(.7,.7,.7),v(5,5,5),c(81,245,251),true)
   end
   for i,pos in route.boxes do items[200+i]=add(M.frame(pos[1],pos[2],2.3),v(15,4.6,3),c(245,72,78)) end
   for i,g in route.gates do
    local f=M.frame(g.d,g.x,0)
    local color=actions[g.kind]
    local start=if g.kind==2 then 7.5 else 5
    local top=add(f*cf(0,start+11,0),v(1,1,1),ink);top.Transparency=1
    sign(top,T.actions[g.kind],color)
    local ring=Instance.new("Folder",dynamic);ring.Name="Gate"..i
    gates[i]=ring;top.Parent=ring
    for j=0,15 do
     local a=j*math.pi/8
     local b=f*cf(0,start,0)*r(0,0,a)*cf(8.9,0,0)
     if start+8.9*math.sin(a)>0 then
      local p=add(b,v(1.05,3.72,1.3),if j%4==0 then Color3.new(1,1,1) else color,j%4~=0)
      p.Parent=ring
     end
    end
    if g.kind==2 then
     local bar=add(f*cf(0,1.35,0),v(16,2.7,2),ink)
     for j=-2,2 do add(bar.CFrame*cf(j*3,0,1.08)*r(0,0,-.45),v(1.3,2.4,.4),color,true) end
    elseif g.kind==1 then
     for _,side in {-1,1} do
      add(f*cf(side*4,2.35,1.63)*r(0,0,.72*side),v(1.2,5,.3),Color3.new(1,1,1),true).Parent=ring
     end
    end
    for j=1,3 do
     local mark=M.frame(g.d-12-j*8,g.x,.13)
     for _,side in {-1,1} do add(mark*cf(3*side,0,0)*r(0,-side*.5,0),v(7,.2,1.2),color,true) end
    end
   end
   for _,pos in route.bells do
    local f=M.frame(pos[1],pos[2],4)
    add(f,v(4.5,4.7,4.5),gold,false,true)
    add(f*cf(0,-1.3,0),v(5.5,1.4,5.5),c(255,144,55),false,true)
    add(f*cf(0,-2.16,0),v(1.48,1.5,1.48),ink,false,true)
    add(f*cf(0,2.23,0),v(1.31,1.42,1.31),gold,true,true)
    local board=add(f*cf(0,5,0),v(12,1.5,.4),ink)
    sign(board,"JUMP OR DASH",gold)
   end
   arch=Instance.new("Folder",dynamic);arch.Name="Sky vault"
   local key=M.frame(2453,0,T.height(2453)+4)
   for i=0,23 do
    local f=key*r(0,0,i*math.pi/12)*cf(12,0,0)
    add(f,v(1.7,3.2,1.7),if i%3==0 then c(255,244,197) else gold,i%3~=0).Parent=arch
   end
   for i=0,3 do
    add(key*r(0,0,i*math.pi/4),v(1.1,if i%2==0 then 10 else 7,1.1),gold,true).Parent=arch
   end

   dynamic.Parent=world
  end
  if step>1 and gates[step-1] then
   for i=1,step-1 do if gates[i] then gates[i]:Destroy();gates[i]=nil end end
  end
  for pos,parts in hoops do
   local delta=distance-pos
   local hide=(pos==2520 and distance<80) or (delta>2 and delta<68)
   if parts.hidden~=hide then
    parts.hidden=hide
    for _,p in ipairs(parts) do
     p.LocalTransparencyModifier=if hide then 1 else 0
     local board=p:FindFirstChildOfClass("BillboardGui")
     if board then board.Enabled=not hide end
    end
   end
  end
  local activeVault=won and not vault
  if arch then
   if activeVault then arch.Parent=dynamic else arch.Parent=nil end
  end
  return route.gates[step]
 end
 return update,function(t) if motion then motion(t) end end
end
