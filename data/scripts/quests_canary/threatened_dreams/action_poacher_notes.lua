-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ThreatenedDreams = QSTabela("Storage.Quest.U11_40.ThreatenedDreams")
local poacherNotes = Action()
function poacherNotes.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(ThreatenedDreams.Mission01[1]) == 7 and player:getStorageValue(ThreatenedDreams.Mission01.PoacherNotes) < 1 then
		player:addItem(45242, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found notes of a poacher.")
		player:setStorageValue(ThreatenedDreams.Mission01.PoacherNotes, 1)
	else
		player:sendCancelMessage("It is empty.")
	end

	return true
end

QC.aid_A(poacherNotes, 20002)
poacherNotes:register()
