--[[
	FolgaOt - VIP (configuracao em data/lib/core/helblazer_vip.lua)

	!vip                         mostra seu VIP, as vantagens e os pacotes
	!vip comprar 30              compra 30 dias (pacotes: 30 ou 90 dias)
	!vip destino                 diz onde fica o Marinheiro VIP
	!vip recompensa              recompensa VIP do dia (uma por dia por conta)
	/vip Nome, 30                (GM) da 30 dias de VIP para a conta do jogador (online)

	Entrada nas cidades VIP: so pelo NPC Marinheiro VIP (barco VIP do porto de Thais).
]]

local V = HELBLAZER_VIP

-- recompensa VIP: uma por dia por conta (tabela folgaot_vip_recompensa: dia e quantas ja pegou)
local function recompensaInstalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_vip_recompensa` (
		`account_id` int NOT NULL, `dia` int NOT NULL DEFAULT 0, `total` int NOT NULL DEFAULT 0,
		PRIMARY KEY (`account_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function recompensaEstado(conta)
	local r = db.storeQuery("SELECT `dia`, `total` FROM `folgaot_vip_recompensa` WHERE `account_id` = " .. conta)
	if not r then
		return 0, 0
	end
	local dia, total = result.getNumber(r, "dia"), result.getNumber(r, "total")
	result.free(r)
	return dia, total
end

local function recompensaDisponivel(player)
	if not helblazerEhVip(player) then
		return false
	end
	local dia = recompensaEstado(player:getAccountId())
	return dia ~= helblazerDia()
end

local function pegarRecompensa(player)
	if not helblazerEhVip(player) then
		player:sendCancelMessage("A recompensa VIP e so para quem tem VIP ativo. Compre com FolgaCoins: !vip")
		return
	end
	local conta = player:getAccountId()
	local dia, total = recompensaEstado(conta)
	if dia == helblazerDia() then
		player:sendCancelMessage("Sua conta ja pegou a recompensa VIP de hoje. Volte amanha!")
		return
	end
	local R = V.recompensa
	total = total + 1
	if not db.query(string.format("INSERT INTO `folgaot_vip_recompensa` (`account_id`, `dia`, `total`) VALUES (%d, %d, %d) ON DUPLICATE KEY UPDATE `dia` = VALUES(`dia`), `total` = VALUES(`total`)",
		conta, helblazerDia(), total)) then
		player:sendCancelMessage("Recompensa VIP indisponivel agora. Avise um GM.")
		return
	end
	local coins = (R.cada > 0 and total % R.cada == 0) and R.coinsExtra or 0
	local texto = player:helblazerRecompensa(0, R.gold, coins, R.pocoes)
	if R.coringas > 0 and folgaotDarCoringas then
		folgaotDarCoringas(player, R.coringas)
		texto = texto .. string.format(", %d coringa(s) de prey", R.coringas)
	end
	player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
	local falta = R.cada - (total % R.cada)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[VIP] Recompensa VIP: %s.%s", texto,
		coins > 0 and "" or string.format(" Faltam %d recompensa(s) para ganhar +%d FolgaCoins.", falta, R.coinsExtra)))
end

-- coluna no banco
local instalar = GlobalEvent("FolgaOtVipInstalar")
function instalar.onStartup()
	helblazerVipInstalar()
	recompensaInstalar()
	return true
end
instalar:register()

local function ehStaff(player)
	return player:getGroup():getAccess()
end

local function expulsar(player, motivo)
	player:teleportTo(V.expulsar)
	V.expulsar:sendMagicEffect(CONST_ME_TELEPORT)
	local cidade = player:getTown()
	for _, c in ipairs(V.cidades) do
		if cidade and c.cidadeId == cidade:getId() then
			player:setTown(Town(V.cidadeExpulsar))
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, motivo)
end

