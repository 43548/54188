-- 基础服务定义
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

-- 加载 UI 库
local UI_Library_URL = "https://raw.githubusercontent.com/114514lzkill/ui/refs/heads/main/ui.lua"
local Library = loadstring(game:HttpGet(UI_Library_URL))()

-- 创建窗口
local Window = Library:CreateWindow({
    ["Folder"] = "MyTestHub",
    ["Title"] = "黑暗欺骗",
    ["Author"] = "JX脚本",
    ["Icon"] = "rbxassetid://7734068321",
    HideSearchBar = false,
})

-------------------------------------------------------------------------
-- Tab: 功能 (DarK)
-------------------------------------------------------------------------
local Tab_DarK = Window:Tab({
    ["Locked"] = false,
    ["Title"] = "功能",
    ["Icon"] = "rbxassetid://7734068321",
})

Tab_Dark:Toggle({
    ["Title"] = "全自动吸水晶",
    ["Desc"] = "吸水晶",
    ["Default"] = false,
    ["Callback"] = function(Value)
        getgenv().JX_Farming = Value
        local eatenCrystals = {}
        
        if Value then
            task.spawn(function()
                while getgenv().JX_Farming do
                    pcall(function()
                        local char = game.Players.LocalPlayer.Character
                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local closestTarget = nil
                            local shortestDistance = math.huge
                            
                            for _, v in pairs(game.Workspace:GetDescendants()) do
                                if v:IsA("BasePart") and not eatenCrystals[v] then
                                    local name = v.Name:lower()
                                    local isCrystal = name:find("crystal") or name:find("shard") or name:find("gem") or name:find("fragment")
                                    local isBlacklisted = name:find("speed") or name:find("stun") or name:find("buy") or name:find("shop") or name:find("purchase")
                                    
                                    if isCrystal and not isBlacklisted then
                                        if not v:IsDescendantOf(char) then
                                            local distance = (hrp.Position - v.Position).Magnitude
                                            if distance < shortestDistance then
                                                shortestDistance = distance
                                                closestTarget = v
                                            end
                                        end
                                    end
                                end
                            end
                            
                            if closestTarget then
                                eatenCrystals[closestTarget] = true 
                                pcall(function() closestTarget:SetNetworkOwner(game.Players.LocalPlayer) end)
                                hrp.CFrame = closestTarget.CFrame
                                for i = 1, 3 do
                                    pcall(function()
                                        firetouchinterest(hrp, closestTarget, 0)
                                        firetouchinterest(hrp, closestTarget, 1)
                                    end)
                                    game:GetService("RunService").Heartbeat:Wait()
                                end
                            else
                                getgenv().JX_Farming = false
                            end
                        else
                            task.wait(0.5)
                        end
                    end)
                    task.wait(0.1)
                end
            end)
        end
    end
})

Tab_Dark:Button({
    ["Title"] = "传送到传送门",
    ["Desc"] = "传送",
    ["Callback"] = function()
        pcall(function()
            local char = game.Players.LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local closest = nil
            local dist = math.huge
            
            for _, v in pairs(game.Workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    local name = v.Name:lower()
                    if name:find("portal") or name:find("gate") or name:find("door") or name:find("exit") or name:find("end") then
                        local d = (hrp.Position - v.Position).Magnitude
                        if d < dist then dist = d; closest = v end
                    end
                end
            end
            
            if closest then
                for _, p in pairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
                hrp.Anchored = true
                hrp.CFrame = CFrame.new(closest.Position + Vector3.new(0, 3, -6)) -- 门前6格，高度3格防卡
                task.wait(0.3)
                hrp.Anchored = false
                for _, p in pairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
            end
        end)
    end
})

Tab_Dark:Button({
    ["Title"] = "传送到雕像",
    ["Desc"] = "安全瞬移",
    ["Callback"] = function()
        pcall(function()
            local char = game.Players.LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local closest = nil
            local dist = math.huge
            
            for _, v in pairs(game.Workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    local name = v.Name:lower()
                    if name:find("statue") or name:find("ring") then
                        local d = (hrp.Position - v.Position).Magnitude
                        if d < dist then dist = d; closest = v end
                    end
                end
            end
            
            if closest then
                for _, p in pairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
                hrp.Anchored = true
                hrp.CFrame = CFrame.new(closest.Position + Vector3.new(0, 8, 0)) -- 从上方8格掉落防卡
                task.wait(0.3)
                hrp.Anchored = false
                for _, p in pairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
            end
        end)
    end
})
