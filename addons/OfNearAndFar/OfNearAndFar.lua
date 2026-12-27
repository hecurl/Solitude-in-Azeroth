local SI = {}
function SI:Clamp(n, lo, hi)
    n = tonumber(n) or lo
    if n < lo then return lo end
    if n > hi then return hi end
    return n
end

function SI:Print(message)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffc4b291Of Near and Far|r: " .. tostring(message))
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

-- OfNearAndFar: camera for NPC dialogue, WoW 3.3.5a / Lua 5.1.
-- Native view slot 5 stores the pre-dialogue view; slot 4 stores the unmounted view.
-- SaveView/SetView preserve the real view; no estimated zoom or modern API.

if not SI then return end

local Camera = {}
SI.Camera = Camera

local VIEW_SLOT = 5
local NORMAL_SLOT = 4
local CLOSE_DELAY = 0.20
local POLL_INTERVAL = 0.05

local WINDOW_NAMES = {
    gossip = "GossipFrame",
    quest = "QuestFrame",
    merchant = "MerchantFrame",
    trainer = "ClassTrainerFrame",
    bank = "BankFrame",
    taxi = "TaxiFrame",
    auction = "AuctionFrame",
    stable = "PetStableFrame",
}

local DIALOGUE_EVENTS = {
    GOSSIP_SHOW = { "gossip", "npc" },
    QUEST_GREETING = { "quest", "questnpc" },
    QUEST_DETAIL = { "quest", "questnpc" },
    QUEST_PROGRESS = { "quest", "questnpc" },
    QUEST_COMPLETE = { "quest", "questnpc" },
}

-- These events confirm that an NPC service has opened.
local SERVICE_EVENTS = {
    MERCHANT_SHOW = "merchant",
    TRAINER_SHOW = "trainer",
    BANKFRAME_OPENED = "bank",
    TAXIMAP_OPENED = "taxi",
    AUCTION_HOUSE_SHOW = "auction",
    PET_STABLE_SHOW = "stable",
}

local SERVICE_WINDOWS = {}
for event, kind in pairs(SERVICE_EVENTS) do
    SERVICE_WINDOWS[kind] = true
    DIALOGUE_EVENTS[event] = {kind, "npc"}
end

local CLOSE_EVENTS = {
    GOSSIP_CLOSED = true,
    QUEST_FINISHED = true,
    MERCHANT_CLOSED = true,
    TRAINER_CLOSED = true,
    BANKFRAME_CLOSED = true,
    TAXIMAP_CLOSED = true,
    AUCTION_HOUSE_CLOSED = true,
    PET_STABLE_CLOSED = true,
}

local function Now()
    return GetTime()
end

local function Enabled()
    return SI.db and SI.db.enabled ~= false and SI.db.camera == true
end

local function IsNPC(unit)
    return UnitExists(unit) and not UnitIsPlayer(unit)
end

local function HasInteractionNPC()
    return IsNPC("npc") or IsNPC("questnpc")
end

local function IsMoving()
    return type(GetUnitSpeed) == "function" and GetUnitSpeed("player") > 0
end

local function IsInCombat()
    return (type(InCombatLockdown) == "function" and InCombatLockdown())
        or (type(UnitAffectingCombat) == "function" and UnitAffectingCombat("player"))
end

local function IsDead()
    return type(UnitIsDeadOrGhost) == "function" and UnitIsDeadOrGhost("player")
end

local function AnyWindowShown(windows)
    if not windows then return false end
    for kind in pairs(windows) do
        local frame = _G[WINDOW_NAMES[kind]]
        -- Check the actual dialogue/service frame, never UIParent or the
        -- quest log. IsShown also survives a separate UI-fading addon.
        if frame and frame.IsShown and frame:IsShown() then
            return true
        end
    end
    return false
end

function Camera:ReportError(message)
    self.lastError = message
    if SI.Print then SI:Print(message) end
end

function Camera:ClearSession()
    self.active = false
    self.saved = false
    self.windows = nil
    self.closeAt = nil
    self.invalidSince = nil
    self.openGraceUntil = nil
