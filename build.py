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
for module in ("Scenery","Creatures","Detailed"):
 item(rs,"ModuleScript",module,module+".luau")
item(rs,"RemoteEvent","Race")
item(item(root,"ServerScriptService","ServerScriptService"),"Script","RaceServer","Race.server.luau")
item(item(item(root,"StarterPlayer","StarterPlayer"),"StarterPlayerScripts","StarterPlayerScripts"),"LocalScript","Runner","Runner.client.luau")
ET.ElementTree(root).write("Rushbeast-Summit.rbxlx",encoding="utf-8")
assert len(ET.parse("Rushbeast-Summit.rbxlx").findall(".//ProtectedString"))==7
