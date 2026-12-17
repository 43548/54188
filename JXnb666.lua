-- 根据游戏ID加载不同的脚本
if game.PlaceId == 136431686349723 then
    -- 游戏ID: 136431686349723（黑暗欺骗）
    loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/-/refs/heads/main/Drak.lua"))()
else
    -- 默认加载的脚本（当ID不匹配时）
    loadstring(game:HttpGet("https://raw.githubusercontent.com/43548/7891/refs/heads/main/JX1.lua"))()
end
