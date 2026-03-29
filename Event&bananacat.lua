-- ============================================
--        SERVER HOP SCRIPT (Script Trong)
--   Đọc config từ getgenv().SwitchHub_Config
-- ============================================

local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

-- Đọc config từ script ngoài
local config = getgenv().SwitchHub_Config
local settings = config and config["Settings"] or {}
local hopDelay = tonumber(settings["HopServer"]) or 1

-- Giới hạn từ 1 đến 120 giây
hopDelay = math.clamp(hopDelay, 1, 120)

print("[HopServer] ✅ Config đã tải | Hop sau: " .. hopDelay .. " giây")

-- Đợi theo thời gian cài đặt
task.wait(hopDelay)

-- Hàm hop server
local function hopServer()
    print("[HopServer] 🔍 Đang tìm server mới...")

    local success, result = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet(
                "https://games.roblox.com/v1/games/"
                .. game.PlaceId
                .. "/servers/Public?sortOrder=Asc&limit=100"
            )
        )
    end)

    if not success or not result or not result.data then
        warn("[HopServer] ❌ Không lấy được danh sách server! Thử lại sau 5 giây...")
        task.wait(5)
        hopServer()
        return
    end

    local currentJobId = game.JobId
    local targetServer = nil

    -- Tìm server khác, còn chỗ trống
    for _, server in ipairs(result.data) do
        if server.id ~= currentJobId
            and type(server.id) == "string"
            and server.playing ~= nil
            and server.maxPlayers ~= nil
            and server.playing < server.maxPlayers
        then
            targetServer = server
            break
        end
    end

    if targetServer then
        print("[HopServer] 🚀 Hop sang server: " .. targetServer.id)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer.id)
    else
        warn("[HopServer] ⚠️ Không tìm được server phù hợp! Thử lại sau 5 giây...")
        task.wait(5)
        hopServer()
    end
end

hopServer()
