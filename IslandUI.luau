-- Leave the stage clear until the owner opens Customize.
local U=require(script.Parent.RaceHUD)
return function(ui,home,theme,sound,shop,gear,prev,nextVisit,mine)
 local title=U.box(ui,"IslandTitle",.235,.028,.53,.097,U.cream,"",nil,4)
 local tray=U.box(ui,"Drawer",.115,.565,.77,.273,U.ink,nil,nil,5)
 U.round(tray,18)
 local page=0
 local edit=U.box(ui,"Customize",.36,.865,.28,.101,U.honey,"Customize",function() page=if page>0 then 0 else 1 end,6)
 local tabs={}
 for i,name in {"Gear","Trails","Style"} do
  tabs[i]=U.box(tray,name,.025+(i-1)*.321,.089,.304,.339,U.cream,name,function() page=i end)
 end
 local function style(o,x,y,w,h,color,layer)
  o.Position=UDim2.fromScale(x,y);o.Size=UDim2.fromScale(w,h)
  o.BackgroundColor3=color;o.BackgroundTransparency=.01;o.Font=Enum.Font.FredokaOne
  o.TextColor3=U.ink;o.ZIndex=layer or 4;U.round(o,14)
  local size=o:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint",o)
  size.MaxTextSize=20
 end
 style(home,.807,.029,.175,.094,U.mint)
 style(ui.Options,.018,.029,.179,.094,U.lilac)
 style(ui.FieldNotes,.018,.865,.182,.101,U.cream)
 style(prev,.016,.41,.122,.088,U.cream);prev.Text="‹ Visit"
 style(nextVisit,.862,.41,.122,.088,U.cream);nextVisit.Text="Visit ›"
 style(mine,.371,.865,.258,.101,U.mint);mine.Text="My island"
 local rows={gear,shop,{theme,sound}}
 for i,row in rows do
  for j,o in row do
   o.Parent=tray
   style(o,.025+(j-1)*.95/#row,.5,.95/#row-.012,.414,U.cream,7)
   o.TextWrapped=true
  end
 end
 title.Visible=false;tray.Visible=false;edit.Visible=false
 return function(on,owner,gallery,count,coins,mode)
  local locked=ui.Preferences.Visible or ui.Journal.Visible
  if not owner or locked then page=0 end
  edit.Visible=owner and not locked and mode~="PRACTICE"
  tray.Visible=edit.Visible and page>0
  title.Visible=on
  if not on then return end
  title.Text=(if owner then "My island" else gallery[1].."’s island").."   •   "..count.."/9   •   "..U.num(coins).." cr"
  edit.Text=if page==0 then "Customize" else "Done"
  for i,row in rows do
   tabs[i].BackgroundColor3=if i==page then U.honey else U.lilac
   for _,o in row do
    o.Visible=o.Visible and i==page and tray.Visible
    o.TextColor3=U.ink
    o.BackgroundColor3=if string.sub(o.Text,1,4)=="NEXT" then U.mint else U.cream
   end
  end
 end
end