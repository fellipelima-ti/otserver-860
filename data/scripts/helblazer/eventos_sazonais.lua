--[[
	FolgaOt - eventos sazonais (ligam e desligam sozinhos pela data, horario do servidor)
	  Halloween     20/10 a 05/11  doces e abobora no loot; hordas de treelings, Grynch... e a Halloween Hare
	  Natal         10/12 a 06/01  bengala de doce, boneco de gengibre e presentes; Gingerbread Man, Grynch Clan Goblin e Yeti
	  Pascoa        1 semana antes e depois do domingo de Pascoa: ovos de Pascoa; Bonny Bunny
	  Orcsoberfest  25/09 a 10/10  cerveja no loot; orcs bebados (Orc Berserker...) e o Pinata Dragon
	Durante o evento:
	  - todo monstro tem uma chance de deixar os itens do evento no corpo;
	  - a cada 45 minutos uma horda do evento aparece em volta do templo de uma cidade (fora da protection zone),
	    com o chefe do evento; os que sobrarem somem em 30 minutos;
	  - aviso no login e quando o evento comeca. !sazonal mostra o evento atual e o proximo.
	GM: /sazonal horda  -> chama uma horda agora (se tiver evento).
	Para mudar: tabela EVENTOS_SAZONAIS.
]]
local function pascoa(ano)
	-- domingo de Pascoa (algoritmo de Meeus)
	local a, b, c = ano % 19, math.floor(ano / 100), ano % 100
	local d, e = math.floor(b / 4), b % 4
	local f = math.floor((b + 8) / 25)
	local g = math.floor((b - f + 1) / 3)
	local h = (19 * a + b - d - g + 15) % 30
	local i, k = math.floor(c / 4), c % 4
	local l = (32 + 2 * e + 2 * i - h - k) % 7
	local m = math.floor((a + 11 * h + 22 * l) / 451)
	local mes = math.floor((h + l - 7 * m + 114) / 31)
	local dia = ((h + l - 7 * m + 114) % 31) + 1
	return os.time({year = ano, month = mes, day = dia, hour = 12})
end

EVENTOS_SAZONAIS = {
	{nome = "Halloween", de = {10, 20}, ate = {11, 5},
		drop = {{"candy", 400, 1, 5}, {"pumpkinhead", 30, 1, 1}, {"blessed wooden stake", 20, 1, 1}},
		horda = {"Haunted Treeling", "Grynch Clan Goblin"}, chefe = "The Halloween Hare",
		texto = "Halloween no FolgaOt! Doces e aboboras no loot e hordas assombradas nas cidades."},
	{nome = "Natal", de = {12, 10}, ate = {1, 6},
		drop = {{"candy cane", 400, 1, 3}, {"gingerbreadman", 300, 1, 2}, {"christmas present bag", 15, 1, 1}},
		horda = {"Gingerbread Man", "Grynch Clan Goblin", "Yeti"}, chefe = "Yeti",
		texto = "Natal no FolgaOt! Doces e presentes no loot e os Grynch atacando as cidades."},
	{nome = "Pascoa", pascoa = 7,
		drop = {{"easter egg", 400, 1, 3}},
		horda = {"Bonny Bunny"}, chefe = "Bonny Bunny",
		texto = "Pascoa no FolgaOt! Ovos de Pascoa no loot e coelhos pelas cidades."},
	{nome = "Orcsoberfest", de = {9, 25}, ate = {10, 10},
		drop = {{"beer", 400, 1, 2}, {"party hat", 20, 1, 1}},
		horda = {"Orc Berserker", "Orc Warlord", "Orc Leader"}, chefe = "Pinata Dragon",
		texto = "Orcsoberfest no FolgaOt! Cerveja no loot e orcs festeiros invadindo as cidades."},
}
local CIDADES = {"Thais", "Carlin", "Venore", "Ab'Dendriel", "Edron", "Darashia", "Ankrahmun", "Liberty Bay", "Port Hope", "Svargrond", "Rhyves"}
local INTERVALO_HORDA = 45 * 60
local DURACAO_HORDA = 30 * 60

local function dentro(e, agora)
	local t = os.date("*t", agora)
	if e.pascoa then
		local p = pascoa(t.year)
		return math.abs(agora - p) <= e.pascoa * 86400
	end
	local hoje = t.month * 100 + t.day
	local ini, fim = e.de[1] * 100 + e.de[2], e.ate[1] * 100 + e.ate[2]
	if ini <= fim then
		return hoje >= ini and hoje <= fim
	end
	return hoje >= ini or hoje <= fim -- passa pela virada do ano
end

function folgaotEventoSazonal(agora)
	agora = agora or os.time()
	for _, e in ipairs(EVENTOS_SAZONAIS) do
		if dentro(e, agora) then
			return e
		end
	end
	return nil
end

local function proximo()
	local agora = os.time()
	for dias = 1, 366 do
		local t = agora + dias * 86400
		local e = folgaotEventoSazonal(t)
		if e and e ~= folgaotEventoSazonal(agora) then
			return e, os.date("%d/%m", t)
		end
	end
end

-- itens do evento no loot
local ids = {}
local function idDe(nome)
	if ids[nome] == nil then
		local it = ItemType(nome)
		ids[nome] = (it and it:getId() ~= 0) and it:getId() or false
	end
	return ids[nome]
