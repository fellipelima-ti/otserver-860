-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local doors = Action()
function doors.onUse(player, target)
	if not player then
		return true
	end
	-- FolgaOt: 12097 e porta de quest comum no resto do mapa: so as da missao 8 (andar 12, perto de y 31112)
	local dp = target:getPosition()
	if dp.z ~= 12 or math.abs(dp.y - 31112) > 3 or dp.x < 33000 then
		return false
	end
	local pos = player:getPosition()
	local tpos = target:getPosition()
	if pos.y == 31112 then
		player:teleportTo(Position(tpos.x, tpos.y - 1, 12))
		pos:sendMagicEffect(CONST_ME_POFF)
	else
		player:teleportTo(Position(tpos.x, tpos.y + 1, 12))
		pos:sendMagicEffect(CONST_ME_POFF)
	end
	return true
end

-- FolgaOt: a porta ja tem script (doors): a quest roda antes dele (data/scripts/lib/acoes_quest.lua)
folgaotAcaoQuest({12097}, doors.onUse)
