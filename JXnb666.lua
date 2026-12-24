-- 多游戏脚本加载器（宇宙 ID 版：黑暗欺骗 + 速度传奇 + 森林中的99夜 + DOORS + 通用脚本）
-- 判定顺序：手动开关 → 宇宙ID(game.GameId) → PlaceId → CreatorId → game.Name 关键词 → Marketplace 官方名
-- 命中特殊游戏 → 加载对应脚本 + 右下角询问是否加载通用脚本
-- 未命中任一特殊游戏 → 直接加载通用脚本
-- ============================================================
-- 手动开关
--   "auto"      = 自动判定（默认）
--   "dark"      = 强制走黑暗欺骗分支
--   "speed"     = 强制走速度传奇分支
--   "nights"    = 强制走森林中的99夜分支
--   "doors"     = 强制走DOORS分支
--   "universal" = 强制走通用脚本
-- ============================================================
local FORCE_MODE = "auto"
-- ============================================================
-- 黑暗欺骗配置
-- ============================================================
local DARK_HALL_PLACE_ID = 136431686349723
local DARK_UNIVERSE_IDS = {
    -- 留空时自动用 DARK_HALL_PLACE_ID 反查并缓存
}
local DARK_PLACE_IDS = {
    136431686349723,
}
local DARK_CREATOR_IDS = {
}
local DARK_NAME_KEYWORDS = {
    "dark deception",
    "darkdeception",
    "dark_deception",
    "黑暗欺骗",
    "黑暗 欺骗",
}
-- ============================================================
-- 速度传奇（Legends of Speed）配置
-- ============================================================
local SPEED_HALL_PLACE_ID = 3101667897
local SPEED_UNIVERSE_IDS = {
    -- 留空时自动用 SPEED_HALL_PLACE_ID 反查并缓存
}
local SPEED_PLACE_IDS = {
    3101667897,
}
local SPEED_CREATOR_IDS = {
}
local SPEED_NAME_KEYWORDS = {
    "legends of speed",
    "legendsofspeed",
    "legends_of_speed",
    "legend of speed",
    "速度传奇",
}
-- ============================================================
-- 森林中的99夜配置
-- NIGHTS_HALL_PLACE_ID 填大厅/主体验 PlaceId 可走单接口反查；
-- 留 0 时自动用搜索接口按体验名抓 universeId / rootPlaceId 列表。
-- 也可以直接填已知宇宙 ID 到 NIGHTS_UNIVERSE_IDS（game.GameId）。
-- ============================================================
local NIGHTS_HALL_PLACE_ID = 0
local NIGHTS_UNIVERSE_IDS = {
    -- 可选：直接填 99夜的宇宙 ID（game.GameId），填了就跳过网络解析
}
local NIGHTS_PLACE_IDS = {
    -- 可选：填 99夜的大厅/关卡 PlaceId
}
local NIGHTS_CREATOR_IDS = {
    -- 可选：开发者 ID
}
local NIGHTS_NAME_KEYWORDS = {
    "99 nights",
    "99nights",
    "99_nights",
    "99 night",
    "99 nights in the forest",
    "森林中的99夜",
    "99夜",
    "99 夜",
}
-- ============================================================
-- DOORS 配置
-- ============================================================
local DOORS_HALL_PLACE_ID = 6516141723
local DOORS_UNIVERSE_IDS = {
    2440500124, -- DOORS宇宙ID[[(Roblox)]](https://www.roblox.com/id/games/6516141723/DOORS?f_link_type=f_linkinlinenote&flow_extra=eyJpbmxpbmVfZGlzcGxheV9wb3NpdGlvbiI6MCwiZG9jX3Bvc2l0aW9uIjowLCJkb2NfaWQiOiIzYmQ2NWQwMzdiZWNkMGE5LTY3MTlkYzNkYTg3Yzk1NGEifQ%3D%3D&isAd=false&numberOfLoadedTiles=6&page=gameDetailPage&placeId=6516141723&position=5&universeId=2440500124 "[(Roblox)]")
}
local DOORS_PLACE_IDS = {
    6516141723,
}
local DOORS_CREATOR_IDS = {
}
local DOORS_NAME_KEYWORDS = {
    "doors",
    "door",
    "👁️ doors",
}
-- ============================================================
-- 脚本地址
-- ============================================================
local UNIVERSAL_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local DARK_DECEPTION_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
local SPEED_URL = "https://raw.githubusercontent.com/43548/Legends-Of-Speed/refs/heads/main/Legends.lua"
local NIGHTS_URL = "https://raw.githubusercontent.com/43548/99days/refs/heads/main/99JX.lua"
local DOORS_URL = "https://raw.githubusercontent.com/43548/door/refs/heads/main/doors.lua"

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local function lower(s)
    return string.lower(tostring(s or ""))
end
local function matchKeywords(text, kws)
    local low = lower(text)
    if low == "" then return false end
    for _, kw in ipairs(kws) do
        if string.find(low, lower(kw), 1, true) then
            return true
        end
    end
    return false
end
local function getGameInfo(id)
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(id, Enum.InfoType.Game)
    end)
    if ok then return info end
    return nil
