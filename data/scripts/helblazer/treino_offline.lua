--[[
	FolgaOt - treino de skill offline (como no Tibia atual / Canary)

	Uma estatua no andar de cima do templo de Thais (32369, 32241, 6), perto do portal da cidade VIP
	(criada pelo servidor ao ligar; nao precisa editar o mapa). Ao usar a estatua, o OTClient FolgaOt abre
	uma janela para escolher a skill; em outro cliente, o jogador diz !treinar <skill> ao lado dela.
	O jogador sai do jogo e, quando volta, ganha a skill pelo tempo que ficou fora: de 10 minutos ate 12 horas.
	  - espada, machado, clava e distancia: treinam a skill e tambem o escudo (shielding)
	  - escudo: so o shielding
	  - magia: magic level
	As rates de skill/magia do servidor valem tambem aqui.
]]

TREINO_OFFLINE = {
	soVip = false,             -- true: so quem tem VIP ativo pode treinar
	minimo = 10 * 60,          -- tempo minimo fora do jogo (segundos)
	maximo = 12 * 60 * 60,     -- tempo maximo contado (segundos)
	storageSkill = 47970,
	storageInicio = 47971,
	-- uma estatua so, no centro do corredor de cima do templo de Thais; ao usar, o jogador escolhe a skill
	estatua = {aid = 47960, item = 1444, pos = Position(32369, 32241, 6)},
	opcode = 202, -- janela de escolha no OTClient FolgaOt (mods/folgaot_treino)
	skills = {
		{chave = "espada", skill = SKILL_SWORD, nome = "Espada (sword)"},
		{chave = "machado", skill = SKILL_AXE, nome = "Machado (axe)"},
		{chave = "clava", skill = SKILL_CLUB, nome = "Clava (club)"},
		{chave = "distancia", skill = SKILL_DISTANCE, nome = "Dist\226ncia (distance)"},
		{chave = "escudo", skill = SKILL_SHIELD, nome = "Escudo (shielding)"},
		{chave = "magia", skill = SKILL_MAGLEVEL, nome = "Magia (magic level)"},
	},
}

local T = TREINO_OFFLINE
local NOMES_SKILL = {[SKILL_SWORD] = "Sword", [SKILL_AXE] = "Axe", [SKILL_CLUB] = "Club", [SKILL_DISTANCE] = "Distance",
	[SKILL_SHIELD] = "Shielding", [SKILL_MAGLEVEL] = "Magic level"}

local function porChave(chave)
	chave = tostring(chave or ""):lower():gsub("[^a-z]", "")
	for _, e in ipairs(T.skills) do
		if e.chave == chave then
			return e
		end
	end
	return nil
end

local function listaTexto()
	local t = {}
	for _, e in ipairs(T.skills) do
		t[#t + 1] = e.chave
	end
	return table.concat(t, ", ")
end

local function pertoDaEstatua(player)
	local p, e = player:getPosition(), T.estatua.pos
	return p.z == e.z and math.max(math.abs(p.x - e.x), math.abs(p.y - e.y)) <= 2
end

-- ao ligar: coloca a estatua (se ainda nao estiver la)
local criar = GlobalEvent("FolgaOtTreinoOfflineEstatuas")
function criar.onStartup()
	local e = T.estatua
	local tile = Tile(e.pos)
	if not tile then
		print(">> [Treino offline] a posicao da estatua nao existe no mapa")
		return true
	end
	local item = tile:getItemById(e.item) or Game.createItem(e.item, 1, e.pos)
	if item then
		item:setActionId(e.aid)
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION,
			"Estatua de treino offline. Use para escolher a skill (espada, machado, clava, distancia, escudo ou magia): voce sai do jogo e, ao voltar, ganha a skill pelo tempo que ficou fora (10 min a 12 h).")
	end
	return true
end
criar:register()

-- comeca o treino da skill escolhida (checa tudo de novo) e tira o jogador do jogo
local function treinar(player, e)
	if T.soVip and helblazerEhVip and not helblazerEhVip(player) and not player:getGroup():getAccess() then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] O treino offline e so para VIP. Compre VIP com FolgaCoins: !vip")
		return
	end
	if not pertoDaEstatua(player) then
		player:sendCancelMessage("Fique ao lado da estatua de treino (templo de Thais, andar de cima).")
		return
	end
	if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		player:sendCancelMessage("Voce esta em batalha. Espere sair do combate para treinar.")
		return
	end
	if e.skill ~= SKILL_MAGLEVEL and player:getVocation():getId() == 0 then
		player:sendCancelMessage("Escolha uma vocacao antes de treinar.")
		return
	end
	player:setStorageValue(T.storageSkill, e.skill)
	player:setStorageValue(T.storageInicio, os.time())
	T.estatua.pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Treinando %s offline. Fique pelo menos 10 minutos fora do jogo (conta ate 12 horas).", e.nome))
	addEvent(function(cid)
		local p = Player(cid)
		if p then
			p:remove()
		end
	end, 1000, player:getId())
