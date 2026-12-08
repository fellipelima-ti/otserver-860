--[[
	FolgaOt - missao diaria
	Todo dia cada personagem recebe uma missao: matar uma quantidade de um monstro do seu level (quem ajudar a matar
	tambem conta). Ao terminar: !missao coletar -> experiencia, gold no banco e 1 coringa de prey.
	7 dias seguidos coletando: +5 FolgaCoins. Uma troca gratis por dia (!missao trocar); as outras custam gold.
	!missao mostra a missao do dia.
]]

local MISSAO = {
	expPorMonstro = 20,   -- experiencia da recompensa = abates x experiencia do monstro x este numero
	goldPorLevel = 150,   -- gold da recompensa = level x este numero (vai para o banco)
	coringas = 1,
	sequencia = 7,        -- dias seguidos para ganhar FOC
	focSequencia = 5,
	trocaGoldPorLevel = 50,
}
local S = {dia = 48450, feito = 48451, coletou = 48452, trocas = 48453, ultimaColeta = 48454, seguidos = 48455}

-- monstros que nascem no mapa em pelo menos 15 lugares (para sempre ter onde cacar)
local candidatos = {}
local function montarCandidatos()
	local nascem = {}
	local f = io.open("data/world/forgotten-spawn.xml", "r")
	if f then
		for nome in f:read("*a"):gmatch('<monster name="([^"]+)"') do
			nascem[nome:lower()] = (nascem[nome:lower()] or 0) + 1
		end
		f:close()
	end
	candidatos = {}
	for nome, qtd in pairs(nascem) do
		local mt = MonsterType(nome)
		if qtd >= 15 and mt and not mt:isBoss() and mt:experience() > 0 and mt:name() ~= "Saco de Pancada" and (mt:outfit().lookType or 0) > 0 then
			candidatos[#candidatos + 1] = {nome = mt:name(), exp = mt:experience()}
		end
	end
	table.sort(candidatos, function(a, b) return a.nome < b.nome end)
end

local function alvoDe(exp)
	if exp < 300 then return 150 elseif exp < 1500 then return 120 elseif exp < 5000 then return 100 end
	return 80
end

-- missao do dia: sempre a mesma no mesmo dia (dia, personagem e trocas), sem mexer no sorteio do servidor
local function missaoDe(player)
	local dia = helblazerDia()
	if player:getStorageValue(S.dia) ~= dia then
		player:setStorageValue(S.dia, dia)
		player:setStorageValue(S.feito, 0)
		player:setStorageValue(S.coletou, 0)
		player:setStorageValue(S.trocas, 0)
	end
	local level = player:getLevel()
	local lo, hi = math.max(5, level / 2), math.max(60, level * 25)
	local faixa = {}
	for _, c in ipairs(candidatos) do
		if c.exp >= lo and c.exp <= hi then
			faixa[#faixa + 1] = c
		end
	end
	if #faixa == 0 then
		faixa = candidatos
	end
	if #faixa == 0 then
		return nil
	end
	local trocas = math.max(0, player:getStorageValue(S.trocas))
	local i = (dia * 7919 + player:getGuid() * 104729 + trocas * 31337) % #faixa + 1
	local c = faixa[i]
	return {nome = c.nome, exp = c.exp, alvo = alvoDe(c.exp), feito = math.max(0, player:getStorageValue(S.feito)),
		coletou = player:getStorageValue(S.coletou) == 1, trocas = trocas}
end

local function recompensa(player, m)
	return m.alvo * m.exp * MISSAO.expPorMonstro, player:getLevel() * MISSAO.goldPorLevel
end

local function texto(player)
	local m = missaoDe(player)
	if not m then
		return "Nenhuma missao disponivel agora."
	end
	local exp, gold = recompensa(player, m)
	if m.coletou then
		return string.format("[Missao] Voce ja fez a missao de hoje (%s). Volte amanha! Dias seguidos: %d.", m.nome, math.max(0, player:getStorageValue(S.seguidos)))
	end
	return string.format("[Missao do dia] Mate %d %s: %d/%d. Recompensa: %d de experiencia, %d gold e %d coringa de prey.%s",
		m.alvo, m.nome, math.min(m.feito, m.alvo), m.alvo, exp, gold, MISSAO.coringas,
		m.feito >= m.alvo and " Pronta: !missao coletar" or " Trocar: !missao trocar")
end

local function coletar(player)
	local m = missaoDe(player)
	if not m then
		return
	end
	if m.coletou then
		player:sendCancelMessage("Voce ja coletou a missao de hoje. Volte amanha!")
		return
	end
	if m.feito < m.alvo then
		player:sendCancelMessage(string.format("A missao ainda nao acabou: %d/%d %s.", m.feito, m.alvo, m.nome))
		return
	end
	player:setStorageValue(S.coletou, 1)
	local exp, gold = recompensa(player, m)
	player:addExperience(exp, true)
	player:setBankBalance(player:getBankBalance() + gold)
	if folgaotDarCoringas then
		folgaotDarCoringas(player, MISSAO.coringas)
	end
	local dia = helblazerDia()
	local seguidos = player:getStorageValue(S.ultimaColeta) == dia - 1 and math.max(0, player:getStorageValue(S.seguidos)) + 1 or 1
	player:setStorageValue(S.ultimaColeta, dia)
	player:setStorageValue(S.seguidos, seguidos)
	local extra = ""
	if seguidos % MISSAO.sequencia == 0 then
		Loja.addCoins(player:getAccountId(), MISSAO.focSequencia)
		extra = string.format(" %d dias seguidos: +%d FolgaCoins!", seguidos, MISSAO.focSequencia)
	else
		extra = string.format(" Dias seguidos: %d (a cada %d, +%d FolgaCoins).", seguidos, MISSAO.sequencia, MISSAO.focSequencia)
	end
	if folgaotPassePontos then folgaotPassePontos(player, PASSE.pontos.missao, "missao do dia") end
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Missao] Missao do dia completa! +%d de experiencia, %d gold no banco e %d coringa de prey.%s",
		exp, gold, MISSAO.coringas, extra))
