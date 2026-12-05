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
}
M.relics = {
    watch_shard={name="Осколок старого дозора",power=2,description="Рунический камень, усиливающий отряд."},
}
M.quests = {
    {id="wood",name="Лесная тропа",map_label="Лес",map={x=.14,y=.60},opponent="Лесные звери",faction="Дикая чаща",days=2,difficulty=0,reward={wood=24,gold=8}, art="world/wood", description="Лесорубы нашли заброшенный склад. Следы ведут вглубь леса.", success="Лес открыт. Рабочие нашли следы разбойников.", failure="Звери отбросили отряд. Герои отступили в город."},
    {id="bandits",name="Лагерь разбойников",map_label="Лагерь",map={x=.51,y=.57},opponent="Вожак Краг",faction="Красные знамена",days=3,difficulty=10,reward={gold=42,wood=12}, art="world/bandits", description="Разбойники держат тракт. Купцы ждут безопасного пути.", success="Тракт свободен. У забытых руин замечен свет.", failure="Краг удержал лагерь. Герои отступили к тракту."},
    {id="ruins",name="Забытые руины",map_label="Руины",map={x=.87,y=.69},opponent="Страж старого дозора",faction="Орден Пепла",days=4,difficulty=13,reward={gold=75,wood=20}, art="world/ruins", description="У древних стен мерцает огонь. Там может быть источник угрозы.", success="Руины исследованы. Источник угрозы погас.", failure="Страж не пропустил героев. Путь к руинам закрыт."},
}
return M
