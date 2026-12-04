local S=require "core.simulation"
local function fresh() return S.new(17) end
local s=fresh(); assert(S.valid(s)); assert(not S.upgrade(s,"farm")); assert(S.upgrade(s,"hall")); assert(S.upgrade(s,"farm")); assert(s.buildings.farm==2); assert(S.valid(s))
s=fresh(); assert(S.hire(s,1)); assert(not S.hire(s,1)); assert(S.dispatch(s,1,"wood")); assert(not S.dispatch(s,1,"bandits")); assert(S.valid(s)); S.advance(s); assert(s.heroes[1].busy); S.advance(s); assert(not s.heroes[1].busy and s.heroes[1].xp==10); assert(s.resources.wood==95); assert(S.valid(s))
assert(S.dispatch(s,1,"wood")); S.advance(s); S.advance(s); assert(s.heroes[1].level==2)
s=fresh(); assert(S.hire(s,2)); assert(S.dispatch(s,2,"ruins")); for i=1,4 do S.advance(s) end; assert(s.heroes[1].xp==0 and not s.heroes[1].busy); assert(s.news:find("отступил",1,true)); assert(S.valid(s))
s=fresh(); for i=1,365 do S.advance(s); assert(S.valid(s)) end; assert(s.threat==8 and s.population<=10)
s=fresh(); s.resources.gold=-1; assert(not S.valid(s)); s=fresh(); s.schema=99; assert(not S.valid(s)); s=fresh(); s.seed=0; assert(not S.valid(s))
print("EVERHOLD: 5 сценариев симуляции пройдены")
