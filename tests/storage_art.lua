local S=require "core.simulation"
local Store=require "core.storage"
local Art=require "presentation.art_catalog"
local C=require "core.content"
local function copy(t) if type(t)~="table" then return t end local o={} for k,v in pairs(t) do o[k]=copy(v) end return o end
local files={legacy=S.new(17)}
local fail=false
local backend={load=function(p) return copy(files[p]) end,save=function(p,v) if fail then return false end files[p]=copy(v); return true end}
local function initial() return S.new(99) end
local store,s=Store.open(backend,{"a","b"},"legacy",initial)
assert(s.seed==17 and store:committed()==1)
S.advance(s); assert(store:save(s))
fail=true; S.advance(s); assert(not store:save(s)); assert(store:committed()==2); fail=false
local st,recovered=Store.open(backend,{"a","b"},"legacy",initial); assert(recovered.day==2 and st:committed()==2)
files.b.payload.resources.gold=-1
local _,fallback=Store.open(backend,{"a","b"},"legacy",initial); assert(fallback.day==1 and fallback.seed==17)
assert(files.legacy.day==1)
local seen={}
local list=Art.manifest(C); assert(#list==23)
for _,a in ipairs(list) do assert(not seen[a.id] and a.status=="planned"); seen[a.id]=true end
for _,b in ipairs(C.buildings) do
 local first=Art.building(b.id,1)
 for i=1,5 do local a=Art.building(b.id,i); assert(a.anchor[1]==first.anchor[1] and a.anchor[2]==first.anchor[2] and #a.title>0 and #a.detail>0) end
end
print("EVERHOLD: миграция, восстановление, ошибка записи и каталог 23 ассетов проверены")
