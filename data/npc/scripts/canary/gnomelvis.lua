-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Gnomelvis"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 493,
	lookHead = 67,
	lookBody = 76,
	lookLegs = 105,
	lookFeet = 95,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "normal",
}
npcConfig.speechBubble = SPEECHBUBBLE_NORMAL

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if MsgContains(message, "looking") then
		if player:getStorageValue(52657) >= 19 or player:getStorageValue(52657) <= 22 then
			npcHandler:say("I'm the gnomish {musical} supervisor!", npc, creature)
		end
	elseif MsgContains(message, "musical") then
		if player:getStorageValue(52657) == 19 then
			npcHandler:say({
				"Ah well. Everyone has a very personal melody in his soul. Only if you know your soul melody then you know yourself. And only if you know yourself will you be admitted to the Bigfoot company. ...",
				"So what you have to do is to find your soul melody. Do you see the huge crystals in this room? Those are harmonic crystals. Use them to deduce your soul melody. Simply use them to create a sound sequence. ...",
				"Every soul melody consists of seven sound sequences. You will have to figure out your correct soul melody by trial and error. If you hit a wrong note, you will have to start over.",
			}, npc, creature)
			player:setStorageValue(52657, 21)
			player:setStorageValue(52638, 1)
			if player:getStorageValue(52639) < 1 then
				for i = 0, 6 do
					player:setStorageValue(52639 + i, math.random(1, 4))
				end
			end
		elseif player:getStorageValue(52657) == 21 then
			npcHandler:say("What you have to do is to find your soul melody. Use the harmonic crystals to deduce your soul melody. Every soul melody consists of seven sound sequences. ...", npc, creature)
			npcHandler:say("You will have to figure out your correct soul melody by trial and error.", npc, creature)
		elseif player:getStorageValue(52657) == 22 then
			npcHandler:say({
				"Congratulations on finding your soul melody. And a pretty one as far as I can tell. Now you are a true recruit of the Bigfoot company! Commander Stone might have some tasks for you to do! ...",
				"Look for him in the central chamber. I marked your map where you will find him.",
			}, npc, creature)
			player:setStorageValue(52657, 25)
			player:setStorageValue(62052, 2)
			player:setStorageValue(52658)
			player:addAchievement("Becoming a Bigfoot")
		elseif player:getStorageValue(52657) == 25 then
			npcHandler:say("Congratulations on finding your soul melody.", npc, creature)
		end
	end

	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Hello. Is it me you're {looking} for?")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)

end
setfenv(corpo, ambiente)
local ok, erro = pcall(corpo)
if not ok then print("[NPC Canary] Gnomelvis: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
