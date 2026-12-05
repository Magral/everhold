local M={}
M.list={
 {id="sawmill",name="Лесопилка",hall=1,gold=25,wood=25,lines={"На берегу реки скрипят пилы,","а запах свежей смолы тянется до ворот.","Мастера превращают брёвна в доски."},effect="+3 дерева за уровень каждый день"},
 {id="market",name="Рынок",hall=1,gold=35,wood=20,lines={"Утром на площади раскрываются навесы.","Купцы торгуют солью, тканью и зерном;","сюда стекаются вести из дальних земель."},effect="+3 золота за уровень каждый день"},
 {id="granary",name="Амбар",hall=1,gold=20,wood=30,lines={"Высокие сухие кладовые берегут урожай.","В неурожайные дни запасы помогают","жителям пережить долгие холодные ночи."},effect="+3 еды за уровень каждый день"},
 {id="houses",name="Жилой квартал",hall=2,gold=40,wood=45,lines={"Новые дома вырастают вдоль улиц.","Семьи путников обретают здесь кров,","а ремесленники — место для мастерских."},effect="+4 места для жителей за уровень"},
 {id="watch",name="Дозорная башня",hall=2,gold=45,wood=40,lines={"С дозорной площадки виден старый тракт.","Смены караула замечают вражеские костры","и предупреждают город о налётах."},effect="Снижает рост угрозы: интервал +2 дня/ур."},
 {id="training",name="Тренировочный двор",hall=2,gold=45,wood=35,lines={"Звон учебных мечей слышен на рассвете.","Наставники разбирают ошибки походов","и учат героев действовать осмотрительнее."},effect="+2 опыта за уровень при успехе похода"},
 {id="smithy",name="Кузница",hall=2,gold=55,wood=40,lines={"Горн гудит, а под молотом летят искры.","Кузнецы закаляют клинки и укрепляют броню.","Хороший инструмент экономит металл и деньги."},effect="Скидка 5% за уровень на экипировку"},
 {id="herbalist",name="Дом травника",hall=2,gold=35,wood=30,lines={"Под потолком сушатся пучки целебных трав.","Знаток леса готовит походные припасы","и хранит записи о свойствах кореньев."},effect="Расход еды в походе −1 за уровень (мин. 1)"},
 {id="shrine",name="Святилище",hall=3,gold=75,wood=45,lines={"Каменные плиты хранят имена защитников.","Перед дорогой герои зажигают здесь свечи,","вспоминая тех, кто не вернулся домой."},effect="+1 силы за уровень в каждой экспедиции"}
}
function M.find(id)
 for _,b in ipairs(M.list) do if b.id==id then return b end end
end
function M.level(s,id) return (s.districts and s.districts[id]) or 0 end
function M.cost(s,id)
 local b=M.find(id); if not b then return nil end
 local n=M.level(s,id)
 if n>=5 then return nil end
 return {gold=b.gold*(n+1),wood=b.wood*(n+1)}
end
function M.required_hall(s,id)
 local b=M.find(id); if not b then return nil end
 return math.max(b.hall,M.level(s,id)+1)
end
function M.upgrade(s,id,pay)
 local b=M.find(id); if not b then return false,"Неизвестная постройка" end
 local n=M.level(s,id)
 if n>=5 then return false,"Достигнут максимальный уровень" end
 if s.buildings.hall<M.required_hall(s,id) then return false,"Сначала улучшите ратушу" end
 if not pay(s,M.cost(s,id)) then return false,"Недостаточно ресурсов" end
 s.districts=s.districts or {}; s.districts[id]=n+1
 s.news=b.name..": уровень "..(n+1)
 return true
end
function M.income(s)
 return {gold=3*M.level(s,"market"),wood=3*M.level(s,"sawmill"),food=3*M.level(s,"granary")}
end
function M.valid(s)
 if s.districts==nil then return true end
 if type(s.districts)~="table" then return false end
 for id,n in pairs(s.districts) do
    local b=M.find(id)
    if not b or type(n)~="number" or n%1~=0 or n<1 or n>5 or math.max(n,b.hall)>s.buildings.hall then return false end
 end
 return true
end
return M
