-- The latch combinator moved to the latch-combinators mod, which takes these latches on init.
remote.add_interface("canus-latch-handoff", {
    take = function()
        local latches = storage.latches or {}
        for _, latch in pairs(latches) do
            for _, list in pairs(latch.lamp_objects or {}) do       -- only this mod can destroy the lamps it drew
                for _, o in pairs(list) do
                    if o.valid then o.destroy() end
                end
            end
        end
        storage.latches = nil
        return latches
    end,
})