end

local function trocar(player)
	local m = missaoDe(player)
	if not m or m.coletou then
		player:sendCancelMessage("Voce ja fez a missao de hoje.")
		return
	end
	if m.trocas >= 1 then
		local preco = player:getLevel() * MISSAO.trocaGoldPorLevel
		if not player:removeTotalMoney(preco) then
			player:sendCancelMessage(string.format("A troca gratis de hoje ja foi usada. Outra troca custa %d gold.", preco))
			return
		end
	end
	player:setStorageValue(S.trocas, m.trocas + 1)
	player:setStorageValue(S.feito, 0)
	player:sendTextMessage(MESSAGE_INFO_DESCR, texto(player))
end

-- abates: todo jogador que causou dano conta
local morte = CreatureEvent("FolgaOtMissaoMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	local nome = creature:getName():lower()
	for cid in pairs(creature:getDamageMap()) do
		local player = Player(cid)
		if player then
			local m = missaoDe(player)
			if m and not m.coletou and m.nome:lower() == nome and m.feito < m.alvo then
				local feito = m.feito + 1
				player:setStorageValue(S.feito, feito)
				if feito >= m.alvo then
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Missao] Missao do dia terminada! Pegue a recompensa: !missao coletar")
				elseif feito % 20 == 0 then
					player:sendTextMessage(MESSAGE_STATUS_SMALL, string.format("Missao do dia: %d/%d %s", feito, m.alvo, m.nome))
				end
			end
		end
	end
	return true
end
morte:register()

local nascer = EventCallback
nascer.onSpawn = function(monster, position, startup, artificial)
	monster:registerEvent("FolgaOtMissaoMorte")
	return true
end
nascer:register()

local login = CreatureEvent("FolgaOtMissaoLogin")
function login.onLogin(player)
	addEvent(function(cid)
		local p = Player(cid)
		if p then
			p:sendTextMessage(MESSAGE_INFO_DESCR, texto(p))
		end
	end, 5000, player:getId())
	return true
end
login:register()

local iniciar = GlobalEvent("FolgaOtMissaoIniciar")
function iniciar.onStartup()
	montarCandidatos()
	return true
end
iniciar:register()

local cmd = TalkAction("!missao")
function cmd.onSay(player, words, param)
	local acao = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if acao == "coletar" then
		coletar(player)
	elseif acao == "trocar" then
		trocar(player)
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, texto(player))
	end
	return false
end
cmd:separator(" ")
cmd:register()
