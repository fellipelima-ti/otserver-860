--[[
	FolgaOt - Recompensa diaria
	!diario uma vez por dia. Dias seguidos aumentam o premio (tabela HELBLAZER_DIARIO em
	data/lib/core/helblazer_sistemas.lua). Se passar um dia sem pegar, a sequencia volta ao dia 1.
	Como no Tibia atual:
	  - alguns dias dao prey wildcards (coringas) e XP Boost;
	  - bonus da area de descanso (protection zone ou casa) pela sequencia: 2 dias vida, 3 mana,
	    4 stamina, 5 soul (tabela HELBLAZER_DIARIO_DESCANSO);
	  - !diario info mostra a sequencia, os bonus ativos e o premio de cada dia.
]]

local S = HELBLAZER_STORAGE

local function proximoDia(player)
	local hoje = helblazerDia()
	local ultimo = player:getStorageValue(S.diarioDia)
	local sequencia = math.max(0, player:getStorageValue(S.diarioSequencia))
	if ultimo == hoje then
		return nil, sequencia
	end
	if ultimo ~= hoje - 1 then
		sequencia = 0
	end
	return sequencia % #HELBLAZER_DIARIO + 1, sequencia + 1
end

local diario = TalkAction("!diario")

-- sequencia que ainda vale (pegou hoje ou ontem)
local function sequenciaAtiva(player)
	local ultimo = player:getStorageValue(S.diarioDia)
	if ultimo < helblazerDia() - 1 then
		return 0
	end
	return math.max(0, player:getStorageValue(S.diarioSequencia))
end
folgaotDiarioSequencia = sequenciaAtiva

