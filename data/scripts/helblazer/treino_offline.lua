--[[
	FolgaOt - treino de skill offline (como no Tibia atual / Canary)

	As estatuas ficam no andar de cima do templo de Thais, perto do portal da cidade VIP
	(sao criadas pelo servidor ao ligar; nao precisa editar o mapa).
	O jogador usa a estatua da skill, sai do jogo e, quando volta, ganha a skill pelo tempo
	que ficou fora: de 10 minutos ate 12 horas.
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
	estatuas = {
		-- aid, item (aparencia), skill, nome, posicao
		{aid = 47960, item = 1444, skill = SKILL_SWORD, nome = "espada", pos = Position(32361, 32241, 6)},
		{aid = 47961, item = 1449, skill = SKILL_AXE, nome = "machado", pos = Position(32363, 32241, 6)},
		{aid = 47962, item = 1450, skill = SKILL_CLUB, nome = "clava", pos = Position(32365, 32241, 6)},
		{aid = 47963, item = 1448, skill = SKILL_DISTANCE, nome = "distancia", pos = Position(32373, 32241, 6)},
		{aid = 47964, item = 1451, skill = SKILL_SHIELD, nome = "escudo", pos = Position(32375, 32241, 6)},
		{aid = 47965, item = 1445, skill = SKILL_MAGLEVEL, nome = "magia", pos = Position(32377, 32241, 6)},
	},
}

local T = TREINO_OFFLINE
local NOMES_SKILL = {[SKILL_SWORD] = "Sword", [SKILL_AXE] = "Axe", [SKILL_CLUB] = "Club", [SKILL_DISTANCE] = "Distance",
	[SKILL_SHIELD] = "Shielding", [SKILL_MAGLEVEL] = "Magic level"}

local function porAid(aid)
	for _, e in ipairs(T.estatuas) do
		if e.aid == aid then
			return e
		end
	end
	return nil
end

-- ao ligar: coloca as estatuas (se ainda nao estiverem la)
local criar = GlobalEvent("FolgaOtTreinoOfflineEstatuas")
function criar.onStartup()
	for _, e in ipairs(T.estatuas) do
		local tile = Tile(e.pos)
		if tile then
			local item = tile:getItemById(e.item) or Game.createItem(e.item, 1, e.pos)
			if item then
				item:setActionId(e.aid)
				item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format(
					"Estatua de treino (%s). Use para sair do jogo treinando %s: ao voltar, voce ganha a skill pelo tempo que ficou fora (10 min a 12 h).",
					e.nome, NOMES_SKILL[e.skill]))
			end
		else
			print(string.format(">> [Treino offline] posicao da estatua de %s nao existe no mapa", e.nome))
		end
	end
	return true
end
criar:register()

local usar = Action()
function usar.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local e = porAid(item:getActionId())
	if not e then
		return false
	end
	if T.soVip and helblazerEhVip and not helblazerEhVip(player) and not player:getGroup():getAccess() then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] O treino offline e so para VIP. Compre VIP com FolgaCoins: !vip")
		return true
	end
	if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		player:sendCancelMessage("Voce esta em batalha. Espere sair do combate para treinar.")
		return true
	end
	if e.skill ~= SKILL_MAGLEVEL and player:getVocation():getId() == 0 then
		player:sendCancelMessage("Escolha uma vocacao antes de treinar.")
		return true
	end
	player:setStorageValue(T.storageSkill, e.skill)
	player:setStorageValue(T.storageInicio, os.time())
	item:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Treinando %s offline. Fique pelo menos 10 minutos fora do jogo (conta ate 12 horas).", NOMES_SKILL[e.skill]))
	addEvent(function(cid)
		local p = Player(cid)
		if p then
			p:remove()
		end
	end, 1000, player:getId())
	return true
end
for _, e in ipairs(T.estatuas) do
	usar:aid(e.aid)
end
usar:register()

-- ao voltar: aplica o treino
local function nivel(player, skill)
	if skill == SKILL_MAGLEVEL then
		return player:getBaseMagicLevel()
	end
	return player:getSkillLevel(skill)
end

local login = CreatureEvent("FolgaOtTreinoOfflineLogin")
function login.onLogin(player)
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
