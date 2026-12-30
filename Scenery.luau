-- Five sets of large landmarks and a small set of moving props, all generated locally.
local cf,v,col,rot=CFrame.new,Vector3.new,Color3.fromRGB,CFrame.Angles
local white=col(255,247,230)
local pi=math.pi
return function(M,index,palette,add)
 local movers={}
 local function ball(f,w,h,d,c,lit) return add(f,v(w,h,d),c,lit,true) end
 local function disk(f,h,d,c,lit)
  local p=add(f*rot(0,0,pi/2),v(h,d,d),c,lit)
  p.Shape=Enum.PartType.Cylinder
  return p
 end
 local function beam(f,a,b,w,c,lit)
  local diff=b-a
  add(f*CFrame.lookAt((a+b)*.5,b),v(w,w,diff.Magnitude+w*.2),c,lit)
 end
 local function rise(f,i)
  local h=12+i%4*4
  if index==1 then
   -- Candy-coloured cherry groves
   ball(f*cf(0,-7,0),45,17,40,col(81,182,133))
   ball(f*cf(0,-13,0),37,20,37,col(82,77,123))
   disk(f*cf(0,h*.5,0),h,4,col(119,68,85))
   for j=-1,1 do
    local tone=if j==0 then col(255,184,212) elseif j==1 then col(255,128,172) else col(245,103,149)
    ball(f*cf(8*j,h+6-6*math.abs(j),j*3),17,16,17,tone)
   end
   ball(f*cf(4,h+10,1),12,9,13,col(255,220,217))
   for j=1,3 do
    local b=rot(0,j*2.1,0)*cf(11,2,0)
    ball(f*b,3,3,3,if j==2 then white else col(255,162,43))
   end
  elseif index==2 then
   -- Ice shelves, pine silhouettes and glacial spires
   local c=if i%3==0 then col(136,171,232) else col(115,210,231)
   add(f*cf(0,-12,0)*rot(0,i,0),v(36,22,32),c)
   add(f*cf(0,-1,0)*rot(0,i,0),v(37,4,33),white)
   if i%2==0 then
    for j=-1,1 do
     local spire=f*cf(j*7,h*.67,-3)*rot(.12,j,-j*.3)
     add(spire,v(7,h*1.6,7),c)
     add(spire*cf(0,h*.8,0)*rot(.8,0,.8),v(6,6,6),palette[3],true)
    end
   else
    disk(f*cf(0,4,0),8,4,col(60,77,109))
    for j=1,3 do
     local b=f*cf(0,1+6*j,0)*rot(0,.35*j,0)
     add(b,v(22-j*4,7,22-j*4),col(43,114+j*15,141))
     add(b*cf(0,3,0),v(23-j*4,2,23-j*4),white)
    end
   end
  elseif index==3 then
   for j=-1,1 do
    local b=f*cf(9*j,h/2-9+(if j==0 then 8 else 0),j*6)*rot(0,j*.7,0)
    add(b,v(13,h+24,13),col(62,38,61))
    add(b*cf(0,h/2+12,0),v(13.2,2,13.2),col(255,82,27),true)
    add(b*cf(2,3,6.6),v(1.7,h+18,.3),col(255,123,30),true)
   end
   local lava=f*cf(0,h+19,0)
   table.insert(movers,{ball(lava,4,4,4,col(255,123,53),true),lava,9})
  elseif index==4 then
   -- Flying jellyfish and seagrass
   local shell=f*cf(0,h,0)
   local c=if i%2==0 then col(251,127,213) else col(77,235,236)
   ball(shell,23,15,23,c)
   disk(shell*cf(0,-3,0),2,23,white,true)
   for j=-2,2 do
    local b=shell*cf(j*4,-11,0)*rot(.1,0,math.sin(i+j)*.22)
    add(b,v(1.4,15+4*math.cos(j),1.4),c)
    ball(b*cf(0,-7,0),2.6,3,2.6,white,true)
   end
   local bubble=f*cf(12,21,5)
   local p=ball(bubble,6,6,6,white);p.Transparency=.52
   table.insert(movers,{p,bubble,13})
  else
   local planet=f*cf(0,h*.8,0)*rot(.35,i,.32)
   local c=if i%2==0 then col(199,133,255) else col(106,185,254)
   ball(planet,29,29,29,c)
   disk(planet,1,46,if i%2==0 then col(255,195,103) else col(123,255,242),true).Transparency=.22
   disk(planet,1.8,37,c)
   local moon=planet*cf(22,5,0)
   table.insert(movers,{ball(moon,6,6,6,white),moon,5})
   for j=1,4 do
    add(f*cf(j*9-19,32+j*5,j*9)*rot(.75,i,.7),v(2.4,2.4,2.4),white,true)
   end
  end
 end
 for i=0,23 do
  for _,side in {-1,1} do
   local d=i*105+(if side>0 then 45 else 90)
   local f=M.frame(d,side*(62+i%4*6),-1)
   rise(f,i+(if side>0 then 1 else 0))
   if i%2==0 then
    local sky=M.frame(d,side*(135+i%4*18),-43)
    if index==2 or index==3 then
     for j=1,4 do
      local w=112-21*j
      add(sky*cf(0,j*23,0)*rot(0,.5,0),v(w,30,w),if j==4 then palette[3] else palette[2],j==4)
     end
    else
     ball(sky,133,43,127,if index==1 then white else palette[2])
     ball(sky*cf(42,8,35),73,28,66,if index==1 then white else palette[3])
    end
   end
  end
 end
 for i=0,5 do
  local f=M.frame(i*420+25,0,0)
  for _,side in {-1,1} do
   local a=v(side*38,0,0);local b=v(side*38,22,0);local c=v(side*24,33,0)
   beam(f,a,b,4,palette[2]);beam(f,b,c,4,palette[2])
   beam(f,c,v(0,36,0),4,palette[2])
   beam(f*cf(0,0,2),b,c,1,palette[3],true)
   beam(f*cf(0,0,2),c,v(0,36,0),1,palette[3],true)
   for j=1,3 do
    local flag=f*cf(side*(35-6*j),30+j,0)
    add(flag*rot(0,0,pi/4),v(3,3,1),if j%2==0 then white else palette[4],true)
   end
  end
 end
 return function(t)
  for i,b in movers do b[1].CFrame=b[2]*cf(0,b[3]*math.sin(t*1.7+i*2),0) end
 end
end
