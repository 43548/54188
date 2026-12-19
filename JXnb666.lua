-- chooser.lua
-- 运行位置：执行器客户端控制台 / 任意 LocalScript
-- 依赖：Players、game:HttpGet、loadstring

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local URL_UNIVERSAL = "https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"
local URL_DARK      = "https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"

local function loadRemote(url, tag)
    local ok, src = pcall(game.HttpGet, game, url)
    if not ok or type(src) ~= "string" or #src == 0 then
        warn("[" .. tag .. "] fetch fail: " .. url .. " err=" .. tostring(src))
        return false
    end
    local fn, cerr = loadstring(src)
    if not fn then
        warn("[" .. tag .. "] compile fail: " .. tostring(cerr))
        return false
    end
    local ok2, rerr = pcall(fn)
    if not ok2 then
        warn("[" .. tag .. "] run fail: " .. tostring(rerr))
        return false
    end
    return true
end

local function buildChooser()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ScriptChooser"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 340, 0, 180)
    frame.Position = UDim2.new(0.5, -170, 0.5, -90)
    frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 170, 255)
    stroke.Thickness = 1.5
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 30)
    title.Position = UDim2.new(0, 12, 0, 14)
    title.BackgroundTransparency = 1
    title.Text = "选择要加载的脚本"
    title.TextColor3 = Color3.fromRGB(235, 235, 245)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.Parent = frame

    local function makeBtn(text, yPos, bg)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -32, 0, 42)
        b.Position = UDim2.new(0, 16, 0, yPos)
        b.BackgroundColor3 = bg
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.fromRGB(245, 245, 250)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 15
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end

    local btnUniversal = makeBtn("通用脚本", 56,  Color3.fromRGB(50, 110, 190))
    local btnDark      = makeBtn("黑暗欺骗", 108, Color3.fromRGB(70, 50, 120))

    btnUniversal.MouseButton1Click:Connect(function()
        gui:Destroy()
        loadRemote(URL_UNIVERSAL, "JX1")
    end)

    btnDark.MouseButton1Click:Connect(function()
        gui:Destroy()
        loadRemote(URL_DARK, "Drak")
    end)
end

buildChooser()
