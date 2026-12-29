----------------------------------------------------------------------------------------------------
-- TradeReporter by Madamsmall
-- Reports in your chat window any items or money given or received in a trade.
--
-- 1.1.0: an offer that changed between two accepts is no longer reported with its old items,
-- an item whose link is missing no longer stops the report, and nothing is global any more.
----------------------------------------------------------------------------------------------------
local ADDON = ...
local ENCHANT_SLOT = 7

local partner = ""
local offer -- what both sides showed when the player last accepted

local function color(message)
	return "|cffA0B5FA" .. message .. "|r"
end

local function say(message)
	DEFAULT_CHAT_FRAME:AddMessage(message)
end

local function money(amount)
	local gold = math.floor(amount / 10000)
	local silver = math.floor(amount / 100) % 100
	return string.format("%d|cffffd100g |r%02d|cffe6e6e6s |r%02d|cffc8602cc|r", gold, silver, amount % 100)
end

local function readPartner()
	local name = TradeFrameRecipientNameText:GetText()
	if name and name ~= "" then partner = name end
end

-- The seventh slot is not traded: an enchant shown there was cast by the other side.
local function readSide(itemInfo, itemLink, enchantPosition)
	local side = { items = {} }
	for slot = 1, ENCHANT_SLOT do
		local name, _, quantity = itemInfo(slot)
		if name then
			local link = itemLink(slot) or name
			if slot < ENCHANT_SLOT then
				table.insert(side.items, { link = link, quantity = quantity or 1 })
			else
				local enchant = select(enchantPosition, itemInfo(slot))
				if enchant then side.enchant = { name = enchant, link = link } end
			end
		end
	end
	return side
end

local function readOffer()
	local mine = readSide(GetTradePlayerItemInfo, GetTradePlayerItemLink, 5)
	local theirs = readSide(GetTradeTargetItemInfo, GetTradeTargetItemLink, 6)
	mine.money = tonumber(GetPlayerTradeMoney()) or 0
	theirs.money = tonumber(GetTargetTradeMoney()) or 0
	-- the window may already be empty when the last accept arrives: keep what was seen before
	if offer and #mine.items + #theirs.items + mine.money + theirs.money == 0 and not mine.enchant and not theirs.enchant then
		return
	end
	offer = { mine = mine, theirs = theirs }
end

local function reportSide(title, side, enchant)
	local titled = false
	local function line(text)
		if not titled then
			titled = true
			say(color("TR: " .. title .. partner .. ": "))
		end
		say(text)
	end
	for _, item in ipairs(side.items) do
		line(color("TR: " .. item.quantity .. "x ") .. item.link)
	end
	if enchant then
		line(color("TR: Enchant [") .. enchant.name .. color("] applied to ") .. enchant.link)
	end
	if side.money > 0 then
		line(color("TR: ") .. money(side.money))
	end
end

local function reset()
	partner, offer = "", nil
end

local frame = CreateFrame("Frame", "TradeReporter")
for _, event in ipairs({ "UI_ERROR_MESSAGE", "UI_INFO_MESSAGE", "TRADE_ACCEPT_UPDATE", "TRADE_SHOW", "PLAYER_LOGIN" }) do
	frame:RegisterEvent(event)
end

frame:SetScript("OnEvent", function(_, event, arg1, message)
	if event == "PLAYER_LOGIN" then
		say(color("TradeReporter: Loaded v" .. C_AddOns.GetAddOnMetadata(ADDON, "Version")))
	elseif event == "TRADE_SHOW" then
		reset()
	elseif event == "TRADE_ACCEPT_UPDATE" then
		readPartner()
		if arg1 == 1 then readOffer() end
	elseif type(message) ~= "string" or issecretvalue(message) then
		return
	elseif message == ERR_TRADE_BAG_FULL or message == ERR_TRADE_TARGET_BAG_FULL then
		say(color("TR: Error - " .. message))
	elseif message == ERR_TRADE_COMPLETE then
		say(color("TR: " .. message))
		if offer then
			reportSide("Received in Trade from ", offer.theirs, offer.mine.enchant)
			reportSide("Gave in Trade to ", offer.mine, offer.theirs.enchant)
		end
		reset()
	elseif message == ERR_TRADE_CANCELLED then
		say(color("TR: " .. message))
		reset()
	end
end)

SLASH_TR1, SLASH_TR2 = "/tr", "/tradereporter"
SlashCmdList.TR = function()
	say(color("TradeReporter: Loaded v" .. C_AddOns.GetAddOnMetadata(ADDON, "Version")))
end
