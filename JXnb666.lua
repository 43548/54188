-- 多游戏脚本加载器（宇宙 ID 版：黑暗欺骗 + 速度传奇 + 森林中的99夜 + DOORS + 通用脚本）
-- 判定顺序：手动开关 → 宇宙ID(game.GameId) → PlaceId → CreatorId → game.Name 关键词 → Marketplace 官方名
-- 命中特殊游戏 → 加载对应脚本 + 右下角询问是否加载通用脚本
-- 未命中任一特殊游戏 → 直接加载通用脚本
-- ============================================================
-- 手动开关
--   "auto"      = 自动判定（默认）
--   "dark"      = 强制走黑暗欺骗分支
--   "speed"     = 强制走速度传奇分支
--   "nights"    = 强制走森林中的99夜分支
--   "doors"     = 强制走DOORS分支
--   "universal" = 强制走通用脚本
-- ============================================================
local FORCE_MODE = "auto"
-- ============================================================
-- 黑暗欺骗配置
-- ============================================================
local DARK_HALL_PLACE_ID = 136431686349723
local DARK_UNIVERSE_IDS = {
    -- 留空时自动用 DARK_HALL_PLACE_ID 反查并缓存
}
local DARK_PLACE_IDS = {
    136431686349723,
}
local DARK_CREATOR_IDS = {
}
local DARK_NAME_KEYWORDS = {
    "dark deception",
    "darkdeception",
    "dark_deception",
    "黑暗欺骗",
    "黑暗 欺骗",
}
-- ============================================================
-- 速度传奇（Legends of Speed）配置
-- ============================================================
local SPEED_HALL_PLACE_ID = 3101667897
local SPEED_UNIVERSE_IDS = {
    -- 留空时自动用 SPEED_HALL_PLACE_ID 反查并缓存
}
local SPEED_PLACE_IDS = {
    3101667897,
}
local SPEED_CREATOR_IDS = {
}
local SPEED_NAME_KEYWORDS = {
    "legends of speed",
    "legendsofspeed",
    "legends_of_sp
