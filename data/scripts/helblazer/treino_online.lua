--[[
	FolgaOt - Centro de Treino VIP (treino de skill online)

	Portal de entrada em Thais (32353, 32219, 7), so para VIP (a equipe passa).
	Dentro: varios andares de cabines com um Saco de Pancada em cada uma (gerado por tools/criar_treino.py;
	posicoes em data/lib/core/helblazer_treino.lua). Todo o predio e zona sem PvP.
	Quem esta la dentro nao e expulso por ficar parado (pode treinar AFK).
	Se o VIP acabar, o jogador e levado de volta para Thais.
	  - quem ataca o saco colado nele, de escudo na mao, treina o shielding junto (como se bloqueasse um golpe
	    a cada 2 segundos; o saco nao bate de verdade, entao ninguem fica preso em batalha);
	  - a mana regenera mais rapido (para o mago treinar magic level soltando magia);
	  - skills e magic level sobem mais rapido la dentro (bonus);
	  - ao sair, o jogador ve um resumo: tempo treinado e quanto cada skill subiu. !treino mostra o resumo la dentro.
]]

TREINO_ONLINE = {
	bonus = 1.5,          -- skills e magic level sobem 50% mais rapido dentro do centro
	manaPorcento = 1,     -- mana extra a cada 2 segundos: 1% da mana maxima
	manaMinima = 10,      -- ... e no minimo isso
	escudoPor10s = 5,     -- treinos de shielding a cada 10 segundos atacando o saco (= 1 golpe bloqueado a cada 2 s)
}

local PORTAL_POS = Position(32353, 32219, 7)
local VOLTA = Position(32353, 32220, 7)
local AID = 47995
local PORTAL = 1387
local CFG = TREINO_ONLINE
local SUBID_MANA = 47996
local NOMES = {[SKILL_FIST] = "Fist", [SKILL_CLUB] = "Club", [SKILL_SWORD] = "Sword", [SKILL_AXE] = "Axe",
	[SKILL_DISTANCE] = "Distance", [SKILL_SHIELD] = "Shielding", [SKILL_MAGLEVEL] = "Magic level"}
local LISTA = {SKILL_FIST, SKILL_CLUB, SKILL_SWORD, SKILL_AXE, SKILL_DISTANCE, SKILL_SHIELD, SKILL_MAGLEVEL}

local function dentro(pos)
	local t = HELBLAZER_TREINO
	if not t then
		return false
	end
	if pos.x < t.de.x or pos.x > t.ate.x or pos.y < t.de.y or pos.y > t.ate.y then
		return false
	end
	for _, z in ipairs(t.andares) do
		if pos.z == z then
			return true
		end
	end
	return false
end

local function ehVip(player)
	return player:getGroup():getAccess() or (helblazerEhVip and helblazerEhVip(player))
end

-- sessao de treino: quando entrou e as skills na entrada (fica na memoria; sobrevive a relog, nao a reinicio)
local sessoes = {}

local function nivel(player, skill)
	if skill == SKILL_MAGLEVEL then
		return player:getBaseMagicLevel()
	end
	return player:getSkillLevel(skill)
end

local function progresso(player, skill)
	if skill == SKILL_MAGLEVEL then
		local precisa = player:getVocation():getRequiredManaSpent(player:getBaseMagicLevel() + 1)
		return precisa > 0 and math.floor(player:getManaSpent() * 100 / precisa) or 0
	end
	return player:getSkillPercent(skill)
end

local function iniciarSessao(player)
	local guid = player:getGuid()
	if sessoes[guid] then
		return
	end
	local s = {inicio = os.time(), niveis = {}, pct = {}}
	for _, sk in ipairs(LISTA) do
		s.niveis[sk] = nivel(player, sk)
		s.pct[sk] = progresso(player, sk)
	end
	sessoes[guid] = s
end

