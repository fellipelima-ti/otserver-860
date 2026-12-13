-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ferumbrasSoulSplinter = CreatureEvent("FerumbrasSoulSplinterDeath")

function ferumbrasSoulSplinter.onDeath(creature, corpse, lasthitkiller, mostdamagekiller, lasthitunjustified, mostdamageunjustified)
	local monster = Game.createMonster("ferumbras essence", creature:getPosition(), true, true)
	if not monster then
		print("[ferumbrasSoulSplinter.onDeath] cannot create monster on position {}", creature:getPosition():toString())
		return true
	end
	return true
end

ferumbrasSoulSplinter:register()

local ferumbrasEssenceImmortal = CreatureEvent("FerumbrasEssenceImmortal")
function ferumbrasEssenceImmortal.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage) -- FolgaOt: no Canary o dano chega positivo
	return 0, 0, 0, 0
end

ferumbrasEssenceImmortal:register()
