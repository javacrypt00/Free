-- ============================================================
--  BLOX GANK SERVER MONITOR  (Free Public Edition)
-- ============================================================

local HttpService       = game:GetService("HttpService")
local Players           = game:GetService("Players")
local TextChatService   = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui           = game:GetService("CoreGui")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")

-- ============================================================
--  CONFIG
-- ============================================================

local WEBHOOK_URL, WEBHOOK_FISH, WEBHOOK_CHECKPLAYER, WEBHOOK_CLAN = "", "", "", ""
local WEBHOOK_AVATAR = ""
local ROLE_FORGOTTEN = "" -- ID role yang di-mention saat Forgotten (opsional)

local PROXY = "https://square-haze-a007.remediashop.workers.dev"

-- Link RAW GitHub ke fish.json. Kosong = pakai database bawaan.
local FISH_DB_URL = ""

local BRAND_NAME        = "BLOX GANK"
local BRAND_ICON        = "https://raw.githubusercontent.com/revkatomy-max/asset-id/main/blox%20logo.png"
local BRAND_FOOTER_TEXT = "BLOX GANK - Server Monitor"

local COMMAND_COOLDOWN     = 60  -- detik, untuk !checkplayer / !checkclan
local NOT_BACK_SECONDS     = 600
local CLAN_POLL_SECONDS    = 20
local CLAN_RECAP_MINUTES   = 60

local TierColors = {
    Secret    = 1752220,
    Forgotten = 15263976,
    Ruby      = 16753920,
    Legendary = 3407871,
    Mythic    = 16711680,
    Join      = 65280,
    Leave     = 16729344,
    NotBack   = 16711680,
    Clan      = 5793266,
}

local BIG_IMAGE = true -- gambar ikan ukuran besar

local TierEnabled = { Secret = true, Forgotten = true, Ruby = true, Legendary = true, Mythic = true }

-- ============================================================
--  STOP INSTANCE LAMA + STATE
-- ============================================================

local ENV = (getgenv and getgenv()) or _G
if ENV.BloxGankStop then pcall(ENV.BloxGankStop) end

local SCRIPT_ACTIVE = false
local DEAD          = false
local Connections   = {}
local mainGui

local function Bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Connections, c)
    return c
end

local function Shutdown()
    DEAD = true
    SCRIPT_ACTIVE = false
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    Connections = {}
    if mainGui then pcall(function() mainGui:Destroy() end) end
end
ENV.BloxGankStop = Shutdown

-- ============================================================
--  FISH DATABASE   format: Nama|Chance|Gambar
--  Gambar: nama file di repo new-pisit-image, atau URL lengkap.
--  "bg_xxx" tanpa ekstensi otomatis jadi .png
-- ============================================================

local NP = "https://raw.githubusercontent.com/revkatomy-max/new-pisit-image/main/"
local AI = "https://raw.githubusercontent.com/revkatomy-max/asset-id/main/"

