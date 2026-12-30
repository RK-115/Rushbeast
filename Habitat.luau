local sin,cos=math.sin,math.cos
-- Three mini landscapes share a footprint, so they can be swapped without touching the plinths.
local v,rgb,cf,rot=Vector3.new,Color3.fromRGB,CFrame.new,CFrame.Angles
local H={}
H.names={"Candy Grove","Crystal Cove","Cloud Garden"}
local colors={
 {rgb(255,157,184),rgb(243,96,148),rgb(255,222,140),rgb(215,237,251)},
 {rgb(80,97,163),rgb(121,243,235),rgb(194,147,252),rgb(86,170,255)},
 {rgb(109,196,171),rgb(243,250,255),rgb(255,209,94),rgb(180,237,255)}
}
local function grove(parent,f,index,part)
 local pal=colors[index]
 local function piece(x,y,z,w,h,d,c,ball,tilt)
  return part(f*cf(x,y,z)*rot(0,0,tilt or 0),v(w,h,d),c,false,ball,parent)
 end
 if index==1 then
  piece(0,4,0,.98,8,.98,rgb(255,243,195))
  piece(0,9,0,7,7,4,pal[2],true)
  for i=0,7 do
   local a=i*math.pi/4
   piece(2*math.cos(a),9+2*math.sin(a),1.44,2.4,1.02,1.15,pal[3],true,a+.55)
  end
  piece(0,9,1.7,2.4,2.4,1.15,pal[4],true)
 elseif index==2 then
  for i=-1,1 do
   local h=if i==0 then 11 else 7
   local pos=cf(i*2.7,h/2,0)*rot(0,0,-i*.38)
   part(f*pos,v(2.64,h,2.64),pal[i+3],false,false,parent)
   part(f*pos*cf(0,h/2,0)*rot(0,0,math.pi*.25),v(1.86,1.86,2.62),pal[i+3],false,false,parent)
   part(f*pos*cf(-.76,1,1.36),v(.43,h*.58,.07),pal[2],false,false,parent)
  end
 else
  for i=-1,1 do
   piece(i*2.3,5.6-math.abs(i),0,5,5,5,pal[2],true)
   piece(i*2.3,2,0,.22,4,.22,pal[4])
   piece(i*2.3,1.5,0,.91,.91,.91,pal[3],false,math.pi*.25)
  end
  piece(0,8.35,0,4.2,4.2,3.8,pal[3],true)
 end
end
function H.mount(world,M,part)
 local scene=Instance.new("Folder",world)
 scene.Name="HomeDecor"
 local old,theme,host
 local C=require(script.Parent.Charms)
 local make=require(script.Parent.Detailed)
 local buddies={}
 local function mount(gallery,center)
  if not gallery then scene.Parent=nil;return end
  scene.Parent=world
  local index=gallery[5]
  if old==center and theme==index and host==gallery[1] then return end
  host=gallery[1]
  old=center;theme=index
  scene:ClearAllChildren()
  table.clear(buddies)
  for a=0,3 do
   if a==0 or gallery[3][M.forms[a]] then
    local m=make(scene,M,a,0)
    m:ScaleTo(1.13)
    table.insert(buddies,C.bind(m,a,a*.7))
   end
  end
  part(center*cf(0,.45,0),v(83,.12,53),colors[index][1],false,false,scene)
  local pal=colors[index]
  local function oval(f,size,color)
   local obj=part(f,size,color,false,false,scene)
   Instance.new("SpecialMesh",obj).MeshType=Enum.MeshType.Sphere
  end
  for i=0,3 do
   local tile=center*cf(math.sin(i)*1.6,.59,9+4*i)
   oval(tile,v(9-i*.62,.18,3),pal[4])
  end
  for _,side in {-1,1} do
   for i=1,5 do
    local bed=center*cf(side*(11+i*3.6),.54,16+math.sin(i*1.6)*2)
    oval(bed,v(6,1.53,4.2),pal[2])
    for k=1,5 do
     local a=k*math.pi*.4
     part(bed*cf(math.cos(a),1.14,math.sin(a)),v(1.48,.67,1.48),rgb(255,251,238),false,true,scene)
    end
    part(bed*cf(0,1.54,0),v(1.3,.74,1.3),pal[3],false,true,scene)
   end
   for _,z in {-15,1,17} do
    grove(scene,center*cf(side*33,.6,z),index,part)
   end
  end
  for i=-3,3 do
   local p=center*cf(i*8,1,-22)
   oval(p,v(7,3,5),pal[2])
   part(p*cf(0,1.65,0),v(2.2,2.2,2.2),colors[index][3],false,true,scene)
  end
 end
 local function play(dt,reduced)
  local now=workspace:GetServerTimeNow()
  for i,p in buddies do
   local side=if i%2==1 then -1 else 1
   local t=now%60*math.pi/5+i
   local z=if i<=2 then -10 else 11
   local pos=(old*cf(23*side+sin(t)*2,2.96,z+1.35*cos(t))).Position
   local face=CFrame.Angles(0,math.pi+.27*sin(t),0)
   C.animate(p,pos,face,math.abs(sin(t))*.55,now,dt,reduced)
  end
 end
 return mount,play
end
return H
