local M = {}

M.DEFAULTS = { skipPressAnyKey = true, delayMs = 0, debug = false }

function M.normalize(cfg)
    cfg = type(cfg) == "table" and cfg or {}
    local out = {}
    for k, v in pairs(M.DEFAULTS) do out[k] = v end
    if type(cfg.skipPressAnyKey) == "boolean" then out.skipPressAnyKey = cfg.skipPressAnyKey end
    if type(cfg.debug) == "boolean" then out.debug = cfg.debug end
    if type(cfg.delayMs) == "number" and cfg.delayMs >= 0 then out.delayMs = math.min(math.floor(cfg.delayMs), 60000) end
    return out
end

function M.isTarget(fullName)
    return fullName:find("PressAnyKeyWidget_C", 1, true) ~= nil and not fullName:find("Default__", 1, true)
end

function M.new(cfg, deps)
    cfg = M.normalize(cfg)
    local armed = false
    local function step(label, f, ...)
        local ok, err = pcall(f, ...)
        if not ok then deps.log(label .. " error: " .. tostring(err)) end
    end
    local function onWidget(w, getName)
        if armed or not cfg.skipPressAnyKey then return end
        local ok, name = pcall(getName)
        if not ok then deps.log("getName error: " .. tostring(name)); return end
        if not M.isTarget(name) then return end
        armed = true
        deps.delay(cfg.delayMs, function()
            local vok, valid = pcall(deps.isValid, w)
            if not vok then deps.log("isValid error: " .. tostring(valid)) end
            if not (vok and valid) then
                armed = false
                deps.log("skip dropped: not valid or not in viewport")
                return
            end
            step("broadcast", deps.broadcast, w)
            step("remove", deps.remove, w)
        end)
    end
    return { onWidget = onWidget }
end

return M
