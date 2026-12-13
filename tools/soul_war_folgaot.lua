-- ===================================================================================================
-- FolgaOt: ajustes da Soul War (vem de tools/soul_war_folgaot.lua, anexado por tools/portar_soul_war.py)
-- ===================================================================================================

-- taints: o cliente 8.60 nao tem o icone de condicao do Tibia atual (CONDITION_GOSHNARTAINT): avisa no console
function Player:setTaintIcon(taintId)
	local nivel = taintId or self:getTaintLevel()
	if nivel and nivel > 0 then
		self:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("Voce carrega %d taint(s) de Goshnar. Confira com !checktaint.", nivel))
	end
end

function Player:resetTaintConditions() end

if not MonsterType.getName then
	function MonsterType:getName() return self:name() end
end

-- eventos de cada tipo de monstro (SoulWarEventos): ligados quando o monstro nasce (soul_war/folgaot_registro.lua)
-- e quando troca de tipo
function SoulWarLigarEventos(monster)
	local tipo = monster.getTypeName and monster:getTypeName() or monster:getName()
	for _, e in ipairs(SoulWarEventos[tipo:lower()] or {}) do
		monster:registerEvent(e)
	end
end

if Monster.setType and not SoulWarSetTypeOriginal then
	SoulWarSetTypeOriginal = Monster.setType
	function Monster:setType(nome, restaurarVida)
		local ok = SoulWarSetTypeOriginal(self, nome, restaurarVida)
		if ok then
			SoulWarLigarEventos(self)
		end
		return ok
	end
end

-- mare da area Ebb and Flow: o Canary troca o mapa com Game.loadMap; aqui os tiles que mudam vem de
-- quests_soulwar_mare.lua (gerado por tools/importar_mare_soul_war.py) e o conteudo de cada um e refeito
local function itensDoTexto(texto)
	local lista = {}
	for parte in texto:gmatch("%S+") do
		local id, resto = parte:match("^(%d+)(.*)$")
		local item = {id = tonumber(id), n = 1}
		local n = resto:match("x(%d+)")
		if n then item.n = tonumber(n) end
		local x, y, z = resto:match(">(%d+),(%d+),(%d+)")
		if x then item.tele = Position(tonumber(x), tonumber(y), tonumber(z)) end
		lista[#lista + 1] = item
	end
	return lista
end

local mareCache = {}
local function refazerTile(pos, lista)
	local tile = Tile(pos)
	if not tile then
		return false
	end
	for _, it in ipairs(tile:getItems() or {}) do
		it:remove()
	end
	local chao = tile:getGround()
	for i, item in ipairs(lista) do
		if i == 1 and ItemType(item.id):isGroundTile() then
			if chao then
				if chao:getId() ~= item.id then chao:transform(item.id) end
			else
				Game.createItem(item.id, 1, pos)
			end
		else
			local novo = Game.createItem(item.id, item.n, pos)
			if novo and item.tele then
				novo:setDestination(item.tele)
			end
		end
	end
	return true
end

function SoulWarAplicarMare(cheia)
	if not SoulWarMare then
		return 0
	end
	local coluna = cheia and 4 or 5
	local feitos = 0
	for i, t in ipairs(SoulWarMare) do
		local chave = i * 2 + (cheia and 1 or 0)
		local lista = mareCache[chave]
		if not lista then
			lista = itensDoTexto(t[coluna])
			mareCache[chave] = lista
		end
		if refazerTile(Position(t[1], t[2], t[3]), lista) then
			feitos = feitos + 1
		end
	end
	return feitos
end

if not SoulWarLoadMapOriginal then
	SoulWarLoadMapOriginal = Game.loadMap
	function Game.loadMap(caminho)
		local mapas = SoulWarQuest.ebbAndFlow.mapsPath
		if caminho == mapas.ebbFlow then
			return true -- a base ja esta no forgotten.otbm
		elseif caminho == mapas.empty then
			SoulWarAplicarMare(false)
			return true
		elseif caminho == mapas.inundate then
			SoulWarAplicarMare(true)
			return true
		end
		-- mapa extra que nao veio para o FolgaOt (ex.: lua cheia da Grimvale): avisa e nao carrega
		local f = io.open(caminho, "rb")
		if not f then
			print(">> [Aviso] Game.loadMap: o mapa " .. caminho .. " nao existe aqui, ignorado.")
			return false
		end
		f:close()
		return SoulWarLoadMapOriginal(caminho)
	end
end

-- zonas das salas dos bosses ("boss.goshnar's-malice"...): ja na lib, porque os arquivos dos monstros as usam ao carregar
-- (no Canary elas nascem quando as alavancas sao registradas)
for _, cfg in pairs(SoulWarQuest.levers) do
	if type(cfg) == "table" and cfg.boss and cfg.specPos then
		local z = Zone("boss." .. cfg.boss.name:lower():gsub(" ", "-"))
		z:addArea(cfg.specPos.from, cfg.specPos.to)
		if cfg.exit then
			z:setRemoveDestination(cfg.exit)
		end
	end
end

-- as alavancas dos bosses (RegisterSoulWarBossesLevers) sao registradas em soul_war/folgaot_registro.lua:
-- Action/CreatureEvent/EventCallback nao podem ser registrados nos arquivos de lib

-- quest log: o progresso da Soul War fica no KV; dois storages espelham para o quest log (data/XML/quests_folgaot.xml)
--   SOULWAR_LOG_ETAPA: 1 aceitou a tarefa, 2 a 6 = 1 a 5 vicios derrotados, 7 Megalomania derrotado, 8 recompensa pega
--   SOULWAR_LOG_TAINTS: quantos taints o jogador carrega
SOULWAR_LOG_ETAPA = 48480
SOULWAR_LOG_TAINTS = 48481
function SoulWarEspelhoQuestLog(player)
	local kv = player:soulWarQuestKV()
	local etapa = kv:get("teleport-access") and 1 or -1
	if etapa > 0 then
		local n = 0
		for nome in pairs(SoulWarQuest.miniBosses) do
			if kv:get(nome) then n = n + 1 end
		end
		etapa = 1 + n
		if kv:get("goshnar's-megalomania-killed") then etapa = 7 end
		if kv:get("final-reward") then etapa = 8 end
	end
	if player:getStorageValue(SOULWAR_LOG_ETAPA) ~= etapa then
		player:setStorageValue(SOULWAR_LOG_ETAPA, etapa)
	end
	player:setStorageValue(SOULWAR_LOG_TAINTS, player:getTaintLevel() or 0)
end

KVGanchos[#KVGanchos + 1] = function(chave)
	local guid = chave:match("^player%.(%d+)%.quest%.soul%-war%.")
	if guid then
		local p = Player(tonumber(guid))
		if not p then
			for _, x in ipairs(Game.getPlayers()) do
				if x:getGuid() == tonumber(guid) then p = x break end
			end
		end
		if p then SoulWarEspelhoQuestLog(p) end
	end
end
