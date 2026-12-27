-- Dumb Map 10.1 | WoW 3.3.5a
local arrowHidden = true
local elapsed = 0
local smallMapPending = false
local hooksInstalled = false
local buttonsHooked = setmetatable({}, {__mode="k"})
local playerHitbox, savedEnter, savedMouseEnabled, hitboxHooked
local savedPlayerAlpha, savedEffectAlpha
local pingFrame, pingHooked
local optionsPanel, otherCheck, mapButton

local options = { showAll = false }
-- Optional pin visibility is intentionally independent of the legacy
-- v8 per-category saved variables. The default is to hide all optional pins.
local pinStates = setmetatable({}, { __mode = "k" })

local originalShowArrow = ShowWorldMapArrowFrame
local originalPing = WorldMapFrame_PingPlayerPosition

local function say(message)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff80c0ffDumb Map:|r " .. message)
    end
end

local function setupPlayerHitbox()
    local f = WorldMapPlayer
    if not f then return end
    if playerHitbox ~= f then
        playerHitbox = f
        savedPlayerAlpha = f:GetAlpha()
        savedEnter = f:GetScript("OnEnter")
        savedMouseEnabled = f:IsMouseEnabled()
        hitboxHooked = false
    end
    if not hitboxHooked then
        hitboxHooked = true
        f:HookScript("OnShow", function(self)
            if arrowHidden then
                self:EnableMouse(false)
                self:SetAlpha(0)
            end
        end)
    end
end

local function setupPing()
    local f = WorldMapPing
    if not f then return end
    if pingFrame ~= f then
        pingFrame = f
        pingHooked = false
    end
    if not pingHooked then
        pingHooked = true
        f:HookScript("OnShow", function(self)
            if arrowHidden then
                self:SetAlpha(0)
                self:Hide()
            end
        end)
    end
end

local function stopPing()
    if not WorldMapPing then return end
    WorldMapPing:SetAlpha(0)
    WorldMapPing:Hide()
    WorldMapPing.timer = 0
    WorldMapPing.fadeOut = nil
end

-- The map-open ping is created before the map's first visible frame.
if type(originalPing) == "function" then
    WorldMapFrame_PingPlayerPosition = function(...)
        if arrowHidden then
            stopPing()
            return
        end
        return originalPing(...)
    end
end

-- This arrow is a CWorldMap-created effect rather than a Lua texture.
if type(originalShowArrow) == "function" then
    ShowWorldMapArrowFrame = function(visible)
        if arrowHidden then
            return originalShowArrow(nil)
        end
        return originalShowArrow(visible)
    end
end

local function applyArrow()
    setupPlayerHitbox()
    setupPing()
    if arrowHidden then
        if type(originalShowArrow) == "function" then originalShowArrow(nil) end
        if PlayerArrowEffectFrame then
            savedEffectAlpha = savedEffectAlpha or PlayerArrowEffectFrame:GetAlpha()
            PlayerArrowEffectFrame:SetAlpha(0)
        end
        stopPing()
        if playerHitbox then
            if playerHitbox:GetScript("OnEnter") then
                playerHitbox:SetScript("OnEnter", nil)
            end
            playerHitbox:EnableMouse(false)
            playerHitbox:SetAlpha(0)
            if WorldMapTooltip and WorldMapTooltip:GetOwner() == playerHitbox then
                WorldMapTooltip:Hide()
            end
        end
    else
        if PlayerArrowEffectFrame and savedEffectAlpha then
            PlayerArrowEffectFrame:SetAlpha(savedEffectAlpha)
            savedEffectAlpha = nil
        end
        if WorldMapPing then WorldMapPing:SetAlpha(1) end
        if playerHitbox then
            playerHitbox:SetAlpha(savedPlayerAlpha)
            playerHitbox:SetScript("OnEnter", savedEnter)
            playerHitbox:EnableMouse(savedMouseEnabled)
        end
    end
end

local function isMapContent(f)
    if f == WorldMapPlayer or f == WorldMapPing or f == PlayerArrowEffectFrame
        or f == WorldMapDetailFrame or f == WorldMapFrame or f == WorldMapButton
        or f == WorldMapHighlight then return false end
    local name = f:GetName() or ""
    return not string.find(name, "^WorldMapDetail")
end

local function applyPinState(f)
    if not f then return end
    if not isMapContent(f) then return end
    local state = pinStates[f]
    if options.showAll then
        if state then
            if state.alpha ~= nil then f:SetAlpha(state.alpha) end
            if state.mouse ~= nil then f:EnableMouse(state.mouse) end
            pinStates[f] = nil
        end
    else
        if not state then
            state = { alpha = f:GetAlpha(), mouse = f:IsMouseEnabled() }
            pinStates[f] = state
        end
        f:SetAlpha(0)
        f:EnableMouse(false)
    end
end

local function hookPin(f)
    if not f or not f.HookScript or not f.IsMouseEnabled or not f.EnableMouse then return end
    if not buttonsHooked[f] then
        buttonsHooked[f] = true
        f:HookScript("OnShow", function(self)
            applyPinState(self)
        end)
    end
    applyPinState(f)