end

local function restoreSpeed()
    local previous = Camera.previous
    if previous then
        for name, value in pairs(previous) do
            pcall(SetCVar, name, value)
        end
    end
    Camera.previous = nil
    Camera.returnUntil = nil
end

local function slowCamera()
    if Camera.previous then
        if Camera.previous.cameraDistanceMoveSpeed then pcall(SetCVar,"cameraDistanceMoveSpeed", math.min(6, tonumber(Camera.previous.cameraDistanceMoveSpeed))) end
        return
    end
    Camera.previous = {}
    for name, target in pairs({cameraDistanceMoveSpeed = 6, cameraViewBlendStyle = 1}) do
        local ok, value = pcall(GetCVar, name)
        if ok and tonumber(value) then
            Camera.previous[name] = value
            pcall(SetCVar,name, name == "cameraDistanceMoveSpeed" and math.min(tonumber(value), target) or target)
        end
    end
end

local function IsRiding()
    return (type(IsMounted) == "function" and IsMounted())
        or (type(UnitOnTaxi) == "function" and UnitOnTaxi("player"))
        or (type(UnitInVehicle) == "function" and UnitInVehicle("player"))
end

-- Use the native camera motion rather than GetCameraZoom (not required on 3.3.5a).
-- Change only on a mode transition; scrolling remains available in normal and riding modes.
local function prepareReturnSpeed(speed, blend)
    slowCamera()
    local original = Camera.previous and tonumber(Camera.previous.cameraDistanceMoveSpeed)
    local actual = math.max(0.1, math.min(original or speed, speed))
    if original then pcall(SetCVar, "cameraDistanceMoveSpeed", actual) end
    for _, name in ipairs({"cameraSmoothTimeMax", "cameraSmoothTimeMin"}) do
        local readable, value = pcall(GetCVar, name)
        if readable and tonumber(value) and Camera.previous then
            if Camera.previous[name] == nil then Camera.previous[name] = value end
            pcall(SetCVar, name, blend)
        end
    end
    return actual
end

function Camera:PollMount()
    if not Enabled() or IsDead() or self.active or self.returnUntil or self.mountUntil
        or self.pendingDialogue then return end
    local mounted = not not IsRiding()
    if mounted == self.baseMounted then return end
    if mounted then
        if SI:Clamp(SI.db.mountExtra,0,30)==0 then
            self.baseMounted=true
            return
        end
        if type(SaveView) ~= "function" or type(CameraZoomOut) ~= "function" then
            self.baseMounted = true
            self:ReportError("Mounted camera: required camera functions are unavailable.")
            return
        end
        local ok = pcall(SaveView, NORMAL_SLOT)
        if not ok then
            self.baseMounted = true
            self:ReportError("Mounted camera: could not save the normal view.")
            return
        end
        self.mountDistance = SI:Clamp(SI.db.mountExtra,0,30)
        self.mountSaved = true
        self.baseMounted = true
        local extra = SI:Clamp(SI.db.mountExtra, 0, 30)
        if extra > 0 then
            local speed = prepareReturnSpeed(3, 3)
            local zoomOK = pcall(CameraZoomOut, extra)
            if not zoomOK then
                restoreSpeed()
                self:ReportError("Mounted camera: zoom out failed.")
                return
            end
            self.mountUntil = Now() + math.max(3.5, extra / speed + 0.5)
        end
    else
        self.baseMounted = false
        if self.mountSaved then
            self.mountSaved = false
            local speed = prepareReturnSpeed(3, 3)
            local ok = pcall(SetView, NORMAL_SLOT)
            if not ok then self:ReportError("Mounted camera: could not restore the normal view.") end
            self.mountUntil = Now() + math.max(3.5, self.mountDistance / speed + 0.5)
        end
    end
end

