-- 根据游戏ID加载不同的脚本
local function IsDarkDeception()
    local DD_ID = 136431686349723

    -- 大厅或宇宙ID直接命中
    if game.PlaceId == DD_ID or game.GameId == DD_ID then
        if game.PlaceId == DD_ID then
            getgenv().__JX_DD_GAMEID = game.GameId
        end
        return true
    end

    -- 大厅跑过一次后，进1~6关用缓存的GameId识别
    if getgenv().__JX_DD_GAMEID and game.GameId == getgenv().__JX_DD_GAMEID then
        return true
    end

    -- 兜底：按游戏名识别
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId, Enum.InfoType.Game)
    end)
    if ok and info and info.Name then
        local n = string.lower(info.Name)
        if string.find(n, "dark deception", 1, true) or string.find(n, "黑暗欺骗", 1, true) then
            return true
        end
    end

    return false
end

if IsDarkDeception() then
    -- 黑暗欺骗：加载专用脚本
    loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"))()

    -- 右下角弹窗：是否加载通用脚本
    local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local old = pg:FindFirstChild("JX_Prompt")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "JX_Prompt"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.Parent = pg

    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, -16, 1, -16)
    frame.Size = UDim2.new(0, 260, 0, 96)
    frame.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local txt = Instance.new("TextLabel")
    txt.BackgroundTransparency = 1
    txt.Position = UDim2.new(0, 12, 0, 12)
    txt.Size = UDim2.new(1, -24, 0, 24)
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 14
    txt.TextColor3 = Color3.new(1, 1, 1)
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Text = "是否加载通用脚本？"
    txt.Parent = frame

    local function makeBtn(text, color, x, cb)
        local b = Instance.new("TextButton")
        b.Position = UDim2.new(0, x, 0, 52)
        b.Size = UDim2.new(0, 114, 0, 32)
        b.BackgroundColor3 = color
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Text = text
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(function()
            gui:Destroy()
            if cb then cb() end
        end)
    end

    makeBtn("否", Color3.fromRGB(70, 75, 85), 12)
    makeBtn("加载", Color3.fromRGB(64, 102, 215), 134, function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"))()
    end)
else
    -- 其他服务器：直接加载通用脚本，不弹窗
    loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"))()
end