end

local function applyPins()
    -- These two frame layers contain Blizzard's quest location dots/blobs.
    hookPin(WorldMapPOIFrame)
    hookPin(WorldMapBlobFrame)

    for i = 1, (NUM_WORLDMAP_POIS or 0) do
        hookPin(_G["WorldMapFramePOI" .. i])
    end
    for i = 1, (MAX_RAID_MEMBERS or 40) do
        hookPin(_G["WorldMapRaid" .. i])
    end
    for i = 1, (MAX_PARTY_MEMBERS or 4) do
        local f = _G["WorldMapParty" .. i]
        if f then hookPin(f) end
    end
    for i = 1, (NUM_WORLDMAP_FLAGS or 4) do
        hookPin(_G["WorldMapFlag" .. i])
    end
    for i = 1, 40 do
        hookPin(_G["WorldMapVehicle" .. i])
        hookPin(_G["WorldMapGraveyard" .. i])
        hookPin(_G["WorldMapCorpse" .. i])
    end

    -- This limited scan catches custom HD-client / addon pin buttons
    -- without suppressing party markers or the map's background artwork.
    if WorldMapButton then
        local children = { WorldMapButton:GetChildren() }
        for i = 1, #children do
            local f = children[i]
            if isMapContent(f) then
                hookPin(f)
            end
        end
    end
end

local function refreshPins()
    -- Let Blizzard update the current zone to restore pins that are now ON.
    -- Do not call :Show() on previously hidden pins, which can expose stale
    -- icons from a different zone or reveal party members who are not nearby.
    if WorldMapFrame and WorldMapFrame:IsShown() then
        if type(WorldMapFrame_Update) == "function" then WorldMapFrame_Update() end
        if type(WorldMapFrame_UpdateMap) == "function" then WorldMapFrame_UpdateMap() end
        if type(WorldMapFrame_UpdateUnits) == "function" then
            WorldMapFrame_UpdateUnits("WorldMapRaid", "WorldMapParty")
        end
    end
    applyPins()
end

local function makeSmallMap()
    if SetCVar then pcall(SetCVar,"miniWorldMap", "1") end
    if WorldMapFrame and WORLDMAP_SETTINGS and WORLDMAP_WINDOWED_SIZE
       and WORLDMAP_SETTINGS.size ~= WORLDMAP_WINDOWED_SIZE
       and type(WorldMap_ToggleSizeDown) == "function" then
        WorldMap_ToggleSizeDown()
    end
end

local function addText(parent, font, message, x, y)
    local line = parent:CreateFontString(nil, "ARTWORK", font)
    line:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    line:SetText(message)
    return line
end

local function updateChecks()
    if otherCheck then
        otherCheck:SetChecked(options.showAll == true)
    end
end

local function setAll(value)
    options.showAll = value and true or false
    local wasHidden = arrowHidden
    arrowHidden = not options.showAll
    applyArrow()
    if wasHidden and not arrowHidden and type(originalShowArrow)=="function"
        and WorldMapFrame and WorldMapFrame:IsShown() and WorldMapPlayer and WorldMapPlayer:IsShown() then
        originalShowArrow(true)
    end
    if not DumbMapSettings then DumbMapSettings = {} end
    DumbMapSettings.showAll = options.showAll
    updateChecks()
    if optionsPanel and optionsPanel.refresh then optionsPanel:refresh() end
    refreshPins()
    say("World-map markers " .. (options.showAll and "SHOWN" or "HIDDEN"))
end

local function createSettingsPanel()
    if optionsPanel then return optionsPanel end
    local panel = CreateFrame("Frame", "DumbMapOptions", UIParent)
    panel.name = "Dumb Map"
    panel:Hide()

    addText(panel, "GameFontNormalLarge", "Dumb Map", 16, -16)
    addText(panel, "GameFontHighlight", "Includes your position, party, flight points, quests and other pins.", 16, -65)
    local check = CreateFrame("CheckButton", "DumbMapOtherCheck", panel, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", panel, "TOPLEFT", 17, -144)
    check:SetHitRectInsets(0, 0, 0, 0)
    check:EnableMouse(true)
    check:RegisterForClicks("LeftButtonUp")
    local checkText = _G[check:GetName() .. "Text"]
    if checkText then
        checkText:SetText("Show all markers")
        checkText:SetTextColor(1, 0.86, 0.2)
    end
    check:SetScript("OnClick", function(self)
        setAll(self:GetChecked() == true or self:GetChecked() == 1)
    end)
    otherCheck = check

    -- A second ordinary button provides a robust backup in custom HD clients,
    -- independent of the CheckButton's template and click hit area.
    local toggle = CreateFrame("Button", "DumbMapToggle", panel, "UIPanelButtonTemplate")
    toggle:SetWidth(155)
    toggle:SetHeight(24)
    toggle:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -193)
    toggle:SetScript("OnClick", function() setAll(not options.showAll) end)
    panel.toggle = toggle

    addText(panel, "GameFontHighlightSmall", "Your choice is saved for the next login.", 18, -239)
    panel.refresh = function(self)
        updateChecks()
        if self.toggle then self.toggle:SetText(options.showAll and "Hide all markers" or "Show all markers") end
    end
    panel.default = function(self)
        setAll(false)
        self:refresh()
    end
    if type(InterfaceOptions_AddCategory) == "function" then
        InterfaceOptions_AddCategory(panel)
    end
    optionsPanel = panel
    panel:refresh()
    return panel
