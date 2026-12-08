local log = require("log")
local scriptDir = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*[/\\])") or ""
local skip = assert(loadfile(scriptDir .. "skip.lua"))()

local ok, res = pcall(function() return assert(loadfile(scriptDir .. "config.lua"))() end)
if not ok then log.info("config error: " .. tostring(res)) end
local cfg = skip.normalize(ok and res or {})
log.verbose = cfg.debug

local delayed = {}
local function runDelayed() local fn = table.remove(delayed, 1); if fn then fn() end end

local controller = skip.new(cfg, {
    log = log.info,
    delay = function(ms, fn) delayed[#delayed + 1] = fn; ExecuteInGameThreadWithDelay(ms, runDelayed) end,
    isValid = function(w)
        if not w:IsValid() then return false end
        local pok, v = pcall(function() return w:IsInViewport() end)
        log.debug("IsInViewport ok=" .. tostring(pok) .. " value=" .. tostring(v))
        return not pok or v ~= false
    end,
    broadcast = function(w) w.EventKeyDown:Broadcast() end,
    remove = function(w) w:RemoveFromParent() end,
})

if cfg.skipPressAnyKey then
    NotifyOnNewObject("/Script/UMG.UserWidget", function(w)
        controller.onWidget(w, function() return w:GetFullName() end)
    end)
end

log.info("loaded" .. (log.verbose and ", debug logging on" or ""))
log.debug("delayMs=" .. cfg.delayMs)
