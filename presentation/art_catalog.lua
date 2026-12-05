-- Independent art metadata; no images are implied to exist until imported.
local M={}
local stages={"Лагерь","Деревня","Посёлок","Город","Столица"}
local buildings={
 hall={anchor={.50,.70},size={.25,.36},titles={"Совет у очага","Деревянная ратуша","Каменный двор","Высокий замок","Королевская цитадель"},details={"Первый дом совета и общий очаг.","Резные балки и колокол над входом.","Каменные стены и собственный архив.","Башни, гербы и просторная площадь.","Шпили, парадная лестница и знамёна."}},
 farm={anchor={.76,.25},size={.29,.21},titles={"Первый надел","Крестьянский двор","Зерновое хозяйство","Мельничный двор","Хлебная житница"},details={"Малые грядки за плетёной оградой.","Амбар, огород и домашний скот.","Золотые поля и просторные склады.","Мельница и каменные зернохранилища.","Большие урожаи и сеть хозяйств."}},
 tavern={anchor={.24,.32},size={.23,.26},titles={"Постоялый двор","Таверна путников","Каменная гостиница","Дом искателей","Зал легенд"},details={"Скамьи у тёплого очага.","Вывеска, комнаты и стойла.","Галерея, кухня и общий зал.","Карты земель и столы для отрядов.","Портреты героев и собрания гильдий."}}
}
function M.stage(level) return stages[level] end
function M.building(id,level)
    local b=buildings[id]
    if not b or not b.titles[level] then return nil end
    return {id=string.format("town/%s/%02d",id,level),resource=string.format("/assets/art/stages/%s/%02d.png",id,level),title=b.titles[level],detail=b.details[level],
        anchor={b.anchor[1],b.anchor[2]},size={b.size[1],b.size[2]},kind="building",status="prototype"}
end
function M.manifest(content)
    local result={{id="town/background",resource="/assets/art/previews/town.png",kind="background",status="prototype"},{id="world/background",resource="/assets/art/previews/world.png",kind="background",status="prototype"}}
    for _,b in ipairs(content.buildings) do for level=1,5 do result[#result+1]=assert(M.building(b.id,level)) end end
    for _,h in ipairs(content.heroes) do result[#result+1]={id=h.art,resource="/assets/art/previews/"..h.art:match("/([^/]+)$")..".png",kind="portrait",status=h.portrait_pending and "missing" or "prototype"} end
    for _,q in ipairs(content.quests) do result[#result+1]={id=q.art,resource="/assets/art/previews/world.png",kind="landmark",status="prototype"} end
    return result
end
return M
