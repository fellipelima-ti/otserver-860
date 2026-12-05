-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ferumbrasAscendantTarbazNotes = Action()
function ferumbrasAscendantTarbazNotes.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.aid_of(item) == 54388 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.BasinCounter"]) ~= 8 then
			return false
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Suddenly, you see the big picture. It all makes sense now. And then you despair.")
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.TarbazNotes"], 1)
	elseif QC.aid_of(item) == 54389 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.BasinCounter"]) ~= 8 and player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.TarbazNotes"]) < 1 then
			return false
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Suddenly, you see the latter A. It all makes sense now. And then you now the secret.")
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.TarbazNotes"], 2)
	end
	toPosition:sendMagicEffect(CONST_ME_THUNDER)
	return true
end

QC.aid_A(ferumbrasAscendantTarbazNotes, 54388, 54389)
ferumbrasAscendantTarbazNotes:register()
