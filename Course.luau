--!strict
local M = {length=2520, radius=2520/(2*math.pi)}
M.names={"Ember","Volt","Bloom"}
M.forms={"Cinderjaw","Zipfin","Budhorn"}
M.hybrids={{"Kiln King","Arcjaw","Bramblecoal"},{"Comet Fang","Thunderwing","Sparkvine"},{"Roseflare","Stormroot","Groveback"}}
M.colors={Color3.fromRGB(255,97,46),Color3.fromRGB(54,225,255),Color3.fromRGB(176,255,82)}
-- The local view projects every racer onto the same ribbon, for players on this island.
local active=1
local hills={12,25,18,16,30}
local periods={2,3,4,5,3}
local waves={3,4,2,4,3}
function M.world(index:number) active=index end
function M.frame(d:number,x:number,y:number)
 local a=d/M.radius
 local n,k=periods[active],waves[active]
 local u,w=n*a,k*a
 local h=hills[active]*(1-math.cos(u))*.85+5*math.sin(5*a)
 local rise=(hills[active]*n*math.sin(u)*.85+25*math.cos(5*a))/M.radius
 local r=M.radius+12*math.sin(w)
 local dr=12*k*math.cos(w)/M.radius
 local f=CFrame.Angles(0,a,0)*CFrame.new(r,100+h,0)
 return f*CFrame.Angles(0,-math.atan(dr*M.radius/r),0)*CFrame.Angles(math.atan(rise),0,0)*CFrame.new(x,y,0)
end
function M.element(x:number)
 return if x< -12 then 1 elseif x>12 then 3 else 2
end
M.sectors={"HATCH BAY","EMBER FOUNDRY","COIL CANYON","BLOOM FALLS","CLOUD QUARRY","STAR MOUTH"}
M.trails={{"Sunflare",60,Color3.fromRGB(255,168,45)},{"Glacier",150,Color3.fromRGB(58,214,255)},{"Orchid",300,Color3.fromRGB(230,107,255)}}
M.gap={start=1059,finish=1071,edge=12,checkpoint=1005}
M.stars={{45,-22},{118,-22},{462,22},{545,22},{875,-22},{953,-22},{1370,22},{1580,22},{2140,-22},{2210,-22}}
return M
