--!strict
-- Island recipe journal. Rows are the first gate, columns are the second gate.
-- Usage: local update=require(Journal)(label,M); update(visiting,known)
local input=game:GetService("UserInputService")
local rgb=Color3.fromRGB
local PANEL=rgb(16,19,37)
local EMPTY=rgb(38,43,68)
local FOUND=rgb(24,28,51)
local MUTED=rgb(165,172,205)

return function(label:any,M:any,pin:any)
 local visiting=false
 local open=false
 local toggle=label("JOURNAL",.82,.21,.16,.1,true)
 toggle.Name="FieldNotes";toggle.Visible=false

 local panel=Instance.new("Frame")
 panel.Name="Journal"
 panel.Position=UDim2.fromScale(.2,.2)
 panel.Size=UDim2.fromScale(.6,.425)
 panel.BackgroundColor3=PANEL
 panel.BackgroundTransparency=.04
 panel.BorderSizePixel=0
 panel.Active=true
 panel.Visible=false
 panel.ZIndex=10
 local corner=Instance.new("UICorner")
 corner.Parent=panel
 panel.Parent=toggle.Parent

 -- label() positions by scale, so reparenting makes coordinates panel-relative.
 local function add(text:string,x:number,y:number,w:number,h:number,button:boolean?):any
  local o=label(text,x,y,w,h,button)
  o.ZIndex=11
  local limit=Instance.new("UITextSizeConstraint")
  limit.MaxTextSize=24
  limit.Parent=o
  o.Parent=panel
  return o
 end

 local title=add("",.02,.03,.82,.15)
 title.BackgroundTransparency=1
 local close=add("X",.86,.03,.12,.15,true)

 for i=1,3 do
  local name=string.upper(M.names[i])
  local row=add(name.." +",.02,.35+.21*(i-1),.2,.19)
  local column=add("+ "..name,.24+.25*(i-1),.2,.24,.13)
  for _,header in {row,column} do
   header.BackgroundTransparency=1
   header.TextColor3=M.colors[i]
  end
 end

 local cells:{any}={}
 for a=1,3 do
  for b=1,3 do
   local cell=add("PIN",.24+.25*(b-1),.35+.21*(a-1),.24,.19,true)
   cell.Activated:Connect(function()
    if pin.a==a and pin.b==b then pin.a=nil;pin.b=nil else pin.a=a;pin.b=b end
   end)
   cell.BackgroundTransparency=0
   cell.BackgroundColor3=EMPTY
   cell.TextColor3=MUTED
   table.insert(cells,{ui=cell,a=a,b=b,name=M.hybrids[a][b],color=M.colors[b],found=false})
  end
 end

 local function caption():string
  if open then return "CLOSE" end
  if string.find(input:GetLastInputType().Name,"Gamepad",1,true) then return "JOURNAL  Y" end
  if not input.TouchEnabled and input.KeyboardEnabled then return "JOURNAL  J" end
  return "JOURNAL"
 end

 local function render()
  toggle.Visible=visiting
  toggle.Text=caption()
  panel.Visible=visiting and open
 end

 local function setOpen(value:boolean)
  open=visiting and value
  render()
 end

 toggle.Activated:Connect(function() setOpen(not open) end)
 close.Activated:Connect(function() setOpen(false) end)
 input.InputBegan:Connect(function(t,blocked)
  if not visiting then return end
  if blocked and t.UserInputType==Enum.UserInputType.Keyboard then return end
  if t.KeyCode==Enum.KeyCode.J or t.KeyCode==Enum.KeyCode.ButtonY then
   setOpen(not open)
  elseif t.KeyCode==Enum.KeyCode.ButtonB and open then
   setOpen(false)
  end
 end)

 return function(isVisiting:boolean,known:{[string]:any}?)
  visiting=isVisiting==true
  if not visiting then open=false end
  render()
  if not visiting then return end
  local count=0
  for _,cell in cells do
   local found=known~=nil and known[cell.name]~=nil and known[cell.name]~=false
   if found then count+=1 end
   local pinned=cell.a==pin.a and cell.b==pin.b
   if found~=cell.found or pinned~=cell.pinned then
    cell.pinned=pinned
    cell.found=found
    cell.ui.Text=if pinned then "PINNED" elseif found then cell.name else "PIN"
    cell.ui.TextColor3=if pinned then rgb(255,215,75) elseif found then cell.color else MUTED
    cell.ui.BackgroundColor3=if found then FOUND else EMPTY
   end
  end
  title.Text="HYBRIDS  "..count.." / "..#cells.."   •   GATE 1 + GATE 2"
 end
end
