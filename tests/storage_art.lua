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
-- Start from a pre-campaign save and complete both objectives with normal actions.
local campaign=fallback
assert(not S.campaign_complete(campaign))
assert(S.hire(campaign,3))
assert(not S.dispatch(campaign,3,"ruins"))
for _=1,2 do
    assert(S.dispatch(campaign,3,"wood"))
    for _=1,2 do S.advance(campaign) end
end
assert(S.hero_power(campaign.heroes[1])==15)
assert(S.dispatch(campaign,3,"bandits"))
for _=1,3 do S.advance(campaign) end
assert(campaign.completed_quests.bandits)
assert(S.dispatch(campaign,3,"ruins"))
for _=1,4 do S.advance(campaign) end
assert(campaign.ruins_cleared_on==campaign.day)
assert(#campaign.reports==4)
assert(not S.campaign_complete(campaign))
while campaign.resources.gold<120 or campaign.resources.wood<90 do S.advance(campaign) end
assert(S.upgrade(campaign,"hall"))
assert(S.upgrade(campaign,"hall"))
assert(S.campaign_complete(campaign))
local campaign_store=Store.open(backend,{"campaign.a","campaign.b"},"unused",initial)
assert(campaign_store:save(campaign))
local _,finished=Store.open(backend,{"campaign.a","campaign.b"},"unused",initial)
assert(S.campaign_complete(finished) and finished.ruins_cleared_on==campaign.ruins_cleared_on and #finished.reports==4 and finished.reports[4]==campaign.reports[4])
S.advance(finished)
assert(S.campaign_complete(finished))
finished.ruins_cleared_on=finished.day+1
assert(not S.valid(finished))
local seen={}
local list=Art.manifest(C); assert(#list==17+#C.heroes+#C.quests)
for _,a in ipairs(list) do
 assert(not seen[a.id]); seen[a.id]=true
 assert((a.status=="prototype" or (a.kind=="portrait" and a.status=="missing")) and a.resource)
end
for _,quest in ipairs(C.quests) do assert(quest.map and quest.map.x>0 and quest.map.x<1 and quest.map.y>0 and quest.map.y<1 and #quest.map_label>0) end
assert(C.quests[1].map.x<C.quests[2].map.x and C.quests[2].map.x<C.quests[3].map.x)
for _,b in ipairs(C.buildings) do
 local first=Art.building(b.id,1)
 for i=1,5 do local a=Art.building(b.id,i); assert(a.anchor[1]==first.anchor[1] and a.anchor[2]==first.anchor[2] and #a.title>0 and #a.detail>0) end
end
print("EVERHOLD: миграция, восстановление, ошибка записи, кампания и каталог игровых идентификаторов проверены")

-- Literary coverage is mandatory for each region and quest.
local Lore=require "core.lore"
assert(#Lore.regions==#C.regions)
for i,r in ipairs(Lore.regions) do
 assert(#r.teaser>30 and #r.lines==8 and #r.resources>15 and #r.danger>15)
 for _,line in ipairs(r.lines) do assert(#line>20) end
end
for _,q in ipairs(C.quests) do
 assert(#Lore.quests[q.id]>=3 and #Lore.quest_history[q.id]==8)
 for _,line in ipairs(Lore.quest_history[q.id]) do assert(#line>20) end
end
print("EVERHOLD: истории 4 областей и 12 заданий проверены на полноту")

local Chronicle=require "core.chronicle"
local Progress=require "core.progression"
for _,q in ipairs(C.quests) do assert(#Chronicle.foes[q.id]==3 and #Chronicle.factions[q.faction]==3 and #Chronicle.scenes[q.id]>20) end
for _,item in ipairs(Progress.items) do assert(#Chronicle.items[item.id]==3) end
for id in pairs(C.relics) do assert(#Chronicle.items[id]==3) end
local cs=S.new(17); assert(S.hire(cs,3)); assert(S.dispatch(cs,3,"wood")); S.advance(cs); S.advance(cs)
local saved=Store.open(backend,{"chron.a","chron.b"},"unused",initial)
assert(saved:save(cs)); local _,loaded=Store.open(backend,{"chron.a","chron.b"},"unused",initial)
assert(loaded.chronicle[1].quest=="wood" and loaded.chronicle[1].reward.wood==24 and S.valid(loaded))
print("EVERHOLD: покрытие бестиария, предметов и сохранение хроники проверены")

assert(#C.heroes==12 and #Lore.heroes==#C.heroes)
local classes={}
for i,h in ipairs(C.heroes) do
 classes[h.role]=true; assert(#Lore.heroes[i]==4 and #h.talent>20)
 if i>3 then assert(h.portrait_pending and Chronicle.factions[h.specialty] and h.bonus>0) end
end
local class_count=0; for _ in pairs(classes) do class_count=class_count+1 end
assert(class_count==8)
