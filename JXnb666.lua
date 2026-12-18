-- 根据游戏ID加载不同的脚本
local DD_ID = 136431686349723
local DRAK_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
local COMMON_URL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"

-- 防重入锁：防止脚本内部再次调用加载器导致无限循环
local lockKey = "__JX_LOADER_LOCK_" .. tostring(game.PlaceId)
if getgenv()[lockKey] then
    return
end
getgenv()[lockKey] = true

local function LoadRemote(url)
    local ok, src = pcall(function()
        return game:HttpGet(url .. "?t=" .. tostring(os.time()))
    end)
    if not ok or type(src) ~= "string" or src == "" then
        return false, "下载失败"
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

-- 判断是不是黑暗欺骗：大厅 ID 或之前缓存过的 GameId
local isDark = (tonumber(game.PlaceId) == DD_ID)
    or (getgenv().__JX_DD_GAMEID ~= nil and tonumber(game.GameId) == getgenv().__JX_DD_GAMEID)

if tonumber(game.PlaceId) == DD_ID then
    getgenv().__JX_DD_GAMEID = tonumber(game.GameId)
end

if isDark then
    local ok, err = LoadRemote(DRAK_URL)
    if not ok then
        warn("[JX Loader] Drak.lua 加载失败: " .. tostring(err))
        getgenv()[lockKey] = nil
        return
    end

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
        local ok2, err2 = LoadRemote(COMMON_URL)
        if not ok2 then
            warn("[JX Loader] 通用脚本加载失败: " .. tostring(err2))
        end
    end)
else
    -- 其他服务器：直接加载通用脚本，不弹窗
    local ok, err = LoadRemote(COMMON_URL)
    if not ok then
        warn("[JX Loader] 通用脚本加载失败: " .. tostring(err))
        getgenv()[lockKey] = nil
    end
end
