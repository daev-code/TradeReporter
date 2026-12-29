-- A strict stand-in for the client.
local real = _G
ENV, USED, out, frames, timers, calls = {}, {}, {}, {}, {}, {}
now, clockTime = 1000, 1798410000
SECRET = setmetatable({}, {__concat = function() error("secret used") end, __index = function() error("secret used") end})
local OWN = {LazyPig=1, LPCONFIG=1, InstanceTimers=1, InstanceTimersDB=1}
local api = {}
local OPTIONAL = {}
setmetatable(ENV, {__index = function(_, k)
	if real.SV[k] ~= nil then return real.SV[k] end
	if OWN[k] or k:find("^SLASH_") or k:find("^BINDING") or k == "LAZYPIG_KEYCAT" then return nil end
	real.USED[k] = true
	local v = api[k]
	if v == nil and not OPTIONAL[k] then error("undefined global " .. k, 2) end
	return v
end, __newindex = function(_, k, v) real.SV[k] = v end})
SV = setmetatable({}, {__index = function(_, k) return rawget(real, k) and OWN[k] and rawget(real, k) or nil end})
API = api
api._G = ENV
for _, k in ipairs({"ipairs","pairs","select","type","tostring","tonumber","math","string","table","unpack","error","pcall"}) do api[k] = real[k] end
function api.time() return clockTime end
api.date = function(f, t) return os.date("!" .. f, t) end
function api.strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function api.issecretvalue(v) return v == SECRET end
function api.GetTime() return now end