end
-- ============================================================
-- 通用：用大厅 PlaceId 反查宇宙 ID
-- ============================================================
local function resolveUniverseIdByPlace(placeId, cacheTable)
    if cacheTable and #cacheTable > 0 then return cacheTable[1] end
    local endpoints = {
        "https://apis.roblox.com/universes/v1/places/" .. placeId .. "/universe",
        "https://games.roblox.com/v1/games/multiget-place-details?placeIds=" .. placeId,
    }
    for _, url in ipairs(endpoints) do
        local ok, body = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(body) == "string" then
            local id = tonumber(string.match(body, '"universeId"%s*:%s*(%d+)'))
            if id then
                if cacheTable then table.insert(cacheTable, id) end
                return id
            end
        end
    end
    return nil
end
-- ============================================================
-- 黑暗欺骗：反查宇宙 ID
-- ============================================================
local function resolveDarkUniverseId()
    return resolveUniverseIdByPlace(DARK_HALL_PLACE_ID, DARK_UNIVERSE_IDS)
end
-- ============================================================
-- 速度传奇：反查宇宙 ID
-- ============================================================
local function resolveSpeedUniverseId()
    return resolveUniverseIdByPlace(SPEED_HALL_PLACE_ID, SPEED_UNIVERSE_IDS)
end
-- ============================================================
-- DOORS：反查宇宙 ID
-- ============================================================
local function resolveDoorsUniverseId()
    return resolveUniverseIdByPlace(DOORS_HALL_PLACE_ID, DOORS_UNIVERSE_IDS)
end
-- ============================================================
-- 森林中的99夜：解析宇宙 ID（game.GameId）与 PlaceId 并缓存
-- ============================================================
local nightsResolved = false
local function resolveNightsIds()
    if nightsResolved then return end
    nightsResolved = true
    if #NIGHTS_UNIVERSE_IDS > 0 or #NIGHTS_PLACE_IDS > 0 then
        return
    end
    local endpoints = {}
    if NIGHTS_HALL_PLACE_ID and NIGHTS_HALL_PLACE_ID > 0 then
        table.insert(endpoints, "https://apis.roblox.com/universes/v1/places/" .. NIGHTS_HALL_PLACE_ID .. "/universe")
        table.insert(endpoints, "https://games.roblox.com/v1/games/multiget-place-details?placeIds=" .. NIGHTS_HALL_PLACE_ID)
    end
    table.insert(endpoints, "https://apis.roblox.com/search-api/omni-search?searchQuery=99%20Nights%20in%20the%20Forest&pageToken=&sessionId=1&pageType=all")
    table.insert(endpoints, "https://games.roblox.com/v1/games/list?model.keyword=99%20Nights%20in%20the%20Forest&model.maxRows=15")
    local seen = {}
    for _, url in ipairs(endpoints) do
        local ok, body = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(body) == "string" and #body > 0 then
            for idStr in string.gmatch(body, '"universeId"%s*:%s*(%d+)') do
                local n = tonumber(idStr)
                if n and n > 0 and not seen["u" .. n] then
                    seen["u" .. n] = true
                    table.insert(NIGHTS_UNIVERSE_IDS, n)
                end
            end
            for idStr in string.gmatch(body, '"rootPlaceId"%s*:%s*(%d+)') do
                local n = tonumber(idStr)
                if n and n > 0 and not seen["p" .. n] then
                    seen["p" .. n] = true
                    table.insert(NIGHTS_PLACE_IDS, n)
                end
            end
        end
    end
    if #NIGHTS_UNIVERSE_IDS == 0 and #NIGHTS_PLACE_IDS > 0 then
        for _, pid in ipairs(NIGHTS_PLACE_IDS) do
            local uid = resolveUniverseIdByPlace(pid, nil)
            if uid and uid > 0 and not seen["u" .. uid] then
                seen["u" .. uid] = true
                table.insert(NIGHTS_UNIVERSE_IDS, uid)
            end
        end
    end
