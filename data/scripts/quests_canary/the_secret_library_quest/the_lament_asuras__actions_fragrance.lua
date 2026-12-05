-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local actions_asura_fragrance = Action()

function actions_asura_fragrance.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Hmmmm, what an infatuating fragrance!")
	player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.Asuras.Fragrance"], os.time() + 10 * 60)
	item:remove(1)

	return true
end

actions_asura_fragrance:id(48495)
actions_asura_fragrance:register()
