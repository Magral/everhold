local M = {}
M.buildings = {
    {id="hall", name="Ратуша", cost={gold=40,wood=30}, art="town/hall", description="Место, где принимаются решения о судьбе поселения."},
    {id="farm", name="Ферма", cost={gold=15,wood=20}, art="town/farm", description="Поля кормят жителей и дают припасы героям."},
    {id="tavern", name="Таверна", cost={gold=25,wood=15}, art="town/tavern", description="Под её крышей странники ищут работу и ночлег."},
}
M.heroes = {
    {name="Эдрик", role="Рыцарь", power=10, art="hero/edric", description="Бывший стражник, верный своему слову."},
    {name="Мира", role="Следопыт", power=8, art="hero/mira", description="Знает лесные тропы и тайники путников."},
    {name="Терен", role="Маг", power=12, art="hero/teren", description="Хранитель фрагментов утраченного знания."},
}
M.quests = {
    {id="wood",name="Лесная тропа",days=2,difficulty=0,reward={wood=24,gold=8}, art="world/wood", description="Лесорубы обнаружили заброшенный склад."},
    {id="bandits",name="Лагерь разбойников",days=3,difficulty=10,reward={gold=42,wood=12}, art="world/bandits", description="Разбойники перекрыли торговый путь."},
    {id="ruins",name="Забытые руины",days=4,difficulty=15,reward={gold=75,wood=20}, art="world/ruins", description="В древних стенах вновь зажглись огни."},
}
return M
