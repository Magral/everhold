local Art=require "presentation.art_catalog"
local M={}
function M.layout(content,levels,x,y,w,h)
    local result={}
    for _,b in ipairs(content.buildings) do
        local a=Art.building(b.id,levels[b.id])
        if a then
            local size=math.min(w*a.size[1],h*a.size[2]*1.65)
            result[#result+1]={id=b.id,level=levels[b.id],title=a.title,
              x=x-w/2+w*a.anchor[1],y=y-h/2+h*a.anchor[2]+size/2,
              size=size,foot=y-h/2+h*a.anchor[2]}
        end
    end
    table.sort(result,function(a,b) if a.foot==b.foot then return a.id<b.id end return a.foot>b.foot end)
    return result
end
local allowed={hall=true,farm=true,tavern=true}
-- Three bounded GPU slots, one per building. Change only when the stage changes.
function M.texture(cache,id,level,backend)
    if not allowed[id] or type(level)~="number" or level%1~=0 or level<1 or level>5 then return nil end
    local entry=cache[id] or {name="stage_"..id}; cache[id]=entry
    if entry.level==level then return entry.name end
    if entry.failed==level then return nil end
    local ok,bytes=pcall(backend.load,string.format("/assets/art/stages/%s/%02d.png",id,level))
    if not ok or type(bytes)~="string" or #bytes==0 or #bytes>1024*1024 then entry.failed=level; return nil end
    local decoded,img=pcall(backend.decode,bytes)
    if not decoded or type(img)~="table" or img.width~=320 or img.height~=320 or img.type~="rgba" or type(img.buffer)~="string" or #img.buffer~=320*320*4 then entry.failed=level; return nil end
    local fn=entry.level and backend.update or backend.create
    local success,created=pcall(fn,entry.name,img.width,img.height,img.type,img.buffer,false)
    if not success or not created then entry.failed=level; return nil end
    entry.level=level; entry.failed=nil; return entry.name
end
return M