local RAW_FISH = [==[
Crystal Crab|1 in 750K|bg_crystalcrab
Orca|1 in 1.5M|bg_orca
Zombie Shark||
Zombie Megalodon|1 in 4M|
Phantom Dead Zombie Shark|1 in 500K|Phantom%20Dead%20Zombie%20Shark.png
Blob Shark|1 in 250K|bg_blobshark
Ghost Shark|1 in 500K|bg_ghostshark
Skeleton Narwhal|1 in 600K|bg_skeletonnarwhal
Ghost Worm Fish|1 in 1M|
Worm Fish|1 in 3M|bg_wormfish
Megalodon|1 in 4M|bg_megalodon
1x1x1x1 Comet Shark|1 in 4M|
Bloodmoon Whale|1 in 5M|bg_bloodmoonwhale
Lochness Monster|1 in 3M|bg_lochness
Monster Shark|1 in 2.5M|bg_monstershark
Eerie Shark|1 in 250K|bg_eerieshark
Great Whale|1 in 900K|bg_greatwhale
Frostborn Shark|1 in 500K|bg_frostborn
Thin Armor Shark|1 in 300K|bg_thinarmor
Scare|1 in 3M|bg_scare
Queen Crab|1 in 800K|bg_queencrab
King Crab|1 in 1.2M|bg_kingcrab
Cryoshade Glider|1 in 450K|bg_cryoshade
Panther Eel|1 in 750K|bg_panthereel
Giant Squid|1 in 800K|bg_giantsquid
Depthseeker Ray|1 in 1.2M|bg_depthseeker
Robot Kraken|1 in 3.5M|bg_robotkraken
Mosasaur Shark|1 in 800K|bg_mosasaur
King Jelly|1 in 1.5M|bg_kingjelly
Bone Whale|1 in 2M|bg_bonewhale
Elshark Gran Maja|1 in 4M|bg_elshark
Elpirate Gran Maja|1 in 4M|bg_elpirate
Ancient Whale|1 in 2.75M|bg_ancientwhale
Gladiator Shark|1 in 1M|bg_gladiator
Ancient Lochness Monster|1 in 3M|bg_ancientloch
Talon Serpent|1 in 3M|
Hacker Shark|1 in 2M|
ElRetro Gran Maja|1 in 4M|
Strawberry Choc Megalodon|1 in 4M|
Krampus Shark|1 in 1M|
Emerald Winter Whale|1 in 1.5M|
Winter Frost Shark|1 in 3M|
Icebreaker Whale|1 in 4M|
Leviathan|1 in 5M|semangat%20kt%20w%20teh.png
Pirate Megalodon|1 in 4M|bg_piratemega
Viridis Lurker|1 in 1.4M|bg_viridis
Cursed Kraken|1 in 3M|bg_cursedkraken
Ancient Magma Whale|1 in 5M|bg_ancientmagma
Rainbow Comet Shark|1 in ??|@Rainbow%20Comet%20Shark.png
Love Nessie|1 in ??|bg_lovenessie
Broken Heart Nessie|1 in ??|bg_brokenheartnessie
Mutant Runic Koi|1 in ??|bg_mutantkoi
Ketupat Whale|1 in ??|@Ketupat%20Whale.png
Cosmic Mutant Shark|1 in 2M|bg_cosmicmutant
Strawberry Orca|1 in 3M|bg_strawberryorca
Bonemaw Tyrant|1 in 2.5M|bg_bonemaw
Deepsea Monster Axolotl|1 in 2M|bg_deepseaaxolotl
Blocky Lochness Monster|1 in 3M|bg_blockyloch
Aurelion|1 in 3M|bg_aurelion
Runic Enchant Stone|1 in 500K|bg_runicstone
Frogalloon|1 in 1.5M|bg_frogalloon
Coral Whale|1 in 2M|bg_coralwhale
Flame Tyrant|1 in 5M|bg_flametyrant
Withering Core|1 in 3M|bg_witheringcore
Sea Eater|1 in 25M|bg_seaeater
Thunderzilla|1 in 30M|bg_thunderzilla
Iridesca|1 in 25M|bg_iridesca
Frostbite Leviathan|1 in 12M|bg_frostbite
Fluorivane|1 in 15M|bg_fluorivane
Cerulean Dragon|1 in 25M|bg_ceruleandragon
Machodon|1 in 10M|https://raw.githubusercontent.com/revkatomy-max/pisit-image/main/42.png
Scorching Veinmaw|1 in 5M|bg_scorchingvein
Crystalline Behemoth|1 in 20M|bg_crystalline
Frostmoon Whale|1 in 5M|bg_frostmoonwhale
Crystal Goliath|1 in 3M|bg_crystalgoliath
Eggy Enchant Stone|1 in 100K|bg_eggy
Dark Megalodon|1 in 8M|bg_darkmega
Elparty Gran Maja|1 in 4M|IMG_6287.PNG
Snowdrift Whale|1 in 750K|IMG_6788.PNG
Gingerbread Whaleshark|1 in 750K|IMG_6789.PNG
Snowglobe Sea Turtle|1 in 1.75M|IMG_6790.PNG
Gingersnapper|1 in 20M|IMG_20261220_171600_583.png
Elemental Tempestray|1 in 1M|bg_elementaltempest
Glacial Serpent|1 in 6M|bg_glacial
Caustic Maw|1 in 4M|bg_causticmaw
Coral Reaper|1 in 6M|bg_coralreaper
Soulwake Express|1 in 18M|bg_soulwakeexpress
Dawnbringer Betta|1 in 1.25M|bg_dawnbringerbetta
Steamforged Whale|1 in 5.5M|138.png
Seraphyrion|1 in 35M|139.png
Outhbreaker Dragonfish||
Pressurized King Crab|1 in 1.15M|IMG_6083.PNG
Sunken Hadalith|1 in ??|
Trench Warden|1 in 15M|bg_trenchwarden
Caeruleum Razerback|1 in 3M|bg_caeruleum
Two-headed shark|1 in 3M|bg_twoheaded
Ragnarex|1 in 35M|bg_ragnarex
Mawsoleum|1 in 20M|Mawsoleum.png
Sweettooth gourdling|1 in 3M|SweetTooth%20Gourdling.png
Soulveil Koi|1 in 3M|IMG_5177.PNG
Midnight Blue Wildes Shark|1 in ?|IMG_5178.PNG
Sky Blue Talon Shark|1 in ?|IMG_5179.PNG
Colossal Shipwreck Crab|1 in 5M|bg_colshipcrab
Astrelle|1 in 6M|bg_astrelle
Moonwake Ray|1 in 5M|bg_moonwake
Astralune|1 in 20M|bg_astralune
Starglass Guardian|1 in 3M|bg_starglass
Pelagon|1 in 4.5M|bg_pelagon
Crimson Dreadtusk|1 in 20M|bg_crimsondread
Riftborn Arowana|1 in 4.5M|bg_riftborn
Gigabyte|1 in 4.5M|bg_gigabyte
Jellybeam|1 in 4M|bg_jellybeam
Vineyard Kraken|1 in 5M|IMG_5176.PNG
Reefborn Monarch|1 in 4M|IMG_6532.PNG
Icebreaker Nessie|1 in 5M|@noFilter.png
Pyrocoil|1 in 4M|bg_pyrocoil
Stormshell Brute|1 in 4M|bg_stormshell
Wintertusk Mammofin|1 in 4M|bg_wintertusk
Elemental Hydra|1 in 40M|bg_overlordhydra
Overlord Hydra|1 in 45M|bg_elementalhydra
Tribunal Withering core|1 in 5M|bg_tribunal
Ashen Kingfish|1 in 3.5M|bg_ashenkingfish.webp
Everbloom|1 in 20M|bg_everbloom.webp
Mr Money Bags|1 in 4M|bg_mrmoneybags.webp
Velobyte|1 in 5M|bg_velobyte
Cenobyte.EXE|1 in 25M|bg_cenobyte
Shellshock X|1 in 3M|bg_shellshockx
Spiritborn Axolotl|1 in 4M|bg_spiritbornaxolotl
Voidspire Core|1 in 6.5M|IMG_6577.PNG
Yule Greench|1 in 1M|IMG_20261220_171558_781.png
]==]

local ForgottenNames = {
    "Sea Eater", "Thunderzilla", "Iridesca", "Frostbite Leviathan", "Fluorivane", "Mawsoleum", "Soulwake Express",
    "Seraphyrion", "Gingersnapper", "Cerulean Dragon", "Crystalline Behemoth", "Trench Warden", "Ragnarex",
    "Astralune", "Crimson Dreadtusk", "Elemental Hydra", "Overlord Hydra", "Everbloom", "Cenobyte.EXE",
}

