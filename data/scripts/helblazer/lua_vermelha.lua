--[[
	FolgaOt - Noite da Lua Vermelha
	Quando a noite comeca no jogo (20h, uma vez por hora real) ha uma chance de ser Lua Vermelha.
	Ate o amanhecer (6h do jogo, ~25 minutos reais):
	  - o ceu fica vermelho;
	  - monstros que nascem ficam mais fortes (mais vida);
	  - +50% de experiencia e o triplo de chance de itens com raridade;
	  - o Senhor da Lua Vermelha aparece numa hunt do !tp e da FolgaCoins a quem ajudar a mata-lo.
	/luavermelha (grupo God) liga ou desliga o evento na hora.
]]

LUA_VERMELHA = {
	chance = 25,             -- % de chance em cada noite
	bonusExp = 50,           -- % a mais de experiencia
	multiplicadorRaridade = 3,
	vidaMonstros = 30,       -- % a mais de vida nos monstros que nascem durante o evento
	luz = {nivel = 40, cor = 180}, -- 180 = vermelho
	focParticipante = 10,    -- FolgaCoins para cada jogador que causou dano no boss
	focMaiorDano = 20,       -- FolgaCoins extras para quem causou mais dano
	-- onde o boss pode aparecer (nome mostrado no aviso, posicao)
	locais = {
		{"hunt de dragons (!tp dragons)", Position(151, 577, 6)},
		{"hunt de vampires (!tp vampires)", Position(146, 488, 13)},
		{"hunt de cyclops (!tp cyclops)", Position(206, 485, 6)},
		{"hunt de spiders (!tp spiders)", Position(148, 519, 7)},
		{"hunt de ghouls (!tp ghouls)", Position(113, 475, 10)},
	},
	ativa = false,
	boss = nil,
}

local NOME_BOSS = "Senhor da Lua Vermelha"

