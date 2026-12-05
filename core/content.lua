local M = {}
M.buildings = {
    {id="hall", name="Ратуша", cost={gold=40,wood=30}, art="town/hall", description="Место, где принимаются решения о судьбе поселения."},
    {id="farm", name="Ферма", cost={gold=15,wood=20}, art="town/farm", description="Поля кормят жителей и дают припасы героям."},
    {id="tavern", name="Таверна", cost={gold=25,wood=15}, art="town/tavern", description="Под её крышей странники ищут работу и ночлег."},
}
M.heroes = {
    {name="Эдрик", role="Рыцарь", power=10, art="hero/edric", description="Бывший стражник, верный своему слову.", talent="Получает +3 силы против разбойников и стражей."},
    {name="Мира", role="Следопыт", power=8, art="hero/mira", description="Знает лесные тропы и тайники путников.", talent="Находит +8 дерева, +2 силы против вожака и +3 у руин."},
    {name="Терен", role="Маг", power=12, art="hero/teren", description="Хранитель фрагментов утраченного знания.", talent="Получает +4 силы при исследовании руин."},
    {name="Бренн",role="Дружинник",power=11,art="hero/brenn",portrait_pending=true,hall=1,hire_gold=30,hire_food=6,specialty="Горные изгнанники",bonus=3,description="Бренн вырос в семье кузнеца у северных перевалов.",talent="+3 силы против горных изгнанников."},
    {name="Лисса",role="Травница",power=9,art="hero/lissa",portrait_pending=true,hall=1,hire_gold=28,hire_food=5,specialty="Круг тростника",bonus=4,description="Лисса изучала лечебные травы у речных деревень.",talent="+4 силы против Круга тростника."},
    {name="Освин",role="Наёмник",power=12,art="hero/oswin",portrait_pending=true,hall=2,hire_gold=45,hire_food=7,specialty="Красные знамена",bonus=4,description="Освин охранял обозы вместе с будущими людьми Крага.",talent="+4 силы против Красных знамён."},
    {name="Селена",role="Жрица",power=11,art="hero/selene",portrait_pending=true,hall=2,hire_gold=44,hire_food=6,specialty="Орден Пепла",bonus=5,description="Селена служила в святилище до исчезновения его хранителей.",talent="+5 силы против Ордена Пепла."},
    {name="Гаррет",role="Разведчик",power=12,art="hero/garret",portrait_pending=true,hall=2,hire_gold=42,hire_food=6,specialty="Дикая чаща",bonus=4,description="Гаррет водил караваны через леса и речные низины.",talent="+4 силы против обитателей Дикой чащи."},
    {name="Ирса",role="Дружинник",power=15,art="hero/yrsa",portrait_pending=true,hall=3,hire_gold=68,hire_food=8,specialty="Горные изгнанники",bonus=5,description="Ирса родилась в крепости среди высоких скал.",talent="+5 силы против горных изгнанников."},
    {name="Маэлис",role="Маг",power=14,art="hero/maelis",portrait_pending=true,hall=3,hire_gold=72,hire_food=8,specialty="Круг тростника",bonus=5,description="Маэлис изучала грозовые явления в старых башнях.",talent="+5 силы против Круга тростника."},
    {name="Родерик",role="Рыцарь",power=16,art="hero/roderic",portrait_pending=true,hall=4,hire_gold=95,hire_food=10,specialty="Орден Пепла",bonus=6,description="Родерик унаследовал лишь герб разрушенного дома.",talent="+6 силы против Ордена Пепла."},
    {name="Весна",role="Следопыт",power=15,art="hero/vesna",portrait_pending=true,hall=4,hire_gold=90,hire_food=9,specialty="Красные знамена",bonus=6,description="Весна выросла в деревне у разбитого моста.",talent="+6 силы против Красных знамён."},
}
M.relics = {
    watch_shard={name="Осколок старого дозора",power=2,description="Рунический камень, усиливающий отряд."},
}
M.quests = {
    {id="wood",name="Лесная тропа",map_label="Лес",map={x=.14,y=.60},opponent="Лесные звери",faction="Дикая чаща",days=2,difficulty=0,reward={wood=24,gold=8}, art="world/wood", description="Лесорубы нашли заброшенный склад. Следы ведут вглубь леса.", success="Лес открыт. Рабочие нашли следы разбойников.", failure="Звери отбросили отряд. Герои отступили в город."},
    {id="bandits",name="Лагерь разбойников",map_label="Лагерь",map={x=.51,y=.57},opponent="Вожак Краг",faction="Красные знамена",days=3,difficulty=10,reward={gold=42,wood=12}, art="world/bandits", description="Разбойники держат тракт. Купцы ждут безопасного пути.", success="Тракт свободен. У забытых руин замечен свет.", failure="Краг удержал лагерь. Герои отступили к тракту."},
    {id="ruins",name="Забытые руины",map_label="Руины",map={x=.87,y=.69},opponent="Страж старого дозора",faction="Орден Пепла",days=4,difficulty=13,reward={gold=75,wood=20}, art="world/ruins", description="У древних стен мерцает огонь. Там может быть источник угрозы.", success="Руины исследованы. Источник угрозы погас.", failure="Страж не пропустил героев. Путь к руинам закрыт."},
}
M.regions={"Земли поселения","Речные земли","Пограничье","Северные владения"}
local extra={
    {id="ford",name="Старый брод",map_label="Брод",map={x=0.17,y=0.54},opponent="Речные волки",faction="Дикая чаща",days=2,difficulty=9,reward={gold=18,wood=8,food=18},art="world/ford",requires="wood",hall=1,region=2,xp=12,relief=0,pressure=false,description="Перевозчик исчез у старого брода. Ночью",success="Переправа открыта. Рыбаки вернулись к реке.",failure="Стая удержала брод. Перевозчик ждёт помощи."},
    {id="quarry",name="Заброшенная каменоломня",map_label="Карьер",map={x=0.5,y=0.65},opponent="Каменные тролли",faction="Горные изгнанники",days=3,difficulty=16,reward={gold=46,wood=24,food=0},art="world/quarry",requires="ford",hall=2,region=2,xp=16,relief=1,pressure=true,description="Каменщики бросили инструменты у скал.",success="Штольни очищены, склады открыты.",failure="Тролли загнали героя за каменные осыпи."},
    {id="mill",name="Мельница на тракте",map_label="Мельница",map={x=0.83,y=0.43},opponent="Сборщик дани",faction="Красные знамена",days=3,difficulty=17,reward={gold=45,wood=10,food=30},art="world/mill",requires="bandits",hall=2,region=2,xp=16,relief=2,pressure=true,description="Разбойники требуют плату с мельников.",success="Мельница снова кормит окрестные деревни.",failure="Сборщик дани удержал мельницу."},
    {id="marsh",name="Туманное болото",map_label="Болото",map={x=0.14,y=0.43},opponent="Болотная ведьма",faction="Круг тростника",days=4,difficulty=22,reward={gold=65,wood=16,food=15},art="world/marsh",requires="ruins",hall=3,region=3,xp=20,relief=1,pressure=true,description="Среди камышей исчезают путники.",success="Рукопись возвращена, тропа отмечена.",failure="Туман скрыл путь. Герой отступил."},
    {id="crypt",name="Склеп хранителей",map_label="Склеп",map={x=0.5,y=0.66},opponent="Пепельный рыцарь",faction="Орден Пепла",days=4,difficulty=26,reward={gold=90,wood=25,food=0},art="world/crypt",requires="marsh",hall=3,region=3,xp=24,relief=1,pressure=true,description="На дверях склепа проступают руны.",success="Печать снята. Открыта хроника дозора.",failure="Хранитель запечатал проход."},
    {id="bridge",name="Разбитый мост",map_label="Мост",map={x=0.85,y=0.54},opponent="Капитан Вальд",faction="Красные знамена",days=3,difficulty=25,reward={gold=85,wood=40,food=0},art="world/bridge",requires="mill",hall=3,region=3,xp=22,relief=2,pressure=true,description="На уцелевших опорах стоит баррикада.",success="Баррикада разобрана, обозы снова в пути.",failure="Капитан удержал переправу."},
    {id="spire",name="Башня ветров",map_label="Башня",map={x=0.15,y=0.66},opponent="Грозовой маг",faction="Круг тростника",days=5,difficulty=32,reward={gold=115,wood=30,food=0},art="world/spire",requires="crypt",hall=4,region=4,xp=28,relief=2,pressure=true,description="На вершине башни бушует вечная буря.",success="Гроза стихла, механизм остановлен.",failure="Ветер отбросил героя от башни."},
    {id="fort",name="Крепость изгнанников",map_label="Крепость",map={x=0.5,y=0.49},opponent="Барон Морн",faction="Горные изгнанники",days=5,difficulty=36,reward={gold=140,wood=50,food=10},art="world/fort",requires="bridge",hall=4,region=4,xp=30,relief=3,pressure=true,description="Барон Морн собрал беглых воинов.",success="Дозоры рассеяны, карта найдена.",failure="Гарнизон удержал крепостные ворота."},
    {id="citadel",name="Цитадель Пепла",map_label="Цитадель",map={x=0.85,y=0.67},opponent="Лорд Пепельного ордена",faction="Орден Пепла",days=6,difficulty=45,reward={gold=220,wood=70,food=30},art="world/citadel",requires="spire",hall=5,region=4,xp=40,relief=4,pressure=true,description="В цитадели собираются остатки ордена.",success="Печать огня разрушена. Север освобождён.",failure="Орден удержал цитадель. Угроза сохраняется."},
}
for _,q in ipairs(extra) do M.quests[#M.quests+1]=q end
return M