end

local function openSettings()
    local panel = createSettingsPanel()
    -- The WotLK world map often occupies the full screen / captures mouse
    -- input. Close it BEFORE showing Interface Options to make clicks work.
    if WorldMapFrame and WorldMapFrame:IsShown() then
        if type(HideUIPanel) == "function" then
            HideUIPanel(WorldMapFrame)
        else
            WorldMapFrame:Hide()
        end
    end
    if type(InterfaceOptionsFrame_OpenToCategory) == "function" then
        InterfaceOptionsFrame_OpenToCategory(panel)
    else
        say("Use /dumbmap on or /dumbmap off to change all markers.")
    end
end

local function createMapButton()
    if mapButton or not WorldMapFrame or not WorldMapFrameCloseButton then return end
    mapButton = CreateFrame("Button", "DumbMapMapButton", WorldMapFrame, "UIPanelButtonTemplate")
    mapButton:SetWidth(64)
    mapButton:SetHeight(22)
    mapButton:SetText("Icons")
    -- Anchor next to the moving close button so the control follows
    -- Blizzard's small/full map layouts.
    mapButton:SetPoint("RIGHT", WorldMapFrameCloseButton, "LEFT", -62, 0)
    mapButton:SetFrameStrata("DIALOG")
    mapButton:SetFrameLevel(220)
    mapButton:SetScript("OnClick", openSettings)
end

local function installMapHooks()
    if hooksInstalled or not WorldMapFrame then return end
    hooksInstalled = true
    WorldMapFrame:HookScript("OnShow", function()
        applyArrow()
        applyPins()
        createMapButton()
    end)
    WorldMapFrame:HookScript("OnHide", function()
        smallMapPending = true
    end)
    if hooksecurefunc then
        if type(WorldMapFrame_Update) == "function" then
            hooksecurefunc("WorldMapFrame_Update", applyPins)
        end
        if type(WorldMapFrame_UpdateMap) == "function" then
            hooksecurefunc("WorldMapFrame_UpdateMap", applyPins)
        end
        if type(WorldMap_CreatePOI) == "function" then
            hooksecurefunc("WorldMap_CreatePOI", applyPins)
        end
        if type(WorldMapFrame_DisplayQuests) == "function" then
            hooksecurefunc("WorldMapFrame_DisplayQuests", applyPins)
        end
    end
end

local monitor = CreateFrame("Frame")
monitor:RegisterEvent("ADDON_LOADED")
monitor:RegisterEvent("PLAYER_LOGIN")
monitor:RegisterEvent("WORLD_MAP_UPDATE")
monitor:SetScript("OnEvent", function(self, event, addonName)
    if event == "ADDON_LOADED" then
        if addonName ~= "DumbMap" then return end
        if type(DumbMapSettings) ~= "table" then DumbMapSettings = {} end
        if type(DumbMapSettings.showAll) ~= "boolean" then
            DumbMapSettings.showAll = DumbMapSettings.showOther == true
        end
        options.showAll = DumbMapSettings.showAll
        arrowHidden = not options.showAll
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        makeSmallMap()
        installMapHooks()
        createMapButton()
        createSettingsPanel()
    end
    applyArrow()
    applyPins()
end)

monitor:SetScript("OnUpdate", function(self, dt)
    if smallMapPending then
        smallMapPending = false
        if WorldMapFrame and not WorldMapFrame:IsShown() then
            makeSmallMap()
        end
    end
    elapsed = elapsed + dt
    if elapsed >= 0.15 then
        elapsed = 0
        if WorldMapFrame and WorldMapFrame:IsShown() then
            if arrowHidden then applyArrow() end
            applyPins()
        end
    end
end)

SLASH_DUMBMAP1="/dumbmap"
SlashCmdList["DUMBMAP"] = function(msg)
    msg = string.lower(msg or "")
    msg = string.gsub(msg, "^%s+", "")
    msg = string.gsub(msg, "%s+$", "")
    local a, b = string.match(msg, "^(%a+)%s+(%a+)$")
    if msg == "toggle" then setAll(not options.showAll)
    elseif msg == "on" or (a == "other" and b == "on") then
        setAll(true)
    elseif msg == "off" or (a == "other" and b == "off") then
        setAll(false)
    elseif msg == "help" then
        say("Click Icons on the map or type /dumbmap for Interface > AddOns options.")
        say("/dumbmap on = show all markers; /dumbmap off = hide them.")
    else
        openSettings()
    end
end
