--# items, money and enchant both ways
mine, theirs = {}, {}
API.GetTradePlayerItemInfo = function(i) local t = mine[i] if t then return t[1], 1, t[2], 2, t[3] end end
API.GetTradeTargetItemInfo = function(i) local t = theirs[i] if t then return t[1], 1, t[2], 2, true, t[3] end end
API.GetTradePlayerItemLink = function(i) return "[" .. mine[i][1] .. "]" end
API.GetTradeTargetItemLink = function(i) return theirs[i][1] ~= "Nolink" and "[" .. theirs[i][1] .. "]" or nil end
API.GetPlayerTradeMoney = function() return 0 end
API.GetTargetTradeMoney = function() return 123456 end
API.TradeFrameRecipientNameText:SetText("Bob")
fire("TRADE_SHOW")
mine[1], mine[2], mine[7] = {"Old", 1}, {"Ore", 5}, {"Sword", 1, "Crusader"}
fire("TRADE_ACCEPT_UPDATE", 1, 0)
mine[1] = nil theirs[3] = {"Nolink", 2}
fire("TRADE_ACCEPT_UPDATE", 0, 0) fire("TRADE_ACCEPT_UPDATE", 1, 1)
mine, theirs = {}, {} API.GetTargetTradeMoney = function() return 0 end
fire("TRADE_ACCEPT_UPDATE", 1, 1) fire("TRADE_ACCEPT_UPDATE", 0, 0)
fire("UI_INFO_MESSAGE", 5, "ERR_TRADE_COMPLETE")
eq(said("Received in Trade from Bob"), true, "from") eq(said("Gave in Trade to Bob"), true, "to")
eq(said("5x |r[Ore]"), true, "ore") eq(said("[Old]"), false, "stale item") eq(said("2x |rNolink"), true, "no link")
eq(said("Crusader"), true, "enchant") eq(said("12|cffffd100g |r34|cffe6e6e6s |r56"), true, "money")
--# cancel, bag full, secrets, nil globals
fire("UI_ERROR_MESSAGE", 1, SECRET) fire("UI_ERROR_MESSAGE", 1, "ERR_TRADE_BAG_FULL") fire("UI_INFO_MESSAGE", 1, "ERR_TRADE_CANCELLED") fire("UI_INFO_MESSAGE", 1, "ERR_TRADE_COMPLETE")
eq(said("Error - ERR_TRADE_BAG_FULL"), true) eq(said("Received"), false) API.SlashCmdList.TR("") 
