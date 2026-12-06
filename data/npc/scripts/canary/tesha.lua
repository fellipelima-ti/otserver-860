-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Tesha"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 140,
	lookHead = 77,
	lookBody = 32,
	lookLegs = 81,
	lookFeet = 94,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "banker",
}
npcConfig.speechBubble = SPEECHBUBBLE_BANKER

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Don't forget to deposit your money here in the Global Bank before you head out for adventure.", yell = false },
}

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

	-- Parse bank
	npc:parseBank(message, npc, creature, npcHandler)
	-- Parse guild bank
	npc:parseGuildBank(message, npc, creature, playerId, npcHandler)
	-- Normal messages
	npc:parseBankMessages(message, npc, creature, npcHandler)
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Yes? What may I do for you, |PLAYERNAME|? Bank business, perhaps?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Have a nice day.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Have a nice day.")
npcHandler:setCallback(CALLBACK_GREET, NpcBankGreetCallback)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcConfig.shop = {
	{ itemName = "bounty talisman", clientId = 51978, buy = 5000 },
	{ itemName = "amber", clientId = 52626, sell = 20000 },
	{ itemName = "amber with a bug", clientId = 52624, sell = 41000 },
	{ itemName = "amber with a dragonfly", clientId = 52625, sell = 56000 },
	{ itemName = "ancient coin", clientId = 44390, sell = 350 },
	{ itemName = "bar of gold", clientId = 34112, sell = 10000 },
	{ itemName = "black pearl", clientId = 2144, buy = 560, sell = 280 },
	{ itemName = "blue crystal shard", clientId = 36119, sell = 1500 },
	{ itemName = "blue crystal splinter", clientId = 36124, sell = 400 },
	{ itemName = "bronze goblet", clientId = 5807, buy = 2000 },
	{ itemName = "brown crystal splinter", clientId = 36123, sell = 400 },
	{ itemName = "brown giant shimmering pearl", clientId = 7633, sell = 3000 },
	{ itemName = "coral brooch", clientId = 44391, sell = 750 },
	{ itemName = "crunor idol", clientId = 50055, sell = 30000 },
	{ itemName = "cyan crystal fragment", clientId = 36125, sell = 800 },
	{ itemName = "diamond", clientId = 52770, sell = 15000 },
	{ itemName = "dragon figurine", clientId = 50053, sell = 45000 },
	{ itemName = "gemmed figurine", clientId = 44392, sell = 3500 },
	{ itemName = "giant amethyst", clientId = 52622, sell = 60000 },
	{ itemName = "giant emerald", clientId = 50060, sell = 90000 },
	{ itemName = "giant ruby", clientId = 50059, sell = 70000 },
	{ itemName = "giant sapphire", clientId = 50061, sell = 50000 },
	{ itemName = "giant topaz", clientId = 52623, sell = 80000 },
	{ itemName = "gold ingot", clientId = 9971, sell = 5000 },
	{ itemName = "gold nugget", clientId = 2157, sell = 850 },
	{ itemName = "golden amulet", clientId = 2130, buy = 6600 },
	{ itemName = "golden figurine", clientId = 5799, sell = 3000 },
	{ itemName = "golden goblet", clientId = 5805, buy = 5000 },
	{ itemName = "green crystal fragment", clientId = 36127, sell = 800 },
	{ itemName = "green crystal shard", clientId = 36121, sell = 1500 },
	{ itemName = "green crystal splinter", clientId = 36122, sell = 400 },
	{ itemName = "green giant shimmering pearl", clientId = 7632, sell = 3000 },
	{ itemName = "hexagonal ruby", clientId = 50180, sell = 30000 },
	{ itemName = "lion figurine", clientId = 53781, sell = 10000 },
	{ itemName = "moonstone", clientId = 52771, sell = 13000 },
	{ itemName = "onyx chip", clientId = 42193, sell = 500 },
	{ itemName = "opal", clientId = 42194, sell = 500 },
	{ itemName = "ornate locket", clientId = 50056, sell = 18000 },
	{ itemName = "prismatic quartz", clientId = 44962, sell = 450 },
	{ itemName = "red crystal fragment", clientId = 36126, sell = 800 },
	{ itemName = "ruby necklace", clientId = 2133, buy = 3560 },
	{ itemName = "scarab coin", clientId = 2159, sell = 100 },
	{ itemName = "silver goblet", clientId = 5806, buy = 3000 },
	{ itemName = "skull coin", clientId = 52583, sell = 12000 },
	{ itemName = "small amethyst", clientId = 2150, buy = 400, sell = 200 },
	{ itemName = "small diamond", clientId = 2145, buy = 600, sell = 300 },
	{ itemName = "small emerald", clientId = 2149, buy = 500, sell = 250 },
	{ itemName = "small enchanted amethyst", clientId = 7762, sell = 200 },
	{ itemName = "small enchanted emerald", clientId = 7761, sell = 250 },
	{ itemName = "small enchanted ruby", clientId = 7760, sell = 250 },
	{ itemName = "small enchanted sapphire", clientId = 7759, sell = 250 },
	{ itemName = "small ruby", clientId = 2147, buy = 500, sell = 250 },
	{ itemName = "small sapphire", clientId = 2146, buy = 500, sell = 250 },
	{ itemName = "small topaz", clientId = 9970, sell = 200 },
	{ itemName = "tiger eye", clientId = 44961, sell = 350 },
	{ itemName = "unicorn figurine", clientId = 50054, sell = 50000 },
	{ itemName = "violet crystal shard", clientId = 36120, sell = 1500 },
	{ itemName = "watermelon tourmaline", clientId = 53780, sell = 230000 },
	{ itemName = "wedding ring", clientId = 2121, buy = 990 },
	{ itemName = "white silk flower", clientId = 54008, sell = 9000 },
	{ itemName = "white pearl", clientId = 2143, buy = 320, sell = 160 },
}
-- On buy npc shop message
npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks, totalCost)
	npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
end
-- On sell npc shop message
npcType.onSellItem = function(npc, player, itemId, subtype, amount, ignore, name, totalCost)
	player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, name, totalCost))
end
-- On check npc shop message (look item)
npcType.onCheckItem = function(npc, player, clientId, subType) end

npcType:register(npcConfig)

end
setfenv(corpo, ambiente)
local ok, erro = pcall(corpo)
if not ok then print("[NPC Canary] Tesha: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
