local M={}
local names={town=true,world=true,edric=true,mira=true,teren=true}
function M.load(cache,id,backend)
    if not names[id] then return nil end
    if cache[id]~=nil then return cache[id] or nil end
    cache[id]=false
    local ok,bytes=pcall(backend.load,"/assets/art/previews/"..id..".png")
    if not ok or type(bytes)~="string" or #bytes==0 or #bytes>8*1024*1024 then return nil end
    local decoded,img=pcall(backend.decode,bytes)
    if not decoded or type(img)~="table" or type(img.width)~="number" or type(img.height)~="number"
        or img.width%1~=0 or img.height%1~=0 or img.width<1 or img.height<1 or img.width>2048 or img.height>2048
        or type(img.buffer)~="string" then return nil end
    local name="preview_"..id
    local success,created=pcall(backend.create,name,img.width,img.height,img.type,img.buffer)
    if not success or not created then return nil end
    cache[id]={name=name,width=img.width,height=img.height}
    return cache[id]
end
function M.fit(image,w,h)
    local scale=math.min(w/image.width,h/image.height)
    return image.width*scale,image.height*scale
end
-- Logical bounds of a FIT-adjusted GUI on the physical screen.
function M.viewport(ww,wh,w,h)
    if not ww or not wh or ww<=0 or wh<=0 then return w,h end
    local scale=math.min(ww/w,wh/h)
    return ww/scale,wh/scale
end
function M.cover(image,w,h)
    local scale=math.max(w/image.width,h/image.height)
    return image.width*scale,image.height*scale
end
-- Project source-image coordinates through the actual cover transform, keeping buttons in the safe central area.
function M.marker(point,sw,sh,w,h)
    local x=w/2+sw*(point.x-.5)
    local y=h/2+sh*(point.y-.5)
    return math.max(100,math.min(w-100,x)),math.max(170,math.min(h-105,y))
end
return M
