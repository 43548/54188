-- ============================================================
-- 独立加载器（带防自加载锁）
-- ============================================================
local DRAK_ID = 136431686349723
local guardKey = "__JX_LOADING_" .. tostring(game.PlaceId)

-- 防重入：同一个 PlaceId 正在加载时直接退出，防止脚本内部再次调自己
if getgenv()[guardKey] then
    return
end
getgenv()[guardKey] = true

local targetUrl
if tonumber(game.PlaceId) == DRAK_ID then
    targetUrl = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
else
    targetUrl = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
end

-- 加时间戳，避开 GitHub raw 旧缓存
local url = targetUrl .. "?t=" .. tostring(os.time())

local ok, err = pcall(function()
    local src = game:HttpGet(url)
    local fn, parseErr = loadstring(src)
    if not fn then
        error("loadstring 解析失败: " .. tostring(parseErr))
    end
    fn()
end)

if not ok then
    warn("[JX Loader] 加载失败: " .. tostring(err))
    getgenv()[guardKey] = nil
end
