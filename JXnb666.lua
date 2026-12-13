--[[
    BCNK  ·  v2.2
    ---------------------------------------------------------------
    · 壁纸库：anime-14 至 anime-26（13 张 webp 过 weserv 转 png）
    · 粉字渐变前奏 + Loading 卡片
    · 手机端极限适配：超大字体、大块侧边栏按钮、大号开关与滑块
    · 窗口强制不缩太小，右上角按钮 38x38 防误触
    ---------------------------------------------------------------
]]

local Players     = game:GetService("Players")
local TweenService= game:GetService("TweenService")
local UIS         = game:GetService("UserInputService")
local RunService  = game:GetService("RunService")

local LP = Players.LocalPlayer
local CoreGui
pcall(function() CoreGui = game:GetService("CoreGui") end)

--============================================================
-- CONFIG
--============================================================
local CFG = {
    Title    = "BCNK",
    Subtitle = "Remote Loader | v2.2",
    Version  = "v2.2",

    Size     = Vector2.new(660, 480),
    Interval = 6,
    Fade     = 1.10,

    Accent   = Color3.fromRGB(154, 124, 255),
    Accent2  = Color3.fromRGB(255, 108, 190),

    WallDir  = "WallpaperHub/walls/",
    Base     = "https://raw.githubusercontent.com/qwrt124578/scripts/main/img/",
    Ext      = ".webp",
    Names    = {
        "anime-14","anime-15","anime-16","anime-17","anime-18","anime-19",
        "anime-20","anime-21","anime-22","anime-23","anime-24","anime-25",
        "anime-26",
    },
}

--============================================================
-- Util
--============================================================
local function New(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function Tween(inst, t, props, style, dir)
    local tw = TweenService:Create(inst,
        TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props)
    tw:Play()
    return tw
end

local function Round(parent, r)
    return New("UICorner", {CornerRadius = UDim.new(0, r or 8), Parent = parent})
end

local function Stroke(parent, color, thick, trans)
    return New("UIStroke", {
        Color = color or Color3.fromRGB(255,255,255),
        Thickness = thick or 1,
        Transparency = trans or 0.9,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Gradient(parent, rot, cs, ts)
    return New("UIGradient", {
        Rotation = rot or 0,
        Color = cs or ColorSequence.new(CFG.Accent, CFG.Accent2),
        Transparency = ts,
        Parent = parent,
    })
end

local function drag(handle, target)
    local st = {moved = false}
    local down, startPos, startMouse = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            down = true
            st.moved = false
            startMouse = input.Position
            startPos = target.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not down then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - startMouse
            if math.abs(d.X) + math.abs(d.Y) > 4 then st.moved = true end
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                        startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            down = false
        end
    end)
    return st
end

--============================================================
-- 壁纸本地库（转 png）
--============================================================
local Store = { items = {}, ready = false }

local function fsOK()
    return type(isfile) == "function" and type(isfolder) == "function"
       and type(writefile) == "function" and type(makefolder) == "function"
       and type(getcustomasset) == "function"
end

function Store.Sync(onStep)
    Store.items = {}
    if not fsOK() then return false end
    if not isfolder(CFG.WallDir) then
        local ok = pcall(makefolder, CFG.WallDir)
        if not ok then return false end
    end

    local total = #CFG.Names
    for i, name in ipairs(CFG.Names) do
        local file = CFG.WallDir .. name .. ".png"
        local ok = true

        if not isfile(file) then
            ok = pcall(function()
                local proxy = "https://images.weserv.nl/?url=raw.githubusercontent.com/qwrt124578/scripts/main/img/" .. name .. ".webp&output=png"
                local body = game:HttpGet(proxy)
                if type(body) ~= "string" or #body < 2048 then error("bad body") end
                if body:sub(1, 4) ~= "\137PNG" then error("not png") end
                writefile(file, body)
            end)
        end

        if ok and isfile(file) then
            local okA, url = pcall(getcustomasset, file)
            if okA and type(url) == "string" and #url > 0 then
                table.insert(Store.items, {key = name, url = url})
            end
        end

        if onStep then onStep(i, total) end
        task.wait(0.05)
    end

    Store.ready = #Store.items > 0
    return Store.ready
end

function Store.Clear()
    if type(delfile) ~= "function" or type(isfolder) ~= "function" then return end
    for _, name in ipairs(CFG.Names) do
        local file = CFG.WallDir .. name .. ".png"
        if isfile(file) then pcall(delfile, file) end
    end
    Store.items, Store.ready = {}, false
end

--============================================================
-- 壁纸引擎
--============================================================
local Wall = {layerA = nil, layerB = nil, front = nil, back = nil, last = 0, idx = 0, running = true}

function Wall.Bind(a, b)
    Wall.layerA, Wall.layerB = a, b
    Wall.front, Wall.back = b, a
end

function Wall.Pick(exclude)
    local n = #Store.items
    if n == 0 then return nil end
    if n == 1 then return 1 end
    local k = math.random(1, n)
    local guard = 0
    while (k == exclude) and guard < 32 do
        k = math.random(1, n); guard = guard + 1
    end
    return k
end

function Wall.Show(k)
    if not Wall.front or #Store.items == 0 then return end
    k = k or Wall.Pick(Wall.idx)
    if not k then return end
    Wall.idx = k
    local url = Store.items[k].url

    Wall.back.ZIndex, Wall.front.ZIndex = 3, 2
    Wall.back.Image = url
    Wall.back.ImageTransparency = 1
    Tween(Wall.back, CFG.Fade, {ImageTransparency = 0})
    Tween(Wall.front, CFG.Fade, {ImageTransparency = 1})
    Wall.front, Wall.back = Wall.back, Wall.front
end

function Wall.Loop()
    while Wall.running do
        task.wait(CFG.Interval)
        if not Wall.running then break end
        if #Store.items > 0 then Wall.Show() end
    end
end

--============================================================
-- 粉字渐变前奏
--============================================================
local function playSplash()
    local sg = New("ScreenGui", {Name = "BCNKSplash", IgnoreGuiInset = true, DisplayOrder = 9002, Parent = CoreGui or LP:WaitForChild("PlayerGui")})
    local splash = New("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 48, Text = CFG.Title,
        TextColor3 = Color3.fromRGB(255, 255, 255), TextTransparency = 0, Parent = sg,
    })
    Gradient(splash, 15, ColorSequence.new(Color3.fromRGB(255, 180, 210), Color3.fromRGB(220, 160, 255)))

    task.wait(1.5)
    Tween(splash, 0.3, {TextTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.wait(0.3)
    sg:Destroy()
end

--============================================================
-- Loading 卡片
--============================================================
local function buildLoader(imageUrl)
    local sg = New("ScreenGui", {Name = "BCNKLoader", IgnoreGuiInset = true, DisplayOrder = 9001, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
    sg.Parent = CoreGui or LP:WaitForChild("PlayerGui")

    local card = New("Frame", {
        Size = UDim2.fromOffset(460, 240), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(15, 15, 20), BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = sg,
    })
    Round(card, 14)
    Stroke(card, Color3.fromRGB(80, 80, 90), 1, 0.5)

    local cardShade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(10, 10, 15), BackgroundTransparency = 0.4,
        BorderSizePixel = 0, ZIndex = 1, Parent = card,
    })
    Round(cardShade, 14)

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 30), Position = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 2, Parent = card,
    })

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 56), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(180,180,190),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 2, Parent = card,
    })

    local status = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = "正在连接服务器...", ZIndex = 2, Parent = card,
    })

    local pct = New("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(0, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", ZIndex = 2, Parent = card,
    })

    local track = New("Frame", {
        Size = UDim2.new(1, -48, 0, 6), Position = UDim2.fromOffset(24, 150), BackgroundColor3 = Color3.fromRGB(40,40,45),
        BorderSizePixel = 0, ZIndex = 2, Parent = card,
    })
    Round(track, 3)

    local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, ZIndex = 3, Parent = track})
    Round(fill, 3)
    Gradient(fill, 0, ColorSequence.new(Color3.fromRGB(255, 180, 210), Color3.fromRGB(220, 160, 255)))

    local footer = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 180), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(150,150,160),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "正在连接 GitHub", ZIndex = 2, Parent = card,
    })

    local fitScale = 1
    do
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize
        if vp and vp.X > 0 then
            fitScale = math.min(1, (vp.X * 0.85) / 460)
        end
    end

    local cardScale = New("UIScale", {Scale = fitScale * 0.85, Parent = card})
    Tween(cardScale, 0.4, {Scale = fitScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local L = {closed = false, target = 0, value = 0}

    L.SetArt = function(url) end

    L.Set = function(p, text, text2)
        L.target = math.clamp(p, 0, 100)
        if text then status.Text = text end
        if text2 then footer.Text = text2 end
    end

    task.spawn(function()
        local last = -1
        while not L.closed do
            local dt = RunService.RenderStepped:Wait()
            L.value = L.value + (L.target - L.value) * math.min(dt * 8, 1)
            if math.abs(L.target - L.value) < 0.05 then L.value = L.target end
            fill.Size = UDim2.new(L.value / 100, 0, 1, 0)
            local n = math.floor(L.value + 0.5)
            if n ~= last then
                last = n
                pct.Text = n .. "%"
            end
        end
    end)

    L.Close = function()
        L.target = 100
        task.wait(0.4)
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("TextLabel") then Tween(d, 0.3, {TextTransparency = 1})
            elseif d:IsA("Frame") and d ~= card then Tween(d, 0.3, {BackgroundTransparency = 1})
            elseif d:IsA("UIStroke") then Tween(d, 0.3, {Transparency = 1}) end
        end
        Tween(card, 0.3, {BackgroundTransparency = 1})
        Tween(cardScale, 0.3, {Scale = 0.9})
        task.wait(0.35)
        L.closed = true
        sg:Destroy()
    end

    return L
end

--============================================================
-- 主界面
--============================================================
local UI = {}
local pages, tabs, tabOrder = {}, {}, 0

local function buildMain()
    local sg = New("ScreenGui", {Name = "BCNK", IgnoreGuiInset = true, DisplayOrder = 9000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = CoreGui or LP:WaitForChild("PlayerGui")})
    UI.Gui = sg

    local scale = New("UIScale", {Scale = 1, Parent = sg})
    UI.Scale = scale
    local baseScale, animating = 1, false

    local root = New("Frame", {
        Name = "Window", Size = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = true, Parent = sg,
    })
    Round(root, 14)
    Stroke(root, Color3.fromRGB(255,255,255), 1, 0.88)
    UI.Root = root

    local wpHolder = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = root})

    local function layer(z)
        local img = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Image = "", ZIndex = z, Parent = wpHolder,
        })
        Round(img, 14)
        return img
    end

    local a, b = layer(2), layer(3)
    Wall.Bind(a, b)

    local shade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 4, Parent = wpHolder,
    }, {New("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.4)})})})
    Round(shade, 14)

    local bar = New("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 10, Parent = root})

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 24), Position = UDim2.fromOffset(20, 12), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 16), Position = UDim2.fromOffset(20, 36), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = Color3.fromRGB(220,220,235), TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    local handle = New("TextButton", {Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = bar})
    drag(handle, root)

    local function winBtn(text, x, cb)
        local btn = New("TextButton", {
            Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, x, 0, 10), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.85,
            AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Color3.fromRGB(255,255,255), ZIndex = 12, Parent = bar,
        })
        Round(btn, 10)
        Stroke(btn, Color3.fromRGB(255,255,255), 1, 0.7)
        btn.MouseEnter:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.6}) end)
        btn.MouseLeave:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.85}) end)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 55), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.8, ZIndex = 10, Parent = root,
    })

    local sidebar = New("ScrollingFrame", {
        Size = UDim2.new(0, 160, 1, -76), Position = UDim2.fromOffset(16, 66),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10, Parent = root,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = CFG.Accent, ScrollBarImageTransparency = 0.35,
    }, {New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10)})})

    local content = New("Frame", {
        Size = UDim2.new(1, -192, 1, -76), Position = UDim2.fromOffset(176, 66), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 10, Parent = root,
    })

    function UI.Page(name)
        tabOrder = tabOrder + 1
        local page = New("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(255,255,255), ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 10, Parent = content,
        }, {New("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)})})

        local tab = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.6, AutoButtonColor = false,
            Text = "", LayoutOrder = tabOrder, ZIndex = 11, Parent = sidebar,
        })
        Round(tab, 10)
        Stroke(tab, Color3.fromRGB(255,255,255), 1, 0.9)

        -- 文字单独用 TextLabel 定位，避免和紫色指示条/滚动条挤在一起
        local tabText = New("TextLabel", {
            Name = "TabText", Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(200,200,215),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = name, ZIndex = 12, Parent = tab,
        })

        local mark = New("Frame", {
            Size = UDim2.new(0, 4, 0, 20), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = CFG.Accent, Visible = false, ZIndex = 13, Parent = tab,
        })
        Round(mark, 2)

        local function select()
            for _, p in pairs(pages) do p.Visible = false end
            for _, t in pairs(tabs) do
                Tween(t, 0.12, {BackgroundTransparency = 0.6})
                local lbl = t:FindFirstChild("TabText")
                if lbl then lbl.TextColor3 = Color3.fromRGB(200,200,21Dir)
        if not ok then return false end
    end

    local total = #CFG.Names
    for i, name in ipairs(CFG.Names) do
        local file = CFG.WallDir .. name .. ".png"
        local ok = true

        if not isfile(file) then
            ok = pcall(function()
                local proxy = "https://images.weserv.nl/?url=raw.githubusercontent.com/qwrt124578/scripts/main/img/" .. name .. ".webp&output=png"
                local body = game:HttpGet(proxy)
                if type(body) ~= "string" or #body < 2048 then error("bad body") end
                if body:sub(1, 4) ~= "\137PNG" then error("not png") end
                writefile(file, body)
            end)
        end

        if ok and isfile(file) then
            local okA, url = pcall(getcustomasset, file)
            if okA and type(url) == "string" and #url > 0 then
                table.insert(Store.items, {key = name, url = url})
            end
        end

        if onStep then onStep(i, total) end
        task.wait(0.05)
    end

    Store.ready = #Store.items > 0
    return Store.ready
