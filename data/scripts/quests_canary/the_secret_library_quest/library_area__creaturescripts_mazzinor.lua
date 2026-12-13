-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local vortexId = 48673
local actionId = 4952

local creaturescripts_library_mazzinor = CreatureEvent("mazzinorDeath")

function creaturescripts_library_mazzinor.onDeath(creature, corpse, killer, mostDamageKiller, unjustified, mostDamageUnjustified)
	local cPos = creature:getPosition()
	if creature:getName():lower() == "wild knowledge" then
		local vortex = Game.createItem(vortexId, 1, cPos)
		if vortex then
			vortex:setActionId(actionId)
			addEvent(function(cPos)
				local item = Tile(cPos):getItemById(vortexId)
				if item then
					item:remove()
				end
			end, 1 * 1000 * 60, cPos)
		end
	end
end

creaturescripts_library_mazzinor:register()

local creaturescripts_library_mazzinor = CreatureEvent("mazzinorHealth")

function creaturescripts_library_mazzinor.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	primaryDamage, secondaryDamage = math.abs(primaryDamage), math.abs(secondaryDamage) -- FolgaOt: no Canary o dano chega positivo
	creature:addHealth(primaryDamage or secondaryDamage)
	primaryDamage = 0
	secondaryDamage = 0
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

creaturescripts_library_mazzinor:register()
