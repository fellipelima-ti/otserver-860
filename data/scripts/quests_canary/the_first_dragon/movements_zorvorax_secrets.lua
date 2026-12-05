-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local UniqueTable = {
	[25002] = {
		storage = QS["Storage.Quest.U11_02.TheFirstDragon.DesertTile"],
		msg = "You enter the beautiful oasis. By visiting this sacred site you're infused with the power of water bringing life to the desert.",
	},
	[25003] = {
		storage = QS["Storage.Quest.U11_02.TheFirstDragon.StoneSculptureTile"],
		msg = "You enter the circle of trees and flowers. By visiting this sacred site you're infused with the power of nature and plants.",
	},
	[25004] = {
		storage = QS["Storage.Quest.U11_02.TheFirstDragon.SuntowerTile"],
		msg = "You entered the suntower of Ab'dendriel. By visiting this sacred site you're infused with the power of the life-giving sun.",
	},
}

local zorvoraxSecrets = MoveEvent()

function zorvoraxSecrets.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local setting = UniqueTable[QC.aid_of(item)]
	if not setting then
		return true
	end

	if player:getStorageValue(setting.storage) < 1 then
		player:setStorageValue(setting.storage, 1)
		player:setStorageValue(QS["Storage.Quest.U11_02.TheFirstDragon.SecretsCounter"], player:getStorageValue(QS["Storage.Quest.U11_02.TheFirstDragon.SecretsCounter"]) + 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, setting.msg)
		return true
	end
	return true
end

for index, value in pairs(UniqueTable) do
	QC.aid_M(zorvoraxSecrets, index)
end

zorvoraxSecrets:register()
