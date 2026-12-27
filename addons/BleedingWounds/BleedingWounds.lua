local SI = {}
function SI:Clamp(n, lo, hi)
    n = tonumber(n) or lo
    if n < lo then return lo end
    if n > hi then return hi end
    return n
end

function SI:Print(message)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffc4b291Bleeding Wounds|r: " .. tostring(message))
    end
end

function SI:IsAlive()
    return not UnitIsDeadOrGhost("player")
end

function SI:GetHealthFraction()
    local maximum = UnitHealthMax("player") or 0
    if maximum <= 0 then return 1 end
    return self:Clamp((UnitHealth("player") or 0) / maximum, 0, 1)
end

SI.media = "Interface\\AddOns\\BleedingWounds\\Media\\"
-- Click-through world overlays and brief sounds. No modern sound-channel API.

SI.Effects = {}
local E = SI.Effects
local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local MAX_MARKS = 260

-- Private deterministic generator: does not change the game's global random state.
local seed = 1 + (time() + floor(GetTime() * 1000)) % 2147483646
local function random01()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
end

local function approach(current, target, seconds, elapsed)
    local step = min(1, elapsed / seconds)
    return current + (target - current) * step
end

function E:CreateWorldLayer(name, level)
    local layer = CreateFrame("Frame", name, UIParent)
    layer:SetAllPoints(UIParent)
    layer:SetFrameStrata("BACKGROUND")
    layer:SetFrameLevel(level)
    layer:EnableMouse(false)
    return layer
end

local function tint(texture)
    if SI.db.color == "red" then texture:SetVertexColor(.26,.014,.022)
    else texture:SetVertexColor(.015,.063,.12) end
end

function E:Initialize()
    if self.frame then return end
    self.online = false
    self.blood = self:CreateWorldLayer("BleedingWoundsOverlay", 2)
    self.marks = {}
    for i = 1, MAX_MARKS do
        local mark = {alpha = 0, variation = 1}
        mark.texture = self.blood:CreateTexture(nil, "OVERLAY")
        local cell = (i * 7 + floor(random01() * 5)) % 16
        mark.texture:SetTexture(SI.media .. string.format("Blood%02d.blp", cell))
        tint(mark.texture)
        mark.texture:SetAlpha(0)
        self.marks[i] = mark
    end
    self:Layout()
    self.blood:Hide()
    self.frame = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "PLAYER_DEAD"}) do
        self.frame:RegisterEvent(event)
    end
    self.frame:SetScript("OnEvent", function(_, event, unit) E:OnEvent(event, unit) end)
    self.frame:SetScript("OnUpdate", function(_, elapsed) E:Update(elapsed) end)
end

local function place(mark, layer, width, height)
    local size = height * mark.size * 2
    mark.texture:SetWidth(size)
    mark.texture:SetHeight(size)
    mark.texture:ClearAllPoints()
    mark.texture:SetPoint("CENTER", layer, "BOTTOMLEFT", width * mark.x, height * mark.y)
end

function E:Layout()
    local width = UIParent:GetWidth()
    local height = UIParent:GetHeight()
    if not width or width < 1 or not height or height < 1 then return end
    for _, mark in ipairs(self.marks) do
        if mark.x then place(mark, self.blood, width, height) end
    end
end

function E:PreviewHealth(fraction)
    self.previewHealth = fraction
    self.previewUntil = GetTime() + 12
end

function E:StopPreview()
    self.previewHealth = nil
    self.previewUntil = nil
end

function E:OnEvent(event, unit)
    if event == "PLAYER_ENTERING_WORLD" then
        self.online = true
        self:Layout()
    elseif event == "PLAYER_LEAVING_WORLD" then
        self.online = false
        self.blood:Hide()
    elseif event == "PLAYER_DEAD" then
        self:StopPreview()
    end
end

function E:Update(elapsed)
    if not SI.db then return end
    elapsed = min(elapsed, 1) -- Ignore loading stalls; no instant jump to hungry.
    local now = GetTime()
    if self.previewUntil and now >= self.previewUntil then self.previewHealth = nil; self.previewUntil = nil end
    if self.fading and now >= (self.layoutAt or 0) then self:Layout(); self.layoutAt = now + 2 end
    if not SI.db.enabled or not self.online then self.blood:Hide() return end
    local alive = SI:IsAlive()
    local hp = self.previewHealth or SI:GetHealthFraction()
    local desiredCount = 0
    if alive and (SI.db.blood or self.previewHealth) and hp < 0.80 then
        local missing = 0.80 - hp + max(0, 0.50 - hp)
        desiredCount = min(MAX_MARKS, 4 * max(1, floor(missing * 50 + 0.5)))
    end
    if desiredCount==0 and not self.fading then return end
    local anyVisible = false
    local strength = SI.db.bloodOpacity * (0.65 + 0.35 * (1 - hp))
    for i, mark in ipairs(self.marks) do
        if i <= desiredCount and not mark.x then
            mark.x = 0.045 + random01() * 0.91
            mark.y = 0.06 + random01() * 0.88
            mark.size = 0.047 + random01() * 0.055
            mark.variation = 0.75 + random01() * 0.25
            local dx, dy = (mark.x - 0.5) / 0.24, (mark.y - 0.5) / 0.25
            if dx * dx + dy * dy < 1 then
                mark.size = mark.size * 0.55
                mark.variation = mark.variation * 0.65
            end
            place(mark, self.blood, UIParent:GetWidth(), UIParent:GetHeight())
        end
        local target = i <= desiredCount and strength * mark.variation or 0
        if not alive then mark.alpha = 0
        else mark.alpha = approach(mark.alpha, target, target > mark.alpha and 0.35 or 1.8, elapsed) end
        if abs(mark.alpha - target) < 0.002 then mark.alpha = target end
        if mark.alpha == 0 and i > desiredCount then mark.x = nil end
        mark.texture:SetAlpha(mark.alpha)
        if mark.alpha > 0 then anyVisible = true end
    end
    self.fading = anyVisible or desiredCount>0
    if anyVisible then self.blood:Show() else self.blood:Hide() end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self,event,name)
    if name ~= "BleedingWounds" then return end
    BloodyScreenDB = BloodyScreenDB or {}
    SI.db = BloodyScreenDB
    for key,value in pairs({color="blue", enabled=true, blood=true, bloodOpacity=0.70}) do
        if SI.db[key] == nil then SI.db[key] = value end
    end
    SI.Effects:Initialize()
    self:UnregisterEvent(event)
end)
SLASH_BLEEDINGWOUNDS1 = "/bleedingwounds"
SlashCmdList["BLEEDINGWOUNDS"] = function(arg)
    arg = arg:lower():match("^%s*(.-)%s*$")
    if arg == "blue" or arg == "red" then
        SI.db.color = arg
        for _,mark in ipairs(E.marks) do tint(mark.texture) end
        SI:Print("Dark " .. arg)
        return
    end
    local n = tonumber(arg)
    if n then SI.Effects:PreviewHealth(SI:Clamp(n,1,100)/100)
    elseif arg == "stop" then SI.Effects:StopPreview()
    else SI:Print("Dark " .. SI.db.color .. ". /bleedingwounds blue | red | 25 | stop") end
end
