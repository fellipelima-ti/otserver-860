--[[
	FolgaOt - anti-bot basico (so avisa a equipe; ninguem e punido automaticamente)
	  - caca sem parar: matando monstros ha mais de ANTIBOT.horasSemPausa horas sem nenhuma pausa de
	    ANTIBOT.pausaMinutos minutos (um humano para para comer, ir ao banheiro...);
	  - muitos personagens no mesmo IP ao mesmo tempo (mais de ANTIBOT.maxPorIp).
	As suspeitas vao para a tabela folgaot_suspeitas (painel da equipe no site) e para os GMs online.
	/suspeitas (GM) mostra as ultimas no jogo.
]]

ANTIBOT = {
	horasSemPausa = 6,
	pausaMinutos = 10,
	maxPorIp = 3,
	repetirHoras = 6, -- nao repete a mesma suspeita do mesmo jogador antes disso
}

local caca = {} -- [guid] = {inicio, ultimo}
local avisado = {} -- ["guid:tipo"] = os.time()

local function registrar(player, tipo, detalhe)
	local chave = player:getGuid() .. ":" .. tipo
	if avisado[chave] and os.time() - avisado[chave] < ANTIBOT.repetirHoras * 3600 then
		return
	end
	avisado[chave] = os.time()
	db.asyncQuery(string.format("INSERT INTO `folgaot_suspeitas` (`quando`, `player_id`, `tipo`, `detalhe`, `ip`) VALUES (%d, %d, %s, %s, %d)",
		os.time(), player:getGuid(), db.escapeString(tipo), db.escapeString(detalhe), player:getIp()))
	for _, gm in ipairs(Game.getPlayers()) do
		if gm:getGroup():getAccess() then
			gm:sendTextMessage(MESSAGE_STATUS_CONSOLE_ORANGE, string.format("[Anti-bot] %s: %s", player:getName(), detalhe))
		end
	end
end

local xp = EventCallback
xp.onGainExperience = function(player, source, experiencia, rawExp)
	if source and source:isMonster() and not player:getGroup():getAccess() then
		local g = player:getGuid()
		local agora = os.time()
		local c = caca[g]
		if not c or agora - c.ultimo > ANTIBOT.pausaMinutos * 60 then
			c = {inicio = agora, ultimo = agora}
			caca[g] = c
		end
		c.ultimo = agora
		local horas = (agora - c.inicio) / 3600
		if horas >= ANTIBOT.horasSemPausa then
			registrar(player, "caca sem pausa", string.format("cacando ha %.1f horas sem nenhuma pausa de %d minutos", horas, ANTIBOT.pausaMinutos))
		end
	end
	return experiencia
end
xp:register()

local sair = CreatureEvent("FolgaOtAntibotSair")
function sair.onLogout(player)
	caca[player:getGuid()] = nil
	return true
end
sair:register()

local entrar = CreatureEvent("FolgaOtAntibotEntrar")
function entrar.onLogin(player)
	player:registerEvent("FolgaOtAntibotSair")
	return true
end
entrar:register()

-- muitos personagens no mesmo IP
function folgaotAntibotConferirIps()
	local porIp = {}
	for _, p in ipairs(Game.getPlayers()) do
		local ip = p:getIp()
		if ip ~= 0 and not p:getGroup():getAccess() then
			porIp[ip] = porIp[ip] or {}
			table.insert(porIp[ip], p)
		end
	end
	for _, lista in pairs(porIp) do
		if #lista > ANTIBOT.maxPorIp then
			local nomes = {}
			for _, p in ipairs(lista) do
				nomes[#nomes + 1] = p:getName()
			end
			for _, p in ipairs(lista) do
				registrar(p, "muitos no mesmo IP", string.format("%d personagens no mesmo IP: %s", #lista, table.concat(nomes, ", ")))
			end
		end
	end
end

local ips = GlobalEvent("FolgaOtAntibotIp")
function ips.onThink(interval)
	folgaotAntibotConferirIps()
	return true
end
ips:interval(5 * 60 * 1000)
ips:register()

local cmd = TalkAction("/suspeitas")
function cmd.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	local linhas = {"Suspeitas do anti-bot (ultimas 25):", ""}
	local r = db.storeQuery([[SELECT s.`quando`, s.`tipo`, s.`detalhe`, p.`name` FROM `folgaot_suspeitas` s
		LEFT JOIN `players` p ON p.`id` = s.`player_id` ORDER BY s.`id` DESC LIMIT 25]])
	if r then
		repeat
			linhas[#linhas + 1] = string.format("%s %s - %s", os.date("%d/%m %H:%M", result.getNumber(r, "quando")),
				result.getString(r, "name"), result.getString(r, "detalhe"))
		until not result.next(r)
		result.free(r)
	else
		linhas[#linhas + 1] = "Nenhuma."
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()

local iniciar = GlobalEvent("FolgaOtAntibotInstalar")
function iniciar.onStartup()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_suspeitas` (`id` int NOT NULL AUTO_INCREMENT, `quando` int NOT NULL,
		`player_id` int NOT NULL, `tipo` varchar(30) NOT NULL, `detalhe` varchar(255) NOT NULL, `ip` bigint NOT NULL DEFAULT 0,
		PRIMARY KEY (`id`), KEY (`quando`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	return true
end
iniciar:register()