-- ao logar: carrega o VIP da conta e avisa os dias
local login = CreatureEvent("FolgaOtVipLogin")
function login.onLogin(player)
	helblazerVipCarregar(player)
	if helblazerEhVip(player) then
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[VIP] Voce tem %d dia(s) de VIP.", helblazerVipDiasRestantes(player)))
		if recompensaDisponivel(player) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] Sua recompensa VIP de hoje esta esperando: !vip recompensa")
		end
	elseif not ehStaff(player) and helblazerCidadeVipEm(player:getPosition()) then
		if player:getStorageValue(HELBLAZER_STORAGE_VIP) > 0 then
			expulsar(player, "[VIP] Seu VIP acabou e voce foi levado para Thais. Renove com !vip comprar.")
		else
			expulsar(player, "[VIP] " .. helblazerCidadesVipTexto() .. " e so para VIP. Voce foi levado para Thais. Compre VIP com FolgaCoins: !vip")
		end
	end
	return true
end
login:register()

-- de tempos em tempos: quem nao e VIP (ou o VIP acabou) sai das cidades VIP
local guarda = GlobalEvent("FolgaOtVipGuarda")
function guarda.onThink(interval)
	for _, player in ipairs(Game.getPlayers()) do
		if not ehStaff(player) and not helblazerEhVip(player) then
			-- montaria so para VIP: desmonta quem nao e (ou cujo VIP acabou)
			if player:isMounted() then
				player:toggleMount(false)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[VIP] Montarias sao so para VIP. Renove com !vip comprar.")
			end
			local c = helblazerCidadeVipEm(player:getPosition())
			if c then
				expulsar(player, string.format("[VIP] %s e uma cidade VIP. Compre VIP com FolgaCoins: !vip", c.nome))
			end
		end
	end
	return true
end
guarda:interval(3000)
guarda:register()

-- o portal do templo de Thais saiu: agora se entra nas cidades VIP so pelo Marinheiro VIP (NPC no barco VIP do
-- porto de Thais, data/scripts/helblazer/barco_vip.lua). Ao ligar, o portal do mapa e tirado.
local tirarPortal = GlobalEvent("FolgaOtVipTirarPortal")
function tirarPortal.onStartup()
	local tile = Tile(V.portal)
	local item = tile and (tile:getItemByType(ITEM_TYPE_TELEPORT) or tile:getItemById(1387))
	while item do
		item:remove()
		item = tile:getItemByType(ITEM_TYPE_TELEPORT) or tile:getItemById(1387)
	end
	return true
end
tirarPortal:register()

-- bonus de experiencia
local exp = EventCallback
exp.onGainExperience = function(player, source, experiencia, rawExp)
	if not source or not source:isMonster() then
		return experiencia
	end
	-- rate de todos (free): rateExpFree no lugar do rateExp do config.lua
	local rateConfig = configManager.getNumber(configKeys.RATE_EXPERIENCE)
	if (V.rateExpFree or 0) > 0 and rateConfig > 0 then
		experiencia = experiencia * V.rateExpFree / rateConfig
	end
	if not helblazerEhVip(player) then
		return experiencia
	end
	local bonus = V.bonusExp or 0
	local pos = player:getPosition()
	if (V.bonusExpCidadeVip or 0) > 0 and (helblazerCidadeVipEm(pos) or (folgaotNaHuntVip and folgaotNaHuntVip(pos))) then
		bonus = bonus + V.bonusExpCidadeVip
	end
	return experiencia * (1 + bonus / 100)
end
exp:register()

local function pacote(dias)
	for _, p in ipairs(V.pacotes) do
		if p.dias == dias then
			return p
		end
	end
	return nil
end

