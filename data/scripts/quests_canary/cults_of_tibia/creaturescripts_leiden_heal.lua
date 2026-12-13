-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local leidenHeal = CreatureEvent("LeidenHeal")
function leidenHeal.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage) -- FolgaOt: no Canary o dano chega positivo
	if attacker and attacker:isPlayer() then
		primaryType = COMBAT_HEALING
		secondaryType = primaryType
		if primaryDamage < 0 then
			primaryDamage = primaryDamage * -1
		end
		secondaryDamage = primaryDamage
		creature:addHealth(primaryDamage < 0 and -primaryDamage or primaryDamage)
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

leidenHeal:register()