function Camera:Restore()
    self.pendingDialogue = nil
    if self.zooming then
        MoveViewInStop()
        self.zooming = false
    end
    local hadSavedView = self.saved
    -- Release first: an error must not leave a loop snapping the camera.
    self:ClearSession()
    if not hadSavedView then return true end

    if type(SetView) ~= "function" then
        self:ReportError("Camera: the saved view could not be restored (SetView is unavailable).")
        return false
    end
    prepareReturnSpeed(2, 3)
    self.returnUntil = Now() + 3.5
    local ok = pcall(SetView, VIEW_SLOT)
    if not ok then
        self:ReportError("Camera: the saved view could not be restored. Camera control has been released.")
    end
    return ok
end

function Camera:Interrupt()
    -- Do not re-enter on another page of the interrupted conversation.
    if self.active then self.suppressedWindows = self.windows end
    self:Restore()
end

function Camera:Begin(kind, unit)
    if not Enabled() or (not SERVICE_WINDOWS[kind] and not IsNPC(unit)) or IsInCombat() or IsMoving() or IsDead() then
        return
    end

    if self.suppressedWindows then
        if AnyWindowShown(self.suppressedWindows) then return end
        self.suppressedWindows = nil
    end

    local now = Now()
    if self.active then
        -- Quest pages and gossip-to-quest transitions belong to one session.
        -- Never save the already zoomed-in camera over the original view.
        self.windows[kind] = true
        self.openGraceUntil = now + CLOSE_DELAY
        self.closeAt = nil
        self.invalidSince = nil
        return
    end

    if type(SaveView) ~= "function" or type(SetView) ~= "function"
        or type(MoveViewInStart) ~= "function" or type(MoveViewInStop) ~= "function" then
        self:ReportError("Camera: this client is missing a required camera function.")
        return
    end

    if not self.returnUntil and not pcall(SaveView, VIEW_SLOT) then
        self:ReportError("Camera: the original view could not be saved; the view was left alone.")
        return
    end

    self.returnUntil = nil
    slowCamera()
    self.saved = true
    self.active = true
    self.windows = { [kind] = true }
    self.openGraceUntil = now + CLOSE_DELAY
    self.closeAt = nil
    self.invalidSince = nil
    self.lastError = nil

    self.zooming = true
    if not pcall(MoveViewInStart, 0.25) then
        self:Restore()
        self:ReportError("Camera: first-person zoom failed; the camera session was stopped.")
    end
end

function Camera:Poll()
    if self.suppressedWindows and not AnyWindowShown(self.suppressedWindows) then
        self.suppressedWindows = nil
    end
    if not self.active then return end

    if not Enabled() or IsInCombat() or IsMoving() or IsDead() then
        self:Interrupt()
        return
    end

    local now = Now()
    if AnyWindowShown(self.windows) then
        self.closeAt = nil
        return
    end

    if HasInteractionNPC() then
        self.invalidSince = nil
    elseif not self.invalidSince then
        self.invalidSince = now
    elseif now - self.invalidSince >= CLOSE_DELAY then
        self:Interrupt()
        return
    end

    -- The Blizzard event handler can show the next frame after ours runs.
    -- Wait briefly so GOSSIP_CLOSED -> QUEST_DETAIL does not restore early.
    if not self.closeAt then
        self.closeAt = math.max(now + CLOSE_DELAY, self.openGraceUntil or 0)
    elseif now >= self.closeAt then
        self:Restore()
    end
end

function Camera:OnEvent(event)
    local dialogue = DIALOGUE_EVENTS[event]
    if dialogue then
        if self.returnUntil or self.mountUntil then
            self.pendingDialogue = {kind = dialogue[1], unit = dialogue[2], checkAt = Now() + 0.35}
        else
            self:Begin(dialogue[1], dialogue[2])
        end
        return
    end

    if CLOSE_EVENTS[event] then
        -- The prior gossip window may close after the next service has opened.
        -- The pending window is checked for visibility when the transition ends.
        if self.active then self.closeAt = Now() + CLOSE_DELAY end
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_DEAD" then
        self:Interrupt()
    elseif event == "PLAYER_LOGOUT" then
        self:Restore()
        if self.mountSaved and type(SetView) == "function" then
            pcall(SetView, NORMAL_SLOT)
        end
        restoreSpeed()
        self.mountUntil = nil
        self.mountSaved = false
        self.baseMounted = false
        self.suppressedWindows = nil
    elseif event == "PLAYER_ENTERING_WORLD" then
        if self.active then self:Restore() end
        self.pendingDialogue = nil
        self.suppressedWindows = nil
    elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED" then
        -- The unit state can update after this event; the poll is authoritative.
        self:PollMount()
    elseif event == "PLAYER_TARGET_CHANGED" then
        -- A selected target is not proof of a conversation. This only checks
        -- an existing session and the dedicated npc / questnpc unit tokens.
        self:Poll()
    end