local function log(name) return function(...) local a = {name} for i = 1, select("#", ...) do a[#a+1] = tostring((select(i, ...))) end calls[#calls+1] = table.concat(a, " ") end end
function called(p) local n = 0 for _, c in ipairs(calls) do if c:find(p) then n = n + 1 end end return n end
for _, k in ipairs({"RollOnLoot","ConfirmLootRoll","AcceptGroup","AcceptResurrect","CancelDuel","StartDuel","RepopMe","LeaveBattlefield","Dismount",
	"SelectActiveQuest","SelectAvailableQuest","GetQuestReward","AcceptQuest","AcknowledgeAutoAcceptQuest","CompleteQuest","RepairAllItems","FollowUnit",
	"InspectUnit","Logout","Stuck","InitiateTrade","AcceptTrade","ReloadUI","ClearCursor","StaticPopup_Hide","CancelUnitBuff"}) do api[k] = log(k) end

-- namespaces: only functions the docs know
local function space(name, t) api[name] = setmetatable({}, {__index = function(_, k)
	if not py_ns(name .. "." .. k) then error("no such API " .. name .. "." .. k, 2) end
	if t[k] == nil then error("not mocked " .. name .. "." .. k, 2) end return t[k] end, __newindex = function(_, k, v) t[k] = v end}) end
bags, state = {}, {mods = "", zone = {"World", "none", 0, "", 0, 0, false, 0}, gossip = {}, active = {}, avail = {}, buffs = {}, money = 1e6, cost = 0}
space("C_Timer", {After = function(d, f) timers[#timers+1] = {at = now + d, f = f} end,
	NewTicker = function(d, f) local t = {at = now + d, every = d, f = f} function t:Cancel() self.dead = true end timers[#timers+1] = t return t end})
space("C_CVar", {GetCVar = function(k) return state[k] end, SetCVar = function(k, v) log("SetCVar")(k, v) return true end})
space("C_AddOns", {GetAddOnMetadata = function() return "1.1.0" end})
space("C_Container", {GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end,
	GetContainerItemInfo = function(_, s) return bags[s] end, UseContainerItem = function(b, s) log("UseContainerItem")(b, s) bags[s] = nil end})
items = {}
space("C_Item", {GetItemInfoInstant = function(l) local id = tonumber(l:match("item:(%d+)")) local i = items[id] or {0, 0} return id, "", "", "", 1, i[1], i[2] end,
	GetItemInfo = function() return "n", "l", 0, 1, 1, "", "", 1, "", 1, 25 end})
space("C_CurrencyInfo", {GetCoinTextureString = function(v) return tostring(v) end})
space("C_GossipInfo", {GetOptions = function() return state.gossip end, GetNumAvailableQuests = function() return #state.avail end,
	GetNumActiveQuests = function() return #state.active end, GetActiveQuests = function() return state.active end, GetAvailableQuests = function() return state.avail end,
	ForceGossip = function() return false end, SelectOptionByIndex = log("SelectOption"), SelectActiveQuest = log("GossipActive"), SelectAvailableQuest = log("GossipAvailable")})
space("C_UnitAuras", {GetAuraDataByIndex = function(_, i) return state.buffs[i] end})
space("C_FriendList", {IsFriend = function(g) return g == "friend" end})
space("C_SummonInfo", {GetSummonConfirmTimeLeft = function() return 0 end, ConfirmSummon = log("ConfirmSummon")})
space("C_DeathInfo", {GetSelfResurrectOptions = function() end})

function api.hooksecurefunc(a, b, c) if type(a) == "table" then local f = assert(a[b]) if b == "InteractUnit" then a[b] = function(...) f(...) c(...) end end else assert(api[a], a) end end
function api.GetInstanceInfo() return unpack(state.zone) end
function api.IsInInstance() return state.zone[2] ~= "none", state.zone[2] end
api.IsShiftKeyDown = function() return state.mods:find("S") ~= nil end
api.IsAltKeyDown = function() return state.mods:find("A") ~= nil end
api.IsControlKeyDown = function() return state.mods:find("C") ~= nil end
api.InCombatLockdown = function() return state.combat or false end
api.UnitName = function() return "Dorn" end; api.UnitGUID = function() return "me" end; api.UnitClassBase = function() return "PALADIN", 2 end
api.UnitIsDead = function() return state.dead or false end; api.UnitIsGhost = function() return state.ghost or false end
api.IsMounted = function() return state.mounted or false end
api.IsGuildMember = function(g) return g == "guildie" end
api.GetMaxBattlefieldID = function() return 1 end; api.GetBattlefieldStatus = function() return "none" end; api.GetBattlefieldWinner = function() end
api.GetCorpseRecoveryDelay = function() return 0 end; api.GetNumGroupMembers = function() return 2 end; api.IsInRaid = function() return false end
api.UnitExists = function(u) return u == "party1" end; api.GetUnitName = function() return "Healer" end; api.UnitAffectingCombat = function() return state.healerCombat or false end
api.GetLootRollItemInfo = function(id) local r = rolls[id] if r then return 1, r.name, 1, r.quality or 2, true, r.need ~= false, r.greed ~= false end end
api.GetLootRollItemLink = function(id) local r = rolls[id] return r and "|cff1eff00|Hitem:" .. r.id .. ":0:0:0|h[" .. r.name .. "]|h|r" end
api.GetActiveLootRollIDs = function() return {1} end
api.CanMerchantRepair = function() return true end; api.GetRepairAllCost = function() return state.cost, state.cost > 0 end; api.GetMoney = function() return state.money end
for _, k in ipairs({"GetBindLocation","GetSubZoneText","GetZoneText","GetRealZoneText","GetMinimapZoneText"}) do api[k] = function() return k end end
api.GetNumActiveQuests = function() return 0 end; api.GetNumAvailableQuests = function() return 0 end; api.GetQuestID = function() return 7 end
api.QuestGetAutoAccept = function() return false end; api.IsQuestCompletable = function() return true end; api.GetQuestMoneyToGet = function() return 0 end
api.GetNumQuestChoices = function() return state.choices or 0 end; api.GetCurrentKeyBoardFocus = function() end; api.GetCursorInfo = function() end
api.GetActiveQuestID = function() end; api.GetAvailableQuestInfo = function() end
api.StaticPopup_FindVisible = function(w) return state.popup == w and {} or nil end
filters = {}
api.ChatFrameUtil = {AddMessageEventFilter = function(e, f) assert(py_event(e), e) filters[#filters+1] = {e, f} end}
api.NUM_BAG_SLOTS, api.UISpecialFrames, api.SlashCmdList = 4, {}, {}
for _, k in ipairs({"ERR_ATTACK_MOUNTED","ERR_NOT_WHILE_MOUNTED","ERR_TAXIPLAYERALREADYMOUNTED","SPELL_FAILED_NOT_MOUNTED"}) do api[k] = k end
for _, k in ipairs({"ERR_TRADE_BAG_FULL","ERR_TRADE_TARGET_BAG_FULL","ERR_TRADE_COMPLETE","ERR_TRADE_CANCELLED"}) do api[k] = k; USED[k] = nil end

-- widgets
local TEMPLATES = {BackdropTemplate=1, UIPanelCloseButton=1, UICheckButtonTemplate=1, UIRadioButtonTemplate=1, UIPanelButtonTemplate=1, InputBoxTemplate=1, SecureActionButtonTemplate=1}
local W = {}
local function widget(kind, name, parent, template)
	if template then assert(TEMPLATES[template], "template " .. template) end
	local f = setmetatable({kind = kind, name = name, parent = parent, scripts = {}, shown = true, backdrop = template == "BackdropTemplate"}, {__index = function(self, k)
		if W[k] then return W[k] end
		if k == "SetBackdrop" or k == "SetBackdropColor" or k == "SetBackdropBorderColor" then assert(rawget(self, "backdrop"), "no BackdropTemplate") return function() end end
		if type(k) == "string" and k:find("^[A-Z]") then assert(py_method(k), "no such widget method " .. k) return function() end end
	end})
	if name then api[name] = f OWN[name] = nil; USED[name] = nil end
	frames[#frames+1] = f
	return f
end
function W:RegisterEvent(e) assert(py_event(e), "no such event " .. e) self.ev = self.ev or {} self.ev[e] = true end
function W:UnregisterEvent(e) self.ev[e] = nil end
function W:SetScript(k, f) self.scripts[k] = f end
function W:GetScript(k) return self.scripts[k] end
function W:HookScript(k, f) self.scripts[k] = f end
function W:Show() local was = self.shown self.shown = true if not was and self.scripts.OnShow then self.scripts.OnShow(self) end end
function W:Hide() self.shown = false end
function W:SetShown(s) if s then self:Show() else self:Hide() end end
function W:IsShown() return self.shown end
function W:IsVisible() local f = self while f do if not f.shown then return false end f = f.parent end return true end
function W:SetText(t) self.text = t end
function W:GetText() return self.text end
function W:AddLine(t) self.text = self.text .. "\n" .. t end
function W:AddDoubleLine(a, b) self.text = self.text .. "\n" .. a .. "|" .. b end
function W:SetOwner() end
function W:SetChecked(v) assert(type(v) == "boolean" or v == nil, "SetChecked") self.checked = v end
function W:GetChecked() return self.checked end
function W:GetStringWidth() return 50 end
function W:GetFrameLevel() return 1 end
function W:CreateFontString() return widget("FontString", nil, self) end
function W:CreateTexture() return widget("Texture", nil, self) end
function W:AddMessage(t) out[#out+1] = t end
function W:Click() if self.scripts.OnClick then self.checked = not self.checked self.scripts.OnClick(self, "LeftButton") end end
function api.CreateFrame(kind, name, parent, template) return widget(kind, name, parent, template) end
loot = {}
space("C_PlayerInteractionManager", {InteractUnit = function() end})
api.GetNumLootItems = function() return #loot end
api.GetLootSlotInfo = function(i) return "icon", loot[i].name, 1, nil, 1, loot[i].locked or false end
api.LootSlot = log("LootSlot")
api.IsInGroup = function() return state.method ~= nil end
space("C_PartyInfo", {GetLootMethod = function() return state.method end})
api.Enum = api.Enum or {} api.Enum.LootMethod = {Masterlooter = 2}
api.ERR_INV_FULL, api.ERR_ITEM_MAX_COUNT = "Inventory is full.", "You can't carry any more of those items."
for _, n in ipairs({"LootFrame","UIParent","Minimap","GameTooltip","DEFAULT_CHAT_FRAME","UIErrorsFrame","MerchantFrame","TradeFrame","SendMailFrame","QuestFrameDetailPanel","TradeFrameRecipientNameText"}) do widget("Frame", n) end
api.MerchantFrame.shown, api.QuestFrameDetailPanel.shown, api.TradeFrame.shown, api.SendMailFrame.shown = false, false, false, false

function fire(e, ...) assert(py_event(e), "no such event " .. e) for _, f in ipairs(frames) do if f.ev and f.ev[e] then f.scripts.OnEvent(f, e, ...) end end end
function wait(s)
	local stop = now + s
	while now < stop - 1e-6 do
		now = now + 0.05 clockTime = clockTime + 0.05
		for i = #timers, 1, -1 do local t = timers[i]
			if t.dead then table.remove(timers, i) elseif t.at <= now + 1e-6 then if t.every then t.at = now + t.every else table.remove(timers, i) end t.f(t) end end
		for _, f in ipairs(frames) do if f.scripts.OnUpdate and f:IsVisible() then f.scripts.OnUpdate(f, 0.05) end end
	end
end
function said(p) for _, m in ipairs(out) do if m:find(p, 1, true) then return true end end return false end
function eq(a, b, m) if a ~= b then error((m or "") .. ": got " .. tostring(a) .. ", wanted " .. tostring(b), 2) end end
function option(text) for _, f in ipairs(frames) do if f.kind == "FontString" and f.text == text then return f.parent end end error("no option " .. text) end