local LegendaryCrystalList = {
    "Blue Sea Dragon", "Star Snail", "Cute Dumbo", "Blossom Jelly", "Bioluminescent Octopus",
}

local RUBY_IMAGE = NP .. "2.png"

local Fish = {} -- [lowercase] = { name, chance, image, tier }

local function AddFish(name, chance, image, tier)
    if type(name) ~= "string" or name == "" then return end
    local key = string.lower(name)
    local old = Fish[key] or {}
    Fish[key] = {
        name   = name,
        chance = (chance and chance ~= "") and chance or old.chance,
        image  = (image and image ~= "") and image or old.image,
        tier   = tier or old.tier or "Secret",
    }
end

local function ExpandImage(s)
    if s == "" then return nil end
    if s:sub(1, 4) == "http" then return s end
    if s:sub(1, 1) == "@" then return AI .. s:sub(2) end
    if not s:find("%.") then s = s .. ".png" end
    return NP .. s
end

for line in RAW_FISH:gmatch("[^\r\n]+") do
    local name, chance, image = line:match("^([^|]+)|([^|]*)|([^|]*)$")
    if name then AddFish(name, chance, ExpandImage(image)) end
end
for _, n in ipairs(ForgottenNames) do AddFish(n, nil, nil, "Forgotten") end
AddFish("Shiny Hammerhead Shark", nil, nil, "Mythic")

local function LoadRemoteDatabase()
    if FISH_DB_URL == "" then return end
    local ok, err = pcall(function()
        local data = HttpService:JSONDecode(game:HttpGet(FISH_DB_URL))
        for _, f in ipairs(data.fish) do AddFish(f.name, f.chance, f.image, f.tier) end
    end)
    if not ok then warn("[BLOX Gank] fish.json gagal dimuat, pakai data bawaan: " .. tostring(err)) end
end

-- ============================================================
--  UTILITY
-- ============================================================

local FishImageCache = {}
local LeaveTokens    = {}
local SessionStats   = {} -- [nama] = { total, fish = { [nama ikan] = jumlah } }
local LastCommand    = {}

local function Trim(s) return s:match("^%s*(.-)%s*$") or s end
local function StripTags(s) return (s:gsub("<[^>]+>", "")) end
local function IsWebhook(s) return type(s) == "string" and s:find("discord%a*%.com/api/webhooks/") ~= nil end

local function Cut(s, max)
    if #s <= max then return s end
    return s:sub(1, max - 3) .. "..."
end

local function FormatNumber(n)
    n = tonumber(n)
    if not n then return "N/A" end
    local sign = n < 0 and "-" or ""
    n = math.abs(n)
    if n >= 1e9 then return sign .. string.format("%.1fB", n / 1e9)
    elseif n >= 1e6 then return sign .. string.format("%.1fM", n / 1e6)
    elseif n >= 1e3 then return sign .. string.format("%.0fK", n / 1e3)
    end
    return sign .. tostring(n)
end