end
-- ============================================================
-- 判定函数
-- ============================================================
local function isDarkDeception()
    if FORCE_MODE == "dark" then return true end
    if FORCE_MODE == "speed" or FORCE_MODE == "nights" or FORCE_MODE == "doors" or FORCE_MODE == "universal" then return false end
    local uid = resolveDarkUniverseId()
    if uid and game.GameId == uid then
        return true
    end
    for _, id in ipairs(DARK_PLACE_IDS) do
        if game.PlaceId == id then return true end
    end
    if matchKeywords(game.Name, DARK_NAME_KEYWORDS) then return true end
    if #DARK_CREATOR_IDS > 0 and game.CreatorId then
        for _, id in ipairs(DARK_CREATOR_IDS) do
            if game.CreatorId == id then return true end
        end
    end
    local info = getGameInfo(game.GameId) or getGameInfo(DARK_HALL_PLACE_ID)
    if info and matchKeywords(info.Name, DARK_NAME_KEYWORDS) then
        return true
    end
    return false
end
local function isLegendsOfSpeed()
    if FORCE_MODE == "speed" then return true end
    if FORCE_MODE == "dark" or FORCE_MODE == "nights" or FORCE_MODE == "doors" or FORCE_MODE == "universal" then return false end
    local uid = resolveSpeedUniverseId()
    if uid and game.GameId == uid then
        return true
    end
    for _, id in ipairs(SPEED_PLACE_IDS) do
        if game.PlaceId == id then return true end
    end
    if matchKeywords(game.Name, SPEED_NAME_KEYWORDS) then return true end
    if #SPEED_CREATOR_IDS > 0 and game.CreatorId then
        for _, id in ipairs(SPEED_CREATOR_IDS) do
            if game.CreatorId == id then return true end
        end
    end
    local info = getGameInfo(game.GameId) or getGameInfo(SPEED_HALL_PLACE_ID)
    if info and matchKeywords(info.Name, SPEED_NAME_KEYWORDS) then
        return true
    end
    return false
end
local function is99Nights()
    if FORCE_MODE == "nights" then return true end
    if FORCE_MODE == "dark" or FORCE_MODE == "speed" or FORCE_MODE == "doors" or FORCE_MODE == "universal" then return false end
    resolveNightsIds()
    for _, uid in ipairs(NIGHTS_UNIVERSE_IDS) do
        if game.GameId == uid then
            return true
        end
    end
    for _, pid in ipairs(NIGHTS_PLACE_IDS) do
        if game.PlaceId == pid then
            return true
        end
    end
    if #NIGHTS_CREATOR_IDS > 0 and game.CreatorId then
        for _, cid in ipairs(NIGHTS_CREATOR_IDS) do
            if game.CreatorId == cid then
                return true
            end
        end
    end
    if matchKeywords(game.Name, NIGHTS_NAME_KEYWORDS) then
        return true
    end
    local info = getGameInfo(game.GameId) or getGameInfo(game.PlaceId)
    if info and matchKeywords(info.Name, NIGHTS_NAME_KEYWORDS) then
        return true
    end
    return false
end
local function isDoors()
    if FORCE_MODE == "doors" then return true end
    if FORCE_MODE == "dark" or FORCE_MODE == "speed" or FORCE_MODE == "nights" or FORCE_MODE == "universal" then return false end
    local uid = resolveDoorsUniverseId()
    if uid and game.GameId == uid then
        return true
    end
    for _, id in ipairs(DOORS_PLACE_IDS) do
        if game.PlaceId == id then return true end
    end
    if matchKeywords(game.Name, DOORS_NAME_KEYWORDS) then return true end
    if #DOORS_CREATOR_IDS >0 and game.CreatorId then
        for _,id in ipairs(DOORS_CREATOR_IDS) do
            if game.CreatorId == id then return true end
        end
    end
    local info = getGameInfo(game.GameId) or getGameInfo(DOORS_HALL_PLACE_ID)
    if info and matchKeywords(info.Name, DOORS_NAME_KEYWORDS) then
        return true
    end
    return false
