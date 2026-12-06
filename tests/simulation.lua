local S=require "core.simulation"
local C=require "core.content"
local function fresh() return S.new(17) end
local function complete_mission(s,hero_id,quest_id)
    assert(S.dispatch(s,hero_id,quest_id))
    local quest
    for _,candidate in ipairs(C.quests) do if candidate.id==quest_id then quest=candidate end end
    for _=1,quest.days do S.advance(s) end
end
for _,quest in ipairs(C.quests) do assert(quest.opponent and quest.faction and quest.success and quest.failure) end
local s=fresh(); assert(S.valid(s)); assert(not S.upgrade(s,"farm")); assert(S.upgrade(s,"hall")); assert(S.upgrade(s,"farm")); assert(s.buildings.farm==2); assert(S.valid(s))
s=fresh(); assert(S.hire(s,1)); assert(not S.hire(s,1)); assert(S.dispatch(s,1,"wood")); assert(not S.dispatch(s,1,"bandits")); assert(S.valid(s)); S.advance(s); assert(s.heroes[1].busy); S.advance(s); assert(not s.heroes[1].busy and s.heroes[1].xp==10); assert(s.resources.wood==97); assert(S.valid(s))
assert(S.dispatch(s,1,"wood")); S.advance(s); S.advance(s); assert(s.heroes[1].level==2)
s=fresh(); assert(S.hire(s,2)); assert(S.hero_power(s.heroes[1],"wood")==8); assert(S.dispatch(s,2,"wood")); S.advance(s); S.advance(s); assert(s.resources.wood==105)
s=fresh(); assert(S.hire(s,3)); assert(S.hero_power(s.heroes[1],"ruins")==16); assert(S.dispatch(s,3,"wood")); for i=1,2 do S.advance(s) end; assert(S.dispatch(s,3,"bandits")); for i=1,3 do S.advance(s) end; assert(S.dispatch(s,3,"ruins")); for i=1,4 do S.advance(s) end; assert(s.ruins_cleared_on==s.day and s.heroes[1].relic=="watch_shard"); assert(S.hero_power(s.heroes[1],"ruins")==21 and S.valid(s))
s=fresh(); assert(S.hire(s,1)); assert(S.hero_power(s.heroes[1],"bandits")==13)
s=fresh(); assert(S.hire(s,3)); for _=1,6 do assert(S.dispatch(s,3,"wood")); S.advance(s); S.advance(s) end; assert(#s.reports==5 and s.reports[5]==C.quests[1].success and S.valid(s))
for hero_id=1,3 do
    s=fresh(); assert(S.hire(s,hero_id))
    complete_mission(s,hero_id,"wood")
    if hero_id==2 then complete_mission(s,hero_id,"wood") end
    complete_mission(s,hero_id,"bandits")
    assert(S.hero_power(s.heroes[1],"ruins")>=C.quests[3].difficulty)
    complete_mission(s,hero_id,"ruins")
    while (s.resources.gold<120 or s.resources.wood<90) and s.day<30 do S.advance(s) end
    assert(s.resources.gold>=120 and s.resources.wood>=90)
    assert(S.upgrade(s,"hall") and S.upgrade(s,"hall"))
    assert(S.campaign_complete(s))
    assert(s.completed_quests.ruins and s.heroes[1].relic=="watch_shard" and S.valid(s))
end
s=fresh(); s.completed_quests=nil; assert(S.valid(s)); assert(S.quest_available(s,"ruins"))
s.reports=nil; assert(S.valid(s))
s=fresh(); s.completed_quests.ruins=true; assert(not S.valid(s))
s=fresh(); assert(S.assign_worker(s,"food",-1)); assert(S.assign_worker(s,"wood",1)); assert(s.workers.wood==3 and S.valid(s)); assert(not S.assign_worker(s,"gold",1)); assert(S.assign_worker(s,"wood",-1)); assert(S.valid(s))
s=fresh(); s.workers=nil; assert(S.valid(s)); assert(S.assign_worker(s,"food",-1)); assert(S.valid(s))
s=fresh(); assert(S.hire(s,2)); assert(not S.dispatch(s,2,"ruins")); assert(S.dispatch(s,2,"wood")); for i=1,2 do S.advance(s) end; assert(not S.quest_available(s,"ruins")); assert(S.dispatch(s,2,"bandits")); for i=1,3 do S.advance(s) end; assert(not s.completed_quests.bandits and not s.heroes[1].busy and s.news==C.quests[2].failure and S.valid(s))
s=fresh(); for i=1,365 do S.advance(s); assert(S.valid(s)) end; assert(s.threat==8 and s.population<=10)
s=fresh(); s.resources.gold=-1; assert(not S.valid(s)); s=fresh(); s.schema=99; assert(not S.valid(s)); s=fresh(); s.seed=0; assert(not S.valid(s))
print("EVERHOLD: 5 сценариев симуляции пройдены")

-- EV-R04: real progression, item ownership, costs, equipment and legacy compatibility.
local P=require "core.progression"
s=fresh(); assert(S.hire(s,1)); local hero=s.heroes[1]
assert(P.points(hero)==0 and not S.learn(s,1,"combat"))
assert(S.purchase_item(s,1,"blade")); assert(P.owned(hero,"blade")==1 and P.equipped(hero,"weapon")=="blade")
assert(S.hero_power(hero)==12 and S.valid(s)); assert(s.resources.gold==47 and s.resources.wood==57)
assert(S.purchase_item(s,1,"blade")); assert(P.owned(hero,"blade")==2 and S.hero_power(hero)==13)
assert(not S.purchase_item(s,1,"rune")); assert(not S.equip_item(s,1,"bow"))
assert(S.unequip_item(s,1,"weapon") and S.hero_power(hero)==10)
assert(S.equip_item(s,1,"blade") and S.hero_power(hero)==13)
assert(S.dispatch(s,1,"wood")); assert(not S.unequip_item(s,1,"weapon")); assert(not S.purchase_item(s,1,"leather"))
S.advance(s); S.advance(s); complete_mission(s,1,"wood"); assert(hero.level==2 and P.points(hero)==1)
assert(S.learn(s,1,"combat") and P.points(hero)==0); assert(not S.learn(s,1,"survival"))
assert(S.hero_power(hero,"bandits")==21 and S.valid(s))
hero.equipment.armor="blade"; assert(not S.valid(s)); hero.equipment.armor=nil
hero.skills.combat=2; assert(not S.valid(s)); hero.skills.combat=1
hero.inventory.blade=6; assert(not S.valid(s)); hero.inventory.blade=2; assert(S.valid(s))
print("EVERHOLD: развитие героев, покупка, улучшение и валидация экипировки проверены")

-- EV-R03: optional town districts and actual economic effects.
local D=require "core.districts"
s=fresh(); assert(#D.list==9 and D.valid(s))
assert(S.upgrade_district(s,"sawmill")); assert(D.level(s,"sawmill")==1)
assert(S.production(s).wood==7 and S.valid(s))
assert(not S.upgrade_district(s,"watch")); assert(not S.upgrade_district(s,"sawmill"))
local w=s.resources.wood; S.advance(s); assert(s.resources.wood==w+7)
s.resources.gold=10000; s.resources.wood=10000
assert(S.upgrade(s,"hall")); assert(S.upgrade_district(s,"watch")); assert(S.upgrade_district(s,"houses"))
assert(S.upgrade_district(s,"smithy")); assert(S.upgrade_district(s,"herbalist")); assert(S.upgrade_district(s,"training"))
assert(S.expedition_food(s)==2); assert(S.item_cost(s,{gold=100,wood=100}).gold==95)
assert(S.hire(s,1)); complete_mission(s,1,"wood"); assert(s.heroes[1].xp==12)
assert(S.upgrade(s,"hall")); assert(S.upgrade_district(s,"shrine"))
assert(S.expedition_power(s,s.heroes[1],"wood")==S.hero_power(s.heroes[1],"wood")+1)
assert(S.valid(s)); s.districts.shred=1; assert(not S.valid(s)); s.districts.shred=nil
s.districts.watch=4; assert(not S.valid(s)); s.districts.watch=1; assert(S.valid(s))
print("EVERHOLD: кварталы и влияние на экономику, походы и снаряжение проверены")

-- EV-R06: 4 regions, prerequisites, costs, pressure, rewards and repeatable missions.
assert(#C.quests==12 and #C.regions==4)
local seen_quests={}
for _,q in ipairs(C.quests) do
 assert(not seen_quests[q.id]); if q.requires then assert(seen_quests[q.requires]) end
 seen_quests[q.id]=true
end
s=fresh(); assert(S.hire(s,3)); assert(not S.quest_available(s,"ford"))
complete_mission(s,3,"wood"); assert(S.quest_available(s,"ford"))
assert(not S.quest_available(s,"quarry"))
local before=s.resources.food
assert(S.dispatch(s,3,"ford")); assert(s.resources.food==before-4)
S.advance(s); S.advance(s); assert(s.completed_quests.ford and S.valid(s))
s.resources.gold=10000; s.resources.wood=10000; s.resources.food=10000
assert(S.upgrade(s,"hall")); assert(S.quest_available(s,"quarry"))
s.heroes[1].level=15
for i=1,4 do assert(S.upgrade(s,"hall") or s.buildings.hall==5) end
for _,id in ipairs({"quarry","bandits","mill","ruins","marsh","crypt","bridge","spire","fort","citadel"}) do
 complete_mission(s,3,id); assert(s.completed_quests[id] and S.valid(s))
end
assert(s.completed_quests.citadel and S.quest_available(s,"citadel"))
s.completed_quests.fort=nil; assert(not S.valid(s))
print("EVERHOLD: четыре региона и расширенная цепочка экспедиций проверены")

-- Structured reports record actual outcomes, not invented rewards.
local Ch=require "core.chronicle"
s=fresh(); assert(S.hire(s,2)); complete_mission(s,2,"wood")
local e=s.chronicle[1]; assert(e.success and e.hero==2 and e.reward.wood==32 and e.xp==10 and e.day==3)
complete_mission(s,2,"bandits"); e=s.chronicle[2]; assert(not e.success and e.xp==0 and e.reward.gold==0 and S.valid(s))
e.reward.gold=1; assert(not S.valid(s)); e.reward.gold=0; assert(S.valid(s))
s.chronicle=nil; assert(S.valid(s)) -- previous release
s=fresh(); assert(S.hire(s,3)); s.resources.food=10000
for i=1,45 do complete_mission(s,3,"wood"); assert(S.valid(s)) end
assert(#s.chronicle==Ch.limit and #s.reports==5)
print("EVERHOLD: структурированная хроника, фактические награды и лимит проверены")

-- Expanded roster preserves original hero IDs and prices.
s=fresh(); assert(S.hire_cost(1).gold==25 and S.hire_cost(4).gold==30)
assert(not S.hire(s,6)); assert(S.hire(s,4)); assert(S.hire(s,5))
assert(not S.hire(s,1)); assert(S.valid(s))
assert(S.hero_power(s.heroes[1],"quarry")==14 and S.hero_power(s.heroes[1],"wood")==11)
assert(S.hero_power(s.heroes[2],"marsh")==13)
s.resources.gold=10000; s.resources.wood=10000; s.resources.food=10000
assert(S.upgrade(s,"hall")); assert(S.upgrade(s,"tavern")); assert(S.hire(s,6))
assert(S.hero_power(s.heroes[3],"bandits")==16 and S.hero_power(s.heroes[3],"ruins")==12)
assert(S.valid(s)); assert(not S.hire(s,6))
for _,id in ipairs({7,8,9,10,11,12}) do
 local v=fresh(); v.buildings.hall=5; v.buildings.tavern=5
 v.resources.gold=10000; v.resources.food=10000
 assert(S.hire(v,id) and S.valid(v)); complete_mission(v,id,"wood"); assert(v.completed_quests.wood and S.valid(v))
end
print("EVERHOLD: расширенный состав, условия найма и специализации проверены")


-- A full tavern can rotate its heroes without resetting progression.
s=fresh(); s.resources.gold=10000; s.resources.food=10000; s.resources.wood=10000
assert(S.hire(s,1)); assert(S.hire(s,2)); assert(not S.hire(s,4))
assert(S.dispatch(s,1,"wood")); assert(not S.reserve_hero(s,1))
S.advance(s); S.advance(s)
local retained=s.heroes[1]; assert(S.purchase_item(s,1,"blade"))
local old_xp=retained.xp; local old_gold=s.resources.gold
assert(S.reserve_hero(s,1)); assert(s.reserve[1]==retained and S.valid(s))
assert(not S.hire(s,1)); assert(not S.dispatch(s,1,"wood"))
assert(S.hire(s,4)); assert(not S.recall_hero(s,1))
assert(S.reserve_hero(s,4)); local before=s.resources.gold
assert(S.recall_hero(s,1)); assert(s.resources.gold==before)
assert(s.heroes[2]==retained and retained.xp==old_xp and retained.inventory.blade==1 and retained.equipment.weapon=="blade")
assert(S.valid(s)); assert(not S.recall_hero(s,1))
s.reserve[1].busy=true; assert(not S.valid(s)); s.reserve[1].busy=false
s.reserve[1].id=1; assert(not S.valid(s)); s.reserve[1].id=4
assert(S.valid(s))
print("EVERHOLD: резерв, ротация и сохранение развития проверены")
