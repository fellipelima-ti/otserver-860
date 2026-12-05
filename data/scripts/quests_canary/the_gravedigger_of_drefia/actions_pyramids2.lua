-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	[4663] = { QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission38"], QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission62"] },
	[4664] = { QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission38a"], QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission63"] },
	[4665] = { QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission38b"], QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission64"] },
	[4666] = { QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission38c"], QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission65"] },
	[4667] = { QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission38c"], QS["Storage.Quest.U10_10.TheGravediggerOfDrefia.Mission66"] },
}

local gravediggerPyramids2 = Action()
function gravediggerPyramids2.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local cStorages = config[target.actionid]
	if not cStorages then
		return true
	end

	if player:getStorageValue(cStorages[1]) == 1 and player:getStorageValue(cStorages[2]) < 1 then
		player:setStorageValue(cStorages[2], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "<screeeech> <squeak> <squeaaaaal>")
		player:getPosition():sendMagicEffect(CONST_ME_ENERGYHIT)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Mission already completed here!")
	end
	return true
end

gravediggerPyramids2:id(38932)
gravediggerPyramids2:register()