local function FormatPoints(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local k
    repeat s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
    return s
end


local function GetAvatarUrlById(userId)
    if not userId then return nil end
    return PROXY .. "/avatar/" .. tostring(userId) .. "?t=" .. tostring(os.time())
end

-- cocokkan kata utuh, supaya "Scare" tidak kena "Scarecrow"
local function ContainsWord(hay, needle)
    local from = 1
    while true do
        local s, e = hay:find(needle, from, true)
        if not s then return false end
        local before, after = hay:sub(s - 1, s - 1), hay:sub(e + 1, e + 1)
        if (s == 1 or not before:match("%a")) and not after:match("%a") then return true end
        from = s + 1
    end
end

local function FindFish(fishName)
    local lower = string.lower(fishName)
    if Fish[lower] then return Fish[lower] end
    local best, bestLen = nil, 0
    for key, f in pairs(Fish) do
        if #key > bestLen and ContainsWord(lower, key) then best, bestLen = f, #key end
    end
    return best
end

-- ============================================================
--  WEBHOOK (antrean + retry 429)
-- ============================================================

local Queue, QueueRunning = {}, false

local function GetRequestFunc()
    return (syn and syn.request) or (http and http.request) or http_request
        or (fluxus and fluxus.request) or request
end

local function SendNow(url, body)
    local requestFunc = GetRequestFunc()
    if not requestFunc then
        warn("[BLOX Gank] Executor ini tidak punya request function.")
        return false
    end
    for attempt = 1, 4 do
        local ok, res = pcall(requestFunc, {
            Url     = url,
            Method  = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body    = HttpService:JSONEncode(body),
        })
        local status = ok and res and (res.StatusCode or res.status_code)
        if status and status >= 200 and status < 300 then return true end
        if status == 429 then
            local wait = 2
            pcall(function() wait = tonumber(HttpService:JSONDecode(res.Body or res.body).retry_after) or 2 end)
            task.wait(wait + 0.25)
        elseif status and status < 500 then
            warn("[BLOX Gank] Webhook ditolak, status " .. tostring(status))
            return false
        else
            task.wait(attempt * 2)
        end
    end
    return false
end

local function PostWebhook(url, body, callback)
    if not IsWebhook(url) then return end
    if #Queue >= 100 then table.remove(Queue, 1) end
    table.insert(Queue, { url = url, body = body, callback = callback })
    if QueueRunning then return end
    QueueRunning = true
    task.spawn(function()
        while #Queue > 0 and not DEAD do
            local job = table.remove(Queue, 1)
            local ok, result = pcall(SendNow, job.url, job.body)
            if job.callback then task.spawn(job.callback, ok and result) end
            task.wait(0.5)
        end
        QueueRunning = false
    end)
end

local function BuildEmbed(title, description, color, fields, thumbUrl, footerTag)
    local embed = {
        title       = title,
        description = Cut(description or "", 4000),
        color       = color,
        fields      = fields,
        footer      = { text = footerTag or BRAND_FOOTER_TEXT },
        timestamp   = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        author      = { name = BRAND_NAME, icon_url = BRAND_ICON ~= "" and BRAND_ICON or nil },
    }
    if thumbUrl then embed.thumbnail = { url = thumbUrl } end
    return embed
end

local function Send(url, embed, roleId, callback)
    local body = {
        username   = BRAND_NAME,
        avatar_url = WEBHOOK_AVATAR ~= "" and WEBHOOK_AVATAR or nil,
        embeds     = { embed },
    }
    if roleId and roleId:match("^%d+$") then
        body.content = "<@&" .. roleId .. ">"
        body.allowed_mentions = { roles = { roleId } }
    end
    PostWebhook(url, body, callback)
end

local function Pick(url) return IsWebhook(url) and url or WEBHOOK_URL end

local function Field(name, value, inline)
    return { name = name, value = tostring(value), inline = inline ~= false }
end

-- ============================================================
--  CHECK PLAYER + REKAP SESI
-- ============================================================

local function GetPlayerCaught(player)
    local ls = player:FindFirstChild("leaderstats")
    local stat = ls and (ls:FindFirstChild("caught") or ls:FindFirstChild("Caught"))
    return stat and FormatNumber(stat.Value) or "N/A"
end

local function ScanServerLuckInfo()
    local value, ends
    local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextButton") then
            local t = v.Text or ""
            value = value or t:match("[Ll]uck.-x%s*(%d+)") or t:match("x%s*(%d+).-[Ll]uck")
            if not ends then
                local h, m, s = t:match("(%d+)h%s*(%d+)m%s*(%d+)s")
                if h then ends = h .. "h " .. m .. "m " .. s .. "s" end
            end
        end
        if value and ends then break end
    end
    return value, ends
end

local function SendPlayerCheckWebhook()
    local players = Players:GetPlayers()
    local lines = { "Total player aktif: " .. #players, "" }
    for _, p in ipairs(players) do
        table.insert(lines, string.format("- %s | Caught: %s", p.Name, GetPlayerCaught(p)))
    end
    local luck, ends = ScanServerLuckInfo()
    table.insert(lines, "")
    table.insert(lines, "Server Luck: x" .. (luck or "?"))
    table.insert(lines, "End Server Luck: " .. (ends or "?"))
    Send(Pick(WEBHOOK_CHECKPLAYER), BuildEmbed("Check Player On Server - " .. Players.LocalPlayer.Name,
        table.concat(lines, "\n"), TierColors.Join, {}, nil, "BLOX GANK - Check Player"))
end

local function SendSessionRecap()
    local list = {}
    for name, s in pairs(SessionStats) do table.insert(list, { name = name, s = s }) end
    table.sort(list, function(a, b) return a.s.total > b.s.total end)
    local lines = {}
    for i, e in ipairs(list) do
        local fish = {}
        for fishName, n in pairs(e.s.fish) do table.insert(fish, fishName .. " x" .. n) end
        table.sort(fish)
        table.insert(lines, string.format("%d. %s - %d tangkapan\n%s", i, e.name, e.s.total, table.concat(fish, ", ")))
    end
    if #lines == 0 then lines = { "Belum ada tangkapan langka di sesi ini." } end
    Send(Pick(WEBHOOK_FISH), BuildEmbed("Rekap Sesi", table.concat(lines, "\n"), TierColors.Secret, {}))
end

-- ============================================================
--  CHAT PARSING & DETECTION
-- ============================================================

local function ParseChat(rawMsg)
    local msg = StripTags(rawMsg):gsub("^%[Server%]:%s*", "")
    local player, fish, weight = msg:match("^(.-) obtained an? (.-) %(([%d%.%a]+ ?kg)%)")
    if not player then
        player, fish = msg:match("^(.-) obtained an? (.+)")
    end
    if not player or not fish then return nil end
    player = Trim(player:match("%[%a+%]:%s*(.+)") or player)
    fish = fish:match("^(.-)%s+with a 1 in") or fish
    fish = Trim(fish:match("^(.-)%s*[!%.]?$") or fish)
    return { player = player, fish = fish, weight = weight and Trim(weight) or "N/A" }
end

local TierTitles = {
    Secret    = "Secret Fish Terdeteksi",
    Forgotten = "Forgotten Tier Terdeteksi",
    Mythic    = "Mythic Fish Terdeteksi",
    Ruby      = "Ruby Gemstone",
    Legendary = "Crystalized Legendary",
}

local function Classify(fishName)
    local lower = string.lower(fishName)
    if lower:find("crystalized", 1, true) then
        for _, name in ipairs(LegendaryCrystalList) do
            if lower:find(string.lower(name), 1, true) then
                local f = Fish[string.lower(name)]
                return "Legendary", name, f and f.image
            end
        end
    end
    if lower:find("ruby", 1, true) and lower:find("gemstone", 1, true) then
        return "Ruby", "Ruby Gemstone", RUBY_IMAGE
    end
    local f = FindFish(fishName)
    if f then return f.tier, f.name, f.image, f.chance end
end

-- teks di depan nama dasar ikan dianggap mutasi
local function GetMutation(fishName, baseName)
    local s = string.lower(fishName):find(string.lower(baseName), 1, true)
    if not s then return nil end
    local prefix = Trim(fishName:sub(1, s - 1))
    return prefix ~= "" and prefix or nil
end

local function CheckAndSend(rawMsg)
    if not SCRIPT_ACTIVE or not string.lower(rawMsg):find("obtained", 1, true) then return end
    local data = ParseChat(rawMsg)
    if not data then return end

    local tier, baseName, image, chance = Classify(data.fish)
    if not tier then return end

    local s = SessionStats[data.player] or { total = 0, fish = {} }
    s.total = s.total + 1
    s.fish[baseName] = (s.fish[baseName] or 0) + 1
    SessionStats[data.player] = s

    if not TierEnabled[tier] then return end
    if not image and FishImageCache[baseName] then image = PROXY .. "/asset/" .. FishImageCache[baseName] end

    local fields = { Field("Pemain", data.player), Field("Ikan", data.fish), Field("Berat", data.weight) }
    if tier ~= "Ruby" and tier ~= "Legendary" then table.insert(fields, Field("Chance", chance or "Unknown")) end

    local mutation = tier ~= "Legendary" and GetMutation(data.fish, baseName)
    if mutation then table.insert(fields, Field("Mutasi", mutation)) end

    local embed = BuildEmbed(TierTitles[tier] or TierTitles.Secret, "", TierColors[tier] or TierColors.Secret, fields,
        (not BIG_IMAGE) and image or nil)
    if BIG_IMAGE and image then embed.image = { url = image } end

    Send(Pick(WEBHOOK_FISH), embed,
        tier == "Forgotten" and ROLE_FORGOTTEN or nil)
end

-- ============================================================
--  BACKPACK MONITOR
-- ============================================================

local function GetFishImageId(item)
    for _, d in ipairs(item:GetDescendants()) do
        local ok, val = pcall(function()
            if d:IsA("SpecialMesh") then return d.TextureId
            elseif d:IsA("Decal") or d:IsA("Texture") then return d.Texture
            elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then return d.Image
            end
        end)
        local id = ok and val and tostring(val):match("%d+")
        if id then return id end
    end
end

local function WatchBackpack(bp)
    Bind(bp.ChildAdded, function(item)
        task.wait(0.1)
        local f = FindFish(item.Name)
        if f and not f.image and not FishImageCache[f.name] then
            FishImageCache[f.name] = GetFishImageId(item)
        end
    end)
end

local function WatchForFish(player)
    local bp = player:FindFirstChild("Backpack")
    if bp then WatchBackpack(bp) end
    Bind(player.CharacterAdded, function()
        local newBp = player:WaitForChild("Backpack", 15)
        if newBp and newBp ~= bp and not DEAD then
            bp = newBp
            WatchBackpack(newBp)
        end
    end)
end

-- ============================================================
--  CLAN MONITOR  (Fishing Crews lewat Replion, read-only)
-- ============================================================

local ClanNameCache, ClanLastRecapPoints = {}, {}
local ClanLastSnapshot, ClanStarted = nil, false

local function ResolveUserName(uid)
    uid = tonumber(uid)
    if not uid then return "?" end
    if ClanNameCache[uid] then return ClanNameCache[uid] end
    local p = Players:GetPlayerByUserId(uid)
    local name = p and p.Name
    if not name then
        local ok, res = pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
        if ok then name = res end
    end
    ClanNameCache[uid] = name or tostring(uid)
    return ClanNameCache[uid]
end

local function GetClanRank(d, uid)
    if tonumber(d.leader) == uid then return "Owner" end
    for k, v in pairs(d) do
        if type(v) == "table" and string.lower(tostring(k)):find("officer", 1, true) then
            if v[uid] or v[tostring(uid)] then return "Officer" end
            for _, x in pairs(v) do
                if tonumber(x) == uid then return "Officer" end
            end
        end
    end
end

local function GetClanReplion(client)
    local ok, dataRep = pcall(function() return client:GetReplion("Data") end)
    if not ok or not dataRep then return nil, "data" end
    local id
    pcall(function() id = dataRep:Get("ClanId") end)
    if type(id) ~= "string" or id == "" then return nil, "noclan" end
    local ok2, rep = pcall(function() return client:GetReplion(id) end)
    if not ok2 or not rep then return nil, "clanrep" end
    return rep, nil, id
end

local function BuildClanSnapshot(rep)
    local d = rep.Data
    if type(d) ~= "table" then return nil end
    local snap = {
        level = tonumber(d.level) or 0, members = {}, points = {}, ranks = {}, count = 0, total = 0,
        name = tostring(d.name or d.Name or (type(d.xinfo) == "table" and d.xinfo.name) or "Crew"),
    }
    for k, v in pairs(d.members or {}) do
        local uid = tonumber(v)
        if not uid or uid < 1000 then uid = tonumber(k) end
        if uid then
            snap.members[uid] = true
            snap.count = snap.count + 1
            local md = type(d.memberData) == "table" and (d.memberData[uid] or d.memberData[tostring(uid)])
            local pts = (type(md) == "table" and type(md.counters) == "table" and tonumber(md.counters.points)) or 0
            snap.points[uid] = pts
            snap.total = snap.total + pts
            snap.ranks[uid] = GetClanRank(d, uid)
        end
    end
    return snap
end

local function SendClan(title, description, color, fields, thumb)
    Send(WEBHOOK_CLAN, BuildEmbed(title, description, color, fields, thumb, "BLOX GANK - Clan Monitor"))
end

local function SendClanRecap(title)
    local snap = ClanLastSnapshot
    if not snap then return end
    local list = {}
    for uid, pts in pairs(snap.points) do table.insert(list, { uid = uid, pts = pts }) end
    table.sort(list, function(a, b) return a.pts > b.pts end)

    local lines = {}
    for i, e in ipairs(list) do
        local delta = ""
        local prev = ClanLastRecapPoints[e.uid]
        if prev then
            local diff = e.pts - prev
            delta = string.format(" (%s%s)", diff >= 0 and "+" or "", FormatPoints(diff))
        end
        local rank = snap.ranks[e.uid]
        table.insert(lines, string.format("%d. %s%s - %s%s", i, ResolveUserName(e.uid),
            rank and (" [" .. rank .. "]") or "", FormatPoints(e.pts), delta))
    end

    ClanLastRecapPoints = {}
    for uid, pts in pairs(snap.points) do ClanLastRecapPoints[uid] = pts end

    SendClan(title, table.concat(lines, "\n"), TierColors.Clan, {
        Field("Crew", snap.name), Field("Level", snap.level),
        Field("Member", snap.count), Field("Total Poin", FormatPoints(snap.total)),
    })
end

local function StartClanMonitor()
    if ClanStarted or not IsWebhook(WEBHOOK_CLAN) then return end
    ClanStarted = true
    task.spawn(function()
        local ok, Replion = pcall(function() return require(ReplicatedStorage.Packages.Replion) end)
        if not ok or not Replion then
            warn("[BLOX Gank] Clan monitor: Replion tidak bisa di-load.")
            return
        end
        local currentId, warned
        local lastRecap = os.time()
        while SCRIPT_ACTIVE do
            local rep, why, id = GetClanReplion(Replion.Client)
            if rep then
                if id ~= currentId then
                    currentId, ClanLastSnapshot, ClanLastRecapPoints = id, nil, {}
                end
                local snap = BuildClanSnapshot(rep)
                if snap then
                    local prev = ClanLastSnapshot
                    ClanLastSnapshot = snap
                    if not prev then
                        lastRecap = os.time()
                        SendClanRecap("Clan Monitor Aktif")
                    else
                        for uid in pairs(snap.members) do
                            if not prev.members[uid] then
                                SendClan("Member Bergabung ke Crew", "", TierColors.Join,
                                    { Field("Username", ResolveUserName(uid)), Field("Member", snap.count) }, GetAvatarUrlById(uid))
                            end
                        end
                        for uid in pairs(prev.members) do
                            if not snap.members[uid] then
                                SendClan("Member Keluar dari Crew", "", TierColors.Leave,
                                    { Field("Username", ResolveUserName(uid)), Field("Member", snap.count) }, GetAvatarUrlById(uid))
                            end
                        end
                        if snap.level ~= prev.level then
                            SendClan("Level Crew Berubah", "", TierColors.Legendary,
                                { Field("Sebelum", prev.level), Field("Sekarang", snap.level) })
                        end
                        if os.time() - lastRecap >= CLAN_RECAP_MINUTES * 60 then
                            lastRecap = os.time()
                            SendClanRecap("Rekap Poin Crew")
                        end
                    end
                end
            elseif why == "noclan" and not warned then
                warned = true
                warn("[BLOX Gank] Clan monitor: akun ini tidak punya crew.")
            end
            task.wait(CLAN_POLL_SECONDS)
        end
    end)
end

-- ============================================================
--  HOOK CHAT
-- ============================================================

local function HandleCommand(text)
    if not SCRIPT_ACTIVE then return end
    local cmd = Trim(string.lower(text))
    if cmd ~= "!checkplayer" and cmd ~= "!checkclan" then return end
    if os.time() - (LastCommand[cmd] or 0) < COMMAND_COOLDOWN then return end
    LastCommand[cmd] = os.time()
    if cmd == "!checkplayer" then SendPlayerCheckWebhook()
    else SendClanRecap("Rekap Poin Crew (manual)") end
end

local function HookChat()
    Bind(TextChatService.MessageReceived, function(msg)
        local text = msg.Text or ""
        if msg.TextSource == nil then CheckAndSend(text) end
        HandleCommand(text)
    end)
    local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local onMessage = events and events:FindFirstChild("OnMessageDoneFiltering")
    if onMessage then
        Bind(onMessage.OnClientEvent, function(d)
            if not (d and d.Message) then return end
            -- pesan dari player asli tidak dianggap notifikasi server
            if not (d.FromSpeaker and Players:FindFirstChild(d.FromSpeaker)) then CheckAndSend(d.Message) end
            HandleCommand(d.Message)
        end)
    end
end

-- ============================================================
--  START MONITORING
-- ============================================================

local function StartMonitoring()
    local all = Players:GetPlayers()
    local names = {}
    for _, p in ipairs(all) do table.insert(names, p.Name) end

    Send(WEBHOOK_URL, BuildEmbed("Monitor Aktif", "Server monitor sudah aktif.", TierColors.Join, {
        Field("Host", Players.LocalPlayer.Name),
        Field("Total Player", #all),
        Field("Daftar Player", "```\n" .. Cut(table.concat(names, ", "), 1000) .. "\n```", false),
    }))

    HookChat()
    for _, p in ipairs(all) do WatchForFish(p) end

    Bind(Players.PlayerAdded, function(player)
        LeaveTokens[player.UserId] = nil
        WatchForFish(player)
        task.wait(1)
        if not SCRIPT_ACTIVE then return end
        Send(WEBHOOK_URL, BuildEmbed("Player Bergabung", "", TierColors.Join, {
            Field("Username", player.Name), Field("Total Player", #Players:GetPlayers()),
        }, GetAvatarUrlById(player.UserId)))
    end)

    Bind(Players.PlayerRemoving, function(player)
        if not SCRIPT_ACTIVE then return end
        local name, id = player.Name, player.UserId
        local avatar = GetAvatarUrlById(id)
        Send(WEBHOOK_URL, BuildEmbed("Player Keluar", "Salah satu pemain keluar server.", TierColors.Leave, {
            Field("Username", name), Field("Total Player", #Players:GetPlayers() - 1),
        }, avatar))

        local token = {}
        LeaveTokens[id] = token
        task.delay(NOT_BACK_SECONDS, function()
            if not SCRIPT_ACTIVE or LeaveTokens[id] ~= token then return end
            LeaveTokens[id] = nil
            Send(WEBHOOK_URL, BuildEmbed("Player Tidak Kembali", "Pemain ini belum balik lagi ke server.", TierColors.NotBack, {
                Field("Username", name), Field("Info", "Tidak kembali selama 10 menit"),
            }, avatar))
        end)
    end)
end

-- ============================================================
--  CONFIG FILE
-- ============================================================

local CONFIG_FILE = "bloxgank_config.json"

local function SaveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode({
            webhook_join = WEBHOOK_URL, webhook_fish = WEBHOOK_FISH,
            webhook_checkplayer = WEBHOOK_CHECKPLAYER, webhook_clan = WEBHOOK_CLAN,
            role_forgotten = ROLE_FORGOTTEN, tiers = TierEnabled, big_image = BIG_IMAGE,
        }))
    end)
end

local function LoadConfig()
    if not readfile or not isfile then return nil end
    local ok, data = pcall(function()
        if not isfile(CONFIG_FILE) then return nil end
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if ok and type(data) == "table" then return data end
end

-- ============================================================
--  UI
-- ============================================================

local rgb = Color3.fromRGB
local BG_MAIN, BG_TOPBAR, BG_CARD = rgb(17, 17, 23), rgb(22, 22, 29), rgb(27, 27, 35)
local BORDER, ACCENT              = rgb(45, 45, 56), rgb(114, 130, 240)
local TEXT, TEXT_DIM              = rgb(235, 235, 242), rgb(140, 140, 158)
local SUCCESS, DANGER             = rgb(76, 224, 137), rgb(235, 80, 90)

local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function Round(o, r) New("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end

local function Label(parent, text, size, pos, color, textSize, font)
    return New("TextLabel", {
        Text = text, Size = size, Position = pos or UDim2.new(), BackgroundTransparency = 1,
        TextColor3 = color or TEXT, TextSize = textSize or 11, Font = font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function Button(parent, text, size, pos, color)
    local b = New("TextButton", {
        Text = text, Size = size, Position = pos or UDim2.new(), BackgroundColor3 = color or BG_CARD,
        TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0,
    }, parent)
    Round(b)
    return b
end

local function Flash(btn, text, seconds)
    local old = btn:GetAttribute("Label") or btn.Text
    btn:SetAttribute("Label", old)
    btn.Text = text
    task.delay(seconds or 1.5, function()
        if btn.Text == text then btn.Text = old end
    end)
end

local function IsPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function MakeDraggable(handle, target, onTap)
    local dragging, start, origin, moved
    Bind(handle.InputBegan, function(input)
        if IsPress(input) then
            dragging, moved, start, origin = true, false, input.Position, target.Position
        end
    end)
    Bind(handle.InputEnded, function(input)
        if IsPress(input) then
            dragging = false
            if not moved and onTap then onTap() end
        end
    end)
    Bind(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - start
            if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then moved = true end
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
end

local function CreateMainUI(gui)
    local saved = LoadConfig()
    if saved and type(saved.tiers) == "table" then
        for k in pairs(TierEnabled) do
            if saved.tiers[k] ~= nil then TierEnabled[k] = saved.tiers[k] == true end
        end
    end

    if saved and saved.big_image ~= nil then BIG_IMAGE = saved.big_image == true end

    local frame = New("Frame", {
        Name = "Main", Size = UDim2.new(0, 300, 0, 340), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = BG_MAIN, BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    Round(frame, 16)
    New("UIStroke", { Color = BORDER }, frame)

    local top = New("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = BG_TOPBAR, BorderSizePixel = 0 }, frame)
    Round(top, 16)
    New("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, top)
    Label(top, "BLOX GANK", UDim2.new(1, -90, 0, 16), UDim2.new(0, 14, 0, 7), TEXT, 13, Enum.Font.GothamBold)
    Label(top, "SERVER MONITOR", UDim2.new(1, -90, 0, 12), UDim2.new(0, 14, 0, 23), TEXT_DIM, 9, Enum.Font.Gotham)
    MakeDraggable(top, frame)

    local minBtn = Button(top, "–", UDim2.new(0, 26, 0, 26), UDim2.new(1, -62, 0.5, -13), BORDER)
    local closeBtn = Button(top, "×", UDim2.new(0, 26, 0, 26), UDim2.new(1, -32, 0.5, -13), DANGER)
    Bind(minBtn.MouseButton1Click, function() frame.Visible = false end)
    Bind(closeBtn.MouseButton1Click, Shutdown)

    local logo = New("ImageButton", {
        Name = "FloatLogo", Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 20, 0, 90),
        BackgroundColor3 = BG_MAIN, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop,
    }, gui)
    pcall(function() logo.Image = BRAND_ICON end)
    Round(logo, 23)
    local logoStroke = New("UIStroke", { Color = DANGER, Thickness = 2 }, logo)
    MakeDraggable(logo, logo, function() frame.Visible = not frame.Visible end)

    local status = Label(frame, "● Tidak Aktif", UDim2.new(1, -28, 0, 20), UDim2.new(0, 14, 0, 50), DANGER)

    local content = New("ScrollingFrame", {
        Position = UDim2.new(0, 0, 0, 74), Size = UDim2.new(1, 0, 1, -122), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = ACCENT, CanvasSize = UDim2.new(),
    }, frame)
    local layout = New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, content)
    New("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingBottom = UDim.new(0, 6) }, content)
    Bind(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        content.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)

    local order = 0
    local function Next(o) order = order + 1; o.LayoutOrder = order; return o end
    local function Header(text) Next(Label(content, string.upper(text), UDim2.new(1, 0, 0, 14), nil, TEXT_DIM, 9)) end

    local inputs = {}
    local function Input(header, placeholder, savedValue)
        Header(header)
        local box = Next(New("TextBox", {
            PlaceholderText = placeholder, Text = savedValue or "", Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = BG_CARD, TextColor3 = TEXT, PlaceholderColor3 = rgb(95, 95, 110),
            Font = Enum.Font.Gotham, TextSize = 10, ClearTextOnFocus = false, ClipsDescendants = true,
            BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
        }, content))
        Round(box)
        New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
        table.insert(inputs, box)
        return box
    end

    local function Toggle(text, default, onChange)
        local row = Next(New("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1 }, content))
        Label(row, text, UDim2.new(1, -50, 1, 0), nil, TEXT_DIM, 10)
        local btn = Button(row, "", UDim2.new(0, 42, 0, 20), UDim2.new(1, -42, 0.5, -10))
        local state = default
        local function paint()
            btn.Text = state and "ON" or "OFF"
            btn.BackgroundColor3 = state and ACCENT or BORDER
        end
        paint()
        Bind(btn.MouseButton1Click, function()
            state = not state
            paint()
            onChange(state)
        end)
    end

    local s = saved or {}
    local inJoin  = Input("Webhook Join / Leave", "Paste webhook join/leave...", s.webhook_join)
    local inFish  = Input("Webhook Secret Fish", "Kosong = pakai webhook join...", s.webhook_fish)
    local inCheck = Input("Webhook Check Player", "Kosong = pakai webhook join...", s.webhook_checkplayer)
    local inClan  = Input("Webhook Clan", "Kosong = clan monitor mati...", s.webhook_clan)
    local inRole  = Input("Role ID Forgotten", "Kosong = tanpa mention...", s.role_forgotten)

    local saveEnabled = saved ~= nil
    Toggle("Simpan Config", saveEnabled, function(v) saveEnabled = v end)

    Header("Notifikasi")
    for _, tier in ipairs({ "Secret", "Forgotten", "Mythic", "Ruby", "Legendary" }) do
        Toggle(tier == "Legendary" and "Crystalized" or tier, TierEnabled[tier], function(v)
            TierEnabled[tier] = v
            if saveEnabled and SCRIPT_ACTIVE then SaveConfig() end
        end)
    end

    Toggle("Gambar Besar", BIG_IMAGE, function(v)
        BIG_IMAGE = v
        if saveEnabled and SCRIPT_ACTIVE then SaveConfig() end
    end)

    Header("Alat")
    local testBtn   = Next(Button(content, "TEST WEBHOOK", UDim2.new(1, 0, 0, 28)))
    local checkBtn  = Next(Button(content, "CHECK PLAYER", UDim2.new(1, 0, 0, 28)))
    local recapBtn  = Next(Button(content, "REKAP SESI", UDim2.new(1, 0, 0, 28)))

    Bind(testBtn.MouseButton1Click, function()
        local sent = 0
        for _, pair in ipairs({ { "Join", inJoin }, { "Fish", inFish }, { "Check Player", inCheck }, { "Clan", inClan } }) do
            local url = Trim(pair[2].Text)
            if IsWebhook(url) then
                sent = sent + 1
                Send(url, BuildEmbed("Test Webhook " .. pair[1], "Webhook tersambung.", TierColors.Join, {}), nil, function(ok)
                    Flash(testBtn, pair[1] .. (ok and " OK" or " GAGAL"))
                end)
            end
        end
        if sent == 0 then Flash(testBtn, "BELUM ADA WEBHOOK VALID") end
    end)

    local function RequireActive(btn, fn)
        Bind(btn.MouseButton1Click, function()
            if not SCRIPT_ACTIVE then return Flash(btn, "START MONITORING DULU") end
            fn()
            Flash(btn, "TERKIRIM")
        end)
    end
    RequireActive(checkBtn, SendPlayerCheckWebhook)
    RequireActive(recapBtn, SendSessionRecap)

    local startBtn = Button(frame, "START MONITORING", UDim2.new(1, -24, 0, 36), UDim2.new(0, 12, 1, -44), ACCENT)

    Bind(startBtn.MouseButton1Click, function()
        if SCRIPT_ACTIVE then return end
        if not IsWebhook(Trim(inJoin.Text)) then return Flash(startBtn, "WEBHOOK JOIN INVALID") end

        WEBHOOK_URL         = Trim(inJoin.Text)
        WEBHOOK_FISH        = Trim(inFish.Text)
        WEBHOOK_CHECKPLAYER = Trim(inCheck.Text)
        WEBHOOK_CLAN        = Trim(inClan.Text)
        ROLE_FORGOTTEN      = Trim(inRole.Text)
        if saveEnabled then SaveConfig() end

        SCRIPT_ACTIVE = true
        status.Text, status.TextColor3, logoStroke.Color = "● Aktif - Monitoring...", SUCCESS, SUCCESS
        startBtn.Text, startBtn.BackgroundColor3 = "MONITORING AKTIF", BG_CARD
        for _, box in ipairs(inputs) do box.TextEditable = false end

        StartMonitoring()
        StartClanMonitor()
    end)
end

-- ============================================================
--  INIT
-- ============================================================

pcall(function()
    local host = (gethui and gethui()) or CoreGui
    local old = host:FindFirstChild("BloxGankUI")
    if old then old:Destroy() end
end)

task.spawn(LoadRemoteDatabase)

mainGui = New("ScreenGui", {
    Name = "BloxGankUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 10000, IgnoreGuiInset = true,
})

local uiOk, uiErr = pcall(CreateMainUI, mainGui)
if not uiOk then
    warn("[BLOX Gank] Gagal bikin UI: " .. tostring(uiErr))
    mainGui:ClearAllChildren()
    New("TextLabel", {
        Size = UDim2.new(0, 320, 0, 90), Position = UDim2.new(0, 10, 0, 60), BackgroundColor3 = Color3.fromRGB(40, 20, 24),
        TextColor3 = Color3.fromRGB(255, 120, 130), Font = Enum.Font.Code, TextSize = 12, TextWrapped = true,
        Text = "BLOX GANK - UI gagal dibuat:\n" .. tostring(uiErr),
    }, mainGui)
end

local parentOk = pcall(function() mainGui.Parent = (gethui and gethui()) or CoreGui end)
if not parentOk or not mainGui.Parent then
    pcall(function() mainGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end)
end