local function textoPremio(p)
	local partes = {}
	if p.gold then partes[#partes + 1] = p.gold .. " gold" end
	if p.pocoes then partes[#partes + 1] = p.pocoes .. " pocoes" end
	if p.coins then partes[#partes + 1] = p.coins .. " coins" end
	if p.coringas then partes[#partes + 1] = p.coringas .. " prey wildcards" end
	if p.xpBoost then partes[#partes + 1] = p.xpBoost .. " min de XP Boost" end
	return table.concat(partes, ", ")
end

local function info(player)
	local seq = sequenciaAtiva(player)
	local linhas = {string.format("Recompensa diaria - sequencia: %d dia(s).", seq)}
	local dia = proximoDia(player)
	linhas[#linhas + 1] = dia and string.format("Disponivel agora: dia %d (!diario).", dia) or "Ja pegou hoje. Volte amanha!"
	linhas[#linhas + 1] = ""
	for i, p in ipairs(HELBLAZER_DIARIO) do
		linhas[#linhas + 1] = string.format("Dia %d: %s", i, textoPremio(p))
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Bonus na area de descanso (protection zone ou casa):"
	for _, b in ipairs(HELBLAZER_DIARIO_DESCANSO) do
		linhas[#linhas + 1] = string.format("%s %d+ dias: %s", seq >= b.dias and "[ativo]" or "[ -- ]", b.dias, b.nome)
	end
	player:showTextDialog(2160, table.concat(linhas, "\n"))
end

function diario.onSay(player, words, param)
	if param and param:lower():find("info") then
		if player:isUsingOtClient() then
			enviar(player, "abrir")
			enviar(player, "estado", estado(player))
			return false
		end
		info(player)
		return false
	end
	local dia, sequencia = proximoDia(player)
	if not dia then
		player:sendCancelMessage(string.format("Voce ja pegou a recompensa de hoje (%d dia(s) seguidos). Volte amanha!", sequencia))
		return false
	end

	local premio = HELBLAZER_DIARIO[dia]
	player:setStorageValue(S.diarioDia, helblazerDia())
	player:setStorageValue(S.diarioSequencia, sequencia)
	local texto = player:helblazerRecompensa(0, premio.gold, premio.coins, premio.pocoes)
	if premio.coringas and folgaotDarCoringas then
		folgaotDarCoringas(player, premio.coringas)
		texto = texto .. string.format(", %d prey wildcards", premio.coringas)
	end
	if premio.xpBoost and LOJA_JANELA then
		local xb = LOJA_JANELA.xpBoost
		player:setStorageValue(xb.storage, math.max(player:getStorageValue(xb.storage), os.time()) + premio.xpBoost * 60)
		texto = texto .. string.format(", %d min de XP Boost (+%d%%)", premio.xpBoost, xb.porcento)
	end
	player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
	if folgaotPassePontos then folgaotPassePontos(player, PASSE.pontos.diario, "recompensa diaria") end
	if folgaotDarConquista then
		if sequencia >= 7 then folgaotDarConquista(player, 514) end
		if sequencia >= 30 then folgaotDarConquista(player, 515) end
	end

	local proximo = HELBLAZER_DIARIO[dia % #HELBLAZER_DIARIO + 1]
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"Recompensa diaria (dia %d de %d): %s. Amanha: %s.", dia, #HELBLAZER_DIARIO, texto, textoPremio(proximo)))
	for _, b in ipairs(HELBLAZER_DIARIO_DESCANSO) do
		if sequencia == b.dias then
			player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("Novo bonus na area de descanso: %s. Veja !diario info.", b.nome))
		end
	end
	return false
end

diario:separator(" ")
diario:register()

-- o santuario de recompensa diaria das casas (Store, kits_casa.lua) usa o mesmo premio
function folgaotPegarDiario(player)
	return diario.onSay(player, "!diario", "")
end

-- ------------------------------------------------------------------ janela do OTClient FolgaOt (cliente/mods/folgaot_diario, opcode 217)
local OPCODE = 217
local function enviar(player, acao, dados)
	player:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados or {}}))
end

local function estado(player)
	local dia, seqNova = proximoDia(player)
	local seq = sequenciaAtiva(player)
	local t = os.date("*t")
	local meiaNoite = os.time({year = t.year, month = t.month, day = t.day, hour = 23, min = 59, sec = 59}) + 1
	local d = {
		disponivel = dia ~= nil,
		dia = dia or (seq % #HELBLAZER_DIARIO + 1),
		hoje = dia and 0 or ((seq - 1) % #HELBLAZER_DIARIO + 1), -- dia que ja pegou hoje
		sequencia = seq,
		falta = meiaNoite - os.time(),
		premios = {},
		descanso = {},
	}
	for i, p in ipairs(HELBLAZER_DIARIO) do
		d.premios[i] = textoPremio(p)
	end
	for _, b in ipairs(HELBLAZER_DIARIO_DESCANSO) do
		d.descanso[#d.descanso + 1] = {dias = b.dias, nome = b.nome, ativo = seq >= b.dias}
	end
	return d
end

local ext = CreatureEvent("FolgaOtDiarioOpcode")
function ext.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE then
		return
	end
	local ok, p = pcall(json.decode, buffer)
	if ok and type(p) == "table" and p.action == "pegar" then
		diario.onSay(player, "!diario", "")
	end
	enviar(player, "estado", estado(player))
end
ext:register()

local login = CreatureEvent("HelblazerDiarioLogin")

function login.onLogin(player)
	player:registerEvent("FolgaOtDiarioOpcode")
	if proximoDia(player) then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, "Sua recompensa diaria esta disponivel! Digite !diario (ou botao Recompensa no cliente).")
		-- como no Tibia: a janela abre sozinha quando tem recompensa para pegar
		addEvent(function(cid)
			local pl = Player(cid)
			if pl and pl:isUsingOtClient() and proximoDia(pl) then
				enviar(pl, "abrir")
				enviar(pl, "estado", estado(pl))
			end
		end, 6000, player:getId())
	end
	return true
end

login:register()


-- bonus da area de descanso (a cada 6 s; stamina a cada 3 min; soul a cada 2 min)
local tique = 0
local descanso = GlobalEvent("FolgaOtDiarioDescanso")
function descanso.onThink(interval)
	tique = tique + 1
	for _, player in ipairs(Game.getPlayers()) do
		local tile = player:getTile()
		if tile and (tile:hasFlag(TILESTATE_PROTECTIONZONE) or tile:getHouse()) then
			local seq = sequenciaAtiva(player)
			for _, b in ipairs(HELBLAZER_DIARIO_DESCANSO) do
				if seq >= b.dias then
					if b.vida and player:getHealth() < player:getMaxHealth() then
						player:addHealth(math.max(1, math.floor(player:getMaxHealth() * b.vida)))
					elseif b.mana and player:getMana() < player:getMaxMana() then
						player:addMana(math.max(1, math.floor(player:getMaxMana() * b.mana)))
					elseif b.stamina and tique % 30 == 0 and player:getStamina() < 2520 then
						player:setStamina(math.min(2520, player:getStamina() + b.stamina))
					elseif b.soul and tique % 20 == 0 and player:getSoul() < player:getVocation():getMaxSoul() then
						player:addSoul(b.soul)
					end
				end
			end
		end
	end
	return true
end
descanso:interval(6000)
descanso:register()
