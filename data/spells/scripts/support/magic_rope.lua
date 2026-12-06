function onCastSpell(creature, variant)
	local position = creature:getPosition()
	position:sendMagicEffect(CONST_ME_POFF)

	-- FolgaOt: saida de hunt por corda (data/lib/core/helblazer_cavernas.lua)
	local saida = folgaotSaidaCorda and folgaotSaidaCorda(position)
	if saida then
		creature:teleportTo(saida, false)
		saida:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	local tile = Tile(position)
	if not table.contains(ropeSpots, tile:getGround():getId()) and not tile:getItemById(14435) and not tile:getItemById(32935) then
		creature:sendCancelMessage(RETURNVALUE_NOTPOSSIBLE)
		return false
	end

	tile = Tile(position:moveUpstairs())
	if not tile then
		creature:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
		return false
	end

	creature:teleportTo(position, false)
	position:sendMagicEffect(CONST_ME_TELEPORT)
	return true
end
