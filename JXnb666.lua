-- loader.lua
-- 运行位置：执行器客户端控制台 / 任意 LocalScript（loadstring 环境）
-- 依赖：game:HttpGet、loadstring（执行器注入）、Players

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local PLACE_ID_WHITELIST = {
    -- 若大厅判定失败，把黑暗欺骗 PlaceId 数字填这里
    -- 获取: 进大厅后控制台 print(game.PlaceId)
}

local KEYWORDS = {
    "dark deception",
    "darkdeception",
    "dark_deception",
    "黑暗欺骗",
}

local DRAK_URL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"
local JX1_URL  = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"

local function nameMatches(n)
    if type(n) ~= "string" or #n == 0 then return false end
    local low = n:lower()
    for _, k in ipairs(KEYWORDS) do
        if low:find(k, 1, true) then return true end
    end
    return false
end

local function isDarkDeceive()
    for _, id in ipairs(PLACE_ID_WHITELIST) do
        if game.PlaceId == id then return true, "PlaceId=" .. tostring(id) end
    end
    if nameMatches(game.Name) then
        return true, "game.Name=" .. game.Name
    end
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId, Enum.InfoType.Game)
    end)
    if ok and info and nameMatches(info.Name) then
        return true, "Marketplace.Name=" .. info.Name
    end
    return false, "no match"
end

local function loadRemote(url)
    local ok, src = pcall(game.HttpGet, game, url)
    if not ok or type(src) ~= "string" or #src == 0 then
        warn("[loader] fetch fail: " .. url .. " err=" .. tostring(src))
        return false
    end
    local fn, cerr = loadstring(src)
    if not fn then
        warn("[loader] compile fail: " .. tostring(cerr))
        return false
    end
    local ok2, rerr = pcall(fn)
    if not ok2 then
        warn("[loader] run fail: " .. tostring(rerr))
        return false
    end
    return true
end

local function promptUniversal(callback)
    local gui = Instance.new("ScreenGui")
    gui.Name = "LoaderPrompt"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 120)
    frame.Position = UDim2.new(1, -300, 1, -140)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 170, 255)
    stroke.Thickness = 1.5
    stroke.Parent = frame

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -24, 0, 40)
    body.Position = UDim2.new(0, 12, 0, 16)
    body.BackgroundTransparency = 1
    body.Text = "是否开启通用脚本？"
    body.TextColor3 = Color3.fromRGB(230, 230, 240)
    body.Font = Enum.Font.GothamBold
    body.TextSize = 15
    body.TextXAlignment = Enum.TextXAlignment.Center
    body.Parent = frame

    local function makeBtn(text, xOff, bg, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.5, -18, 0, 34)
        b.Position = UDim2.new(0, 12 + xOff, 1, -44)
        b.BackgroundColor3 = bg
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.fromRGB(240, 240, 245)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function()
            gui:Destroy()
            cb()
        end)
        return b
    end

    makeBtn("开启", 0,   Color3.fromRGB(40, 140, 90), function() callback(true)  end)
    makeBtn("关闭", 130, Color3.fromRGB(60, 60, 75),  function() callback(false) end)
end

local hit, why = isDarkDeceive()
if hit then
    print("[loader] dark-deceive -> Drak.lua (" .. why .. ")")
    loadRemote(DRAK_URL)
    promptUniversal(function(yes)
        if yes then
            print("[loader] user confirmed -> JX1.lua")
            loadRemote(JX1_URL)
        else
            print("[loader] user declined -> skip JX1.lua")
        end
    end)
else
    print("[loader] not dark-deceive -> JX1.lua directly (" .. why .. ")")
    loadRemote(JX1_URL)
end
