--[[
	FolgaOt - torneio semanal da arena (mata-mata com os duelos da arena: arena_pvp.lua)
	  !torneio entrar / !torneio sair   inscricao (vale para o torneio da semana)
	  !torneio                          horario, inscritos e situacao
	  /torneio comecar                  (GM) comeca agora
	Comeca sabado as 20:00 (agenda de eventos). Precisa de 2 inscritos online. Chaveamento sorteado; quem sobra passa
	direto para a proxima rodada; quem nao estiver online na sua luta perde por W.O.; no torneio nao tem empate
	(vence quem tiver mais vida no fim do tempo). Premio: campeao 50 FolgaCoins, vice 20. Ranking de campeoes no site.
]]

TORNEIO = {
	focCampeao = 50,
	focVice = 20,
	levelMin = 20,
}

local rodando = nil -- {rodada = n, fila = {{a, b}}, vencedores = {}, emLuta = 0, nomes = {[guid] = nome}}

local function semana()
	return tonumber(os.date("%Y%W"))
end

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_torneio` (
		`player_id` int NOT NULL, `semana` int NOT NULL, PRIMARY KEY (`player_id`, `semana`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_torneio_campeoes` (
		`id` int NOT NULL AUTO_INCREMENT, `quando` int NOT NULL, `campeao` int NOT NULL, `vice` int NOT NULL DEFAULT 0,
		`participantes` int NOT NULL DEFAULT 0, PRIMARY KEY (`id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function inscritos()
	local lista = {}
	local r = db.storeQuery("SELECT `player_id` FROM `folgaot_torneio` WHERE `semana` = " .. semana())
	if r then
		repeat
			lista[#lista + 1] = result.getNumber(r, "player_id")
		until not result.next(r)
		result.free(r)
	end
	return lista
end

local function anunciar(texto)
	Game.broadcastMessage("[Torneio] " .. texto, MESSAGE_STATUS_WARNING)
end

local proximaLuta

local function fimDoTorneio(campeao, vice)
	local nc = rodando.nomes[campeao] or "?"
	local nv = vice and rodando.nomes[vice] or nil
	local total = rodando.total
	rodando = nil
	local pc = Player(campeao)
	if pc then
		Loja.addCoins(pc:getAccountId(), TORNEIO.focCampeao)
		pc:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Torneio] Voce e o campeao do torneio da arena! +%d FolgaCoins.", TORNEIO.focCampeao))
		pc:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
		if folgaotDarConquista then
			folgaotDarConquista(pc, 513)
		end
	else
		db.query(string.format("UPDATE `accounts` SET `coins` = `coins` + %d WHERE `id` = (SELECT `account_id` FROM `players` WHERE `id` = %d)", TORNEIO.focCampeao, campeao))
	end
	if vice then
		local pv = Player(vice)
		if pv then
			Loja.addCoins(pv:getAccountId(), TORNEIO.focVice)
			pv:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Torneio] Voce foi vice-campeao! +%d FolgaCoins.", TORNEIO.focVice))
		else
			db.query(string.format("UPDATE `accounts` SET `coins` = `coins` + %d WHERE `id` = (SELECT `account_id` FROM `players` WHERE `id` = %d)", TORNEIO.focVice, vice))
		end
	end
	db.query(string.format("INSERT INTO `folgaot_torneio_campeoes` (`quando`, `campeao`, `vice`, `participantes`) VALUES (%d, %d, %d, %d)",
		os.time(), campeao, vice or 0, total))
	anunciar(string.format("%s e o CAMPEAO do torneio da arena%s! Parabens!", nc, nv and (" (vice: " .. nv .. ")") or ""))
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":trophy: **%s** e o campeao do torneio semanal da arena%s! (%d participantes)", nc, nv and (", vice: " .. nv) or "", total))
	end
end

local function proximaRodada()
	local passam = rodando.vencedores
	if #passam <= 1 then
		if #passam == 1 then
			fimDoTorneio(passam[1], rodando.ultimoPerdedor)
		else
			anunciar("O torneio terminou sem campeao (ninguem compareceu as lutas finais).")
			rodando = nil
		end
		return
	end
	rodando.rodada = rodando.rodada + 1
	rodando.vencedores = {}
	-- sorteia os pares
	for i = #passam, 2, -1 do
		local j = math.random(i)
		passam[i], passam[j] = passam[j], passam[i]
	end
	rodando.fila = {}
	local i = 1
	while i <= #passam do
		if passam[i + 1] then
			rodando.fila[#rodando.fila + 1] = {passam[i], passam[i + 1]}
		else
			rodando.vencedores[#rodando.vencedores + 1] = passam[i] -- passa direto
			local p = Player(passam[i])
			if p then
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Torneio] Voce passou direto para a proxima rodada.")
			end
		end
		i = i + 2
	end
	local nomes = {}
	for _, par in ipairs(rodando.fila) do
		nomes[#nomes + 1] = (rodando.nomes[par[1]] or "?") .. " x " .. (rodando.nomes[par[2]] or "?")
	end
	anunciar(string.format("Rodada %d: %s.", rodando.rodada, table.concat(nomes, ", ")))
	addEvent(proximaLuta, 5000)
end

local function lutaAcabou(vencedor, perdedor)
	if not rodando then
		return
	end
	rodando.emLuta = rodando.emLuta - 1
	rodando.vencedores[#rodando.vencedores + 1] = vencedor
	rodando.ultimoPerdedor = perdedor
	addEvent(proximaLuta, 3000)
end

proximaLuta = function()
	if not rodando then
		return
	end
	while #rodando.fila > 0 and folgaotArenaSalaLivre and folgaotArenaSalaLivre() do
		local par = table.remove(rodando.fila, 1)
		local pa, pb = Player(par[1]), Player(par[2])
		if pa and pb and not folgaotEmDuelo(par[1]) and not folgaotEmDuelo(par[2]) then
			local ok = folgaotArenaDuelo(pa, pb, lutaAcabou)
			if ok then
				rodando.emLuta = rodando.emLuta + 1
				pa:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Torneio] Sua luta do torneio comecou! Vence quem zerar a vida do outro.")
				pb:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Torneio] Sua luta do torneio comecou! Vence quem zerar a vida do outro.")
			else
				table.insert(rodando.fila, 1, par)
				break
			end
		else
			-- W.O.: passa quem estiver online (se nenhum, ninguem passa)
			local passa = pa and par[1] or (pb and par[2] or nil)
			if passa then
				rodando.vencedores[#rodando.vencedores + 1] = passa
				rodando.ultimoPerdedor = passa == par[1] and par[2] or par[1]
				anunciar(string.format("%s venceu por W.O. (o adversario nao estava online).", rodando.nomes[passa] or "?"))
			end
		end
	end
	if #rodando.fila > 0 then
		addEvent(proximaLuta, 3000)
	elseif rodando.emLuta == 0 then
		proximaRodada()
	end
end

function folgaotIniciarTorneio()
	if rodando then
		return false, "O torneio ja esta acontecendo."
	end
	local lista = {}
	local nomes = {}
	local total = 0
	for _, guid in ipairs(inscritos()) do
		total = total + 1
		local p = Player(guid)
		if p then
			lista[#lista + 1] = guid
			nomes[guid] = p:getName()
		end
	end
	if #lista < 2 then
		anunciar(string.format("O torneio da arena foi cancelado: precisa de pelo menos 2 inscritos online (havia %d online de %d inscritos).", #lista, total))
		return false, "Inscritos online insuficientes."
	end
	rodando = {rodada = 0, fila = {}, vencedores = lista, emLuta = 0, nomes = nomes, total = #lista}
	for _, guid in ipairs(lista) do
		if folgaotPassePontos then folgaotPassePontos(Player(guid), PASSE.pontos.torneio, "torneio da arena") end
	end
	anunciar(string.format("O torneio da arena comecou com %d lutadores! Boa sorte!", #lista))
	if folgaotAvisoDiscord then
		folgaotAvisoDiscord(string.format(":crossed_swords: O **torneio semanal da arena** comecou com %d lutadores!", #lista))
	end
	proximaRodada()
	return true, "Torneio iniciado."
end

local iniciar = GlobalEvent("FolgaOtTorneioInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()

local cmd = TalkAction("!torneio")
function cmd.onSay(player, words, param)
	local acao = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	local guid = player:getGuid()
	if acao == "entrar" then
		if player:getLevel() < TORNEIO.levelMin then
			player:sendCancelMessage(string.format("Precisa de level %d para entrar no torneio.", TORNEIO.levelMin))
			return false
		end
		db.query(string.format("INSERT IGNORE INTO `folgaot_torneio` (`player_id`, `semana`) VALUES (%d, %d)", guid, semana()))
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Torneio] Voce esta inscrito no torneio da arena! Ele comeca sabado as 20:00: esteja online. Premio: " ..
			TORNEIO.focCampeao .. " FolgaCoins para o campeao e " .. TORNEIO.focVice .. " para o vice.")
	elseif acao == "sair" then
		db.query(string.format("DELETE FROM `folgaot_torneio` WHERE `player_id` = %d AND `semana` = %d", guid, semana()))
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Torneio] Voce saiu do torneio desta semana.")
	elseif acao == "comecar" and player:getGroup():getAccess() then
		local _, msg = folgaotIniciarTorneio()
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Torneio] " .. msg)
	else
		local lista = inscritos()
		local eu = false
		for _, g in ipairs(lista) do
			if g == guid then eu = true end
		end
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Torneio] Torneio da arena: sabado as 20:00. Inscritos esta semana: %d.%s %s",
			#lista, eu and " Voce esta inscrito." or " Entre com: !torneio entrar.",
			rodando and string.format("Acontecendo agora: rodada %d.", rodando.rodada) or ""))
	end
	return false
end
cmd:separator(" ")
cmd:register()

local gm = TalkAction("/torneio")
function gm.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local _, msg = folgaotIniciarTorneio()
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Torneio] " .. msg)
	return false
end
gm:register()