end

function Store.Clear()
    if type(delfile) ~= "function" or type(isfolder) ~= "function" then return end
    for _, name in ipairs(CFG.Names) do
        local file = CFG.WallDir .. name .. ".png"
        if isfile(file) then pcall(delfile, file) end
    end
    Store.items, Store.ready = {}, false
end

--============================================================
-- 壁纸引擎
--============================================================
local Wall = {layerA = nil, layerB = nil, front = nil, back = nil, last = 0, idx = 0, running = true}

function Wall.Bind(a, b)
    Wall.layerA, Wall.layerB = a, b
    Wall.front, Wall.back = b, a
end

function Wall.Pick(exclude)
    local n = #Store.items
    if n == 0 then return nil end
    if n == 1 then return 1 end
    local k = math.random(1, n)
    local guard = 0
    while (k == exclude) and guard < 32 do
        k = math.random(1, n); guard = guard + 1
    end
    return k
end

function Wall.Show(k)
    if not Wall.front or #Store.items == 0 then return end
    k = k or Wall.Pick(Wall.idx)
    if not k then return end
    Wall.idx = k
    local url = Store.items[k].url

    Wall.back.ZIndex, Wall.front.ZIndex = 3, 2
    Wall.back.Image = url
    Wall.back.ImageTransparency = 1
    Tween(Wall.back, CFG.Fade, {ImageTransparency = 0})
    Tween(Wall.front, CFG.Fade, {ImageTransparency = 1})
    Wall.front, Wall.back = Wall.back, Wall.front
end

function Wall.Loop()
    while Wall.running do
        task.wait(CFG.Interval)
        if not Wall.running then break end
        if #Store.items > 0 then Wall.Show() end
    end
end

