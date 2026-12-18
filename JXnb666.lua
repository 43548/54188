-- ============================================================
-- 完整加载器：黑暗欺骗大厅 + 1~6关自动识别
-- 识别成功加载 Drak.lua，并右下角询问是否开启通用脚本
-- ============================================================
local DRAK_LOBBY_PLACE = 136431686349723
local DRAK_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
local COMMON_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local CACHE_FILE = "jx_dd_universe.txt"

-- 同一个服务器内防重复执行；切关卡后 PlaceId 变了会自动失效
local lockKey = "__JX_LOADER_LOCK_" .. tostring(game.PlaceId)
if getgenv()[lockKey] then
    return
end
getgenv()[lockKey] = true

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

local function LoadRemote(url)
    local ok, src = pcall(function()
        return game:HttpGet(url .. "?t=" .. tostring(os.time()))
    end)
    if not ok or type(src) ~= "string" or src == "" then
        return false, "下载失败: " .. tostring(src)
    end
    local fn, parseErr = loadstring(src)
    if not fn then
        return false, "解析失败: " .. tostring(parseErr)
    end
    local ok2, runErr = pcall(fn)
    if not ok2 then
        return false, "执行失败: " .. tostring(runErr)
    end
    return true
end

local function GetSavedUniverse()
    local mem = tonumber(getgenv().__JX_DD_UNIVERSE)
    if mem then
        return mem
    end
    local ok, data = pcall(function()
        return readfile(CACHE_FILE)
    end)
    if ok and data then
        local n = tonumber(string.match(tostring(data), "%d+"))
        if n then
            getgenv().__JX_DD_UNIVERSE = n
            return n
        end
    end
    return nil
end

local function SaveUniverse(id)
    if not id then return end
    getgenv().__JX_DD_UNIVERSE = id
    pcall(function()
        writefile(CACHE_FILE, tostring(id))
    end)
end

-- 通过大厅 PlaceId 反查 UniverseId，关卡里即使没缓存也能识别
local function FetchUniverseFromPlace(placeId)
    local api = "https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe"
    local ok, body = pcall(function()
        return game:HttpGet(api)
    end)
    if ok and type(body) == "string" then
        local id = tonumber(string.match(body, '"universeId"%s*:%s*(%d+)'))
        if id then
            return id
        end
    end
    return nil
end

local function IsDrakByProductInfo()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Game)
    end)
    if not ok or not info then
        return false
    end
    local text = string.lower((info.Name or "") .. " " .. (info.Description or ""))
    return string.find(text, "dark deception", 1, true)
        or string.find(text, "darkdeception", 1, true)
        or string.find(text, "黑暗欺骗", 1, true)
        or string.find(text, "deception", 1, true)
end

-- 关卡场景关键词兜底
local function DetectDrakScene(timeout)
    local deadline = os.clock() + (timeout or 2)
    local keywords = {
        "shard", "crystal", "fragment", "piece", "soul",
        "deception", "nightmare", "ring", "portal",
        "碎片", "水晶", "戒指", "传送门"
    }
    repeat
        local roots = { Workspace, ReplicatedStorage }
        for _, root in ipairs(roots) do
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder") then
                    local name = string.lower(obj.Name or "")
                    for _, kw in ipairs(keywords) do
                        if string.find(name, kw, 1, true) then
                            return true
                        end
                    end
                end
            end
        end
        task.wait(0.25)
    until os.clock() >= deadline
    return false
end

local function ShowCommonCorner()
    local pg = LocalPlayer:WaitForChild("PlayerGui")
    local old = pg:FindFirstChild("JX_CommonPrompt")
    if old then
        old:Destroy()
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "JX_CommonPrompt"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999999
    gui.IgnoreGuiInset = true
    gui.Parent = pg

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(1, 1)
    panel.Position = UDim2.new(1, -16, 1, -16)
    panel.Size = UDim2.new(0, 280, 0, 108)
    panel.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
    panel.BackgroundTransparency = 0.05
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 170, 255)
    stroke.Thickness = 1.5
    stroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 22)
    title.Position = UDim2.new(0, 12, 0, 10)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "服务器脚本已加载"
    title.Parent = panel

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -24, 0, 20)
    msg.Position = UDim2.new(0, 12, 0, 34)
    msg.BackgroundTransparency = 1
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 13
    msg.TextColor3 = Color3.fromRGB(210, 215, 225)
    msg.TextXAlignment = Enum.TextXAlignment.Left
    msg.Text = "是否开启通用脚本？"
    msg.Parent = panel

    local function MakeButton(text, color, posX, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 124, 0, 32)
        btn.Position = UDim2.new(0, posX, 0, 64)
        btn.BackgroundColor3 = color
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = true
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = text
        btn.Parent = panel

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = btn

        btn.MouseButton1Click:Connect(function()
            gui:Destroy()
            if callback then
                callback()
            end
        end)
    end

    MakeButton("否", Color3.fromRGB(70, 75, 85), 12, nil)

    MakeButton("开启", Color3.fromRGB(64, 102, 215), 144, function()
        local ok, err = LoadRemote(COMMON_URL)
        if not ok then
            warn("[JX Loader] 通用脚本加载失败: " .. tostring(err))
        end
    end)
end

local placeId = tonumber(game.PlaceId)
local gameId = tonumber(game.GameId)

local savedUniverse = GetSavedUniverse()
local targetUniverse = savedUniverse

-- 大厅：直接记录当前 UniverseId
if placeId == DRAK_LOBBY_PLACE then
    targetUniverse = gameId
    SaveUniverse(gameId)
end

-- 关卡内冷启动且没有缓存：用大厅 PlaceId 反查 UniverseId
if not targetUniverse then
    targetUniverse = FetchUniverseFromPlace(DRAK_LOBBY_PLACE)
    if targetUniverse then
        SaveUniverse(targetUniverse)
    end
end

local isDrak = false

if placeId == DRAK_LOBBY_PLACE then
    isDrak = true
elseif targetUniverse and gameId == targetUniverse then
    -- 同一宇宙下的大厅和 1~6 关 GameId 完全相同
    isDrak = true
end

-- 双重兜底：游戏名 / 场景关键词
if not isDrak then
    isDrak = IsDrakByProductInfo()
end

if not isDrak then
    isDrak = DetectDrakScene(2)
end

warn("[JX Loader] PlaceId=" .. tostring(placeId)
    .. " GameId=" .. tostring(gameId)
    .. " targetUniverse=" .. tostring(targetUniverse)
    .. " isDrak=" .. tostring(isDrak))

if isDrak then
    local ok, err = LoadRemote(DRAK_URL)
    if ok then
        ShowCommonCorner()
    else
        warn("[JX Loader] 黑暗欺骗脚本加载失败: " .. tostring(err))
        getgenv()[lockKey] = nil
    end
else
    local ok, err = LoadRemote(COMMON_URL)
    if not ok then
        warn("[JX Loader] 通用脚本加载失败: " .. tostring(err))
        getgenv()[lockKey] = nil
    end
end
