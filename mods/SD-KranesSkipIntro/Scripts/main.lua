local TAG = "[SD-KranesSkipIntro] "
local scriptDir = (debug.getinfo(1, "S").source:gsub("^@", "")):match("^(.*[/\\])") or ""
local skip = assert(loadfile(scriptDir .. "skip.lua"))()

local function log(m) print(TAG .. m .. "\n") end

local ok, res = pcall(function() return assert(loadfile(scriptDir .. "config.lua"))() end)
if not ok then log("config error: " .. tostring(res)) end
local cfg = skip.normalize(ok and res or {})

local controller = skip.new(cfg, {
    log = log,
    delay = function(ms, fn) ExecuteWithDelay(ms, function() ExecuteInGameThread(fn) end) end,
    isValid = function(w)
        if not w:IsValid() then return false end
        local pok, v = pcall(function() return w:IsInViewport() end)
        if cfg.debug then log("IsInViewport ok=" .. tostring(pok) .. " value=" .. tostring(v)) end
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

log("loaded")
if cfg.debug then log("delayMs=" .. cfg.delayMs) end