--============================================================
-- 粉字渐变前奏
--============================================================
local function playSplash()
    local sg = New("ScreenGui", {Name = "BCNKSplash", IgnoreGuiInset = true, DisplayOrder = 9002, Parent = CoreGui or LP:WaitForChild("PlayerGui")})
    local splash = New("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 48, Text = CFG.Title,
        TextColor3 = Color3.fromRGB(255, 255, 255), TextTransparency = 0, Parent = sg,
    })
    Gradient(splash, 15, ColorSequence.new(Color3.fromRGB(255, 180, 210), Color3.fromRGB(220, 160, 255)))

    task.wait(1.5)
    Tween(splash, 0.3, {TextTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.wait(0.3)
    sg:Destroy()
end

--============================================================
-- Loading 卡片
--============================================================
local function buildLoader(imageUrl)
    local sg = New("ScreenGui", {Name = "BCNKLoader", IgnoreGuiInset = true, DisplayOrder = 9001, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
    sg.Parent = CoreGui or LP:WaitForChild("PlayerGui")

    local card = New("Frame", {
        Size = UDim2.fromOffset(460, 240), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(15, 15, 20), BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = sg,
    })
    Round(card, 14)
    Stroke(card, Color3.fromRGB(80, 80, 90), 1, 0.5)

    local cardShade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(10, 10, 15), BackgroundTransparency = 0.4,
        BorderSizePixel = 0, ZIndex = 1, Parent = card,
    })
    Round(cardShade, 14)

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 30), Position = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 2, Parent = card,
    })

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 56), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(180,180,190),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 2, Parent = card,
    })

    local status = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = "正在连接服务器...", ZIndex = 2, Parent = card,
    })

    local pct = New("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(0, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", ZIndex = 2, Parent = card,
    })

    local track = New("Frame", {
        Size = UDim2.new(1, -48, 0, 6), Position = UDim2.fromOffset(24, 150), BackgroundColor3 = Color3.fromRGB(40,40,45),
        BorderSizePixel = 0, ZIndex = 2, Parent = card,
    })
    Round(track, 3)

    local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, ZIndex = 3, Parent = track})
    Round(fill, 3)
    Gradient(fill, 0, ColorSequence.new(Color3.fromRGB(255, 180, 210), Color3.fromRGB(220, 160, 255)))

    local footer = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 180), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(150,150,160),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "正在连接 GitHub", ZIndex = 2, Parent = card,
    })

    local fitScale = 1
    do
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize
        if vp and vp.X > 0 then
            fitScale = math.min(1, (vp.X * 0.85) / 460)
        end
    end

    local cardScale = New("UIScale", {Scale = fitScale * 0.85, Parent = card})
    Tween(cardScale, 0.4, {Scale = fitScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local L = {closed = false, target = 0, value = 0}

    L.SetArt = function(url) end

    L.Set = function(p, text, text2)
        L.target = math.clamp(p, 0, 100)
        if text then status.Text = text end
        if text2 then footer.Text = text2 end
    end

    task.spawn(function()
        local last = -1
        while not L.closed do
            local dt = RunService.RenderStepped:Wait()
            L.value = L.value + (L.target - L.value) * math.min(dt * 8, 1)
            if math.abs(L.target - L.value) < 0.05 then L.value = L.target end
            fill.Size = UDim2.new(L.value / 100, 0, 1, 0)
            local n = math.floor(L.value + 0.5)
            if n ~= last then
                last = n
                pct.Text = n .. "%"
            end
        end
    end)

    L.Close = function()
        L.target = 100
        task.wait(0.4)
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("TextLabel") then Tween(d, 0.3, {TextTransparency = 1})
            elseif d:IsA("Frame") and d ~= card then Tween(d, 0.3, {BackgroundTransparency = 1})
            elseif d:IsA("UIStroke") then Tween(d, 0.3, {Transparency = 1}) end
        end
        Tween(card, 0.3, {BackgroundTransparency = 1})
        Tween(cardScale, 0.3, {Scale = 0.9})
        task.wait(0.35)
        L.closed = true
        sg:Destroy()
    end

    return L
end

--============================================================
-- 主界面
--============================================================el = 0, ZIndex = 1, Parent = card,
    })
    Round(cardShade, 14)

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 30), Position = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 2, Parent = card,
    })

    New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 56), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.fromRGB(180,180,190),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 2, Parent = card,
    })

    local status = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = "正在连接服务器...", ZIndex = 2, Parent = card,
    })

    local pct = New("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(0, 120), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
        TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", ZIndex = 2, Parent = card,
    })

    local track = New("Frame", {
        Size = UDim2.new(1, -48, 0, 6), Position = UDim2.fromOffset(24, 150), BackgroundColor3 = Color3.fromRGB(40,40,45),
        BorderSizePixel = 0, ZIndex = 2, Parent = card,
    })
    Round(track, 3)

    local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, ZIndex = 3, Parent = track})
    Round(fill, 3)
    Gradient(fill, 0, ColorSequence.new(Color3.fromRGB(255, 180, 210), Color3.fromRGB(220, 160, 255)))

    local footer = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 20), Position = UDim2.fromOffset(24, 180), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(150,150,160),
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "正在连接 GitHub", ZIndex = 2, Parent = card,
    })

    local fitScale = 1
    do
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize
        if vp and vp.X > 0 then
            fitScale = math.min(1, (vp.X * 0.85) / 460)
        end
    end

    local cardScale = New("UIScale", {Scale = fitScale * 0.85, Parent = card})
    Tween(cardScale, 0.4, {Scale = fitScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local L = {closed = false, target = 0, value = 0}

    L.SetArt = function(url) end

    L.Set = function(p, text, text2)
        L.target = math.clamp(p, 0, 100)
        if text then status.Text = text end
        if text2 then footer.Text = text2 end
    end

    task.spawn(function()
        local last = -1
        while not L.closed do
            local dt = RunService.RenderStepped:Wait()
            L.value = L.value + (L.target - L.value) * math.min(dt * 8, 1)
            if math.abs(L.target - L.value) < 0.05 then L.value = L.target end
            fill.Size = UDim2.new(L.value / 100, 0, 1, 0)
            local n = math.floor(L.value + 0.5)
            if n ~= last then
                last = n
                pct.Text = n .. "%"
            end
        end
    end)

    L.Close = function()
        L.target = 100
        task.wait(0.4)
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("TextLabel") then Tween(d, 0.3, {TextTransparency = 1})
            elseif d:IsA("Frame") and d ~= card then Tween(d, 0.3, {BackgroundTransparency = 1})
            elseif d:IsA("UIStroke") then Tween(d, 0.3, {Transparency = 1}) end
        end
        Tween(card, 0.3, {BackgroundTransparency = 1})
        Tween(cardScale, 0.3, {Scale = 0.9})
        task.wait(0.35)
        L.closed = true
        sg:Destroy()
    end

    return L
end

--============================================================
-- 主界面
--============================================================
local UI = {}
local pages, tabs, tabOrder = {}, {}, 0

local function buildMain()
    local sg = New("ScreenGui", {Name = "BCNK", IgnoreGuiInset = true, DisplayOrder = 9000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = CoreGui or LP:WaitForChild("PlayerGui")})
    UI.Gui = sg

    local scale = New("UIScale", {Scale = 1, Parent = sg})
    UI.Scale = scale
    local baseScale, animating = 1, false

    local root = New("Frame", {
        Name = "Window", Size = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = true, Parent = sg,
    })
    Round(root, 14)
    Stroke(root, Color3.fromRGB(255,255,255), 1, 0.88)
    UI.Root = root

    local wpHolder = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = root})

    local function layer(z)
        local img = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Image = "", ZIndex = z, Parent = wpHolder,
        })
        Round(img, 14)
        return img
    end

    local a, b = layer(2), layer(3)
    Wall.Bind(a, b)

    local shade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 4, Parent = wpHolder,
    }, {New("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.4)})})})
    Round(shade, 14)

    local bar = New("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 10, Parent = root})

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 24), Position = UDim2.fromOffset(20, 12), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 16), Position = UDim2.fromOffset(20, 36), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = Color3.fromRGB(220,220,235), TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    local handle = New("TextButton", {Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = bar})
    drag(handle, root)

    local function winBtn(text, x, cb)
        local btn = New("TextButton", {
            Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, x, 0, 10), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.85,
            AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Color3.fromRGB(255,255,255), ZIndex = 12, Parent = bar,
        })
        Round(btn, 10)
        Stroke(btn, Color3.fromRGB(255,255,255), 1, 0.7)
        btn.MouseEnter:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.6}) end)
        btn.MouseLeave:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.85}) end)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 55), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.8, ZIndex = 10, Parent = root,
    })

    local sidebar = New("ScrollingFrame", {
        Size = UDim2.new(0, 160, 1, -76), Position = UDim2.fromOffset(16, 66),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10, Parent = root,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = CFG.Accent, ScrollBarImageTransparency = 0.35,
    }, {New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10)})})

    local content = New("Frame", {
        Size = UDim2.new(1, -192, 1, -76), Position = UDim2.fromOffset(176, 66), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 10, Parent = root,
    })

    function UI.Page(name)
        tabOrder = tabOrder + 1
        local page = New("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(255,255,255), ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 10, Parent = content,
        }, {New("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)})})

        local tab = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.6, AutoButtonColor = false,
            Text = "", LayoutOrder = tabOrder, ZIndex = 11, Parent = sidebar,
        })
        Round(tab, 10)
        Stroke(tab, Color3.fromRGB(255,255,255), 1, 0.9)

        -- 文字单独用 TextLabel 定位，避免和紫色指示条/滚动条挤在一起
        local tabText = New("TextLabel", {
            Name = "TabText", Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(200,200,215),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = name, ZIndex = 12, Parent = tab,
        })

        local mark = New("Frame", {
            Size = UDim2.new(0, 4, 0, 20), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = CFG.Accent, Visible = false, ZIndex = 13, Parent = tab,
        })
        Round(mark, 2)

        local function select()
            for _, p in pairs(pages) do p.Visible = false end
            for _, t in pairs(tabs) do
                Tween(t, 0.12, {BackgroundTransparency = 0.6})
                local lbl = t:FindFirstChild("TabText")
                if lbl then lbl.TextColor3 = Color3.fromRGB(200,200,215) end
                local m = t:FindFirstChild("Mark")
                if m then m.Visible = false end
            end
            page.Visible = true
            tabText.TextColor3 = Color3.fromRGB(255,255,255)
            Tween(tab, 0.12, {BackgroundTransparency = 0.2})
            mark.Visible = true
            UI.CurrentTab = name
        end

        mark.Name = "Mark"
        tab.MouseButton1Click:Connect(select)
        tab.MouseEnter:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.4}) end)
        tab.MouseLeave:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.6}) end)

        pages[name], tabs[name] = page, tab
        if not UI.CurrentTab then select() end
        return page
    end

    local seq = 0
    local function nextOrder()
        seq = seq + 1
        return seq
    end
    local function getPage(p)
        if type(p) == "string" then return pages[p] end
        return p
    end

    function UI.Section(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
            TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text), LayoutOrder = nextOrder(), Parent = getPage(page),
            TextStrokeTransparency = 0.5
        })
    end

    local ROW_BG = Color3.fromRGB(25,25,30)

    local function rowBase(page, h)
        local row = New("Frame", {Size = UDim2.new(1, 0, 0, h or 50), BackgroundColor3 = ROW_BG, BackgroundTransparency = 0.1, BorderSizePixel = 0, LayoutOrder = nextOrder(), Parent = getPage(page)})
        Round(row, 12)
        Stroke(row, Color3.fromRGB(255,255,255), 1, 0.85)
        return row
    end

    function UI.Label(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 15, TextColor3 = Color3.fromRGB(230,230,240),
            TextXAlignment = Enum.TextXAlignment.Left, Text = text, LayoutOrder = nextOrder(), Parent = getPage(page), TextStrokeTransparency = 0.5
        })
    end

    function UI.Button(page, opts)
        local row = rowBase(page, 50)
        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Button", Parent = row,
        })
        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})
        hit.MouseEnter:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.3}) end)
        hit.MouseLeave:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.1}) end)
        hit.MouseButton1Click:Connect(function()
            Tween(row, 0.06, {BackgroundTransparency = 0.5})
            task.delay(0.07, function() Tween(row, 0.14, {BackgroundTransparency = 0.1}) end)
            if opts.Callback then task.spawn(opts.Callback) end
        end)
        return {Row = row, Label = label}
    end

    function UI.Toggle(page, opts)
        local state = opts.Default and true or false
        local row = rowBase(page, 50)

        New("TextLabel", {
            Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Toggle", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -64, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Color3.fromRGB(60,60,70), BorderSizePixel = 0, Parent = row,
        })
        Round(track, 13)

        local fillT = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, BorderSizePixel = 0, Parent = track})
        Round(fillT, 13)
        Gradient(fillT, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local knob = New("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, Parent = track})
        Round(knob, 11)

        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})

        local function render(anim)
            local pos = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
            local fs  = state and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 1)
            if anim then
                Tween(knob, 0.16, {Position = pos})
                Tween(fillT, 0.16, {Size = fs})
            else
                knob.Position = pos
                fillT.Size = fs
            end
        end
        render(false)

        hit.MouseButton1Click:Connect(function()
            state = not state
            render(true)
            if opts.Callback then task.spawn(opts.Callback, state) end
        end)

        local api = {}
        function api.Set(v) state = v and true or false; render(true) end
        function api.Get() return state end
        return api
    end

    function UI.Slider(page, opts)
        local min, max = opts.Min or 0, opts.Max or 100
        local value = math.clamp(opts.Default or min, min, max)
        local row = rowBase(page, 62)

        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(20, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Slider", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.new(1, -40, 0, 8), Position = UDim2.fromOffset(20, 42), BackgroundColor3 = Color3.fromRGB(60,60,70), Parent = row,
        })
        Round(track, 4)

        local fillS = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, Parent = track})
        Round(fillS, 4)
        Gradient(fillS, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local function apply(v, fire)
            value = math.clamp(v, min, max)
            local a = (value - min) / math.max(max - min, 1e-6)
            fillS.Size = UDim2.fromScale(a, 1)
            label.Text = string.format("%s  [ %s%s ]", opts.Text or "Slider", tostring(math.floor(value * 100 + 0.5) / 100), opts.Suffix or "")
            if fire and opts.Callback then task.spawn(opts.Callback, value) end
        end
        apply(value, false)

        local hit = New("TextButton", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Text = "", Parent = row})

        local function fromX(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + rel * (max - min), true)
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then fromX(input.Position.X) end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)

        local api = {}
        function api.Set(v) apply(v, false) end
        function api.Get() return value end
        return api
    end

    -- 顶部胶囊（收起后的迷你条）
    local pill = New("Frame", {
        Name = "MiniBar", Size = UDim2.fromOffset(196, 34), Position = UDim2.new(0.5, -98, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.06, Visible = false, Parent = sg,
    })
    Round(pill, 17)

    local pillDot = New("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(16, 13),
        BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = pill,
    })
    Round(pillDot, 4)

    local pillText = New("TextLabel", {
        Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(32, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, Parent = pill,
    })

    local pillTime = NeUI.Gui = sg

    local scale = New("UIScale", {Scale = 1, Parent = sg})
    UI.Scale = scale
    local baseScale, animating = 1, false

    local root = New("Frame", {
        Name = "Window", Size = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.08, BorderSizePixel = 0, ClipsDescendants = true, Parent = sg,
    })
    Round(root, 14)
    Stroke(root, Color3.fromRGB(255,255,255), 1, 0.88)
    UI.Root = root

    local wpHolder = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = root})

    local function layer(z)
        local img = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Image = "", ZIndex = z, Parent = wpHolder,
        })
        Round(img, 14)
        return img
    end

    local a, b = layer(2), layer(3)
    Wall.Bind(a, b)

    local shade = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 4, Parent = wpHolder,
    }, {New("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.4)})})})
    Round(shade, 14)

    local bar = New("Frame", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 10, Parent = root})

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 24), Position = UDim2.fromOffset(20, 12), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    New("TextLabel", {
        Size = UDim2.new(1, -160, 0, 16), Position = UDim2.fromOffset(20, 36), BackgroundTransparency = 1,
        Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = Color3.fromRGB(220,220,235), TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Subtitle, ZIndex = 11, Parent = bar,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.fromRGB(0,0,0)
    })

    local handle = New("TextButton", {Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = bar})
    drag(handle, root)

    local function winBtn(text, x, cb)
        local btn = New("TextButton", {
            Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, x, 0, 10), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.85,
            AutoButtonColor = false, Text = text, Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = Color3.fromRGB(255,255,255), ZIndex = 12, Parent = bar,
        })
        Round(btn, 10)
        Stroke(btn, Color3.fromRGB(255,255,255), 1, 0.7)
        btn.MouseEnter:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.6}) end)
        btn.MouseLeave:Connect(function() Tween(btn, 0.12, {BackgroundTransparency = 0.85}) end)
        btn.MouseButton1Click:Connect(cb)
        return btn
    end

    New("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 55), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.8, ZIndex = 10, Parent = root,
    })

    local sidebar = New("ScrollingFrame", {
        Size = UDim2.new(0, 160, 1, -76), Position = UDim2.fromOffset(16, 66),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10, Parent = root,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
        ScrollBarImageColor3 = CFG.Accent, ScrollBarImageTransparency = 0.35,
    }, {New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10)})})

    local content = New("Frame", {
        Size = UDim2.new(1, -192, 1, -76), Position = UDim2.fromOffset(176, 66), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 10, Parent = root,
    })

    function UI.Page(name)
        tabOrder = tabOrder + 1
        local page = New("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(255,255,255), ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 10, Parent = content,
        }, {New("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)})})

        local tab = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.6, AutoButtonColor = false,
            Text = "", LayoutOrder = tabOrder, ZIndex = 11, Parent = sidebar,
        })
        Round(tab, 10)
        Stroke(tab, Color3.fromRGB(255,255,255), 1, 0.9)

        -- 文字单独用 TextLabel 定位，避免和紫色指示条/滚动条挤在一起
        local tabText = New("TextLabel", {
            Name = "TabText", Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(200,200,215),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = name, ZIndex = 12, Parent = tab,
        })

        local mark = New("Frame", {
            Size = UDim2.new(0, 4, 0, 20), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = CFG.Accent, Visible = false, ZIndex = 13, Parent = tab,
        })
        Round(mark, 2)

        local function select()
            for _, p in pairs(pages) do p.Visible = false end
            for _, t in pairs(tabs) do
                Tween(t, 0.12, {BackgroundTransparency = 0.6})
                local lbl = t:FindFirstChild("TabText")
                if lbl then lbl.TextColor3 = Color3.fromRGB(200,200,215) end
                local m = t:FindFirstChild("Mark")
                if m then m.Visible = false end
            end
            page.Visible = true
            tabText.TextColor3 = Color3.fromRGB(255,255,255)
            Tween(tab, 0.12, {BackgroundTransparency = 0.2})
            mark.Visible = true
            UI.CurrentTab = name
        end

        mark.Name = "Mark"
        tab.MouseButton1Click:Connect(select)
        tab.MouseEnter:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.4}) end)
        tab.MouseLeave:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.6}) end)

        pages[name], tabs[name] = page, tab
        if not UI.CurrentTab then select() end
        return page
    end

    local seq = 0
    local function nextOrder()
        seq = seq + 1
        return seq
    end
    local function getPage(p)
        if type(p) == "string" then return pages[p] end
        return p
    end

    function UI.Section(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
            TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text), LayoutOrder = nextOrder(), Parent = getPage(page),
            TextStrokeTransparency = 0.5
        })
    end

    local ROW_BG = Color3.fromRGB(25,25,30)

    local function rowBase(page, h)
        local row = New("Frame", {Size = UDim2.new(1, 0, 0, h or 50), BackgroundColor3 = ROW_BG, BackgroundTransparency = 0.1, BorderSizePixel = 0, LayoutOrder = nextOrder(), Parent = getPage(page)})
        Round(row, 12)
        Stroke(row, Color3.fromRGB(255,255,255), 1, 0.85)
        return row
    end

    function UI.Label(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 15, TextColor3 = Color3.fromRGB(230,230,240),
            TextXAlignment = Enum.TextXAlignment.Left, Text = text, LayoutOrder = nextOrder(), Parent = getPage(page), TextStrokeTransparency = 0.5
        })
    end

    function UI.Button(page, opts)
        local row = rowBase(page, 50)
        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Button", Parent = row,
        })
        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})
        hit.MouseEnter:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.3}) end)
        hit.MouseLeave:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.1}) end)
        hit.MouseButton1Click:Connect(function()
            Tween(row, 0.06, {BackgroundTransparency = 0.5})
            task.delay(0.07, function() Tween(row, 0.14, {BackgroundTransparency = 0.1}) end)
            if opts.Callback then task.spawn(opts.Callback) end
        end)
        return {Row = row, Label = label}
    end

    function UI.Toggle(page, opts)
        local state = opts.Default and true or false
        local row = rowBase(page, 50)

        New("TextLabel", {
            Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Toggle", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -64, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Color3.fromRGB(60,60,70), BorderSizePixel = 0, Parent = row,
        })
        Round(track, 13)

        local fillT = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, BorderSizePixel = 0, Parent = track})
        Round(fillT, 13)
        Gradient(fillT, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local knob = New("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, Parent = track})
        Round(knob, 11)

        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})

        local function render(anim)
            local pos = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
            local fs  = state and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 1)
            if anim then
                Tween(knob, 0.16, {Position = pos})
                Tween(fillT, 0.16, {Size = fs})
            else
                knob.Position = pos
                fillT.Size = fs
            end
        end
        render(false)

        hit.MouseButton1Click:Connect(function()
            state = not state
            render(true)
            if opts.Callback then task.spawn(opts.Callback, state) end
        end)

        local api = {}
        function api.Set(v) state = v and true or false; render(true) end
        function api.Get() return state end
        return api
    end

    function UI.Slider(page, opts)
        local min, max = opts.Min or 0, opts.Max or 100
        local value = math.clamp(opts.Default or min, min, max)
        local row = rowBase(page, 62)

        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(20, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Slider", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.new(1, -40, 0, 8), Position = UDim2.fromOffset(20, 42), BackgroundColor3 = Color3.fromRGB(60,60,70), Parent = row,
        })
        Round(track, 4)

        local fillS = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, Parent = track})
        Round(fillS, 4)
        Gradient(fillS, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local function apply(v, fire)
            value = math.clamp(v, min, max)
            local a = (value - min) / math.max(max - min, 1e-6)
            fillS.Size = UDim2.fromScale(a, 1)
            label.Text = string.format("%s  [ %s%s ]", opts.Text or "Slider", tostring(math.floor(value * 100 + 0.5) / 100), opts.Suffix or "")
            if fire and opts.Callback then task.spawn(opts.Callback, value) end
        end
        apply(value, false)

        local hit = New("TextButton", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Text = "", Parent = row})

        local function fromX(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + rel * (max - min), true)
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then fromX(input.Position.X) end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)

        local api = {}
        function api.Set(v) apply(v, false) end
        function api.Get() return value end
        return api
    end

    -- 顶部胶囊（收起后的迷你条）
    local pill = New("Frame", {
        Name = "MiniBar", Size = UDim2.fromOffset(196, 34), Position = UDim2.new(0.5, -98, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.06, Visible = false, Parent = sg,
    })
    Round(pill, 17)

    local pillDot = New("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(16, 13),
        BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = pill,
    })
    Round(pillDot, 4)

    local pillText = New("TextLabel", {
        Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(32, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, Parent = pill,
    })

    local pillTime = New("TextLabel", {
        Size = UDim2.fromOffset(44, 20), Position = UDim2.fromOffset(140, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(160, 160, 175),
        TextXAlignment = Enum.TextXAlignment.Right, Text = os.date("%H:%M"), Parent = pill,
    })

    task.spawn(function()
        while pill.Parent do
            pillTime.Text = os.date("%H:%M")
            task.wait(1)
        end
    end)

    local pillHit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = pill})

    local minimized, maximized = false, false

    local function applyMin(v)
        minimized = v
        animating = true
        if v then
            Tween(root, 0.18, {BackgroundTransparency = 1})
            Tween(scale, 0.20, {Scale = baseScale * 0.5}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.20, function()
                if not minimized then return end
                root.Visible = false
                scale.Scale = baseScale
                animating = false
                pill.Visible = true
                pill.BackgroundTransparency = 1
                Tween(pill, 0.18, {BackgroundTransparency = 0.06})
            end)
        else
            pill.Visible = false
            root.Visible = true
            root.BackgroundTransparency = 1
            scale.Scale = math.max(baseScale * 0.5, 0.1)
            Tween(scale, 0.26, {Scale = baseScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(root, 0.22, {BackgroundTransparency = 0.08})
            task.delay(0.28, function() animating = false end)
        end
    end

    local pillDrag = drag(pillHit, pill)
    pillHit.MouseButton1Click:Connect(function()
        if pillDrag.moved then return end
        applyMin(false)
    end)

    local function applyMax()
        maximized = not maximized
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local target
        if maximized then
            target = UDim2.fromOffset(math.floor(vp.X * 0.86), math.floor(vp.Y * 0.82))
        else
            target = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y)
        end
        Tween(root, 0.24, {Size = target}, Enum.EasingStyle.Quint)
    end

    winBtn("-", -116, function() applyMin(true) end)
    winBtn("□", -78, applyMax)
    winBtn("×", -40, function()
        Wall.running = false
        Tween(root, 0.16, {BackgroundTransparency = 1})
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ImageLabel") then Tween(d, 0.14, {ImageTransparency = 1}) end
        end
        task.delay(0.18, function() sg:Destroy() end)
    end)

    local toastHolder = New("Frame", {
        Size = UDim2.new(0, 260, 1, -140), Position = UDim2.new(1, -16, 0, 70), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, ZIndex = 30, Parent = sg,
    }, {New("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder})})

    local tOrder = 0
    function UI.Notify(title, text, dur)
        tOrder = tOrder + 1
        local card = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Color3.fromRGB(18,18,22), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = tOrder, ZIndex = 31, Parent = toastHolder})
        Round(card, 10)
        Stroke(card, CFG.Accent, 1, 0.55)
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = title or "Notice", Parent = card})
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 24), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(195,195,210), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Text = text or "", Parent = card})
        Tween(card, 0.2, {BackgroundTransparency = 0.1})
        task.delay(dur or 3, function()
            Tween(card, 0.2, {BackgroundTransparency = 1})
            task.delay(0.25, function() card:Destroy() end)
        end)
    end

    local function fit()
        local cam = workspace.CurrentCamera
        if not cam then return end
      page = New("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(255,255,255), ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 10, Parent = content,
        }, {New("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}), New("UIPadding", {PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)})})

        local tab = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(20,20,24), BackgroundTransparency = 0.6, AutoButtonColor = false,
            Text = "", LayoutOrder = tabOrder, ZIndex = 11, Parent = sidebar,
        })
        Round(tab, 10)
        Stroke(tab, Color3.fromRGB(255,255,255), 1, 0.9)

        -- 文字单独用 TextLabel 定位，避免和紫色指示条/滚动条挤在一起
        local tabText = New("TextLabel", {
            Name = "TabText", Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(200,200,215),
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = name, ZIndex = 12, Parent = tab,
        })

        local mark = New("Frame", {
            Size = UDim2.new(0, 4, 0, 20), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = CFG.Accent, Visible = false, ZIndex = 13, Parent = tab,
        })
        Round(mark, 2)

        local function select()
            for _, p in pairs(pages) do p.Visible = false end
            for _, t in pairs(tabs) do
                Tween(t, 0.12, {BackgroundTransparency = 0.6})
                local lbl = t:FindFirstChild("TabText")
                if lbl then lbl.TextColor3 = Color3.fromRGB(200,200,215) end
                local m = t:FindFirstChild("Mark")
                if m then m.Visible = false end
            end
            page.Visible = true
            tabText.TextColor3 = Color3.fromRGB(255,255,255)
            Tween(tab, 0.12, {BackgroundTransparency = 0.2})
            mark.Visible = true
            UI.CurrentTab = name
        end

        mark.Name = "Mark"
        tab.MouseButton1Click:Connect(select)
        tab.MouseEnter:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.4}) end)
        tab.MouseLeave:Connect(function() if page.Visible then return end Tween(tab, 0.12, {BackgroundTransparency = 0.6}) end)

        pages[name], tabs[name] = page, tab
        if not UI.CurrentTab then select() end
        return page
    end

    local seq = 0
    local function nextOrder()
        seq = seq + 1
        return seq
    end
    local function getPage(p)
        if type(p) == "string" then return pages[p] end
        return p
    end

    function UI.Section(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255,255,255),
            TextTransparency = 0.1, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text), LayoutOrder = nextOrder(), Parent = getPage(page),
            TextStrokeTransparency = 0.5
        })
    end

    local ROW_BG = Color3.fromRGB(25,25,30)

    local function rowBase(page, h)
        local row = New("Frame", {Size = UDim2.new(1, 0, 0, h or 50), BackgroundColor3 = ROW_BG, BackgroundTransparency = 0.1, BorderSizePixel = 0, LayoutOrder = nextOrder(), Parent = getPage(page)})
        Round(row, 12)
        Stroke(row, Color3.fromRGB(255,255,255), 1, 0.85)
        return row
    end

    function UI.Label(page, text)
        return New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 15, TextColor3 = Color3.fromRGB(230,230,240),
            TextXAlignment = Enum.TextXAlignment.Left, Text = text, LayoutOrder = nextOrder(), Parent = getPage(page), TextStrokeTransparency = 0.5
        })
    end

    function UI.Button(page, opts)
        local row = rowBase(page, 50)
        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Button", Parent = row,
        })
        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})
        hit.MouseEnter:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.3}) end)
        hit.MouseLeave:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.1}) end)
        hit.MouseButton1Click:Connect(function()
            Tween(row, 0.06, {BackgroundTransparency = 0.5})
            task.delay(0.07, function() Tween(row, 0.14, {BackgroundTransparency = 0.1}) end)
            if opts.Callback then task.spawn(opts.Callback) end
        end)
        return {Row = row, Label = label}
    end

    function UI.Toggle(page, opts)
        local state = opts.Default and true or false
        local row = rowBase(page, 50)

        New("TextLabel", {
            Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Toggle", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -64, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Color3.fromRGB(60,60,70), BorderSizePixel = 0, Parent = row,
        })
        Round(track, 13)

        local fillT = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, BorderSizePixel = 0, Parent = track})
        Round(fillT, 13)
        Gradient(fillT, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local knob = New("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, Parent = track})
        Round(knob, 11)

        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})

        local function render(anim)
            local pos = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
            local fs  = state and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 1)
            if anim then
                Tween(knob, 0.16, {Position = pos})
                Tween(fillT, 0.16, {Size = fs})
            else
                knob.Position = pos
                fillT.Size = fs
            end
        end
        render(false)

        hit.MouseButton1Click:Connect(function()
            state = not state
            render(true)
            if opts.Callback then task.spawn(opts.Callback, state) end
        end)

        local api = {}
        function api.Set(v) state = v and true or false; render(true) end
        function api.Get() return state end
        return api
    end

    function UI.Slider(page, opts)
        local min, max = opts.Min or 0, opts.Max or 100
        local value = math.clamp(opts.Default or min, min, max)
        local row = rowBase(page, 62)

        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(20, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Slider", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.new(1, -40, 0, 8), Position = UDim2.fromOffset(20, 42), BackgroundColor3 = Color3.fromRGB(60,60,70), Parent = row,
        })
        Round(track, 4)

        local fillS = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, Parent = track})
        Round(fillS, 4)
        Gradient(fillS, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local function apply(v, fire)
            value = math.clamp(v, min, max)
            local a = (value - min) / math.max(max - min, 1e-6)
            fillS.Size = UDim2.fromScale(a, 1)
            label.Text = string.format("%s  [ %s%s ]", opts.Text or "Slider", tostring(math.floor(value * 100 + 0.5) / 100), opts.Suffix or "")
            if fire and opts.Callback then task.spawn(opts.Callback, value) end
        end
        apply(value, false)

        local hit = New("TextButton", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Text = "", Parent = row})

        local function fromX(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + rel * (max - min), true)
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then fromX(input.Position.X) end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)

        local api = {}
        function api.Set(v) apply(v, false) end
        function api.Get() return value end
        return api
    end

    -- 顶部胶囊（收起后的迷你条）
    local pill = New("Frame", {
        Name = "MiniBar", Size = UDim2.fromOffset(196, 34), Position = UDim2.new(0.5, -98, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.06, Visible = false, Parent = sg,
    })
    Round(pill, 17)

    local pillDot = New("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(16, 13),
        BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = pill,
    })
    Round(pillDot, 4)

    local pillText = New("TextLabel", {
        Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(32, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, Parent = pill,
    })

    local pillTime = New("TextLabel", {
        Size = UDim2.fromOffset(44, 20), Position = UDim2.fromOffset(140, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(160, 160, 175),
        TextXAlignment = Enum.TextXAlignment.Right, Text = os.date("%H:%M"), Parent = pill,
    })

    task.spawn(function()
        while pill.Parent do
            pillTime.Text = os.date("%H:%M")
            task.wait(1)
        end
    end)

    local pillHit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = pill})

    local minimized, maximized = false, false

    local function applyMin(v)
        minimized = v
        animating = true
        if v then
            Tween(root, 0.18, {BackgroundTransparency = 1})
            Tween(scale, 0.20, {Scale = baseScale * 0.5}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.20, function()
                if not minimized then return end
                root.Visible = false
                scale.Scale = baseScale
                animating = false
                pill.Visible = true
                pill.BackgroundTransparency = 1
                Tween(pill, 0.18, {BackgroundTransparency = 0.06})
            end)
        else
            pill.Visible = false
            root.Visible = true
            root.BackgroundTransparency = 1
            scale.Scale = math.max(baseScale * 0.5, 0.1)
            Tween(scale, 0.26, {Scale = baseScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(root, 0.22, {BackgroundTransparency = 0.08})
            task.delay(0.28, function() animating = false end)
        end
    end

    local pillDrag = drag(pillHit, pill)
    pillHit.MouseButton1Click:Connect(function()TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Button", Parent = row,
        })
        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})
        hit.MouseEnter:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.3}) end)
        hit.MouseLeave:Connect(function() Tween(row, 0.12, {BackgroundTransparency = 0.1}) end)
        hit.MouseButton1Click:Connect(function()
            Tween(row, 0.06, {BackgroundTransparency = 0.5})
            task.delay(0.07, function() Tween(row, 0.14, {BackgroundTransparency = 0.1}) end)
            if opts.Callback then task.spawn(opts.Callback) end
        end)
        return {Row = row, Label = label}
    end

    function UI.Toggle(page, opts)
        local state = opts.Default and true or false
        local row = rowBase(page, 50)

        New("TextLabel", {
            Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Toggle", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -64, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Color3.fromRGB(60,60,70), BorderSizePixel = 0, Parent = row,
        })
        Round(track, 13)

        local fillT = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, BorderSizePixel = 0, Parent = track})
        Round(fillT, 13)
        Gradient(fillT, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local knob = New("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0, Parent = track})
        Round(knob, 11)

        local hit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row})

        local function render(anim)
            local pos = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
            local fs  = state and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 1)
            if anim then
                Tween(knob, 0.16, {Position = pos})
                Tween(fillT, 0.16, {Size = fs})
            else
                knob.Position = pos
                fillT.Size = fs
            end
        end
        render(false)

        hit.MouseButton1Click:Connect(function()
            state = not state
            render(true)
            if opts.Callback then task.spawn(opts.Callback, state) end
        end)

        local api = {}
        function api.Set(v) state = v and true or false; render(true) end
        function api.Get() return state end
        return api
    end

    function UI.Slider(page, opts)
        local min, max = opts.Min or 0, opts.Max or 100
        local value = math.clamp(opts.Default or min, min, max)
        local row = rowBase(page, 62)

        local label = New("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(20, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16,
            TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = opts.Text or "Slider", Parent = row,
        })

        local track = New("Frame", {
            Size = UDim2.new(1, -40, 0, 8), Position = UDim2.fromOffset(20, 42), BackgroundColor3 = Color3.fromRGB(60,60,70), Parent = row,
        })
        Round(track, 4)

        local fillS = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = CFG.Accent, Parent = track})
        Round(fillS, 4)
        Gradient(fillS, 0, ColorSequence.new(CFG.Accent, CFG.Accent2))

        local function apply(v, fire)
            value = math.clamp(v, min, max)
            local a = (value - min) / math.max(max - min, 1e-6)
            fillS.Size = UDim2.fromScale(a, 1)
            label.Text = string.format("%s  [ %s%s ]", opts.Text or "Slider", tostring(math.floor(value * 100 + 0.5) / 100), opts.Suffix or "")
            if fire and opts.Callback then task.spawn(opts.Callback, value) end
        end
        apply(value, false)

        local hit = New("TextButton", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Text = "", Parent = row})

        local function fromX(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + rel * (max - min), true)
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then fromX(input.Position.X) end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)

        local api = {}
        function api.Set(v) apply(v, false) end
        function api.Get() return value end
        return api
    end

    -- 顶部胶囊（收起后的迷你条）
    local pill = New("Frame", {
        Name = "MiniBar", Size = UDim2.fromOffset(196, 34), Position = UDim2.new(0.5, -98, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.06, Visible = false, Parent = sg,
    })
    Round(pill, 17)

    local pillDot = New("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(16, 13),
        BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = pill,
    })
    Round(pillDot, 4)

    local pillText = New("TextLabel", {
        Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(32, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, Parent = pill,
    })

    local pillTime = New("TextLabel", {
        Size = UDim2.fromOffset(44, 20), Position = UDim2.fromOffset(140, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(160, 160, 175),
        TextXAlignment = Enum.TextXAlignment.Right, Text = os.date("%H:%M"), Parent = pill,
    })

    task.spawn(function()
        while pill.Parent do
            pillTime.Text = os.date("%H:%M")
            task.wait(1)
        end
    end)

    local pillHit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = pill})

    local minimized, maximized = false, false

    local function applyMin(v)
        minimized = v
        animating = true
        if v then
            Tween(root, 0.18, {BackgroundTransparency = 1})
            Tween(scale, 0.20, {Scale = baseScale * 0.5}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.20, function()
                if not minimized then return end
                root.Visible = false
                scale.Scale = baseScale
                animating = false
                pill.Visible = true
                pill.BackgroundTransparency = 1
                Tween(pill, 0.18, {BackgroundTransparency = 0.06})
            end)
        else
            pill.Visible = false
            root.Visible = true
            root.BackgroundTransparency = 1
            scale.Scale = math.max(baseScale * 0.5, 0.1)
            Tween(scale, 0.26, {Scale = baseScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(root, 0.22, {BackgroundTransparency = 0.08})
            task.delay(0.28, function() animating = false end)
        end
    end

    local pillDrag = drag(pillHit, pill)
    pillHit.MouseButton1Click:Connect(function()
        if pillDrag.moved then return end
        applyMin(false)
    end)

    local function applyMax()
        maximized = not maximized
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local target
        if maximized then
            target = UDim2.fromOffset(math.floor(vp.X * 0.86), math.floor(vp.Y * 0.82))
        else
            target = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y)
        end
        Tween(root, 0.24, {Size = target}, Enum.EasingStyle.Quint)
    end

    winBtn("-", -116, function() applyMin(true) end)
    winBtn("□", -78, applyMax)
    winBtn("×", -40, function()
        Wall.running = false
        Tween(root, 0.16, {BackgroundTransparency = 1})
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ImageLabel") then Tween(d, 0.14, {ImageTransparency = 1}) end
        end
        task.delay(0.18, function() sg:Destroy() end)
    end)

    local toastHolder = New("Frame", {
        Size = UDim2.new(0, 260, 1, -140), Position = UDim2.new(1, -16, 0, 70), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, ZIndex = 30, Parent = sg,
    }, {New("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder})})

    local tOrder = 0
    function UI.Notify(title, text, dur)
        tOrder = tOrder + 1
        local card = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Color3.fromRGB(18,18,22), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = tOrder, ZIndex = 31, Parent = toastHolder})
        Round(card, 10)
        Stroke(card, CFG.Accent, 1, 0.55)
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = title or "Notice", Parent = card})
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 24), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(195,195,210), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Text = text or "", Parent = card})
        Tween(card, 0.2, {BackgroundTransparency = 0.1})
        task.delay(dur or 3, function()
            Tween(card, 0.2, {BackgroundTransparency = 1})
            task.delay(0.25, function() card:Destroy() end)
        end)
    end

    local function fit()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        baseScale = math.clamp(math.min(vp.X / 750, vp.Y / 550), 0.6, 1.15)
        if not animating then scale.Scale = baseScale end
    end
    fit()
    task.spawn(function()
        while sg.Parent do
            local cam = workspace.CurrentCamera
            if cam then
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
                break
            end
            task.wait(0.2)
        end
    end)

    local core = UI.Page("核心功能")
    UI.Section(core, "任务")
    UI.Toggle(core, {Text = "自动接取任务", Default = true})
    UI.Toggle(core, {Text = "优先高收益任务", Default = true})
    UI.Slider(core, {Text = "接取间隔", Min = 0, Max = 10, Default = 2, Suffix = " s"})
    UI.Toggle(core, {Text = "安全模式（出租车）", Default = true})

    return sg
