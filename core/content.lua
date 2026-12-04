local M = {}
M.buildings = {
    {id="hall", name="Ратуша", cost={gold=40,wood=30}, art="town/hall", description="Место, где принимаются решения о судьбе поселения."},
    {id="farm", name="Ферма", cost={gold=15,wood=20}, art="town/farm", description="Поля кормят жителей и дают припасы героям."},
    {id="tavern", name="Таверна", cost={gold=25,wood=15}, art="town/tavern", description="Под её крышей странники ищут работу и ночлег."},
}
M.heroes = {
    {name="Эдрик", role="Рыцарь", power=10, art="hero/edric", description="Бывший стражник, верный своему слову.", talent="Получает +3 силы в бою с разбойниками."},
    {name="Мира", role="Следопыт", power=8, art="hero/mira", description="Знает лесные тропы и тайники путников.", talent="Приносит из лесных экспедиций на 8 дерева больше."},
    {name="Терен", role="Маг", power=12, art="hero/teren", description="Хранитель фрагментов утраченного знания.", talent="Получает +4 силы при исследовании руин."},
}
M.quests = {
    {id="wood",name="Лесная тропа",days=2,difficulty=0,reward={wood=24,gold=8}, art="world/wood", description="Лесорубы нашли заброшенный склад. Следы уводят к лагерю в глубине леса.", success="Рабочие вернулись с досками и рассказали о лагере у старого тракта."},
    {id="bandits",name="Лагерь разбойников",days=3,difficulty=10,reward={gold=42,wood=12}, art="world/bandits", description="Разбойники держат тракт. Торговцы ждут, пока дорога снова станет безопасной.", success="Тракт открыт. Купцы рассказали о свете среди забытых руин."},
    {id="ruins",name="Забытые руины",days=4,difficulty=15,reward={gold=75,wood=20}, art="world/ruins", description="У древних стен мерцает огонь. За ним, кажется, скрыт источник угрозы.", success="Руины исследованы. Затихший источник угрозы оставил поселению древнюю казну."},
}
return M