local function iniciar()
	if LUA_VERMELHA.ativa then
		return false
	end
	LUA_VERMELHA.ativa = true
	HELBLAZER_RARIDADE.multiplicador = LUA_VERMELHA.multiplicadorRaridade
	Game.setLightOverride(LUA_VERMELHA.luz.nivel, LUA_VERMELHA.luz.cor)

	local local_ = LUA_VERMELHA.locais[math.random(#LUA_VERMELHA.locais)]
	local boss = Game.createMonster(NOME_BOSS, local_[2], true, true)
	LUA_VERMELHA.boss = boss and boss:getId() or nil
	if boss then
		boss:registerEvent("LuaVermelhaBossMorte")
	end

	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(":red_circle: **A Noite da Lua Vermelha comecou!** +" .. LUA_VERMELHA.bonusExp .. "% de experiencia, itens raros em triplo e o Senhor da Lua Vermelha da FolgaCoins. Corra para o jogo!")
	end
	Game.broadcastMessage("A NOITE DA LUA VERMELHA COMECOU! Monstros mais fortes, +" .. LUA_VERMELHA.bonusExp ..
		"% de experiencia e itens raros com mais frequencia ate o amanhecer!", MESSAGE_STATUS_WARNING)
	if boss then
		Game.broadcastMessage("O " .. NOME_BOSS .. " apareceu na " .. local_[1] .. "! Quem ajudar a derrota-lo ganha FolgaCoins.", MESSAGE_STATUS_WARNING)
	end
	return true
end

-- usado pela agenda de eventos (data/scripts/helblazer/agenda_eventos.lua)
function folgaotIniciarLuaVermelha()
	return iniciar()
end

local function terminar()
	if not LUA_VERMELHA.ativa then
		return false
	end
	LUA_VERMELHA.ativa = false
	HELBLAZER_RARIDADE.multiplicador = 1
	Game.setLightOverride()
	local boss = LUA_VERMELHA.boss and Monster(LUA_VERMELHA.boss)
	if boss then
		boss:getPosition():sendMagicEffect(CONST_ME_POFF)
		boss:remove()
		Game.broadcastMessage("O amanhecer chegou e o " .. NOME_BOSS .. " fugiu para as sombras...", MESSAGE_STATUS_WARNING)
	end
	LUA_VERMELHA.boss = nil
	Game.broadcastMessage("A Noite da Lua Vermelha terminou.", MESSAGE_STATUS_WARNING)
	return true
end

-- Ciclo: a cada minuto ve se a noite comecou ou acabou
local ciclo = GlobalEvent("LuaVermelhaCiclo")
local eraNoite = nil

function ciclo.onThink(interval)
	local t = getWorldTime()
	local noite = t >= 1200 or t < 360
	if eraNoite == false and noite and math.random(100) <= LUA_VERMELHA.chance then
		iniciar()
	elseif LUA_VERMELHA.ativa and not noite then
		terminar()
	end
	eraNoite = noite
	return true
end

ciclo:interval(60000)
ciclo:register()

-- Experiencia extra
local exp = EventCallback
exp.onGainExperience = function(player, source, experiencia, rawExp)
	if LUA_VERMELHA.ativa and source and source:isMonster() then
		return experiencia * (1 + LUA_VERMELHA.bonusExp / 100)
	end
	return experiencia
end
exp:register()

-- Monstros mais fortes
local spawn = EventCallback
spawn.onSpawn = function(monster, position, startup, artificial)
	if LUA_VERMELHA.ativa and monster:getName() ~= NOME_BOSS then
		local vida = math.floor(monster:getMaxHealth() * (1 + LUA_VERMELHA.vidaMonstros / 100))
		monster:setMaxHealth(vida)
		monster:addHealth(vida)
	end
	return true
end
spawn:register()

-- Boss: o loot sempre sai Epico ou Lendario (antes da raridade normal, que pula itens ja nomeados)
local lootBoss = EventCallback
lootBoss.onDropLoot = function(monster, corpse)
	if monster:getName() ~= NOME_BOSS then
		return
	end
	for i = corpse:getSize() - 1, 0, -1 do
		local item = corpse:getItem(i)
		if item and not item:isContainer() then
			local it = ItemType(item:getId())
			if not it:isStackable() and (it:getArmor() > 0 or it:getAttack() > 0 or it:getDefense() > 0) then
				helblazerAplicarRaridade(item, math.random(100) <= 30 and "Lendario" or "Epico")
			end
		end
	end
end
lootBoss:register(4)

-- Boss morto: FolgaCoins para quem ajudou
local morte = CreatureEvent("LuaVermelhaBossMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller)
	local maior, maiorDano = nil, 0
	local nomes = {}
	for cid, info in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p then
			Loja.addCoins(p:getAccountId(), LUA_VERMELHA.focParticipante)
			if folgaotDarConquista then folgaotDarConquista(p, 511) end
			if folgaotPassePontos then folgaotPassePontos(p, PASSE.pontos.luaVermelha, "Lua Vermelha") end
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Voce ajudou a derrotar o %s e ganhou %d FolgaCoins!", NOME_BOSS, LUA_VERMELHA.focParticipante))
			nomes[#nomes + 1] = p:getName()
			if info.total > maiorDano then
				maior, maiorDano = p, info.total
			end
		end
	end
	if maior then
		Loja.addCoins(maior:getAccountId(), LUA_VERMELHA.focMaiorDano)
		maior:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Voce causou o maior dano e ganhou mais %d FolgaCoins!", LUA_VERMELHA.focMaiorDano))
	end
	LUA_VERMELHA.boss = nil
	Game.broadcastMessage(string.format("O %s foi derrotado por: %s!", NOME_BOSS, #nomes > 0 and table.concat(nomes, ", ") or "ninguem"), MESSAGE_STATUS_WARNING)
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":full_moon: O **%s** foi derrotado por: %s!", NOME_BOSS, #nomes > 0 and table.concat(nomes, ", ") or "ninguem"))
	end
	return true
end
morte:register()

-- /luavermelha (God): liga/desliga na hora
local cmd = TalkAction("/luavermelha")
function cmd.onSay(player, words, param)
	if player:getGroup():getId() < 6 then
		return true
	end
	if LUA_VERMELHA.ativa then
		terminar()
	else
		iniciar()
	end
	return false
end
cmd:register()
