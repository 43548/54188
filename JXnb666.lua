-- Dark Deception 脚本加载器
-- 判定顺序：手动开关 → PlaceId 白名单 → CreatorId 白名单 → game.Name 关键词
--          → Marketplace 官方体验名 → Creator 关键词
-- 关卡 PlaceId 会变，但同一 universe 下 CreatorId 和官方体验名不变，这两层负责兜住

-- ============================================================
-- 手动开关
--   "auto"      = 自动判定（默认）
--   "dark"      = 强制走黑暗欺骗分支（自动判定失败时用这个）
--   "universal" = 强制走通用脚本
-- ============================================================
local FORCE_MODE = "auto"

-- 已知大厅 PlaceId；关卡 PlaceId 不用填，后面 CreatorId / Marketplace 会兜住
local DARK_PLACE_IDS = {
    136431686349723,
}

-- 可选：大厅的 CreatorId，填了以后所有关卡自动命中（同一 universe 共享）
-- 获取方式：大厅里控制台执行 print(game.CreatorId)，把数字填进来
local DARK_CREATOR_IDS = {
    -- 例如 1234567890,
}

-- 游戏名关键词，大小写不敏感，包含即命中
local DARK_NAME_KEYWORDS = {
    "dark deception",
    "darkdeception",
    "dark_deception",
    "黑暗欺骗",
    "黑暗 欺骗",
}

-- 可选：开发者名关键词兜底（Marketplace Creator.Name）
-- 不确定就去掉这一行，或在大厅诊断打印 info.Creator.Name 后填真实值
local DARK_CREATOR_KEYWORDS = {
    "gloo",
}

local UNIVERSAL_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local DARK_DECEPTION_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"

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

local function getGameInfo()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Game)
    end)
    if ok then return info end
    return nil
end

local function isDarkDeception()
    if FORCE_MODE == "dark" then return true end
    if FORCE_MODE == "universal" then return false end

    -- 1. PlaceId 白名单（大厅精确命中）
    for _, id in ipairs(DARK_PLACE_IDS) do
        if game.PlaceId == id then return true end
    end

    -- 2. CreatorId 白名单（同 universe 所有关卡共用）
    if #DARK_CREATOR_IDS > 0 and game.CreatorId then
        for _, id in ipairs(DARK_CREATOR_IDS) do
            if game.CreatorId == id then return true end
        end
    end

    -- 3. game.Name 关键词（大厅 / 部分关卡名里带 Dark Deception 时命中）
    if matchKeywords(game.Name, DARK_NAME_KEYWORDS) then return true end

    -- 4. Marketplace 官方体验名 + 开发者名兜底
    local info = getGameInfo()
    if info then
        if matchKeywords(info.Name, DARK_NAME_KEYWORDS) then return true end
        if info.Creator and matchKeywords(info.Creator.Name, DARK_CREATOR_KEYWORDS) then
            return true
        end
    end

    return false
end


-- ============================================================
-- 右下角询问弹窗（仅黑暗欺骗分支使用）
-- ============================================================
local function showUniversalPrompt()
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
    title.Text = "脚本已加载"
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
    body.Text = "是否加载通用脚本？"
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
    noBtn.Text = "否"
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
if isDarkDeception() then
    loadstring(game:HttpGet(DARK_DECEPTION_URL))()
    showUniversalPrompt()
else
    loadstring(game:HttpGet(UNIVERSAL_URL))()
end
