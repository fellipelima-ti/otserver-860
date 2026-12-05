-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local cultsOfTibiaMagnifier = Action()
function cultsOfTibiaMagnifier.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local sqm = Position(33296, 32140, 8)
	local tile = Tile(Position(target:getPosition()))

	if not player then
		return true
	end

	if not target or type(target) ~= "userdata" or not target:isItem() then
		return false
	end

	if target:isCreature() then
		return false
	end

	if table.contains({ 1835, 1814, 1809, 1825, 1831 }, target:getId()) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Nothing special. This picture looks genuine.")
		target:getPosition():sendMagicEffect(CONST_ME_POFF)
	elseif target:getPosition() == sqm and target:getId() == 2613 and player:getStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.MotA.Mission"]) == 8 then
		target:getPosition():sendMagicEffect(CONST_ME_POFF)
		player:setStorageValue(QS["Storage.Quest.U11_40.CultsOfTibia.MotA.Mission"], 9)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This is it. It looks like it was painted by a child!")
	end

	return true
end

cultsOfTibiaMagnifier:id(45306)
cultsOfTibiaMagnifier:register()
