-- Leave UIParent, dialogue windows and other addons' overlays alone.
local hud = {
 "PlayerFrame","TargetFrame","FocusFrame","PetFrame","BuffFrame","TemporaryEnchantFrame",
 "MinimapCluster","MainMenuBar","MainMenuBarArtFrame","MultiBarBottomLeft","MultiBarBottomRight",
 "MultiBarRight","MultiBarLeft","ShapeshiftBarFrame","PossessBarFrame","PetActionBarFrame",
 "MainMenuBarBackpackButton","ObjectiveTrackerFrame","WatchFrame","QuestWatchFrame",
 "ChatFrameMenuButton","SocialsMicroButton","ConsolidatedBuffs","MainMenuBarMaxLevelBar",
 "MainMenuExpBar","ReputationWatchBar","PartyMemberFrame1","PartyMemberFrame2",
 "PartyMemberFrame3","PartyMemberFrame4","DurabilityFrame","ZoneTextFrame","SubZoneTextFrame"
}
for i=1,10 do
 for _,tail in ipairs({"","Tab","ButtonFrame"}) do hud[#hud+1]="ChatFrame"..i..tail end
end
local windows = {
 "GameMenuFrame","WorldMapFrame","CharacterFrame","SpellBookFrame","QuestLogFrame",
 "MerchantFrame","GossipFrame","QuestFrame","LootFrame","TradeFrame","BankFrame",
 "MailFrame","TaxiFrame","AuctionFrame","FriendsFrame","InterfaceOptionsFrame",
 "TradeSkillFrame","WhisperingAvatarSettings","ChatFrameEditBox","GameTooltip","VehicleMenuBar"
}
for i=1,13 do windows[#windows+1]="ContainerFrame"..i end
for i=1,4 do windows[#windows+1]="StaticPopup"..i end
local clock=CreateFrame("Frame")
local cfg,rest,level,checkAt=nil,0,1,0
local saved={}
local function paint(value)
 if value==1 then
  for frame,alpha in pairs(saved) do frame:SetAlpha(alpha) saved[frame]=nil end
 else
  for _,name in ipairs(hud) do
   local frame=_G[name]
   if frame and frame:IsVisible() then
    local parent=frame:GetParent()
    while parent and not saved[parent] do parent=parent:GetParent() end
    if not parent then
     saved[frame]=saved[frame] or frame:GetAlpha()
     frame:SetAlpha(saved[frame]*value)
    end
   end
  end
 end
 level=value
end
local function wake()
 paint(1)
 rest=GetTime()+(cfg and cfg.delay or 5)
end
local function busy()
 if InCombatLockdown() or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player")
  or UnitExists("target") or UnitCastingInfo("player") or UnitChannelInfo("player")
  or UnitHealth("player")<UnitHealthMax("player")*.85 then return true end
 if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then return true end
 local focus=GetMouseFocus()
 if focus and focus~=WorldFrame and focus~=UIParent then return true end
 for _,name in ipairs(windows) do
  local frame=_G[name]
  if frame and frame:IsVisible() then return true end
 end
 for _,name in ipairs(hud) do
  local frame=_G[name]
  if frame and frame:IsVisible() and MouseIsOver(frame) then return true end
 end
end
clock:SetScript("OnUpdate",function(_,dt)
 if not cfg or not cfg.enabled then return end
 local now=GetTime()
 if now>=checkAt then
  checkAt=now+.08
  if busy() then wake() return end
  if level==0 then paint(0) end
 end
 if now>=rest and level>0 then paint(math.max(0,level-dt/1.4)) end
end)
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_REGEN_DISABLED",
 "PLAYER_REGEN_ENABLED","PLAYER_TARGET_CHANGED","PLAYER_DEAD","CHAT_MSG_WHISPER",
 "CHAT_MSG_PARTY","CHAT_MSG_RAID","LOOT_OPENED","BAG_UPDATE","UNIT_SPELLCAST_START"}) do
 clock:RegisterEvent(event)
end
clock:SetScript("OnEvent",function(_,event,unit)
 if event=="PLAYER_LOGIN" then
  if type(HUDNullifierSettings)~="table" then HUDNullifierSettings={} end
  cfg=HUDNullifierSettings
  cfg.enabled=cfg.enabled~=false
  cfg.delay=math.max(1,math.min(60,tonumber(cfg.delay) or 5))
 end
 if event~="UNIT_SPELLCAST_START" or unit=="player" then wake() end
end)
SLASH_HUDNULLIFIER1="/hudnullifier"
SlashCmdList.HUDNULLIFIER=function(msg)
 local arg=msg:lower():match("^%s*(.-)%s*$")
 if arg=="off" or arg=="on" then cfg.enabled=arg=="on"
 elseif tonumber(arg) then cfg.delay=math.max(1,math.min(60,tonumber(arg))) end
 wake()
 print("HUD Nullifier "..(cfg.enabled and "on" or "off").." / "..cfg.delay.." seconds. /hudnullifier on, off, or 1-60")
end
