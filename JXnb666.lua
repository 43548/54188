-- Dark Deception 脚本加载器
-- 判定顺序：手动开关 → PlaceId 白名单 → 游戏名关键词
-- 关卡 PlaceId 会变，但游戏名一般带 "Dark Deception" / "黑暗欺骗"，所以按名字判定最稳

-- ============================================================
-- 手动开关
--   "auto"      = 自动判定（默认）
--   "dark"      = 强制走黑暗欺骗分支（自动判定失败时用这个）
--   "universal" = 强制走通用脚本
-- ============================================================
local FORCE_MODE = "auto"

-- 已知大厅 PlaceId，关卡 PlaceId 不用填，名字判定会兜住
local DARK_PLACE_IDS = {
    136431686349723,
}

-- 游戏名关键词，大小写不敏感，包含即命中
local DARK_NAME_KEYWORDS = {
    "dark deception",
    "darkdeception",
    "黑暗欺骗",
    "黑暗 欺骗",
}

local UNIVERSAL_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local DARK_DECEPTION_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer


local function isDarkDeception()
    if FORCE_MODE == "dark" then return true end
    if FORCE_MODE == "universal" then return false end

    local pid = game.PlaceId
    for _, id in ipairs(DARK_PLACE_IDS) do
        if pid == id then return true end
    end

    local name = string.lower(game.Name or "")
    for _, kw in ipairs(DARK_NAME_KEYWORDS) do
        if string.find(name, kw, 1, true) then return true end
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
    title.Text = "黑暗欺骗脚本已加载"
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
    body.Text = "是否同时加载通用脚本？（JX1.lua）"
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
    yesBtn.Text = "加载通用脚本"
    yesBtn.Parent = btnRow

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0, 120, 1, 0)
    noBtn.Position = UDim2.new(1, -120, 0, 0)
    noBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 58)
    noBtn.BorderSizePixel = 0
    noBtn.Font = Enum.Font.GothamBold
    noBtn.TextSize = 13
    noBtn.TextColor3 = Color3.fromRGB(220, 220, 225)
    noBtn.Text = "只用黑暗欺骗脚本"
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
