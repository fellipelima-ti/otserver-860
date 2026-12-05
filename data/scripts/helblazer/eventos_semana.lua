--[[
	FolgaOt - Eventos da semana (ligam e desligam sozinhos pelo dia da semana, horario do servidor)
	  Sabado e domingo:  XP em dobro
	  Quarta-feira:      loot em dobro (o loot dos monstros e sorteado duas vezes)
	  Sexta-feira:       skills e magic level 2x mais rapido
	Avisa no login e quando o dia vira. !eventos mostra a semana.
	Para mudar: tabela EVENTOS_SEMANA (os.date wday: 1 = domingo ... 7 = sabado).
]]

EVENTOS_SEMANA = {
	[1] = {nome = "Domingo de XP em dobro", xp = 2},
	[4] = {nome = "Quarta do loot em dobro", loot = true},
	[6] = {nome = "Sexta do treino (skills 2x)", skill = 2},
	[7] = {nome = "Sabado de XP em dobro", xp = 2},
}
local DIAS = {"domingo", "segunda", "terca", "quarta", "quinta", "sexta", "sabado"}

function folgaotEventoHoje()
	return EVENTOS_SEMANA[tonumber(os.date("%w")) + 1]
end

local function anuncio()
	local e = folgaotEventoHoje()
	if e then
		return "[Evento] Hoje: " .. e.nome .. "! Digite !eventos para ver a semana."
	end
	return nil
end

local login = CreatureEvent("FolgaOtEventosLogin")
function login.onLogin(player)
	local a = anuncio()
	if a then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, a)
	end
	return true
end
login:register()

local cmd = TalkAction("!eventos")
function cmd.onSay(player, words, param)
	local linhas = {}
	for d = 1, 7 do
		local e = EVENTOS_SEMANA[d]
		if e then
			linhas[#linhas + 1] = DIAS[d] .. ": " .. e.nome
		end
	end
	local hoje = folgaotEventoHoje()
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Eventos da semana] " .. table.concat(linhas, " | ") ..
		(hoje and (" -- Hoje: " .. hoje.nome .. ".") or " -- Hoje nao tem evento."))
	return false
end
cmd:register()

-- XP
local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	local e = folgaotEventoHoje()
	if e and e.xp and source and source:isMonster() then
		return experiencia * e.xp
	end
	return experiencia
end
xp:register()

-- skills
local skill = EventCallback
skill.onGainSkillTries = function(player, sk, tries)
	local e = folgaotEventoHoje()
	if e and e.skill then
		return math.floor(tries * e.skill)
	end
	return tries
end
skill:register()

-- loot: sorteia o loot mais uma vez antes do loot normal (a mensagem "Loot of" ja mostra tudo)
local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	local e = folgaotEventoHoje()
	if not (e and e.loot) or configManager.getNumber(configKeys.RATE_LOOT) == 0 then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if player and player:getStamina() <= 840 then
		return
	end
	for _, lootItem in ipairs(monster:getType():getLoot()) do
		corpse:createLootItem(lootItem)
	end
end
loot:register(-1)

-- anuncia quando o dia vira
local virada = GlobalEvent("FolgaOtEventosVirada")
local ultimo = nil
function virada.onThink(interval)
	local hoje = os.date("%w")
	if ultimo and ultimo ~= hoje then
		local a = anuncio()
		if a then
			Game.broadcastMessage(a, MESSAGE_STATUS_WARNING)
		end
	end
	ultimo = hoje
	return true
end
virada:interval(60000)
virada:register()
