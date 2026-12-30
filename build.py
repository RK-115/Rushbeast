from pathlib import Path
import xml.etree.ElementTree as ET
root=ET.Element("roblox",version="4")
def item(parent,cls,name,file=None):
 obj=ET.SubElement(parent,"Item",{"class":cls,"referent":"RBX"+name})
 props=ET.SubElement(obj,"Properties")
 ET.SubElement(props,"string",name="Name").text=name
 if file:ET.SubElement(props,"ProtectedString",name="Source").text=Path(file).read_text(encoding="utf-8-sig")
 return obj
item(root,"Workspace","Workspace")
rs=item(root,"ReplicatedStorage","ReplicatedStorage")
item(rs,"ModuleScript","Course","Course.luau")
item(rs,"ModuleScript","Progression","Progression.luau")
for module in ("Scenery","Creatures","Detailed","RetryPanel","Journal","Companions","Charms","Garden","Habitat","Celebrations","Settings","Gallery","Tour","Tracks","PitStop","Chase","RaceHUD","Inventory","Rebirth","FinishLine","Pack","Guide","Passport","Village","IslandUI"):
 item(rs,"ModuleScript",module,module+".luau")
item(rs,"RemoteEvent","Race")
item(rs,"RemoteEvent","Standings")
server=item(root,"ServerScriptService","ServerScriptService")
for module in ("Contracts","Saves","IslandSlots","Meteor","Loadouts","LapClock","Plaza","Showcase","Economy","Ranks","Season"):
 item(server,"ModuleScript",module,module+".luau")
item(server,"Script","RaceServer","Race.server.luau")
item(item(item(root,"StarterPlayer","StarterPlayer"),"StarterPlayerScripts","StarterPlayerScripts"),"LocalScript","Runner","Runner.client.luau")
ET.ElementTree(root).write("Rushbeast-Rally.rbxlx",encoding="utf-8")
assert len(ET.parse("Rushbeast-Rally.rbxlx").findall(".//ProtectedString"))==40
# Generate a paste-once installer from the exact same embedded scripts.
# Preflight the whole tree before creating anything. Existing code must match.
def literal(value):
 for depth in range(1,20):
  eq="="*depth
  if "]"+eq+"]" not in value:
   return "["+eq+"["+value+"]"+eq+"]"
 raise ValueError("No safe Luau delimiter")

lines=["""assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
local pending={}
local function check(parent,name,class,source)
 local found
 for _,o in parent:GetChildren() do
  if o.Name==name then
   assert(not found and o.ClassName==class and (not source or o.Source==source),"Conflict at "..parent.Name.."."..name)
   found=o
  end
 end
 if not found then table.insert(pending,{parent,name,class,source}) end
end"""]
for parent,expr in [(rs,'game:GetService("ReplicatedStorage")'),(server,'game:GetService("ServerScriptService")'),(root.find(".//Item[@class='StarterPlayerScripts']"),'game:GetService("StarterPlayer").StarterPlayerScripts')]:
 for obj in parent.findall('Item'):
  name=obj.find('Properties/string').text
  source=obj.findtext("Properties/ProtectedString")
  lines.append(f'check({expr},"{name}","{obj.get("class")}",{literal(source) if source else "nil"})')
lines.append("""for _,row in pending do
 local obj=Instance.new(row[3])
 obj.Name=row[2]
 if row[4] then obj.Source=row[4] end
 obj.Parent=row[1]
end
print("Rushbeast installed",#pending)""")
Path("Install.command.txt").write_text("\n".join(lines),encoding="utf-8")
