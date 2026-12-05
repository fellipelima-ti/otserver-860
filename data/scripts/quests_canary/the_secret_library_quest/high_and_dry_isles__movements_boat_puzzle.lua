-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local movements_isle_color_puzzle = MoveEvent()

function movements_isle_color_puzzle.onStepIn(creature, item, position, fromPosition)
	if not creature:isPlayer() then
		return false
	end

	local player = Player(creature:getId())
	local boatStage = player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.BoatStages"])

	if QC.aid_of(item) == 4936 then
		if boatStage < 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You see the scattered parts of a wrecked ship. Miraculously the ship telescope survived the wreckm it seems still to be intact.")
			player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.BoatStages"], 1)
		elseif boatStage >= 1 and boatStage < 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "There are still some loose planks and hawsers. You can't use the raft like this, it will sink for sure.")
		end
	elseif QC.aid_of(item) == 4937 then
		if boatStage <= 1 then
			if player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.Hawser"]) == 1 then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You use the hawser to lash up the loose planks. The raft should be seaworthy now.")
				if player:getItemCount(48707) >= 1 then
					player:removeItem(48707, 1)
				end
				player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.BoatStages"], 2)
			else
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You see the scattered parts of a wrecked ship. Miraculously the ship telescope survived the wreck it seems still to be intact.")
			end
		elseif boatStage == 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Witout any points of orientation you will never find your way back. Try to find a way to improve your navigation.")
		elseif boatStage == 3 then
			player:teleportTo(Position(32187, 32473, 7))
			if player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.Questline"]) < 3 then
				player:setStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.SmallIslands.Questline"], 3)
			end
		end
	end

	return true
end

QC.aid_M(movements_isle_color_puzzle, 4936, 4937)
movements_isle_color_puzzle:register()
