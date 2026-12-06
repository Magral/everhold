local content = require "core.content"
local Progress=require "core.progression"
local Districts=require "core.districts"
local Chronicle=require "core.chronicle"
local M = {schema=1}
local function find(list,id)
    for _,v in ipairs(list) do if v.id==id then return v end end
end
local function pay(s,cost)
    for k,v in pairs(cost) do if (s.resources[k] or 0)<v then return false end end
    for k,v in pairs(cost) do s.resources[k]=s.resources[k]-v end
    return true
end
local function grant(s,reward)
    for k,v in pairs(reward) do s.resources[k]=(s.resources[k] or 0)+v end
end
function M.new(seed)
    return {schema=M.schema,seed=seed or 1,day=1,resources={gold=90,wood=65,food=30},population=6,
        buildings={hall=1,farm=1,tavern=1},workers={gold=1,wood=2,food=3},heroes={},missions={},completed_quests={},reports={},threat=1,news="Основано поселение."}
end
M.campaign_hall_level = 3

function M.campaign_complete(s)
    return s.buildings.hall >= M.campaign_hall_level and s.ruins_cleared_on ~= nil
end

function M.upgrade(s,id)
    local b=find(content.buildings,id)
    if not b then return false,"Неизвестное здание" end
    local level=s.buildings[id]
    if level>=5 then return false,"Достигнут максимальный уровень" end
    if id~="hall" and level>=s.buildings.hall then return false,"Сначала улучшите ратушу" end
    local cost={}; for k,v in pairs(b.cost) do cost[k]=v*level end
    if not pay(s,cost) then return false,"Недостаточно ресурсов" end
    s.buildings[id]=level+1; s.news=b.name..": уровень "..(level+1); return true
end
function M.upgrade_district(s,id)
    return Districts.upgrade(s,id,pay)
end
function M.assign_worker(s,job,delta)
    if job~="gold" and job~="wood" and job~="food" then return false,"Неизвестная профессия" end
    if delta~=1 and delta~=-1 then return false,"Неверное число жителей" end
    if not s.workers then
        local food=math.ceil(s.population/2)
        local wood=math.floor(s.population/3)
        s.workers={food=food,wood=wood,gold=s.population-food-wood}
    end
    local total=s.workers.gold+s.workers.wood+s.workers.food
    if delta>0 and total>=s.population then return false,"Все жители уже заняты" end
    if delta<0 and s.workers[job]<1 then return false,"В этой профессии нет жителей" end
    s.workers[job]=s.workers[job]+delta
    return true
end
function M.quest_available(s,quest_id)
    local q=find(content.quests,quest_id)
    if not q then return false,"Неизвестное задание" end
    local completed=s.completed_quests
    if completed then
        if q.id=="bandits" and not completed.wood then return false,"Сначала исследуйте лесную тропу" end
        if q.id=="ruins" and not completed.bandits then return false,"Сначала освободите торговый тракт" end
    end
    if q.hall and s.buildings.hall<q.hall then return false,"Нужна ратуша уровня "..q.hall end
    if q.requires and not (completed and completed[q.requires]) then return false,"Сначала: "..find(content.quests,q.requires).name end
    if q.id=="citadel" and not (completed and completed.fort) then return false,"Сначала освободите крепость изгнанников" end
    for _,mission in ipairs(s.missions) do
        if mission.quest==quest_id then return false,"Задание уже выполняется" end
    end
    return true
end
function M.hire_cost(index)
    local h=content.heroes[index]; if not h then return nil end
    return {gold=h.hire_gold or 25,food=h.hire_food or 5}
end
function M.hire_available(s,index)
    local h=content.heroes[index]; if not h then return false,"Нет кандидата" end
    for _,hero in ipairs(s.heroes) do if hero.id==index then return false,"Уже нанят" end end
    if find(s.reserve or {},index) then return false,"Герой в резерве" end
    if s.buildings.tavern<(h.hall or 1) then return false,"Нужна таверна уровня "..h.hall end
    if #s.heroes>=s.buildings.tavern+1 then return false,"Таверна заполнена" end
    return true
