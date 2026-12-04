local Slots = require "visual_core.save_slots"
local Simulation = require "core.simulation"
local M = {}
function M.open(backend, paths, legacy_path, initial)
    local store=Slots.new(backend,paths,{validate=Simulation.valid})
    local state=store:load()
    if state then return store,state end
    local ok,old=pcall(backend.load,legacy_path)
    if ok and Simulation.valid(old) then state=old else state=initial() end
    local saved,reason=store:save(state)
    return store,state,saved and nil or (not saved and reason or nil)
end
return M
