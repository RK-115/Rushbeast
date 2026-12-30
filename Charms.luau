-- Shared, purely visual pet rig. All movement is relative to the authored model pivot.
local C={}
local v,cf,rot,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local sin,pi=math.sin,math.pi
local pink=rgb(255,97,145)
local butter=rgb(255,219,94)
local ice=rgb(166,230,255)
local cream=rgb(255,250,229)
C.traits={[0]="Sleepy", "Bouncy", "Curious", "Gentle"}
C.tricks={[0]="Roll","Puff","Zigzag","Twirl"}
C.styles={"Natural","Berry bow","Daisy","Sky wings","Sun crown"}
function C.dress(m,style)
 if not style or style==1 then return end
 local s=m:GetScale()
 local function gem(x,y,z,w,h,d,color,angle)
  local o=Instance.new("Part")
  o.Name="Charm";o.Anchored=true;o.CanCollide=false;o.CanQuery=false;o.CanTouch=false
  o.Shape=Enum.PartType.Ball;o.Size=v(w,h,d)*s;o.Color=color
  o.CFrame=m:GetPivot()*cf(x*s,y*s,z*s)*rot(0,0,angle or 0)
  o.Parent=m
 end
 if style==2 then
  for _,i in {-1,1} do gem(-1.26+i*.46,1.51,-1.13,1.08,.82,.59,pink,i*.45) end
  gem(-1.26,1.5,-1.45,.64,.59,.45,butter)
 elseif style==3 then
  for i=0,5 do
   local a=pi*i/3
   gem(1.39+.48*math.cos(a),1.42+.48*sin(a),-1.22,.84,.55,.44,cream,a)
  end
  gem(1.39,1.42,-1.53,.81,.81,.43,butter)
 elseif style==4 then
  for _,i in {-1,1} do
   for j=0,2 do gem(i*(2.45-.15*j),.85-.56*j,1.26,2.4-.23*j,.76,.56,if j==1 then ice else cream,i*(.73-j*.32)) end
  end
 elseif style==5 then
  gem(0,1.98,-.53,2.33,.75,1.68,butter)
  for j=-1,1 do
   gem(j*.79,2.44,-.67,.62,1.25,.58,butter,-j*.31)
   gem(j*.92,2.98,-.82,.49,.5,.5,if j==0 then pink else ice)
  end
 end
end

local eyes={Eye=true,Iris=true,Pupil=true,Shine=true}
local movable={Paw=true,Pad=true,Foot=true,Toe=true,Tail=true,Ear=true}
function C.bind(model,a,seed)
 local parts={}
 local scale=model:GetScale()
 for _,o in model:GetChildren() do
  if o:IsA("BasePart") and (eyes[o.Name] or o.Name=="Lid" or movable[o.Name] or o.Name=="Tongue") then
   parts[o]=model:GetPivot():ToObjectSpace(o.CFrame)
  end
 end
 local bubble=Instance.new("BillboardGui")
 bubble.Name="Mood";bubble.Adornee=model.PrimaryPart;bubble.Size=UDim2.fromOffset(74,38)
 bubble.MaxDistance=50;bubble.StudsOffsetWorldSpace=v(0,4.7*scale,0);bubble.Enabled=false;bubble.Parent=model
 local caption=Instance.new("TextLabel")
 caption.BackgroundTransparency=1;caption.Font=Enum.Font.GothamBlack;caption.TextSize=25
 caption.Size=UDim2.fromScale(1,1);caption.TextStrokeColor3=rgb(66,40,90);caption.TextStrokeTransparency=.12
 caption.Parent=bubble
 return {parts=parts,bubble=bubble,caption=caption,seed=seed,kind=a,model=model,phase=0,still=0,scale=scale}
