-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local gravediggerPalanca = Action()

function gravediggerPalanca.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission39"]) == 1 and player:getStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission40"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission40"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "<sizzle> <fizz>")
		player:getPosition():sendMagicEffect(CONST_ME_ENERGYHIT)
	end

	return true
end

QC.aid_A(gravediggerPalanca, 4650)
gravediggerPalanca:register()