local function textoPacotes()
	local t = {}
	for _, p in ipairs(V.pacotes) do
		t[#t + 1] = string.format("%d dias = %d FOC", p.dias, p.preco)
	end
	return table.concat(t, ", ")
end

local cmd = TalkAction("!vip")
function cmd.onSay(player, words, param)
	local acao, resto = param:match("^%s*(%S*)%s*(.-)%s*$")
	acao = (acao or ""):lower()

	if acao == "comprar" then
		local p = pacote(tonumber(resto:match("%d+") or ""))
		if not p then
			player:sendCancelMessage("Pacotes: " .. textoPacotes() .. ". Ex.: !vip comprar 30")
			return false
		end
		local foc = Loja.getCoins(player:getAccountId())
		if foc < p.preco or not Loja.removeCoins(player:getAccountId(), p.preco) then
			player:sendCancelMessage(string.format("%d dias de VIP custam %d FOC e voce tem %d.", p.dias, p.preco, foc))
			return false
		end
		helblazerVipAdicionar(player:getAccountId(), p.dias)
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[VIP] Voce comprou %d dias de VIP por %d FOC! Agora voce tem %d dia(s).",
			p.dias, p.preco, helblazerVipDiasRestantes(player)))
		return false
	elseif acao == "recompensa" then
		pegarRecompensa(player)
		return false
	elseif acao == "destino" then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[VIP] Para ir as cidades VIP (" .. helblazerCidadesVipTexto() ..
			") fale com o Marinheiro VIP, no barco VIP do porto de Thais.")
		return false
	end

	local situacao = helblazerEhVip(player) and string.format("Voce e VIP: faltam %d dia(s).", helblazerVipDiasRestantes(player)) or "Voce nao e VIP."
	player:showTextDialog(2160, table.concat({
		"VIP FolgaOt - pago com FolgaCoins (FOC)",
		situacao,
		string.format("Voce tem %d FOC.", Loja.getCoins(player:getAccountId())),
		"",
		"Vantagens:",
		"  - Entrada nas cidades VIP: " .. helblazerCidadesVipTexto(),
		"    (fale com o Marinheiro VIP, no barco VIP do porto de Thais)",
		"  - Usar montarias (as compradas so andam com VIP ativo)",
		"  - !autoloot: os itens da sua lista caem direto na LootFOC",
		"  - 20% de desconto nas bencaos (NPCs de bencao e Henricus)",
		"  - !refinar: +5% de chance no refinamento",
		"  - Passe de temporada: trilha VIP com FolgaCoins, mais gold e coringas (!passe)",
		"  - Centro de Treino VIP (portal em Thais): 480 cabines, skills 50% mais rapido",
		string.format("  - +%d%% de experiencia de monstros (+%d%% a mais nas cidades VIP e hunts VIP)", V.bonusExp, V.bonusExpCidadeVip or 0),
		string.format("  - +%d%% de chance de item com raridade", math.floor((V.bonusRaridade - 1) * 100 + 0.5)),
		V.viagemGratis and "  - Viagem de barco gratis" or "  - Viagem de barco pelo preco normal",
		"  - 3o espaco do Prey",
		string.format("  - Recompensa VIP todo dia (!vip recompensa): %d gold, %d pocoes e %d coringa de prey;", V.recompensa.gold, V.recompensa.pocoes, V.recompensa.coringas),
		string.format("    a cada %d recompensas, mais %d FolgaCoins", V.recompensa.cada, V.recompensa.coinsExtra),
		"",
		"Pacotes: " .. textoPacotes(),
		"Comprar: !vip comprar 30",
		"Viajar para as cidades VIP: Marinheiro VIP (barco VIP do porto de Thais)",
		"Recompensa do dia: !vip recompensa",
		"O VIP vale para todos os personagens da conta.",
	}, "\n"))
	return false
end
cmd:separator(" ")
cmd:register()

-- GM: /vip Nome, dias
local gm = TalkAction("/vip")
function gm.onSay(player, words, param)
	if not ehStaff(player) then
		return true
	end
	local nome, dias = param:match("^%s*(.-)%s*,%s*(-?%d+)%s*$")
	local alvo = nome and Player(nome)
	if not alvo then
		player:sendCancelMessage("Uso: /vip Nome, dias (o jogador precisa estar online).")
		return false
	end
	helblazerVipAdicionar(alvo:getAccountId(), tonumber(dias))
	alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[VIP] Voce recebeu %s dia(s) de VIP. Total: %d dia(s).", dias, helblazerVipDiasRestantes(alvo)))
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("VIP de %s: %d dia(s).", alvo:getName(), helblazerVipDiasRestantes(alvo)))
	return false
end
gm:separator(" ")
gm:register()
