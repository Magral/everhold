local T=require "presentation.town_scene"
local C=require "core.content"
local S=require "core.simulation"
local s=S.new(17)
local a=T.layout(C,s.buildings,395,425,744,245)
assert(#a==3 and a[1].id=="hall" and a[2].id=="tavern")
for _,b in ipairs(a) do assert(b.x>23 and b.x<767 and b.foot>=302.5 and b.y+b.size/2<=625) end
assert(S.upgrade(s,"hall")); local upgraded=T.layout(C,s.buildings,395,425,744,245)
assert(upgraded[1].level==2 and upgraded[1].foot==a[1].foot)
local create,update,load=0,0,0
local backend={load=function(p) load=load+1; if p:find("/03.png",1,true) then return nil end; return "png" end,
 decode=function() return {width=320,height=320,type="rgba",buffer=string.rep("x",320*320*4)} end,
 create=function(_,_,_,_,_,flip) assert(flip==false); create=create+1; return true end,update=function(_,_,_,_,_,flip) assert(flip==false); update=update+1; return true end}
local cache={}
assert(T.texture(cache,"hall",1,backend)=="stage_hall")
assert(T.texture(cache,"hall",1,backend)=="stage_hall" and load==1)
assert(T.texture(cache,"hall",2,backend)=="stage_hall" and create==1 and update==1)
assert(not T.texture(cache,"hall",3,backend)); assert(not T.texture(cache,"hall",3,backend) and load==3)
assert(T.texture(cache,"hall",2,backend)=="stage_hall")
assert(not T.texture(cache,"../hall",1,backend))
print("EVERHOLD: геометрия, выбор уровня и ограниченные слоты графики проверены")