end
function M.hire(s,index)
    local ok,reason=M.hire_available(s,index); if not ok then return false,reason end
    local h=content.heroes[index]
    if not pay(s,M.hire_cost(index)) then return false,"Недостаточно припасов" end
    s.heroes[#s.heroes+1]={id=index,level=1,xp=0,busy=false}; s.news=h.name.." присоединился к городу"; return true
end
-- Reserve keeps the complete hero record, including equipment and relics.
function M.reserve_hero(s,id)
    for i,h in ipairs(s.heroes) do
        if h.id==id then
            if h.busy then return false,"Герой в экспедиции" end
            s.reserve=s.reserve or {}
            table.remove(s.heroes,i)
            s.reserve[#s.reserve+1]=h
            s.news=content.heroes[id].name.." переведён в резерв"
            return true
        end
    end
    return false,"Герой не в отряде"
end
function M.recall_hero(s,id)
    for i,h in ipairs(s.reserve or {}) do
        if h.id==id then
            if #s.heroes>=s.buildings.tavern+1 then return false,"Таверна заполнена: освободите место" end
            table.remove(s.reserve,i)
            s.heroes[#s.heroes+1]=h
            s.news=content.heroes[id].name.." возвращается в отряд"
            return true
        end
    end
    return false,"Герой не в резерве"
end
function M.expedition_food(s,quest_id)
    local q=find(content.quests,quest_id)
    return math.max(1,3+(q and q.region and math.floor(q.days/2) or 0)-Districts.level(s,"herbalist"))
end
function M.quest_difficulty(s,id)
    local q=find(content.quests,id); if not q then return nil end
    return q.difficulty+((q.id=="bandits" or q.pressure) and math.max(0,s.threat-1) or 0)
end
function M.dispatch(s,hero_id,quest_id)
    local hero=find(s.heroes,hero_id); local q=find(content.quests,quest_id)
    if not hero or not q or hero.busy then return false,"Герой недоступен" end
    local available,reason=M.quest_available(s,quest_id)
    if not available then return false,reason end
    if not pay(s,{food=M.expedition_food(s,quest_id)}) then return false,"Нет продовольствия" end
    hero.busy=true
    s.missions[#s.missions+1]={hero=hero_id,quest=quest_id,finish=s.day+q.days}
    s.news=content.heroes[hero_id].name.." отправился в путь"; return true
end
local function develop(s,hero_id,fn)
    local h=find(s.heroes,hero_id)
    if not h then return false,"Герой не нанят" end
    return fn(h)
end
function M.learn(s,hero_id,id)
    return develop(s,hero_id,function(h) return Progress.learn(h,id) end)
end
function M.item_cost(s,cost)
    if not cost then return nil end
    local factor=100-5*Districts.level(s,"smithy")
    return {gold=math.ceil(cost.gold*factor/100),wood=math.ceil(cost.wood*factor/100)}
end
function M.purchase_item(s,hero_id,id)
    return develop(s,hero_id,function(h) return Progress.purchase(s,h,id,function(state,cost)
        return pay(state,M.item_cost(state,cost))
    end) end)
end
function M.equip_item(s,hero_id,id)
    return develop(s,hero_id,function(h) return Progress.equip(h,id) end)
end
function M.unequip_item(s,hero_id,slot)
    return develop(s,hero_id,function(h) return Progress.unequip(h,slot) end)
end
function M.hero_power(hero,quest_id)
    local power=content.heroes[hero.id].power+3*(hero.level-1)
    if quest_id=="bandits" and hero.id==1 then power=power+3 end
    if quest_id=="bandits" and hero.id==2 then power=power+2 end
    if quest_id=="ruins" and (hero.id==1 or hero.id==2) then power=power+3 end
    if quest_id=="ruins" and hero.id==3 then power=power+4 end
    local candidate=content.heroes[hero.id]
    local mission=find(content.quests,quest_id)
    if mission and candidate.specialty==mission.faction then power=power+(candidate.bonus or 0) end
    local relic=content.relics[hero.relic]
    if relic then power=power+relic.power end
    return power+Progress.bonus(hero,quest_id)
end

function M.expedition_power(s,hero,quest_id)
    return M.hero_power(hero,quest_id)+Districts.level(s,"shrine")
end
function M.production(s)
    local extra=Districts.income(s)
    local w=s.workers
    if w then
        return {gold=s.buildings.hall+w.gold*2+extra.gold,wood=w.wood*2+extra.wood,food=math.ceil(s.buildings.farm*w.food*1.5)+extra.food}
    end
    return {gold=4+s.buildings.hall+extra.gold,wood=3+extra.wood,food=s.buildings.farm*5+extra.food}
end
function M.advance(s)
    s.day=s.day+1
    grant(s,M.production(s))
    local upkeep=math.ceil(s.population/2)
    s.resources.food=math.max(0,s.resources.food-upkeep)
    if s.day%3==0 and s.resources.food>=10 and s.population<6+s.buildings.hall*4+4*Districts.level(s,"houses") then
        s.population=s.population+1; s.resources.food=s.resources.food-5
    end
    if s.day%(4+2*Districts.level(s,"watch"))==0 then s.threat=math.min(8,s.threat+1) end
    local messages={}
    for i=#s.missions,1,-1 do
        local m=s.missions[i]
        if m.finish<=s.day then
            local h=find(s.heroes,m.hero); local q=find(content.quests,m.quest)
            local power=M.expedition_power(s,h,q.id)
            local difficulty=M.quest_difficulty(s,q.id)
            local success=power>=difficulty
            local entry={day=s.day,quest=q.id,hero=h.id,success=success,power=power,difficulty=difficulty,xp=0,level_before=h.level,threat_before=s.threat,reward={gold=0,wood=0,food=0},relic=false}
            if success then
                local reward={gold=q.reward.gold or 0,wood=q.reward.wood or 0,food=q.reward.food or 0}
                if q.id=="wood" and h.id==2 then reward.wood=reward.wood+8 end
                grant(s,reward); entry.reward=reward; entry.xp=(q.xp or 10)+2*Districts.level(s,"training"); h.xp=h.xp+entry.xp
                while h.xp>=h.level*20 do h.xp=h.xp-h.level*20; h.level=h.level+1 end
                if q.id=="bandits" or (q.relief or 0)>0 then s.threat=math.max(1,s.threat-(q.relief or 2)) end
                s.completed_quests=s.completed_quests or {}
                -- Legacy saves may lack campaign flags; reconstruct required original milestones only when earned.
                s.completed_quests[q.id]=true
                if q.id=="ruins" then
                    if not s.ruins_cleared_on then s.ruins_cleared_on=s.day end
                    entry.relic=h.relic==nil
                    h.relic=h.relic or "watch_shard"
                end
            end
            entry.level_after=h.level; entry.threat_after=s.threat
            Chronicle.append(s,entry)
            h.busy=false; table.remove(s.missions,i)
            local report=success and q.success or q.failure
            messages[#messages+1]=report
            s.reports=s.reports or {}
            s.reports[#s.reports+1]=report
            if #s.reports>5 then table.remove(s.reports,1) end
        end
    end
    s.news=#messages>0 and table.concat(messages,"; ") or "Наступил день "..s.day
end
local function int(v,lo,hi) return type(v)=="number" and v==v and v%1==0 and v>=lo and (not hi or v<=hi) end
function M.valid(s)
    if type(s)~="table" or s.schema~=M.schema or not int(s.day,1) or not int(s.seed,1) then return false end
    if type(s.resources)~="table" or type(s.buildings)~="table" or type(s.heroes)~="table" or type(s.missions)~="table" then return false end
    for _,k in ipairs({"gold","wood","food"}) do if not int(s.resources[k],0) then return false end end
    for _,k in ipairs({"hall","farm","tavern"}) do if not int(s.buildings[k],1,5) then return false end end
    if s.buildings.farm>s.buildings.hall or s.buildings.tavern>s.buildings.hall then return false end
    if not Districts.valid(s) then return false end
    if not int(s.population,0) or not int(s.threat,1,8) or type(s.news)~="string" then return false end
    if s.workers~=nil then
        if type(s.workers)~="table" then return false end
        for _,job in ipairs({"gold","wood","food"}) do if not int(s.workers[job],0) then return false end end
        if s.workers.gold+s.workers.wood+s.workers.food>s.population then return false end
    end
    if s.ruins_cleared_on ~= nil and not int(s.ruins_cleared_on,1,s.day) then return false end
    if s.completed_quests ~= nil then
        if type(s.completed_quests)~="table" then return false end
        for id,completed in pairs(s.completed_quests) do
            if not find(content.quests,id) or completed~=true then return false end
        end
        for _,q in ipairs(content.quests) do
            if s.completed_quests[q.id] and q.requires and not s.completed_quests[q.requires] then return false end
        end
        if s.completed_quests.citadel and not s.completed_quests.fort then return false end
        if s.completed_quests.bandits and not s.completed_quests.wood then return false end
        if s.completed_quests.ruins and not s.completed_quests.bandits then return false end
        if s.completed_quests.ruins and not s.ruins_cleared_on then return false end
        if s.ruins_cleared_on and not s.completed_quests.ruins then return false end
    end
    if not Chronicle.valid(s,content) then return false end
    if s.reports~=nil then
        if type(s.reports)~="table" or #s.reports>5 then return false end
        for _,report in ipairs(s.reports) do if type(report)~="string" then return false end end
    end
    local seen,busy,quests={},{},{}
    for _,h in ipairs(s.heroes) do
        if type(h)~="table" or not int(h.id,1,#content.heroes) or seen[h.id] or not int(h.level,1) or not int(h.xp,0) or type(h.busy)~="boolean" then return false end
        if h.relic~=nil and not content.relics[h.relic] then return false end
        if not Progress.valid(h) then return false end
        seen[h.id]=true; busy[h.id]=h.busy
    end
    if s.reserve~=nil then
        if type(s.reserve)~="table" or #s.reserve>#content.heroes then return false end
        local count=0
        for k,h in pairs(s.reserve) do
            count=count+1
            if not int(k,1,#s.reserve) or type(h)~="table" or not int(h.id,1,#content.heroes) or seen[h.id]
                or not int(h.level,1) or not int(h.xp,0) or h.busy~=false then return false end
            if h.relic~=nil and not content.relics[h.relic] then return false end
            if not Progress.valid(h) then return false end
            seen[h.id]=true
        end
        if count~=#s.reserve then return false end
    end
    if #s.heroes>s.buildings.tavern+1 then return false end
    for _,m in ipairs(s.missions) do
        if type(m)~="table" or not busy[m.hero] or quests[m.quest] or not find(content.quests,m.quest) or not int(m.finish,s.day+1) then return false end
        busy[m.hero]=false; quests[m.quest]=true
    end
    for _,v in pairs(busy) do if v then return false end end
    return true
end
return M
