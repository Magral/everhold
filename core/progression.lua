-- Optional fields retain compatibility with the first release's schema.
local M={}
M.slots={"weapon","armor","charm"}
M.slot_names={weapon="Оружие",armor="Броня",charm="Талисман"}
M.skills={
 {id="combat",name="Мастерство боя",detail="Каждый ранг: +2 силы против разбойников."},
 {id="explore",name="Искатель тайн",detail="Каждый ранг: +2 силы в руинах, +1 в лесу."},
 {id="survival",name="Выносливость",detail="Каждый ранг: +1 силы в любой экспедиции."}
}
M.items={
 {id="blade",slot="weapon",name="Стальной меч",rarity="Обычный",power=2,hall=1,gold=18,wood=8,detail="Надёжный клинок городской стражи."},
 {id="bow",slot="weapon",name="Тисовый лук",rarity="Необычный",power=3,hall=2,gold=34,wood=24,detail="Гибкая тисовая дуга и прочная тетива."},
 {id="rune",slot="weapon",name="Рунный клинок",rarity="Редкий",power=5,hall=3,gold=70,wood=30,detail="Клинок с печатью древнего дозора."},
 {id="leather",slot="armor",name="Кожаный доспех",rarity="Обычный",power=1,hall=1,gold=14,wood=6,detail="Лёгкая защита из выделанной кожи."},
 {id="mail",slot="armor",name="Кольчуга",rarity="Необычный",power=3,hall=2,gold=40,wood=12,detail="Плотное плетение стальных колец."},
 {id="plate",slot="armor",name="Доспех дозора",rarity="Редкий",power=4,hall=3,gold=65,wood=22,detail="Закалённые пластины с гербом дозора."},
 {id="bone",slot="charm",name="Костяной оберег",rarity="Обычный",power=1,hall=1,gold=12,wood=5,detail="Оберег, вырезанный лесными охотниками."},
 {id="silver",slot="charm",name="Серебряное кольцо",rarity="Необычный",power=2,hall=2,gold=32,wood=10,detail="Кольцо с узором северных созвездий."},
 {id="star",slot="charm",name="Звезда хранителя",rarity="Редкий",power=4,hall=3,gold=60,wood=18,detail="Камень хранит слабое сияние древних звёзд."}
}
local function lookup(list,id)
 for _,v in ipairs(list) do if v.id==id then return v end end
end
M.item=function(id) return lookup(M.items,id) end
local function rank(h,id) return (h.skills and h.skills[id]) or 0 end
function M.points(h)
 local spent=0
 for _,skill in ipairs(M.skills) do spent=spent+rank(h,skill.id) end
 return h.level-1-spent
end
function M.learn(h,id)
 if not lookup(M.skills,id) then return false,"Неизвестный навык" end
 if h.busy then return false,"Герой в пути" end
 if rank(h,id)>=5 then return false,"Навык развит полностью" end
 if M.points(h)<=0 then return false,"Нет свободных очков навыков" end
 h.skills=h.skills or {}; h.skills[id]=rank(h,id)+1
 return true
end
function M.owned(h,id) return (h.inventory and h.inventory[id]) or 0 end
function M.equipped(h,slot) return h.equipment and h.equipment[slot] end
function M.cost(h,id)
 local item=M.item(id); if not item then return nil end
 local level=M.owned(h,id)
 if level>=5 then return nil end
 return {gold=item.gold*(level+1),wood=item.wood*(level+1)}
end
function M.purchase(s,h,id,pay)
 local item=M.item(id)
 if not item then return false,"Неизвестный предмет" end
 if h.busy then return false,"Герой в пути" end
 local level=M.owned(h,id)
 if level>=5 then return false,"Предмет улучшен до предела" end
 if s.buildings.hall<item.hall then return false,"Нужна ратуша уровня "..item.hall end
 if not pay(s,M.cost(h,id)) then return false,"Недостаточно ресурсов" end
 h.inventory=h.inventory or {}; h.inventory[id]=level+1
 if level==0 then
    h.equipment=h.equipment or {}
    if not h.equipment[item.slot] then h.equipment[item.slot]=id end
 end
 return true
end
function M.equip(h,id)
 local item=M.item(id)
 if not item or M.owned(h,id)==0 then return false,"Предмет не принадлежит герою" end
 if h.busy then return false,"Герой в пути" end
 h.equipment=h.equipment or {}; h.equipment[item.slot]=id
 return true
end
function M.unequip(h,slot)
 if not M.slot_names[slot] then return false,"Неизвестный слот" end
 if h.busy then return false,"Герой в пути" end
 if h.equipment then h.equipment[slot]=nil end
 return true
end
function M.bonus(h,quest)
 local result=rank(h,"survival")
 if quest=="bandits" then result=result+2*rank(h,"combat") end
 if quest=="ruins" then result=result+2*rank(h,"explore") end
 if quest=="wood" then result=result+rank(h,"explore") end
 for _,slot in ipairs(M.slots) do
    local id=M.equipped(h,slot); local item=M.item(id)
    if item then result=result+item.power+M.owned(h,id)-1 end
 end
 return result
end
local function integer(v) return type(v)=="number" and v%1==0 and v>=1 and v<=5 end
function M.valid(h)
 if h.skills~=nil then
    if type(h.skills)~="table" then return false end
    for id,n in pairs(h.skills) do if not lookup(M.skills,id) or not integer(n) then return false end end
    if M.points(h)<0 then return false end
 end
 if h.inventory~=nil then
    if type(h.inventory)~="table" then return false end
    for id,n in pairs(h.inventory) do if not M.item(id) or not integer(n) then return false end end
 end
 if h.equipment~=nil then
    if type(h.equipment)~="table" then return false end
    for slot,id in pairs(h.equipment) do
       local item=M.item(id)
       if not item or item.slot~=slot or M.owned(h,id)==0 then return false end
    end
 end
 return true
end
return M
