local input=game:GetService("UserInputService")
local gui=game:GetService("GuiService")
return function(label,event)
 local info=label("",.18,.82,.64,.08)
 local open=label("LOAD SAVE",.34,.91,.32,.08,true)
 local cancel=label("CANCEL",.18,.91,.31,.08,true)
 local confirm=label("DISCARD + LOAD",.51,.91,.31,.08,true)
 open.TextColor3=Color3.fromRGB(255,230,62)
 confirm.TextColor3=Color3.fromRGB(255,105,66)
 local buttons={open,cancel,confirm}
 info.Visible=false
 for _,b in buttons do b.Visible=false end
 local ready=false
 local confirming=false
 local openedAt=0
 local pendingUntil=0
 local function show(text,asking,canOpen)
  info.Visible=text~=nil
  info.Text=text or ""
  open.Visible=canOpen
  cancel.Visible=asking
  confirm.Visible=asking
  local selected=gui.SelectedObject
  local stale=selected~=nil and table.find(buttons,selected)~=nil and not selected.Visible
  local target=if asking then cancel elseif canOpen then open else nil
  local gamepad=string.find(input:GetLastInputType().Name,"Gamepad",1,true)~=nil
  if target and gamepad and (selected==nil or stale) then
   gui.SelectedObject=target
  elseif stale then
   gui.SelectedObject=nil
  end
 end
 open.Activated:Connect(function()
  if not ready or confirming then return end
  confirming=true
  openedAt=os.clock()
 end)
 cancel.Activated:Connect(function() confirming=false end)
 confirm.Activated:Connect(function()
  -- Brief guard so a double tap on LOAD SAVE cannot confirm.
  if not ready or not confirming or os.clock()-openedAt<.35 then return end
  confirming=false
  ready=false
  pendingUntil=os.clock()+5
  event:FireServer("retry")
 end)
 return function(visiting,mode,retry)
  if not visiting or mode~="PRACTICE" then
   ready=false
   confirming=false
   pendingUntil=0
   show(nil,false,false)
   return
  end
  if retry~="READY" then pendingUntil=0 end
  local pending=os.clock()<pendingUntil
  ready=retry=="READY" and not pending
  if not ready then confirming=false end
  if confirming then
   show("LOADING DISCARDS PRACTICE PROGRESS AND YOUR SUSPENDED LAP",true,false)
  elseif ready then
   show("PRACTICE MODE   /   PROGRESS IS NOT SAVED",false,true)
  elseif pending or retry=="BUSY" then
   show("LOADING YOUR SAVE...",false,false)
  elseif retry=="AUTO" then
   show("SAVING IS RETRYING AUTOMATICALLY",false,false)
  else
   local wait=type(retry)=="string" and tonumber(string.match(retry,"^WAIT:(%d+%.?%d*)$"))
   show(if wait then "LOAD FAILED   /   TRY AGAIN IN "..math.ceil(wait).."s" else "RETRY UNAVAILABLE",false,false)
  end
 end
end
