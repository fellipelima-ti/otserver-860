-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local morik = MoveEvent()

function morik.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 51 then
		-- StorageValue for Questlog 'Mission 10: The Final Battle'
		player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission10"], 3)
		player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 52)
		player:say(
			"It seems by defeating Azerus you have stopped this army from entering your world! \z
			Better leave this ghastly place forever.",
			TALKTYPE_MONSTER_SAY
		)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	end
	return true
end

morik:type("stepin")
QC.uid_M(morik, 3087)
morik:register()
