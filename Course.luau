--!strict
local M = {length=2520, radius=2520/(2*math.pi)}
M.names={"Ember","Volt","Bloom"}
M.forms={"Cinderjaw","Zipfin","Budhorn"}
M.hybrids={{"Kiln King","Arcjaw","Bramblecoal"},{"Comet Fang","Thunderwing","Sparkvine"},{"Roseflare","Stormroot","Groveback"}}
M.colors={Color3.fromRGB(255,97,46),Color3.fromRGB(54,225,255),Color3.fromRGB(176,255,82)}
function M.frame(d:number,x:number,y:number)
 local a=d/M.radius
 return CFrame.Angles(0,a,0)*CFrame.new(M.radius+x,100+y,0)
end
function M.lane(d:number)
 if d<240 then return 0 end
 return 16*math.sin((d-240)*math.pi/180)
end
function M.spark(i:number)
 local d=12+(i-1)*15
 return d,M.lane(d)
end
function M.element(x:number)
 return if x< -12 then 1 elseif x>12 then 3 else 2
end
M.sectors={"HATCH BAY","EMBER FOUNDRY","COIL CANYON","BLOOM FALLS","CLOUD QUARRY","STAR MOUTH"}
M.trails={{"Sunflare",60,Color3.fromRGB(255,168,45)},{"Glacier",150,Color3.fromRGB(58,214,255)},{"Orchid",300,Color3.fromRGB(230,107,255)}}
M.crates={}
M.cores={}
M.boosts={}
M.hurdles={}
for i=0,5 do
 local d=420*i
 local side=if i%2==0 then -1 else 1
 table.insert(M.crates,{d+150,0})
 table.insert(M.crates,{d+230,side*21})
 table.insert(M.crates,{d+245,side*21})
 table.insert(M.cores,{d+292,side*21})
 table.insert(M.boosts,{d+80,-side*21})
 if i>0 then table.insert(M.hurdles,{d+190,side*21}) end
end
return M
