-- Only publish a player's best after the matching profile has been stored.
local R={}
local studio=game:GetService("RunService"):IsStudio()
local scores
local cache,expires,busy={},0,false
local mock={}
local function board()
 scores=scores or game:GetService("DataStoreService"):GetOrderedDataStore("RushbeastBestLap_v1")
 return scores
end
function R.update(player,s)
 if s.mode=="PRACTICE" then return end
 if not s.value then
  local stats=player:FindFirstChild("leaderstats") or Instance.new("Folder")
  stats.Name="leaderstats"
  s.value=stats:FindFirstChild("Best lap") or Instance.new("IntValue")
  s.value.Name="Best lap";s.value.Parent=stats
  stats.Parent=player
 end
 if s.value.Value~=s.profile.best then s.value.Value=s.profile.best end
end
function R.commit(key,best)
 local id=key:match("^u_(%-?%d+)$")
 if not id or best<=0 then return true end
 if studio then mock[id]=math.max(mock[id] or 0,best);return true end
 return pcall(function()
  board():UpdateAsync(id,function(old)
   if type(old)=="number" and old>=best then return nil end
   return best
  end)
 end)
end
function R.ask(p,event)
 if studio then return end
 if expires>os.clock() then event:FireClient(p,cache);return end
 if busy then return end
 busy=true
 local ok,rows=pcall(function()
  local pages=board():GetSortedAsync(false,8,1)
  local out,ids,names={},{},{}
  for _,row in pages:GetCurrentPage() do
   local id=tonumber(row.key)
   if id then table.insert(ids,id);table.insert(out,{id,row.value}) end
  end
  if #ids>0 then
   pcall(function()
    for _,info in game:GetService("UserService"):GetUserInfosByUserIdsAsync(ids) do names[info.Id]=info.Username end
   end)
  end
  for _,row in out do row[3]=names[row[1]] or "Racer" end
  return out
 end)
 if ok then cache=rows end
 expires=os.clock()+(if ok then 50 else 12)
 busy=false
 event:FireAllClients(cache)
end
function R.test()
 assert(studio)
 R.commit("u_-4000",5100);R.commit("u_-4000",2100)
 assert(mock["-4000"]==5100)
 return true
end
return R
