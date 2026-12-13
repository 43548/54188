
local MainScriptURL = "https://raw.githubusercontent.com/43548/-/refs/heads/main/J.lua"

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local success, CoreGui = pcall(function() return game:GetService("CoreGui") end)
if not success then CoreGui = Players.LocalPlayer:WaitForChild("PlayerGui") end

local old = CoreGui:FindFirstChild("JX_WelcomeScreen")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JX_WelcomeScreen"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = CoreGui

local Overlay = Instance.new("Frame")
Overlay.Size = UDim2.new(1, 0, 1, 0)
Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Overlay.BackgroundTransparency = 1 
Overlay.BorderSizePixel = 0
Overlay.Parent = ScreenGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 480, 0, 240)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Parent = Overlay

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(60, 60, 60)
UIStroke.Thickness = 1
UIStroke.Transparency = 0.5
UIStroke.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 40)
Title.Position = UDim2.new(0, 20, 0, 15)
Title.BackgroundTransparency = 1
Title.Text = "提示"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local Content = Instance.new("TextLabel")
Content.Size = UDim2.new(1, -40, 0, 120)
Content.Position = UDim2.new(0, 20, 0, 55)
Content.BackgroundTransparency = 1
Content.Text = "欢迎使用JX脚本\n\n制作作者：无解\n完全免费，禁止倒卖🚫\n\nQ群：772490407"
Content.TextColor3 = Color3.fromRGB(200, 200, 200)
Content.Font = Enum.Font.GothamMedium
Content.TextSize = 15
Content.TextXAlignment = Enum.TextXAlignment.Left
Content.TextYAlignment = Enum.TextYAlignment.Top
Content.TextWrapped = true
Content.Parent = MainFrame

local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, -40, 0, 40)
ButtonContainer.Position = UDim2.new(0, 20, 1, -50)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.FillDirection = Enum.FillDirection.Horizontal
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
UIListLayout.Padding = UDim.new(0, 12)
UIListLayout.Parent = ButtonContainer

local CancelBtn = Instance.new("TextButton")
CancelBtn.Size = UDim2.new(0, 160, 0, 38)
CancelBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
CancelBtn.Text = "👁 取消"
CancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CancelBtn.Font = Enum.Font.GothamBold
CancelBtn.TextSize = 15
CancelBtn.AutoButtonColor = true
CancelBtn.Parent = ButtonContainer
Instance.new("UICorner", CancelBtn).CornerRadius = UDim.new(0, 8)

local ContinueBtn = Instance.new("TextButton")
ContinueBtn.Size = UDim2.new(0, 160, 0, 38)
ContinueBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ContinueBtn.Text = "➡ 继续"
ContinueBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ContinueBtn.Font = Enum.Font.GothamBold
ContinueBtn.TextSize = 15
ContinueBtn.AutoButtonColor = true
ContinueBtn.Parent = ButtonContainer
Instance.new("UICorner", ContinueBtn).CornerRadius = UDim.new(0, 8)

MainFrame.Size = UDim2.new(0, 450, 0, 220) 
TweenService:Create(Overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {BackgroundTransparency = 0.4}):Play()
TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 480, 0, 240)}):Play()

CancelBtn.MouseButton1Click:Connect(function()

    ScreenGui:Destroy()
end)

ContinueBtn.MouseButton1Click:Connect(function()
    
    local fadeOut = TweenService:Create(MainFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 400, 0, 200), BackgroundTransparency = 1})
    local fadeOverlay = TweenService:Create(Overlay, TweenInfo.new(0.2), {BackgroundTransparency = 1})
    fadeOut:Play()
    fadeOverlay:Play()
    task.wait(0.2) 
    
    ScreenGui:Destroy()
    
    local loadSuccess, err = pcall(function()
        loadstring(game:HttpGet(MainScriptURL, true))()
    end)
    if not loadSuccess then
        warn("[JX脚本加载失败] " .. tostring(err))
    end
end)
