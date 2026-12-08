-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local spawns = {
	[1] = { position = Position(32876, 32270, 15), monster = "Massacre" },
	[2] = { position = Position(32837, 32309, 15), monster = "Dracola" },
	[3] = { position = Position(32907, 32215, 15), monster = "The Imperor" },
	[4] = { position = Position(32763, 32243, 15), monster = "Mr. Punish" },
	[5] = { position = Position(32802, 32333, 15), monster = "Countess Sorrow" },
	[6] = { position = Position(32845, 32332, 15), monster = "The Plasmother" },
	[7] = { position = Position(32785, 32290, 15), monster = "The Handmaiden" },
}

-- FolgaOt: um dos Ruthless Seven a cada 4 horas (sem repetir quem ainda esta vivo), com anuncio no jogo e no Discord
local pitsOfInfernoBosses = GlobalEvent("PitsOfInfernoBosses")
function pitsOfInfernoBosses.onThink(interval, lastExecution)
	local livres = {}
	for _, s in ipairs(spawns) do
		if not Creature(s.monster) then
			livres[#livres + 1] = s
		end
	end
	if #livres == 0 then
		return true
	end
	local spawn = livres[math.random(#livres)]
	local monster = Game.createMonster(spawn.monster, spawn.position, true, true)
	if not monster then
		print("[PitsOfInfernoBosses] nao conseguiu criar " .. spawn.monster)
		return true
	end
	Game.broadcastMessage(string.format("[Pits of Inferno] %s despertou nas profundezas da Pits of Inferno!", spawn.monster), MESSAGE_STATUS_WARNING)
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":fire: **%s** despertou na Pits of Inferno!", spawn.monster))
	end
	return true
end

pitsOfInfernoBosses:interval(4 * 60 * 60 * 1000)
pitsOfInfernoBosses:register()
