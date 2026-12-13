-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function filter(list, f, i)
	if i < #list then
		if f(list[i]) then
			return list[i], filter(list, f, i + 1)
		else
			return filter(list, f, i + 1)
		end
	elseif list[i] and f(list[i]) then
		return list[i]
	end
end

local function spawnBoss(inf)
	local boss = Game.createMonster(inf.boss, inf.bossResp)
	boss:registerEvent("BossWarzoneDeath")
end

local warzoneBoss = MoveEvent()

function warzoneBoss.onStepIn(creature, item, pos, fromPosition)
	if not creature:isPlayer() then
		creature:teleportTo(fromPosition)
		return false
	end

	-- FolgaOt: 45700/45702 vem crus dos teleports criados na hora; 45701 e o action id remapeado do mapa (QC)
	local aid = item:getActionId()
	if QC_POS and QC_POS["aid:45701"] and aid == QC_POS["aid:45701"].aid then
		aid = 45701
	end
	local warzone = warzoneConfig[aid]
	if not warzone then
		return false
	end

	if not creature:canFightBoss(warzone.boss) then
		creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already cleared this warzone in the last 20 hours.")
		creature:teleportTo(fromPosition)
		return false
	end

	if warzone.locked then
		creature:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			"Please, wait until the room is cleared. \z
		This happens 30 minutes after the last team entered."
		)
		creature:teleportTo(fromPosition)
		return true
	end

	creature:teleportTo(warzone.teleportTo)
	creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have half an hour to heroically defeat the \z
	" .. warzone.boss .. ". Otherwise you'll be teleported out by the gnomish emergency device.")
	return true
end

warzoneBoss:type("stepin")
QC.aid_M(warzoneBoss, 45701)
warzoneBoss:aid(45700, 45702)
warzoneBoss:register()
