-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local skullPosition = Position(33348, 32117, 10)

local actions_museum_sample_blood = Action()

function actions_museum_sample_blood.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if target:getPosition() == skullPosition and player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.MoTA.SkullSample"]) ~= 1 then
		item:remove(1)
		player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.MoTA.SkullSample"], 1)
	end

	return true
end

actions_museum_sample_blood:id(47874)
actions_museum_sample_blood:register()