end

--============================================================
-- 启动流程
--============================================================
task.spawn(function()
    playSplash()

    local loader = buildLoader(nil)

    local function firstArt()
        if not fsOK() then return nil end
        if not isfolder(CFG.WallDir) then return nil end
        local pool = {}
        for _, name in ipairs(CFG.Names) do
            local f = CFG.WallDir .. name .. ".png"
            if isfile(f) then
                local ok, url = pcall(getcustomasset, f)
                if ok and type(url) == "string" and #url > 0 then
                    table.insert(pool, url)
                end
            end
        end
        if #pool == 0 then return nil end
        return pool[math.random(1, #pool)]
    end

    local pre = firstArt()
    if pre then loader.SetArt(pre) end

    loader.Set(6, "正在初始化...", "正在检查运行环境")

    local ok = Store.Sync(function(i, n)
        local p = 6 + (i / n) * 78
        loader.Set(p, "正在下载壁纸 " .. i .. "/" .. n, "Remote Loader · " .. CFG.Base)
        if i == 1 and #Store.items > 0 then
            loader.SetArt(Store.items[math.random(1, #Store.items)].url)
        end
    end)

    loader.Set(88, "正在准备加载环境", ok and "本地壁纸已就绪" or "未检测到文件系统，使用动态底图")
    task.wait(0.45)
    loader.Set(94, "正在启动 " .. CFG.Title, "Loading UI modules")
    task.wait(0.35)

    local sg = buildMain()
    local root = sg:FindFirstChild("Window")
    if root then
        local target = root.Size
        root.Size = UDim2.fromOffset(target.X.Offset * 0.94, target.Y.Offset * 0.94)
        Tween(root, 0.34, {Size = target}, Enum.EasingStyle.Back)
    end

    loader.Set(100, "启动完成", "欢迎回来")
    task.wait(0.42)
    loader.Close()

    if #Store.items > 0 then Wall.Show() end
    task.spawn(Wall.Loop)
end)

return UI        local function fromX(x)
            local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
            apply(min + rel * (max - min), true)
        end

        local dragging = false
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                fromX(input.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then fromX(input.Position.X) end
        end)
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)

        local api = {}
        function api.Set(v) apply(v, false) end
        function api.Get() return value end
        return api
    end

    -- 顶部胶囊（收起后的迷你条）
    local pill = New("Frame", {
        Name = "MiniBar", Size = UDim2.fromOffset(196, 34), Position = UDim2.new(0.5, -98, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.06, Visible = false, Parent = sg,
    })
    Round(pill, 17)

    local pillDot = New("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(16, 13),
        BackgroundColor3 = Color3.fromRGB(34, 197, 94), BorderSizePixel = 0, Parent = pill,
    })
    Round(pillDot, 4)

    local pillText = New("TextLabel", {
        Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(32, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left, Text = CFG.Title, Parent = pill,
    })

    local pillTime = New("TextLabel", {
        Size = UDim2.fromOffset(44, 20), Position = UDim2.fromOffset(140, 7), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(160, 160, 175),
        TextXAlignment = Enum.TextXAlignment.Right, Text = os.date("%H:%M"), Parent = pill,
    })

    task.spawn(function()
        while pill.Parent do
            pillTime.Text = os.date("%H:%M")
            task.wait(1)
        end
    end)

    local pillHit = New("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = pill})

    local minimized, maximized = false, false

    local function applyMin(v)
        minimized = v
        animating = true
        if v then
            Tween(root, 0.18, {BackgroundTransparency = 1})
            Tween(scale, 0.20, {Scale = baseScale * 0.5}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.20, function()
                if not minimized then return end
                root.Visible = false
                scale.Scale = baseScale
                animating = false
                pill.Visible = true
                pill.BackgroundTransparency = 1
                Tween(pill, 0.18, {BackgroundTransparency = 0.06})
            end)
        else
            pill.Visible = false
            root.Visible = true
            root.BackgroundTransparency = 1
            scale.Scale = math.max(baseScale * 0.5, 0.1)
            Tween(scale, 0.26, {Scale = baseScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(root, 0.22, {BackgroundTransparency = 0.08})
            task.delay(0.28, function() animating = false end)
        end
    end

    local pillDrag = drag(pillHit, pill)
    pillHit.MouseButton1Click:Connect(function()
        if pillDrag.moved then return end
        applyMin(false)
    end)

    local function applyMax()
        maximized = not maximized
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local target
        if maximized then
            target = UDim2.fromOffset(math.floor(vp.X * 0.86), math.floor(vp.Y * 0.82))
        else
            target = UDim2.fromOffset(CFG.Size.X, CFG.Size.Y)
        end
        Tween(root, 0.24, {Size = target}, Enum.EasingStyle.Quint)
    end

    winBtn("-", -116, function() applyMin(true) end)
    winBtn("□", -78, applyMax)
    winBtn("×", -40, function()
        Wall.running = false
        Tween(root, 0.16, {BackgroundTransparency = 1})
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ImageLabel") then Tween(d, 0.14, {ImageTransparency = 1}) end
        end
        task.delay(0.18, function() sg:Destroy() end)
    end)

    local toastHolder = New("Frame", {
        Size = UDim2.new(0, 260, 1, -140), Position = UDim2.new(1, -16, 0, 70), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, ZIndex = 30, Parent = sg,
    }, {New("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder})})

    local tOrder = 0
    function UI.Notify(title, text, dur)
        tOrder = tOrder + 1
        local card = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Color3.fromRGB(18,18,22), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = tOrder, ZIndex = 31, Parent = toastHolder})
        Round(card, 10)
        Stroke(card, CFG.Accent, 1, 0.55)
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255,255,255), TextXAlignment = Enum.TextXAlignment.Left, Text = title or "Notice", Parent = card})
        New("TextLabel", {Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 24), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(195,195,210), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Text = text or "", Parent = card})
        Tween(card, 0.2, {BackgroundTransparency = 0.1})
        task.delay(dur or 3, function()
            Tween(card, 0.2, {BackgroundTransparency = 1})
            task.delay(0.25, function() card:Destroy() end)
        end)
    end

    local function fit()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        baseScale = math.clamp(math.min(vp.X / 750, vp.Y / 550), 0.6, 1.15)
        if not animating then scale.Scale = baseScale end
    end
    fit()
    task.spawn(function()
        while sg.Parent do
            local cam = workspace.CurrentCamera
            if cam then
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
                break
            end
            task.wait(0.2)
        end
    end)

    local core = UI.Page("核心功能")
    UI.Section(core, "任务")
    UI.Toggle(core, {Text = "自动接取任务", Default = true})
    UI.Toggle(core, {Text = "优先高收益任务", Default = true})
    UI.Slider(core, {Text = "接取间隔", Min = 0, Max = 10, Default = 2, Suffix = " s"})
    UI.Toggle(core, {Text = "安全模式（出租车）", Default = true})

    return sg
end

--============================================================
-- 启动流程
--============================================================
task.spawn(function()
    playSplash()

    local loader = buildLoader(nil)

    local function firstArt()
        if not fsOK() then return nil end
        if not isfolder(CFG.WallDir) then return nil end
        local pool = {}
        for _, name in ipairs(CFG.Names) do
            local f = CFG.WallDir .. name .. ".png"
            if isfile(f) then
                local ok, url = pcall(getcustomasset, f)
                if ok and type(url) == "string" and #url > 0 then
                    table.insert(pool, url)
                end
            end
        end
        if #pool == 0 then return nil end
        return pool[math.random(1, #pool)]
    end

    local pre = firstArt()
    if pre then loader.SetArt(pre) end

    loader.Set(6, "正在初始化...", "正在检查运行环境")

    local ok = Store.Sync(function(i, n)
        local p = 6 + (i / n) * 78
        loader.Set(p, "正在下载壁纸 " .. i .. "/" .. n, "Remote Loader · " .. CFG.Base)
        if i == 1 and #Store.items > 0 then
            loader.SetArt(Store.items[math.random(1, #Store.items)].url)
        end
    end)

    loader.Set(88, "正在准备加载环境", ok and "本地壁纸已就绪" or "未检测到文件系统，使用动态底图")
    task.wait(0.45)
    loader.Set(94, "正在启动 " .. CFG.Title, "Loading UI modules")
    task.wait(0.35)

    local sg = buildMain()
    local root = sg:FindFirstChild("Window")
    if root then
        local target = root.Size
        root.Size = UDim2.fromOffset(target.X.Offset * 0.94, target.Y.Offset * 0.94)
        Tween(root, 0.34, {Size = target}, Enum.EasingStyle.Back)
    end

    loader.Set(100, "启动完成", "欢迎回来")
    task.wait(0.42)
    loader.Close()

    if #Store.items > 0 then Wall.Show() end
    task.spawn(Wall.Loop)
end)

return UIroundTransparency = 1})
            task.delay(0.25, function() card:Destroy() end)
        end)
    end

    local function fit()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        baseScale = math.clamp(math.min(vp.X / 750, vp.Y / 550), 0.6, 1.15)
        if not animating then scale.Scale = baseScale end
    end
    fit()
    task.spawn(function()
        while sg.Parent do
            local cam = workspace.CurrentCamera
            if cam then
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
                break
            end
            task.wait(0.2)
        end
    end)

    local core = UI.Page("核心功能")
    UI.Section(core, "任务")
    UI.Toggle(core, {Text = "自动接取任务", Default = true})
    UI.Toggle(core, {Text = "优先高收益任务", Default = true})
    UI.Slider(core, {Text = "接取间隔", Min = 0, Max = 10, Default = 2, Suffix = " s"})
    UI.Toggle(core, {Text = "安全模式（出租车）", Default = true})

    return sg
end

--============================================================
-- 启动流程
--============================================================
task.spawn(function()
    playSplash()

    local loader = buildLoader(nil)

    local function firstArt()
        if not fsOK() then return nil end
        if not isfolder(CFG.WallDir) then return nil end
        local pool = {}
        for _, name in ipairs(CFG.Names) do
            local f = CFG.WallDir .. name .. ".png"
            if isfile(f) then
                local ok, url = pcall(getcustomasset, f)
                if ok and type(url) == "string" and #url > 0 then
                    table.insert(pool, url)
                end
            end
        end
        if #pool == 0 then return nil end
        return pool[math.random(1, #pool)]
    end

    local pre = firstArt()
    if pre then loader.SetArt(pre) end

    loader.Set(6, "正在初始化...", "正在检查运行环境")

    local ok = Store.Sync(function(i, n)
        local p = 6 + (i / n) * 78
        loader.Set(p, "正在下载壁纸 " .. i .. "/" .. n, "Remote Loader · " .. CFG.Base)
        if i == 1 and #Store.items > 0 then
            loader.SetArt(Store.items[math.random(1, #Store.items)].url)
        end
    end)

    loader.Set(88, "正在准备加载环境", ok and "本地壁纸已就绪" or "未检测到文件系统，使用动态底图")
    task.wait(0.45)
    loader.Set(94, "正在启动 " .. CFG.Title, "Loading UI modules")
    task.wait(0.35)

    local sg = buildMain()
    local root = sg:FindFirstChild("Window")
    if root then
        local target = root.Size
        root.Size = UDim2.fromOffset(target.X.Offset * 0.94, target.Y.Offset * 0.94)
        Tween(root, 0.34, {Size = target}, Enum.EasingStyle.Back)
    end

    loader.Set(100, "启动完成", "欢迎回来")
    task.wait(0.42)
    loader.Close()

    if #Store.items > 0 then Wall.Show() end
    task.spawn(Wall.Loop)
end)

return UI
