-- Shared allowlist. Only booleans from this list can enter the profile.
local S={}
local rows={
 {"motion","REDUCE MOTION",false},
 {"contrast","HIGH CONTRAST",false},
 {"effects","PARTICLE EFFECTS",true},
 {"hints","CONTROL HINTS",true},
 {"leftHand","LEFT-HANDED",false},
 {"racerNames","RACER NAMES",true},
 {"steeringTip","STEERING TIP",true},
}
function S.normalize(raw)
 local prefs={}
 for _,row in rows do
  local key=row[1]
  prefs[key]=if type(raw)=="table" and type(raw[key])=="boolean" then raw[key] else row[3]
 end
 return prefs
end
function S.toggle(prefs,key)
 if type(key)~="string" then return false end
 for _,row in rows do
  if key==row[1] then prefs[key]=not prefs[key];return true end
 end
 return false
end

function S.menu(ui,label,event)
 local input=game:GetService("UserInputService")
 local toggle=label("OPTIONS",.02,.21,.16,.10,true)
 toggle.Name="Options";toggle.Visible=false
 local panel=Instance.new("Frame")
 panel.Name="Preferences";panel.Active=true;panel.Visible=false;panel.ZIndex=15
 panel.BackgroundColor3=Color3.fromRGB(13,17,33);panel.BorderSizePixel=0
 panel.Position=UDim2.fromScale(.2,.2);panel.Size=UDim2.fromScale(.6,.53)
 Instance.new("UICorner",panel);panel.Parent=ui
 local buttons={}
 local function control(name,x,y,width)
  local b=label(name,x,y,width,.208,true)
  b.Name=name;b.Parent=panel;b.ZIndex=16
  buttons[name]=b
  return b
 end
 for i,row in rows do
  local key=row[1]
  local b=control(key,.025+.485*((i-1)%2),.04+.24*math.floor((i-1)/2),.46)
  b.Activated:Connect(function()
   if panel.Visible then event:FireServer("option",key) end
  end)
 end
 local close=control("DONE",.51,.76,.46)
 local function setOpen(open)
  panel.Visible=toggle.Visible and open
  toggle.Text=if panel.Visible then "CLOSE" else "OPTIONS"
 end
 close.Activated:Connect(function() setOpen(false) end)
 toggle.Activated:Connect(function() setOpen(not panel.Visible) end)
 input.InputBegan:Connect(function(t,blocked)
  if blocked or not toggle.Visible then return end
  if t.KeyCode==Enum.KeyCode.O or t.KeyCode==Enum.KeyCode.ButtonX then setOpen(not panel.Visible)
  elseif t.KeyCode==Enum.KeyCode.J or t.KeyCode==Enum.KeyCode.ButtonY or t.KeyCode==Enum.KeyCode.ButtonB then setOpen(false) end
 end)
 local contrast=nil
 return function(owner,prefs)
  toggle.Visible=owner
  if not owner then setOpen(false) end

  if contrast~=prefs.contrast then
   contrast=prefs.contrast
   for _,o in ui:GetDescendants() do
    if (o:IsA("TextButton") or o:IsA("TextLabel")) and not o:FindFirstAncestor("PitStop") and not o:FindFirstAncestor("Race") and not o:FindFirstAncestor("Results") then
     if o:GetAttribute("BaseAlpha")==nil then
      o:SetAttribute("BaseAlpha",o.BackgroundTransparency)
      o:SetAttribute("BaseColor",o.BackgroundColor3)
     end
     o.BackgroundTransparency=if contrast then 0 else o:GetAttribute("BaseAlpha")
     if o:GetAttribute("BaseText")==nil then o:SetAttribute("BaseText",o.TextColor3) end
     o.BackgroundColor3=if contrast then Color3.new(0,0,0) else o:GetAttribute("BaseColor")
     o.TextColor3=if contrast then Color3.new(1,1,1) else o:GetAttribute("BaseText")
    end
   end
  end
  for _,row in rows do
   local b=buttons[row[1]]
   local on=prefs[row[1]]
   b.Text=row[2]..(if on then "   ON" else "   OFF")
   b.TextColor3=if on then Color3.fromRGB(151,255,140) else Color3.new(1,1,1)
  end
  return panel.Visible
 end
end
return S
