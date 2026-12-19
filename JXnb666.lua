-- Dark Deception 脚本加载器
-- 检测 PlaceId，黑暗欺骗走专属分支并弹窗询问是否附带通用脚本

local DARK_DECEPTION_PLACE_ID = 136431686349723 -- Hunted 版本

local UNIVERSAL_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local DARK_DECEPTION_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer


-- ============================================================
-- 右下角询问弹窗（仅黑暗欺骗分支使用）
-- ============================================================
local function showUniversalPrompt()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end

    -- 防重复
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
    frame.Position = UDim2.new(1, -16, 1, -16) -- 右下角，留 16 像素边距
    frame.Size = UDim2.new(0, 300, 0, 110)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui

    -- 细边框（可选，仅视觉区分）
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

    -- 按钮容器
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

    -- 「是」：加载通用脚本，然后关闭弹窗
    yesBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
        loadstring(game:HttpGet(UNIVERSAL_URL))()
    end)

    -- 「否」：只关闭弹窗，黑暗欺骗脚本已经加载过了
    noBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)
end


-- ============================================================
-- 主逻辑
-- ============================================================
if game.PlaceId == DARK_DECEPTION_PLACE_ID then
    -- 黑暗欺骗：先加载专属脚本，再弹窗询问通用脚本
    loadstring(game:HttpGet(DARK_DECEPTION_URL))()
    showUniversalPrompt()
else
    -- 非黑暗欺骗：直接加载通用脚本，无弹窗
    loadstring(game:HttpGet(UNIVERSAL_URL))()
end