end
-- ============================================================
-- 右下角询问弹窗
-- ============================================================
local function showUniversalPrompt(scriptLabel)
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end
    if playerGui:FindFirstChild("DD_UniversalPrompt") then
        playerGui.DD_UniversalPrompt:Destroy()
    end
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "DD_UniversalPrompt"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    screenGui.Parent = playerGui
    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, -16, 1, -16)
    frame.Size = UDim2.new(0, 300, 0, 110)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(70, 70, 78)
    stroke.Thickness = 1
    stroke.Parent = frame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 28)
    title.Position = UDim2.new(0, 10, 0, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextColor3 = Color3.fromRGB(235, 235, 240)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = (scriptLabel or "脚本") .. "已加载"
    title.Parent = frame
    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -20, 0, 30)
    body.Position = UDim2.new(0, 10, 0, 36)
    body.BackgroundTransparency = 1
    body.Font = Enum.Font.Gotham
    body.TextSize = 12
    body.TextColor3 = Color3.fromRGB(170, 170, 180)
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextWrapped = true
    body.Text = "是否加载通用脚本😎"
    body.Parent = frame
    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, -20, 0, 30)
    btnRow.Position = UDim2.new(0, 10, 1, -40)
    btnRow.BackgroundTransparency = 1
    btnRow.Parent = frame
    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0, 120, 1, 0)
    yesBtn.Position = UDim2.new(0, 0, 0, 0)
    yesBtn.BackgroundColor3 = Color3.fromRGB(48, 110, 62)
    yesBtn.BorderSizePixel = 0
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.TextSize = 13
    yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    yesBtn.Text = "加载"
    yesBtn.Parent = btnRow
    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0, 120, 1, 0)
    noBtn.Position = UDim2.new(1, -120, 0, 0)
    noBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 58)
    noBtn.BorderSizePixel = 0
    noBtn.Font = Enum.Font.GothamBold
    noBtn.TextSize = 13
    noBtn.TextColor3 = Color3.fromRGB(220, 220, 225)
    noBtn.Text = "拒绝"
    noBtn.Parent = btnRow
    yesBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
        loadstring(game:HttpGet(UNIVERSAL_URL))()
    end)
    noBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)
end
-- ============================================================
-- 主逻辑
-- ============================================================
local hitDark = isDarkDeception()
local hitSpeed = (not hitDark) and isLegendsOfSpeed()
local hitNights = (not hitDark and not hitSpeed) and is99Nights()
local hitDoors = (not hitDark and not hitSpeed and not hitNights) and isDoors()

local modeLabel = hitDark and "dark" or (hitSpeed and "speed" or (hitNights and "nights" or (hitDoors and "doors" or "universal")))
print(string.format("[loader] mode=%s GameId=%s PlaceId=%s Name=%s SpeedUIDs=%d NightsUIDs=%d DoorsUIDs=%d",
    modeLabel, tostring(game.GameId), tostring(game.PlaceId), tostring(game.Name),
    #SPEED_UNIVERSE_IDS, #NIGHTS_UNIVERSE_IDS,#DOORS_UNIVERSE_IDS))

if hitDark then
    loadstring(game:HttpGet(DARK_DECEPTION_URL))()
    showUniversalPrompt("黑暗欺骗脚本")
elseif hitSpeed then
    loadstring(game:HttpGet(SPEED_URL))()
    showUniversalPrompt("速度传奇脚本")
elseif hitNights then
    loadstring(game:HttpGet(NIGHTS_URL))()
    showUniversalPrompt("森林中的99夜脚本")
elseif hitDoors then
    loadstring(game:HttpGet(DOORS_URL))()
    showUniversalPrompt("DOORS脚本")
else
    loadstring(game:HttpGet(UNIVERSAL_URL))()
end
