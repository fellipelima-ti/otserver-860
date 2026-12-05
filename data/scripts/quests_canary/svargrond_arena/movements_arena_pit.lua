-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local condition = Condition(CONDITION_OUTFIT)
condition:setTicks(120000)
condition:setOutfit({ lookType = 111 })

local arenaPit = MoveEvent()

function arenaPit.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local playerId = player.uid
	if QC.aid_of(item) == 25300 then
		player:addCondition(condition)

		player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.PitDoor"], -1)
		player:teleportTo(SvargrondArena.kickPosition)
		player:say("Coward!", TALKTYPE_MONSTER_SAY)
		SvargrondArena.cancelEvents(playerId)
		return true
	end

	local pitId = player:getStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.PitDoor"])
	local arenaId = player:getStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.Arena"])
	if pitId > 10 then
		player:teleportTo(SvargrondArena.rewardPosition)
		player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.PitDoor"], 0)

		if arenaId == 1 then
			SvargrondArena.rewardPosition:sendMagicEffect(CONST_ME_FIREWORK_BLUE)
			player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.GreenhornDoor"], 1)
			player:say("Welcome back, little hero!", TALKTYPE_MONSTER_SAY)
		elseif arenaId == 2 then
			SvargrondArena.rewardPosition:sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.ScrapperDoor"], 1)
			player:say("Congratulations, brave warrior!", TALKTYPE_MONSTER_SAY)
		elseif arenaId == 3 then
			SvargrondArena.rewardPosition:sendMagicEffect(CONST_ME_FIREWORK_RED)
			player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.WarlordDoor"], 1)
			player:say("Respect and honour to you, champion!", TALKTYPE_MONSTER_SAY)
		end

		player:setStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.Arena"], player:getStorageValue(QS["Storage.Quest.U8_0.BarbarianArena.Arena"]) + 1)
		player:say("Congratulations! You completed " .. ARENA[arenaId].name .. " arena, you should take your reward now.")
		player:setStorageValue(ARENA[arenaId].questLog, 2)
		player:addAchievement(ARENA[arenaId].achievement)
		SvargrondArena.cancelEvents(playerId)
		return true
	end

	local occupant = SvargrondArena.getPitOccupant(pitId, player)
	if occupant then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, occupant:getName() .. " is currently in the next arena pit. Please wait until " .. (occupant:getSex() == PLAYERSEX_FEMALE and "s" or "") .. "he is done fighting.")
		player:teleportTo(fromPosition, true)
		return true
	end

	SvargrondArena.cancelEvents(playerId)
	SvargrondArena.resetPit(pitId)
	SvargrondArena.scheduleKickPlayer(playerId, pitId)
	Game.createMonster(ARENA[arenaId].creatures[pitId], PITS[pitId].summon, false, true)

	player:teleportTo(PITS[pitId].center)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	player:say("Fight!", TALKTYPE_MONSTER_SAY)
	return true
end

arenaPit:type("stepin")
QC.aid_M(arenaPit, 25200, 25300)
arenaPit:register()
