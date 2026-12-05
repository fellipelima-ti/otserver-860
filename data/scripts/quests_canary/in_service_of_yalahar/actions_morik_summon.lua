-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local inServiceYalaharMorik = Action()
function inServiceYalaharMorik.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.uid_of(item) == 1015 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 31 and player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MorikSummon"]) < 1 then
			local ret = Game.createMonster("Morik the Gladiator", fromPosition)
			ret:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MorikSummon"], 1)
		end
	end
	return true
end

QC.uid_A(inServiceYalaharMorik, 1015)
inServiceYalaharMorik:register()