local function resumo(player)
	local s = sessoes[player:getGuid()]
	if not s then
		return nil
	end
	local tempo = os.time() - s.inicio
	local partes = {}
	for _, sk in ipairs(LISTA) do
		local antes, agora = s.niveis[sk], nivel(player, sk)
		if agora > antes then
			partes[#partes + 1] = string.format("%s %d -> %d", NOMES[sk], antes, agora)
		elseif agora == antes and progresso(player, sk) > s.pct[sk] then
			partes[#partes + 1] = string.format("%s %d (+%d%%)", NOMES[sk], agora, progresso(player, sk) - s.pct[sk])
		end
	end
	return string.format("%dh%02dmin", math.floor(tempo / 3600), math.floor(tempo % 3600 / 60)),
		#partes > 0 and table.concat(partes, ", ") or "nenhuma skill subiu ainda"
end

local function encerrarSessao(player)
	local tempo, texto = resumo(player)
	sessoes[player:getGuid()] = nil
	player:removeCondition(CONDITION_REGENERATION, CONDITIONID_DEFAULT, SUBID_MANA)
	if tempo then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Voce treinou %s. %s.", tempo, texto))
	end
end

-- shielding: atacando o saco, colado nele e com escudo na mao
local function temEscudo(player)
	for _, slot in ipairs({CONST_SLOT_LEFT, CONST_SLOT_RIGHT}) do
		local item = player:getSlotItem(slot)
		if item and item:getType():getWeaponType() == WEAPON_SHIELD then
			return true
		end
	end
	return false
end

local function treinarEscudo(player)
	local alvo = player:getTarget()
	if not alvo or not alvo:isMonster() or alvo:getName():lower() ~= "saco de pancada" then
		return
	end
	if player:getPosition():getDistance(alvo:getPosition()) > 1 or not temEscudo(player) then
		return
	end
	player:addSkillTries(SKILL_SHIELD, CFG.escudoPor10s)
end

-- mana mais rapida enquanto esta la dentro (renovada pela guarda a cada 10 segundos)
local function darMana(player)
	local ganho = math.max(CFG.manaMinima, math.floor(player:getMaxMana() * CFG.manaPorcento / 100))
	local c = Condition(CONDITION_REGENERATION, CONDITIONID_DEFAULT)
	c:setParameter(CONDITION_PARAM_SUBID, SUBID_MANA)
	c:setParameter(CONDITION_PARAM_TICKS, 15000)
	c:setParameter(CONDITION_PARAM_MANAGAIN, ganho)
	c:setParameter(CONDITION_PARAM_MANATICKS, 2000)
	player:addCondition(c)
end

-- ao ligar: portal de entrada com o action id (usa o portal que ja esta no mapa ou cria um)
local iniciar = GlobalEvent("FolgaOtTreinoOnlinePortal")
function iniciar.onStartup()
	local tile = Tile(PORTAL_POS)
	if not tile then
		print(">> [Centro de Treino] a posicao do portal de entrada nao existe no mapa")
		return true
	end
	local item = tile:getItemById(PORTAL) or Game.createItem(PORTAL, 1, PORTAL_POS)
	if item then
		item:setActionId(AID)
		item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Centro de Treino VIP: cabines com saco de pancada para treinar skill e magia.")
	end
	return true
end
iniciar:register()

local entrar = MoveEvent()
entrar:type("stepin")
function entrar.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if not ehVip(player) then
		player:teleportTo(VOLTA, true)
		VOLTA:sendMagicEffect(CONST_ME_POFF)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] O Centro de Treino e so para VIP. Compre VIP com FolgaCoins: !vip")
		return true
	end
	if not HELBLAZER_TREINO then
		player:teleportTo(VOLTA, true)
		player:sendCancelMessage("O Centro de Treino ainda nao foi aberto.")
		return true
	end
	player:teleportTo(HELBLAZER_TREINO.chegada)
	HELBLAZER_TREINO.chegada:sendMagicEffect(CONST_ME_TELEPORT)
	iniciarSessao(player)
	darMana(player)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"[Treino] Bem-vindo ao Centro de Treino VIP! Fique numa cabine e ataque o Saco de Pancada (com escudo na mao, o shielding treina junto). Aqui as skills sobem %d%% mais rapido e a mana regenera mais rapido para treinar magia. Sao %d cabines em %d andares (buraco desce, escada sobe). Voce nao e desconectado por ficar parado. !treino mostra quanto voce ja treinou.",
		math.floor((CFG.bonus - 1) * 100 + 0.5), HELBLAZER_TREINO.cabines, #HELBLAZER_TREINO.andares))
	return true
end
entrar:aid(AID)
entrar:register()

-- a cada 10 segundos: mana extra e sessao para quem esta la dentro; resumo para quem saiu;
-- a cada minuto: quem esta treinando nao e expulso por ficar parado; quem perdeu o VIP volta para Thais
local voltas = 0
local guarda = GlobalEvent("FolgaOtTreinoOnlineGuarda")
function guarda.onThink(interval)
	voltas = voltas + 1
	local minuto = voltas % 6 == 0
	for _, player in ipairs(Game.getPlayers()) do
		if dentro(player:getPosition()) then
			if ehVip(player) then
				iniciarSessao(player)
				darMana(player)
				treinarEscudo(player)
				if minuto then
					player:resetIdleTime()
				end
			else
				encerrarSessao(player)
				player:teleportTo(VOLTA)
				VOLTA:sendMagicEffect(CONST_ME_TELEPORT)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] Seu VIP acabou e voce saiu do Centro de Treino. Renove com !vip comprar.")
			end
		elseif sessoes[player:getGuid()] then
			encerrarSessao(player)
		end
	end
	return true
end
guarda:interval(10000)
guarda:register()

-- bonus de skill e magic level dentro do centro
local bonus = EventCallback
bonus.onGainSkillTries = function(player, skill, tries)
	if CFG.bonus > 1 and dentro(player:getPosition()) and ehVip(player) then
		return math.floor(tries * CFG.bonus)
	end
	return tries
end
bonus:register()

-- !treino: quanto ja treinou nesta visita
local cmd = TalkAction("!treino")
function cmd.onSay(player, words, param)
	if not dentro(player:getPosition()) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Treino] O Centro de Treino VIP fica no portal de Thais (na frente do Alfaiate Adalberto). La dentro: skills " ..
			math.floor((CFG.bonus - 1) * 100 + 0.5) .. "% mais rapido, escudo treinando junto e mana mais rapida para magia.")
		return false
	end
	iniciarSessao(player)
	local tempo, texto = resumo(player)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Treino] Treinando ha %s. %s.", tempo, texto))
	return false
end
cmd:register()
