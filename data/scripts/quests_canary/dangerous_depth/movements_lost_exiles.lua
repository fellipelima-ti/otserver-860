-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lostExiles = MoveEvent()

function lostExiles.onStepIn(creature, position, fromPosition, toPosition)
	if not creature or not creature:isMonster() then
		return true
	end

	local pos = creature:getPosition()
	local fromPos = Position(pos.x - 5, pos.y - 5, pos.z)
	local toPos = Position(pos.x + 5, pos.y + 5, pos.z)
	if creature:getName():lower() == "captured dwarf" then
		for x = fromPos.x, toPos.x do
			for y = fromPos.y, toPos.y do
				for z = fromPos.z, toPos.z do
					if Tile(Position(x, y, z)) then
						if Tile(Position(x, y, z)) then
							local creature = Tile(Position(x, y, z)):getTopCreature()
							if creature then
								if creature:isPlayer() then
									if creature:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Dwarves.Home"]) == 1 then
										if creature:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Dwarves.Prisoners"]) < 3 then
											creature:setStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Dwarves.Prisoners"], creature:getStorageValue(QS["Storage.Quest.U11_50.DangerousDepths.Dwarves.Prisoners"]) + 1)
											creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Your escort has end.")
										end
									end
								end
							end
						end
					end
				end
			end
		end
		creature:getPosition():sendMagicEffect(CONST_ME_POFF)
		creature:remove()
	end
	return true
end

lostExiles:type("stepin")
QC.aid_M(lostExiles, 57231)
lostExiles:register()
