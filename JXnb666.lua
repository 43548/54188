-- 作者：无解
local C=string.char
local U0=C(104,116,116,112,115,58,47,47,114,97,119,46,103,105,116,104,117,98,117,115,101,114,99,111,110,116,101,110,116,46,99,111,109,47,52,51,53,52,56,47)
local UR=C(114,101,102,115,47,104,101,97,100,115,47,109,97,105,110,47)
local AB=C(104,116,116,112,115,58,47,47,97,112,105,115,46,114,111,98,108,111,120,46,99,111,109,47)
local AP=AB..C(117,110,105,118,101,114,115,101,115,47,118,49,47,112,108,97,99,101,115,47)
local GB=C(104,116,116,112,115,58,47,47,103,97,109,101,115,46,114,111,98,108,111,120,46,99,111,109,47)
local GM=GB..C(118,49,47,103,97,109,101,115,47,109,117,108,116,105,103,101,116,45,112,108,97,99,101,45,100,101,116,97,105,108,115,63,112,108,97,99,101,73,100,115,61)
local GL=GB..C(118,49,47,103,97,109,101,115,47,108,105,115,116,63,109,111,100,101,108,46,107,101,121,119,111,114,100,61)
local Q=C(57,57,37,50,48,78,105,103,104,116,115,37,50,48,105,110,37,50,48,116,104,101,37,50,48,70,111,114,101,115,116)
local SA=C(115,101,97,114,99,104,45,97,112,105,47,111,109,110,105,45,115,101,97,114,99,104,63,115,101,97,114,99,104,81,117,101,114,121,61)
local S1=AB..SA..Q..C(38,112,97,103,101,84,111,107,101,110,61,38,115,101,115,115,105,111,110,73,100,61,49,38,112,97,103,101,84,121,112,101,61,97,108,108)
local S2=GL..Q..C(38,109,111,100,101,108,46,109,97,120,82,111,119,115,61,49,53)
local CN_TITLE=C(230,152,175,229,144,166,233,162,157,229,164,150,229,138,160,232,189,189,233,128,154,231,148,168,232,132,154,230,156,172)
local CN_Y=C(230,152,175)
local CN_N=C(229,144,166)
local FORCE_MODE="auto"
local DARK_HALL_PLACE_ID=136431686349723
local DARK_UNIVERSE_IDS={}
local DARK_PLACE_IDS={136431686349723}
local DARK_CREATOR_IDS={}
local SPEED_HALL_PLACE_ID=3101667897
local SPEED_UNIVERSE_IDS={}
local SPEED_PLACE_IDS={3101667897}
local SPEED_CREATOR_IDS={}
local POWER_HALL_PLACE_ID=3623096087
local POWER_UNIVERSE_IDS={}
local POWER_PLACE_IDS={3623096087}
local POWER_CREATOR_IDS={}
local NIGHTS_HALL_PLACE_ID=0
local NIGHTS_UNIVERSE_IDS={}
local NIGHTS_PLACE_IDS={}
local NIGHTS_CREATOR_IDS={}
local DOORS_HALL_PLACE_ID=6516141723
local DOORS_UNIVERSE_IDS={}
local DOORS_PLACE_IDS={6516141723}
local DOORS_CREATOR_IDS={}
local UNIVERSAL_URL=U0..C(55,56,57,49,47)..UR..C(74,88,49,46,108,117,97)
local DARK_DECEPTION_URL=U0..C(45,47)..UR..C(68,114,97,107,46,108,117,97)
local SPEED_URL=U0..C(76,101,103,101,110,100,115,45,79,102,45,83,112,101,101,100,47)..UR..C(76,101,103,101,110,100,115,46,108,117,97)
local POWER_URL=U0..C(108,105,108,105,97,110,103,47)..UR..C(54,54,54,46,108,117,97)
local NIGHTS_URL=U0..C(57,57,100,97,121,115,47)..UR..C(57,57,74,88,46,108,117,97)
local DOORS_URL=U0..C(109,101,110,47)..UR..C(100,111,111,114,46,108,117,97)
local Players=game:GetService("Players")
local MarketplaceService=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local LocalPlayer=Players.LocalPlayer
local function resolveUniverseIdByPlace(placeId,cacheTable)
if cacheTable and #cacheTable>0 then return cacheTable[1] end
local endpoints={AP..placeId..C(47,117,110,105,118,101,114,115,101),GM..placeId}
for _,url in ipairs(endpoints) do
local ok,body=pcall(function() return game:HttpGet(url) end)
if ok and type(body)=="string" then
local id=tonumber(string.match(body,'"universeId"%s*:%s*(%d+)'))
if id then if cacheTable then table.insert(cacheTable,id) end return id end
end
end
return nil
end
local function resolveDarkUniverseId() return resolveUniverseIdByPlace(DARK_HALL_PLACE_ID,DARK_UNIVERSE_IDS) end
local function resolveSpeedUniverseId() return resolveUniverseIdByPlace(SPEED_HALL_PLACE_ID,SPEED_UNIVERSE_IDS) end
local function resolvePowerUniverseId() return resolveUniverseIdByPlace(POWER_HALL_PLACE_ID,POWER_UNIVERSE_IDS) end
local function resolveDoorsUniverseId() return resolveUniverseIdByPlace(DOORS_HALL_PLACE_ID,DOORS_UNIVERSE_IDS) end
local nightsResolved=false
local function resolveNightsIds()
if nightsResolved then return end
nightsResolved=true
if #NIGHTS_UNIVERSE_IDS>0 or #NIGHTS_PLACE_IDS>0 then return end
local endpoints={}
if NIGHTS_HALL_PLACE_ID and NIGHTS_HALL_PLACE_ID>0 then
table.insert(endpoints,AP..NIGHTS_HALL_PLACE_ID..C(47,117,110,105,118,101,114,115,101))
table.insert(endpoints,GM..NIGHTS_HALL_PLACE_ID)
end
table.insert(endpoints,S1)
table.insert(endpoints,S2)
local seen={}
for _,url in ipairs(endpoints) do
local ok,body=pcall(function() return game:HttpGet(url) end)
if ok and type(body)=="string" and #body>0 then
for idStr in string.gmatch(body,'"universeId"%s*:%s*(%d+)') do
local n=tonumber(idStr)
if n and n>0 and not seen["u"..n] then seen["u"..n]=true table.insert(NIGHTS_UNIVERSE_IDS,n) end
end
for idStr in string.gmatch(body,'"rootPlaceId"%s*:%s*(%d+)') do
local n=tonumber(idStr)
if n and n>0 and not seen["p"..n] then seen["p"..n]=true table.insert(NIGHTS_PLACE_IDS,n) end
end
end
end
if #NIGHTS_UNIVERSE_IDS==0 and #NIGHTS_PLACE_IDS>0 then
for _,pid in ipairs(NIGHTS_PLACE_IDS) do
local uid=resolveUniverseIdByPlace(pid,nil)
if uid and uid>0 and not seen["u"..uid] then seen["u"..uid]=true table.insert(NIGHTS_UNIVERSE_IDS,uid) end
end
end
end
local function isDarkDeception()
if FORCE_MODE=="dark" then return true end
if FORCE_MODE=="speed" or FORCE_MODE=="power" or FORCE_MODE=="nights" or FORCE_MODE=="doors" or FORCE_MODE=="universal" then return false end
local uid=resolveDarkUniverseId()
if uid and game.GameId==uid then return true end
for _,id in ipairs(DARK_PLACE_IDS) do if game.PlaceId==id then return true end end
if #DARK_CREATOR_IDS>0 and game.CreatorId then for _,id in ipairs(DARK_CREATOR_IDS) do if game.CreatorId==id then return true end end end
return false
end
local function isLegendsOfSpeed()
if FORCE_MODE=="speed" then return true end
if FORCE_MODE=="dark" or FORCE_MODE=="power" or FORCE_MODE=="nights" or FORCE_MODE=="doors" or FORCE_MODE=="universal" then return false end
local uid=resolveSpeedUniverseId()
if uid and game.GameId==uid then return true end
for _,id in ipairs(SPEED_PLACE_IDS) do if game.PlaceId==id then return true end end
if #SPEED_CREATOR_IDS>0 and game.CreatorId then for _,id in ipairs(SPEED_CREATOR_IDS) do if game.CreatorId==id then return true end end end
return false
end
local function isMuscleLegends()
if FORCE_MODE=="power" then return true end
if FORCE_MODE=="dark" or FORCE_MODE=="speed" or FORCE_MODE=="nights" or FORCE_MODE=="doors" or FORCE_MODE=="universal" then return false end
local uid=resolvePowerUniverseId()
if uid and game.GameId==uid then return true end
for _,id in ipairs(POWER_PLACE_IDS) do if game.PlaceId==id then return true end end
if #POWER_CREATOR_IDS>0 and game.CreatorId then for _,id in ipairs(POWER_CREATOR_IDS) do if game.CreatorId==id then return true end end end
return false
end
local function is99Nights()
if FORCE_MODE=="nights" then return true end
if FORCE_MODE=="dark" or FORCE_MODE=="speed" or FORCE_MODE=="power" or FORCE_MODE=="doors" or FORCE_MODE=="universal" then return false end
resolveNightsIds()
for _,uid in ipairs(NIGHTS_UNIVERSE_IDS) do if game.GameId==uid then return true end end
for _,pid in ipairs(NIGHTS_PLACE_IDS) do if game.PlaceId==pid then return true end end
if #NIGHTS_CREATOR_IDS>0 and game.CreatorId then for _,cid in ipairs(NIGHTS_CREATOR_IDS) do if game.CreatorId==cid then return true end end end
return false
end
local function isDoors()
if FORCE_MODE=="doors" then return true end
if FORCE_MODE=="dark" or FORCE_MODE=="speed" or FORCE_MODE=="power" or FORCE_MODE=="nights" or FORCE_MODE=="universal" then return false end
local uid=resolveDoorsUniverseId()
if uid and game.GameId==uid then return true end
for _,id in ipairs(DOORS_PLACE_IDS) do if game.PlaceId==id then return true end end
if #DOORS_CREATOR_IDS>0 and game.CreatorId then for _,id in ipairs(DOORS_CREATOR_IDS) do if game.CreatorId==id then return true end end end
return false
end
local function showUniversalPrompt()
local playerGui=LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not playerGui then return end
local old=playerGui:FindFirstChild("DD_UniversalPrompt")
if old then old:Destroy() end
local screenGui=Instance.new("ScreenGui")
screenGui.Name="DD_UniversalPrompt"
screenGui.ResetOnSpawn=false
screenGui.ZIndexBehavior=Enum.ZIndexBehavior.Global
screenGui.Parent=playerGui
local frame=Instance.new("Frame")
frame.AnchorPoint=Vector2.new(1,1)
frame.Position=UDim2.new(1,-20,1,-20)
frame.Size=UDim2.new(0,320,0,168)
frame.BackgroundColor3=Color3.fromRGB(0,0,0)
frame.BackgroundTransparency=0.05
frame.BorderSizePixel=0
frame.Parent=screenGui
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,18)
corner.Parent=frame
local stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(255,255,255)
stroke.Transparency=0.82
stroke.Thickness=1
stroke.Parent=frame
local title=Instance.new("TextLabel")
title.Name="Title"
title.Size=UDim2.new(1,-24,0,30)
title.Position=UDim2.new(0,12,0,22)
title.BackgroundTransparency=1
title.Font=Enum.Font.GothamBold
title.TextSize=18
title.TextColor3=Color3.fromRGB(255,255,255)
title.Text=CN_TITLE
title.TextXAlignment=Enum.TextXAlignment.Center
title.Parent=frame
local timerLabel=Instance.new("TextLabel")
timerLabel.Name="Timer"
timerLabel.Size=UDim2.new(1,-24,0,24)
timerLabel.Position=UDim2.new(0,12,0,68)
timerLabel.BackgroundTransparency=1
timerLabel.Font=Enum.Font.Gotham
timerLabel.TextSize=15
timerLabel.TextColor3=Color3.fromRGB(210,210,210)
timerLabel.Text="0:10"
timerLabel.TextXAlignment=Enum.TextXAlignment.Center
timerLabel.Parent=frame
local btnRow=Instance.new("Frame")
btnRow.Name="BtnRow"
btnRow.Size=UDim2.new(1,-40,0,38)
btnRow.Position=UDim2.new(0,20,1,-48)
btnRow.BackgroundTransparency=1
btnRow.Parent=frame
local yesBtn=Instance.new("TextButton")
yesBtn.Name="Yes"
yesBtn.Size=UDim2.new(0.5,-10,1,0)
yesBtn.Position=UDim2.new(0,0,0,0)
yesBtn.BackgroundColor3=Color3.fromRGB(52,52,58)
yesBtn.BorderSizePixel=0
yesBtn.Font=Enum.Font.GothamBold
yesBtn.TextSize=16
yesBtn.TextColor3=Color3.fromRGB(255,255,255)
yesBtn.Text=CN_Y
yesBtn.Parent=btnRow
local yesCorner=Instance.new("UICorner")
yesCorner.CornerRadius=UDim.new(0,10)
yesCorner.Parent=yesBtn
local noBtn=Instance.new("TextButton")
noBtn.Name="No"
noBtn.Size=UDim2.new(0.5,-10,1,0)
noBtn.Position=UDim2.new(0.5,10,0,0)
noBtn.BackgroundColor3=Color3.fromRGB(52,52,58)
noBtn.BorderSizePixel=0
noBtn.Font=Enum.Font.GothamBold
noBtn.TextSize=16
noBtn.TextColor3=Color3.fromRGB(255,255,255)
noBtn.Text=CN_N
noBtn.Parent=btnRow
local noCorner=Instance.new("UICorner")
noCorner.CornerRadius=UDim.new(0,10)
noCorner.Parent=noBtn
local closed=false
local conn
local function closePrompt()
if closed then return end
closed=true
if conn then pcall(function() conn:Disconnect() end) conn=nil end
if screenGui and screenGui.Parent then screenGui:Destroy() end
end
yesBtn.MouseButton1Click:Connect(function() closePrompt() loadstring(game:HttpGet(UNIVERSAL_URL))() end)
noBtn.MouseButton1Click:Connect(function() closePrompt() end)
local startTime=os.clock()
conn=RunService.Heartbeat:Connect(function()
if closed or not screenGui.Parent then if conn then pcall(function() conn:Disconnect() end) conn=nil end return end
local elapsed=os.clock()-startTime
local remain=math.max(0,10-math.floor(elapsed))
timerLabel.Text=string.format("0:%02d",remain)
if remain<=0 then closePrompt() end
end)
end
local hitDark=isDarkDeception()
local hitSpeed=(not hitDark) and isLegendsOfSpeed()
local hitPower=(not hitDark and not hitSpeed) and isMuscleLegends()
local hitNights=(not hitDark and not hitSpeed and not hitPower) and is99Nights()
local hitDoors=(not hitDark and not hitSpeed and not hitPower and not hitNights) and isDoors()
local modeLabel=hitDark and "dark" or (hitSpeed and "speed" or (hitPower and "power" or (hitNights and "nights" or (hitDoors and "doors" or "universal"))))
print(string.format("[loader] mode=%s GameId=%s PlaceId=%s Name=%s SpeedUIDs=%d PowerUIDs=%d NightsUIDs=%d DoorsUIDs=%d",modeLabel,tostring(game.GameId),tostring(game.PlaceId),tostring(game.Name),#SPEED_UNIVERSE_IDS,#POWER_UNIVERSE_IDS,#NIGHTS_UNIVERSE_IDS,#DOORS_UNIVERSE_IDS))
if hitDark then
loadstring(game:HttpGet(DARK_DECEPTION_URL))()
showUniversalPrompt()
elseif hitSpeed then
loadstring(game:HttpGet(SPEED_URL))()
showUniversalPrompt()
elseif hitPower then
loadstring(game:HttpGet(POWER_URL))()
showUniversalPrompt()
elseif hitNights then
loadstring(game:HttpGet(NIGHTS_URL))()
showUniversalPrompt()
elseif hitDoors then
loadstring(game:HttpGet(DOORS_URL))()
showUniversalPrompt()
else
loadstring(game:HttpGet(UNIVERSAL_URL))()
end
