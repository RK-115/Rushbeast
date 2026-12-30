-- Local pacers never enter the server player list, economy or score board.
local U=require(script.Parent.RaceHUD)
local T=require(script.Parent.Tour)
local mine=game.Players.LocalPlayer.Name
local v=Vector3.new
local peers={}
local labels={"Poppy · CPU","Bean · CPU"}
local function tag(model,name,bot)
 local ui=Instance.new("BillboardGui")
 ui.Name="RacerTag";ui.Adornee=model.PrimaryPart;ui.Size=UDim2.fromOffset(if bot then 84 else 104,22)
 ui.MaxDistance=98;ui.LightInfluence=0;ui.StudsOffsetWorldSpace=v(0,4.7,0)
 ui.Parent=model
 local text=U.box(ui,"Runner",0,0,1,1,if bot then U.cream else U.mint,name,nil,3)
 U.pad(text,.095,.095,.12)
 return ui
end
local Pack={}
function Pack.prepare(pack,t,rail,hidden)
 local self=pack[mine]
 local count=0
 local visible={}
 for name,a in pack do
  if name==mine then continue end
  local away=a[7] or a[11] or a[20]~=t[1] or a[21] or hidden
  a.off=away
  if away then continue end
  visible[name]=true
  if not peers[name] then
   local dot=U.box(rail,"Peer",.5,.5,0,1,U.lilac,nil,nil,rail.ZIndex+1)
   U.stroke(dot,U.ink,1);dot.Size=UDim2.fromOffset(9,9);dot.AnchorPoint=Vector2.new(.5,.5)
   peers[name]=dot
  end
  peers[name].Position=UDim2.fromScale(a[1]/2520,.5)
  if math.abs(a[1]-self[1])<80 and not a[22] then count+=1 end
  -- Fan out coincident avatars without changing authoritative pickup positions.
  if math.abs(a[1]-self[1])<12 and math.abs(a[2]-self[2])<7 then
   local sign=if math.abs(self[2])>22 then -math.sign(self[2]) elseif name<mine then -1 else 1
   a.offset=self[2]+sign*9-a[2]
  end
 end
 for name,o in peers do if not visible[name] then o:Destroy();peers[name]=nil end end
 if hidden then return end
 local d=self[1]
 for i=1,math.max(0,2-count) do
  local phase=d/93+i*2.7
  local pace=2520*t[37]/(T.targets[t[1]]*(if i==1 then .97 else 1.04))
  local lead=math.clamp((pace-d)*.09,-7,14)+12+14*math.sin(phase)
  local pos=math.clamp(d+lead,0,2520)
  local x=(if i==1 then -1 else 1)*(13+3*math.sin(phase*.7))
  if math.abs(x-self[2])<8 then x=if i==1 then -24 else 24 end
  local z=if x>0 and pos>1000 and pos<1240 then 4.7 else math.max(0,3*math.sin(pos/19)-1)
  local a={pos,x,z,if i==1 then 3 else 2,0,0,false,0,0,0,false,16,0,0,0,0,0,0,0,t[1],false,false}
  a.bot=true;pack[labels[i]]=a
 end
end
function Pack.label(r,name,t,show)
 if name==mine then return end
 r.tag=r.tag or tag(r.model,name,t.bot)
 r.tag.Enabled=show and not t.off
 r.tag.StudsOffsetWorldSpace=v(0,3.8*r.model:GetScale(),0)
end
return Pack