end

local loot = EventCallback
loot.onDropLoot = function(monster, corpse)
	local e = folgaotEventoSazonal()
	if not e or not corpse or not corpse:isContainer() or monster:getMaster() then
		return
	end
	for _, d in ipairs(e.drop) do
		local id = idDe(d[1])
		if id and math.random(10000) <= d[2] then
			corpse:addItem(id, math.random(d[3], d[4]))
		end
	end
end
loot:register(-1)

-- hordas
local hordaAtual = {}
local function posLivre(centro)
	for _ = 1, 30 do
		local p = Position(centro.x + math.random(-12, 12), centro.y + math.random(-12, 12), centro.z)
		local t = Tile(p)
		if t and t:getGround() and not t:hasFlag(TILESTATE_PROTECTIONZONE) and not t:hasProperty(CONST_PROP_BLOCKSOLID)
				and not t:getTopCreature() and not t:hasFlag(TILESTATE_HOUSE) then
			return p
		end
	end
end

function folgaotHordaSazonal()
	local e = folgaotEventoSazonal()
	if not e then
		return false
	end
	local cidades = {}
	for _, t in ipairs(Game.getTowns()) do
		for _, nome in ipairs(CIDADES) do
			if t:getName() == nome then
				cidades[#cidades + 1] = t
			end
		end
	end
	if #cidades == 0 then
		return false
	end
	local cidade = cidades[math.random(#cidades)]
	local centro = cidade:getTemplePosition()
	local criados = {}
	for i = 1, math.random(8, 12) do
		local p = posLivre(centro)
		local nome = e.horda[math.random(#e.horda)]
		local m = p and Game.createMonster(nome, p, false, true)
		if m then
			criados[#criados + 1] = m:getId()
		end
	end
	local p = posLivre(centro)
	local chefe = p and e.chefe and Game.createMonster(e.chefe, p, false, true)
	if chefe then
		criados[#criados + 1] = chefe:getId()
		chefe:registerEvent("FolgaOtSazonalChefe")
	end
	Game.broadcastMessage(string.format("[%s] Uma horda do evento apareceu em volta do templo de %s!", e.nome, cidade:getName()), MESSAGE_EVENT_ADVANCE)
	addEvent(function()
		for _, id in ipairs(criados) do
			local m = Monster(id)
			if m then
				m:getPosition():sendMagicEffect(CONST_ME_POFF)
				m:remove()
			end
		end
	end, DURACAO_HORDA * 1000)
	return true
end

-- quem ajudou a derrotar o chefe da horda ganha a conquista Espirito Festivo
local chefeMorte = CreatureEvent("FolgaOtSazonalChefe")
function chefeMorte.onDeath(creature, corpse, killer, mostDamageKiller)
	for cid, _ in pairs(creature:getDamageMap()) do
		local p = Player(cid)
		if p and folgaotDarConquista then
			folgaotDarConquista(p, 519)
		end
	end
	return true
end
chefeMorte:register()

local ultimoEvento, ultimaHorda = nil, os.time()
local relogio = GlobalEvent("FolgaOtEventosSazonais")
function relogio.onThink(interval)
	local e = folgaotEventoSazonal()
	local nome = e and e.nome or nil
	if nome ~= ultimoEvento then
		ultimoEvento = nome
		if e then
			Game.broadcastMessage("[Evento] " .. e.texto, MESSAGE_EVENT_ADVANCE)
		end
	end
	if e and os.time() - ultimaHorda >= INTERVALO_HORDA and #Game.getPlayers() > 0 then
		ultimaHorda = os.time()
		folgaotHordaSazonal()
	end
	return true
end
relogio:interval(60 * 1000)
relogio:register()

local login = CreatureEvent("FolgaOtEventosSazonaisLogin")
function login.onLogin(player)
	local e = folgaotEventoSazonal()
	if e then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Evento] " .. e.texto .. " Digite !sazonal.")
	end
	return true
end
login:register()

local cmd = TalkAction("!sazonal", "/sazonal")
function cmd.onSay(player, words, param)
	if words == "/sazonal" then
		if not player:getGroup():getAccess() then
			return true
		end
		if param == "horda" then
			player:sendTextMessage(MESSAGE_INFO_DESCR, folgaotHordaSazonal() and "Horda chamada." or "Nenhum evento sazonal agora.")
		end
		return false
	end
	local e = folgaotEventoSazonal()
	local linhas = {}
	if e then
		local itens = {}
		for _, d in ipairs(e.drop) do
			itens[#itens + 1] = d[1]
		end
		linhas[#linhas + 1] = string.format("Evento agora: %s. Loot extra: %s. Hordas a cada 45 minutos em volta de um templo (%s).",
			e.nome, table.concat(itens, ", "), e.chefe or "sem chefe")
	else
		linhas[#linhas + 1] = "Nenhum evento sazonal agora."
	end
	local p, data = proximo()
	if p then
		linhas[#linhas + 1] = string.format("Proximo: %s, a partir de %s.", p.nome, data)
	end
	player:showTextDialog(2160, table.concat(linhas, "\n"))
	return false
end
cmd:separator(" ")
cmd:register()