end
function C.animate(p,pos,turn,speed,now,dt,reduced)
 local a=p.kind
 local t=now%3600+p.seed
 local still=speed<.14
 p.still=if still then p.still+dt else 0
 p.phase+=dt*14*speed
 local elapsed=now-(p.cheer or 0)
 local trick=math.clamp(elapsed/1.35,0,1)
 local active=elapsed>=0 and trick<1
 local hug=math.clamp((now-(p.hug or 0))/1.85,0,1)
 local happy=hug<1
 local hello=now-(p.hello or 0)
 local greeting=hello>=0 and hello<1.2
 local asleep=p.still>(if a==0 then 5.5 else 11) and not (active or happy or greeting) and (p.still%20)<15
 local sneeze=a==1 and p.still>1.3 and t%7<.55 and not asleep
 local blink=(t%(3.44+.14*a))<.145 or asleep or happy or sneeze
 if blink~=p.closed then
  p.closed=blink
  for o in p.parts do
   if eyes[o.Name] then o.Transparency=if blink then 1 else 0
   elseif o.Name=="Lid" then o.Transparency=if blink then 0 else 1 end
  end
 end
 local msg=if happy then "♥" elseif active then (if a==1 then "POOF!" else "★") elseif greeting then "Hi!" elseif asleep then "z z" elseif sneeze then "choo!" else ""
 p.bubble.Enabled=msg~=""
 p.caption.Text=msg;p.caption.TextColor3=if happy then pink elseif asleep then ice else butter
 local walk=math.sin(p.phase)*speed
 local pitch,yaw,roll,dx=0,0,walk*.09,0
 local bob=.07+.06*sin(t*3)+.2*math.abs(walk)
 if asleep then
  pitch=.17;roll=-.12;bob=-.13+.045*sin(t*1.9)
 elseif happy then
  roll=.18*sin(hug*pi*4);bob+=.34*sin(hug*pi)
 elseif active then
  local h=sin(trick*pi)
  if p.trickKind==2 then yaw=2*pi*trick;roll=.23*sin(4*pi*trick);bob+=1.3*h
  elseif p.trickKind==3 then bob+=3.8*h^.8;roll=.41*sin(4*pi*trick);yaw=4*pi*trick
  elseif p.trickKind==1 or a==0 then pitch=-2*pi*trick;bob+=1.14*h
  elseif a==1 then pitch=-.39*sin(trick*2*pi);bob+=2.26*h
  elseif a==2 then dx=1.65*sin(4*pi*trick)*h;roll=-dx*.31;bob+=1.1*h;yaw=2*pi*trick
  else bob+=3.55*h^.8;yaw=2*pi*trick;roll=.28*h end
 elseif greeting then
  roll=.2*sin(hello*5.24);bob+=.79*math.abs(sin(hello*5.24))
 elseif still then
  if a==0 then pitch=.08*sin(t*2);bob+=.14*math.max(0,sin(t*2))^6
  elseif a==1 then bob+=.46*math.max(0,sin(t*4.5))^4;pitch=if sneeze then -.37*sin(t%7*11) else 0
  elseif a==2 then yaw=.33*math.tanh(5*sin(t*2.7));roll=.1*sin(t*2.7)
  else roll=.115*sin(t*2.4) end
 end
 if reduced then pitch,yaw,roll,dx,bob=0,0,0,0,.1 end
 local pivot=cf(pos+v(dx,bob,0))*turn*rot(pitch,yaw,roll)
 p.model:PivotTo(pivot)
 local s=p.scale
 for o,localFrame in p.parts do
  local k=o.Name
  local side=math.sign(localFrame.X)
  local stride=walk*side
  if k=="Foot" or k=="Toe" then
   o.CFrame=pivot*cf(0,(if active and a==0 then .55 else .28*math.max(0,stride))*s,stride*.55*s)*localFrame*rot(-stride*.48,0,0)
  elseif k=="Ear" then
   local flick=if reduced then 0 elseif a==3 then .26*sin(t*2.42+side*.4) else .16*sin(t*7)*math.max(0,sin(t*1.7))^5
   o.CFrame=pivot*localFrame*rot(0,0,side*(flick+(if asleep then -.39 else 0)))
  elseif k=="Tail" then
   o.CFrame=pivot*rot(0,if reduced then 0 else sin(t*(if happy then 14 else 5))*.22,0)*localFrame
  elseif k=="Paw" or k=="Pad" then
   local lift=if happy or active then .68 elseif greeting and side==1 then .86 else 0
   o.CFrame=pivot*cf(-side*lift*.5*s,lift*s,-lift*.8*s-stride*.26*s)*localFrame*rot(0,0,-lift*side)
  elseif k=="Tongue" then o.Transparency=if asleep then 1 else 0 end
 end
end
return C