end

function Camera:ApplySettings()
    if not Enabled() then
        self:Interrupt()
        self.mountUntil = nil
        if self.mountSaved then
            self.mountSaved = false
            prepareReturnSpeed(3, 3)
            pcall(SetView, NORMAL_SLOT)
            self.returnUntil = Now() + 3.5
        elseif not self.returnUntil then
            restoreSpeed()
        end
        self.baseMounted = false
    end
end

function Camera:Initialize()
    if self.initialized then
        self:ApplySettings()
        return
    end
    self.initialized = true
    self:ClearSession()
    self.baseMounted = false

    local frame = CreateFrame("Frame")
    self.frame = frame
    for event in pairs(DIALOGUE_EVENTS) do frame:RegisterEvent(event) end
    for event in pairs(CLOSE_EVENTS) do frame:RegisterEvent(event) end
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("PLAYER_DEAD")
    frame:RegisterEvent("PLAYER_LOGOUT")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    pcall(frame.RegisterEvent, frame, "PLAYER_MOUNT_DISPLAY_CHANGED")
    frame:SetScript("OnEvent", function(_, event) Camera:OnEvent(event) end)
    frame:SetScript("OnUpdate", function(_, elapsed)
        local now = Now()
        if Camera.returnUntil and now >= Camera.returnUntil then restoreSpeed() end
        if Camera.mountUntil and now >= Camera.mountUntil then
            Camera.mountUntil = nil
            restoreSpeed()
        end
        local pending = Camera.pendingDialogue
        if pending and not Camera.returnUntil and not Camera.mountUntil and now >= pending.checkAt then
            Camera.pendingDialogue = nil
            if AnyWindowShown({[pending.kind] = true}) then
                Camera:Begin(pending.kind, pending.unit)
            end
        end
        Camera.elapsed = (Camera.elapsed or 0) + elapsed
        if Camera.elapsed < POLL_INTERVAL then return end
        Camera.elapsed = 0
        Camera:Poll()
        Camera:PollMount()
    end)
    self:ApplySettings()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self,event,name)
    if name ~= "OfNearAndFar" then return end
    CameraAdjusterDB = CameraAdjusterDB or {}
    SI.db = CameraAdjusterDB
    for key,value in pairs({enabled=true, camera=true, mountExtra=8}) do
        if SI.db[key] == nil then SI.db[key] = value end
    end
    SI.Camera:Initialize()
    self:UnregisterEvent(event)
end)
SLASH_OFNEARANDFAR1="/ofnearandfar"
SlashCmdList["OFNEARANDFAR"] = function(arg)
    if not SI.db then return end
    arg = string.lower(arg or "")
    if arg == "on" or arg == "off" then
        SI.db.camera = arg == "on"
        SI.Camera:ApplySettings()
        SI:Print("Camera " .. arg)
        return
    end
    local amount = string.match(arg, "^mount%s+([%d%.]+)$")
    if tonumber(amount) then
        SI.db.mountExtra = SI:Clamp(amount, 0, 30)
        SI:Print("Mounted extra zoom: " .. SI.db.mountExtra .. " (applies on next mount).")
        return
    end
    SI:Print("Camera 2.3 " .. (Enabled() and "on" or "off") .. " | Mount extra: " .. SI.db.mountExtra)
    SI:Print("/ofnearandfar on | off | mount 8")
end
