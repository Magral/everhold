local P=require "presentation.preview"
local calls={load=0,decode=0,create=0}
local b={load=function(path) calls.load=calls.load+1; if path:find("world",1,true) then return nil end return "png" end,
 decode=function(data) calls.decode=calls.decode+1; return {width=900,height=300,type="rgb",buffer="pixels"} end,
 create=function(name,w,h,t,data) calls.create=calls.create+1; return name=="preview_town" end}
local cache={}
assert(not P.load(cache,"invalid",b)); assert(calls.load==0)
local t=P.load(cache,"town",b); assert(t and t.width==900)
assert(P.load(cache,"town",b)==t and calls.create==1)
local w,h=P.fit(t,600,300); assert(w==600 and h==200)
assert(not P.load(cache,"world",b)); assert(not P.load(cache,"world",b)); assert(calls.load==2)
assert(not P.load(cache,"mira",b)); assert(not P.load(cache,"mira",b)); assert(calls.create==2)
local huge={load=function() return "png" end,decode=function() return {width=4096,height=1,buffer="a"} end,create=function() error("must not create") end}
assert(not P.load({},"edric",huge))
print("EVERHOLD: загрузка, кэширование, пропорции и fallback иллюстраций проверены")