end

-- clientes que avisaram que tem a janela de escolha (mod folgaot_treino do OTClient FolgaOt)
local comJanela = {}

local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	-- a mensagem vai sempre (serve em qualquer cliente); no OTClient FolgaOt atualizado abre tambem a janela
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] Escolha a skill na janela ou diga, ao lado da estatua: !treinar " .. listaTexto() .. " (ex.: !treinar espada).")
	if comJanela[player:getId()] and player:isUsingOtClient() then
		local opcoes = {}
		for _, e in ipairs(T.skills) do
			opcoes[#opcoes + 1] = {chave = e.chave, nome = e.nome}
		end
		player:sendExtendedOpcode(T.opcode, json.encode({action = "escolher", data = {opcoes = opcoes}}))
	end
	return true
end
usar:aid(T.estatua.aid)
usar:register()

-- resposta da janela do OTClient FolgaOt
local escolha = CreatureEvent("FolgaOtTreinoEscolha")
function escolha.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= T.opcode then
		return true
	end
	local ok, pacote = pcall(json.decode, buffer)
	if not ok or type(pacote) ~= "table" then
		return true
	end
	if pacote.action == "ola" then
		comJanela[player:getId()] = true
		return true
	end
	if pacote.action ~= "treinar" or type(pacote.data) ~= "table" then
		return true
	end
	local e = porChave(pacote.data.chave)
	if e then
		treinar(player, e)
	end
	return true
end
escolha:register()

-- reserva para quem nao usa o OTClient FolgaOt: !treinar espada
local cmd = TalkAction("!treinar")
function cmd.onSay(player, words, param)
	local e = porChave(param)
	if not e then
		player:sendCancelMessage("Use ao lado da estatua de treino: !treinar " .. listaTexto())
		return false
	end
	treinar(player, e)
	return false
end
cmd:separator(" ")
cmd:register()

-- ao voltar: aplica o treino
local function nivel(player, skill)
	if skill == SKILL_MAGLEVEL then
		return player:getBaseMagicLevel()
	end
	return player:getSkillLevel(skill)
end

local login = CreatureEvent("FolgaOtTreinoOfflineLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtTreinoEscolha")
	local skill = player:getStorageValue(T.storageSkill)
	local inicio = player:getStorageValue(T.storageInicio)
	if skill < 0 or inicio <= 0 then
		return true
	end
	player:setStorageValue(T.storageSkill, -1)
	player:setStorageValue(T.storageInicio, -1)

	local fora = os.time() - inicio
	if fora < T.minimo then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Voce ficou so %d minuto(s) fora. O treino offline precisa de pelo menos 10 minutos.", math.floor(fora / 60)))
		return true
	end
	local tempo = math.min(fora, T.maximo)
	local voc = player:getVocation()
	local antes = {nivel(player, skill), nivel(player, SKILL_SHIELD)}

	if skill == SKILL_MAGLEVEL then
		local ticks = math.max(1, voc:getManaGainTicks() / 1000)
		local mana = math.floor(tempo / ticks) * math.max(1, voc:getManaGainAmount())
		player:addManaSpent(mana)
	else
		local ataque = math.max(1, voc:getAttackSpeed() / 1000)
		local tentativas = math.floor(tempo / ataque)
		player:addSkillTries(skill, tentativas)
		if skill ~= SKILL_SHIELD then
			player:addSkillTries(SKILL_SHIELD, tentativas)
		end
	end

	local partes = {string.format("%s %d -> %d", NOMES_SKILL[skill], antes[1], nivel(player, skill))}
	if skill ~= SKILL_SHIELD and skill ~= SKILL_MAGLEVEL then
		partes[#partes + 1] = string.format("Shielding %d -> %d", antes[2], nivel(player, SKILL_SHIELD))
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Voce treinou offline por %dh%02d. %s.",
		math.floor(tempo / 3600), math.floor(tempo % 3600 / 60), table.concat(partes, ", ")))
	return true
end
login:register()
