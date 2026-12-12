-- ==========================================
-- JX脚本
-- ==========================================
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

-- 清理旧界面
if CoreGui:FindFirstChild("JX_AuthGui") then
    CoreGui.JX_AuthGui:Destroy()
end

-- 1. 创建 UI 容器 
local AuthGui = Instance.new("ScreenGui")
AuthGui.Name = "JX_AuthGui"
AuthGui.IgnoreGuiInset = true
AuthGui.DisplayOrder = 999
AuthGui.Parent = CoreGui

-- 2. 主面板 
local AuthFrame = Instance.new("Frame")
AuthFrame.Size = UDim2.new(0, 400, 0, 220)
AuthFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
AuthFrame.AnchorPoint = Vector2.new(0.5, 0.5)
AuthFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0) -- 只有这个框是纯黑
AuthFrame.BorderSizePixel = 0
AuthFrame.Parent = AuthGui

-- 稍微留一圈极暗的深灰线，不然你看不到框的边缘
local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(40, 40, 40) 
UIStroke.Thickness = 1
UIStroke.Parent = AuthFrame

-- 拖拽功能
local dragging, dragInput, dragStart, startPos
AuthFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = AuthFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
AuthFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        AuthFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- 3. 标题
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 60)
Title.BackgroundTransparency = 1
Title.Text = "JX脚本"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 24
Title.Parent = AuthFrame

-- 4. 卡密输入框 (纯黑)
local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0, 320, 0, 45)
TextBox.Position = UDim2.new(0.5, 0, 0.38, 0)
TextBox.AnchorPoint = Vector2.new(0.5, 0)
TextBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
TextBox.PlaceholderText = "请输入卡密..."
TextBox.Text = ""
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
TextBox.Font = Enum.Font.Gotham
TextBox.TextSize = 16
TextBox.BorderSizePixel = 1
TextBox.BorderColor3 = Color3.fromRGB(40, 40, 40)
TextBox.Parent = AuthFrame

-- 5. 验证按钮 
local VerifyBtn = Instance.new("TextButton")
VerifyBtn.Size = UDim2.new(0, 320, 0, 45)
VerifyBtn.Position = UDim2.new(0.5, 0, 0.7, 0)
VerifyBtn.AnchorPoint = Vector2.new(0.5, 0)
VerifyBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
VerifyBtn.Text = "验证并执行"
VerifyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
VerifyBtn.Font = Enum.Font.GothamBold
VerifyBtn.TextSize = 16
VerifyBtn.BorderSizePixel = 1
VerifyBtn.BorderColor3 = Color3.fromRGB(40, 40, 40)
VerifyBtn.Parent = AuthFrame

-- ==========================================
-- 6. 验证逻辑 
-- ==========================================
local CorrectKey = "无解JX57"
local IsVerified = false

VerifyBtn.MouseButton1Click:Connect(function()
    if TextBox.Text == CorrectKey then
        VerifyBtn.Text = "验证成功..."
        VerifyBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        task.wait(0.5)
        
        IsVerified = true
        AuthGui:Destroy()
        UserInputService.MouseIconEnabled = false 
    else
        TextBox.Text = ""
        TextBox.PlaceholderText = "卡密错误！"
        TextBox.BorderColor3 = Color3.fromRGB(255, 0, 0)
        task.wait(1.5)
        TextBox.BorderColor3 = Color3.fromRGB(40, 40, 40)
        TextBox.PlaceholderText = "请输入卡密..."
    end
end)

-- 7. 核心拦截墙
while not IsVerified do
    task.wait(0.1)
end

-- ==========================================
-- 👇👇👇 验证成功后，把你要加载的脚本放下面 👇👇👇
-- ==========================================
print("验证通过！")
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/-/refs/heads/main/J.lua"))()  
