--[[
	FolgaOt - agenda de eventos (dias e horarios fixos, horario do servidor)
	  - Invasao nas cidades: todo dia as 15:00 e as 21:00 (cidade sorteada);
	  - Torneio da arena: sabado as 20:00 (torneio_arena.lua);
	  - Guerra pelo Castelo: domingo as 19:00 (castelo_guild.lua);
	  - Noite da Lua Vermelha: sexta e sabado as 22:00.
	Avisa o servidor todo 15 e 5 minutos antes. As invasoes e luas surpresa continuam acontecendo tambem.
	O site mostra a agenda (pagina Eventos): o servidor grava os proximos 7 dias na tabela folgaot_agenda.
	!agenda mostra os proximos eventos no jogo.
	Para mudar: tabela AGENDA (dias: 1 = domingo ... 7 = sabado; vazio = todos os dias).
]]

AGENDA = {
	{nome = "Invasao nas cidades", hora = "15:00", dias = {},
		descricao = "Uma horda invade uma cidade: 3 ondas e o chefe, que da FolgaCoins a quem ajudar.",
		iniciar = function() return folgaotComecarInvasao and folgaotComecarInvasao() end},
	{nome = "Invasao nas cidades", hora = "21:00", dias = {},
		descricao = "Uma horda invade uma cidade: 3 ondas e o chefe, que da FolgaCoins a quem ajudar.",
		iniciar = function() return folgaotComecarInvasao and folgaotComecarInvasao() end},
	{nome = "Torneio da arena", hora = "20:00", dias = {7},
		descricao = "Mata-mata de duelos 1x1 entre os inscritos (!torneio entrar). Campeao ganha 50 FolgaCoins, vice 20.",
		iniciar = function() return folgaotIniciarTorneio and folgaotIniciarTorneio() end},
	{nome = "Guerra pelo Castelo", hora = "19:00", dias = {1},
		descricao = "Guilds disputam o castelo (!castelo entrar): quem dominar o cristal no fim fica com +10% de experiencia ate a proxima guerra.",
		iniciar = function() return folgaotIniciarCastelo and folgaotIniciarCastelo() end},
	{nome = "Noite da Lua Vermelha", hora = "22:00", dias = {6, 7},
		descricao = "Ceu vermelho, monstros mais fortes, +50% de experiencia, 3x itens raros e o Senhor da Lua Vermelha.",
		iniciar = function() return folgaotIniciarLuaVermelha and folgaotIniciarLuaVermelha() end},
}
local AVISOS = {15, 5} -- minutos antes

local DIAS = {"domingo", "segunda", "terca", "quarta", "quinta", "sexta", "sabado"}

local function hoje(e, t)
	if not e.dias or #e.dias == 0 then
		return true
	end
	local wday = tonumber(os.date("%w", t)) + 1
	for _, d in ipairs(e.dias) do
		if d == wday then
			return true
		end
	end
	return false
end

-- momento (os.time) do evento no dia de t
local function momento(e, t)
	local h, m = e.hora:match("(%d+):(%d+)")
	local d = os.date("*t", t)
	return os.time({year = d.year, month = d.month, day = d.day, hour = tonumber(h), min = tonumber(m), sec = 0})
end

-- proximos eventos (ate 'dias' dias), em ordem
function folgaotProximosEventos(dias)
	local lista = {}
	local agora = os.time()
	for dia = 0, dias do
		local t = agora + dia * 86400
		for _, e in ipairs(AGENDA) do
			if hoje(e, t) then
				local quando = momento(e, t)
				if quando > agora then
					lista[#lista + 1] = {quando = quando, evento = e}
				end
			end
		end
	end
	table.sort(lista, function(a, b) return a.quando < b.quando end)
	return lista
end

local function gravarSite()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_agenda` (
		`inicio` int NOT NULL, `nome` varchar(80) NOT NULL, `descricao` varchar(255) NOT NULL DEFAULT '',
		KEY (`inicio`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	db.query("DELETE FROM `folgaot_agenda`")
	-- "hoje no FolgaOt" para a lateral do site: criatura e boss do dia, evento do dia
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_hoje` (`chave` varchar(20) NOT NULL, `valor` varchar(120) NOT NULL DEFAULT '',
		PRIMARY KEY (`chave`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	local boss = HELBLAZER_BOSSES and helblazerBossDoDia and HELBLAZER_BOSSES[helblazerBossDoDia()]
	local evento = folgaotEventoHoje and folgaotEventoHoje()
	for chave, valor in pairs({
		criatura = helblazerBoostedHoje and helblazerBoostedHoje() or "",
		boss = boss and (boss.nome .. " (" .. boss.cidade .. ")") or "",
		evento = evento and evento.nome or "",
	}) do
		db.query(string.format("REPLACE INTO `folgaot_hoje` (`chave`, `valor`) VALUES (%s, %s)", db.escapeString(chave), db.escapeString(valor)))
	end
	for _, p in ipairs(folgaotProximosEventos(7)) do
		db.query(string.format("INSERT INTO `folgaot_agenda` (`inicio`, `nome`, `descricao`) VALUES (%d, %s, %s)",
			p.quando, db.escapeString(p.evento.nome), db.escapeString(p.evento.descricao or "")))
	end
end

local feito = {} -- "indice:quando:aviso" ja tratado

local relogio = GlobalEvent("FolgaOtAgenda")
function relogio.onThink(interval)
	local agora = os.time()
	for i, e in ipairs(AGENDA) do
		if hoje(e, agora) then
			local quando = momento(e, agora)
			for _, min in ipairs(AVISOS) do
				local chave = i .. ":" .. quando .. ":" .. min
				if not feito[chave] and agora >= quando - min * 60 and agora < quando then
					feito[chave] = true
					Game.broadcastMessage(string.format("[Agenda] %s em %d minutos! %s", e.nome, min, e.descricao or ""), MESSAGE_STATUS_WARNING)
				end
			end
			local chave = i .. ":" .. quando .. ":inicio"
			if not feito[chave] and agora >= quando and agora < quando + 120 then
				feito[chave] = true
				local ok, erro = pcall(e.iniciar)
				if not ok then
					print(">> [Agenda] erro ao iniciar " .. e.nome .. ": " .. tostring(erro))
				end
			end
		end
	end
	if tonumber(os.date("%M")) == 0 then
		gravarSite()
	end
	return true
end
relogio:interval(30000)
relogio:register()

local iniciar = GlobalEvent("FolgaOtAgendaInicio")
function iniciar.onStartup()
	gravarSite()
	return true
end
iniciar:register()

local cmd = TalkAction("!agenda")
function cmd.onSay(player, words, param)
	local linhas = {"Agenda de eventos do FolgaOt (horario do servidor):", ""}
	for n, p in ipairs(folgaotProximosEventos(7)) do
		if n > 12 then
			break
		end
		local d = os.date("*t", p.quando)
		linhas[#linhas + 1] = string.format("%s %02d/%02d %s - %s", DIAS[d.wday], d.day, d.month, os.date("%H:%M", p.quando), p.evento.nome)
	end
	local semana = EVENTOS_SEMANA or {}
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Eventos do dia (o dia todo):"
	for wday = 1, 7 do
		if semana[wday] then
			linhas[#linhas + 1] = string.format("  %s: %s", DIAS[wday], semana[wday].nome)
		end
	end
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
cmd:register()
