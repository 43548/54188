-- ============================================================
-- 加载器：大厅+1~6关统一识别，右下角询问通用脚本
-- ============================================================
local DRAK_LOBBY_PLACE_ID = 136431686349723
local DRAK_GAME_ID = 0 -- 在大厅 F9 执行 print(game.PlaceId, game.GameId)，把第二个数字填这里

local DRAK_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
local COMMON_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"

if getgenv().__JX_LOADER_RUNNING then return end
getgenv().__JX_LOADER_RUNNING = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function LoadRemote(url)
    local ok, src = pcall(function()
        return game:HttpGet(url .. "?t=" .. tostring(os.time()))
    end)
    if not ok or type(src) ~= "string" or src == "" then
        return false, "下载失败"
    end
    local fn, parseErr = loadstring(src)
    if not fn then return false, "解析失败: " .. tostring(parseErr) end
    local ok2, runErr = pcall(fn)
    if not ok2 then return false, "执行失败: " .. tostring(runErr) end
    return true
end

local function ShowCommonCorner()
    local pg = LocalPlayer:WaitForChild("PlayerGui")
    local old = pg:FindFirstChild("JX_CommonPrompt")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "JX_CommonPrompt"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999999
    gui.IgnoreGuiInset = true
    gui.Parent = pg

    local panel = Instance.new("Frame")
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
            if callback then callback() end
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
local isDrak = (placeId == DRAK_LOBBY_PLACE_ID)
    or (DRAK_GAME_ID > 0 and gameId == DRAK_GAME_ID)

if isDrak then
    local ok, err = LoadRemote(DRAK_URL)
    if ok then
        ShowCommonCorner()
    else
        warn("[JX Loader] 黑暗欺骗脚本加载失败: " .. tostring(err))
    end
else
    local ok, err = LoadRemote(COMMON_URL)
    if not ok then
        warn("[JX Loader] 通用脚本加载失败: " .. tostring(err))
    end
end
