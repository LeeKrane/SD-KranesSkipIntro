package.path = "./?.lua;" .. package.path
local skip = require("skip")
local D = skip.DEFAULTS

local TARGET = "PressAnyKeyWidget_C /Engine/Transient.GameEngine_1:SD_GameInstance_C_1.PressAnyKeyWidget_C_2147481857"
assert(skip.isTarget(TARGET))
assert(not skip.isTarget(TARGET:gsub("%.PressAnyKeyWidget_C_", ".Default__PressAnyKeyWidget_C_")))
assert(not skip.isTarget("LoadingScreenWidget_C /Engine/Transient.GameEngine_1:SD_GameInstance_C_1.LoadingScreenWidget_C_1"))
assert(not skip.isTarget(""))

assert(skip.normalize(nil).delayMs == D.delayMs)
assert(skip.normalize({ delayMs = -5 }).delayMs == D.delayMs)
assert(skip.normalize({ delayMs = "x" }).delayMs == D.delayMs)
assert(skip.normalize({ skipPressAnyKey = "yes" }).skipPressAnyKey == D.skipPressAnyKey)
assert(skip.normalize({ debug = 1 }).debug == D.debug)
assert(skip.normalize({ delayMs = 0 }).delayMs == 0)
assert(skip.normalize({ delayMs = 2.7 }).delayMs == 2)
assert(skip.normalize({ delayMs = 999999 }).delayMs == 60000)

local function rig(cfg, over)
    local r = { calls = {}, logs = {}, delays = 0 }
    local deps = {
        log = function(m) r.logs[#r.logs + 1] = m end,
        delay = function(_, fn) r.delays = r.delays + 1; fn() end,
        isValid = function() return true end,
        broadcast = function() r.calls[#r.calls + 1] = "broadcast" end,
        remove = function() r.calls[#r.calls + 1] = "remove" end,
    }
    for k, v in pairs(over or {}) do deps[k] = v end
    r.s = skip.new(cfg or {}, deps)
    return r
end
local function names(n) return function() return n end end
local function calls(r) return table.concat(r.calls, ",") end
local function logged(r, s) for _, l in ipairs(r.logs) do if l:find(s, 1, true) then return true end end end

local r = rig()
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "broadcast,remove")
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "broadcast,remove")
local called = false
r.s.onWidget({}, function() called = true; return TARGET end)
assert(not called)

r = rig({}, { isValid = function() return false end })
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "" and logged(r, "skip dropped: not valid or not in viewport"))

local n = 0
r = rig({}, { isValid = function() n = n + 1; return n > 1 end })
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "")
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "broadcast,remove")

r = rig({}, { isValid = function() error("boom") end })
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "" and logged(r, "isValid"))

r = rig({}, { broadcast = function() error("boom") end })
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "remove" and logged(r, "broadcast"))

r = rig({ skipPressAnyKey = false })
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "" and r.delays == 0)

r = rig()
r.s.onWidget({}, names("LoadingScreenWidget_C x"))
assert(calls(r) == "" and r.delays == 0)

r = rig()
r.s.onWidget({}, function() error("boom") end)
assert(calls(r) == "" and #r.logs == 1)
r.s.onWidget({}, names(TARGET))
assert(calls(r) == "broadcast,remove")

local shipped = skip.normalize(dofile("config.lua"))
for k, v in pairs(D) do assert(shipped[k] == v, "config.lua " .. k) end

do
    assert(require("config").debug == false, "debug off by default")
    local log = require("log")
    local out, realPrint = {}, print
    print = function(s) out[#out + 1] = s end
    log.debug("hidden")
    log.verbose = true
    log.debug("shown")
    log.info("info")
    log.verbose = false
    print = realPrint
    local all = table.concat(out)
    assert(not all:find("hidden", 1, true), "debug quiet when off")
    assert(all:find("[SD-KranesSkipIntro] debug: shown", 1, true), "debug printed when on")
    assert(all:find("[SD-KranesSkipIntro] info", 1, true), "info printed")
end

for _, n in ipairs({ "main.lua" }) do
    local f = assert(io.open(n, "rb"))
    local s = f:read("*a")
    f:close()
    for _, p in ipairs({ "LoopAsync", "ExecuteWithDelay", "ExecuteInGameThread%(%s*function" }) do
        assert(not s:find(p), n .. " runs Lua off the game thread or passes an inline callback: " .. p)
    end
end

print("selftest ok")
