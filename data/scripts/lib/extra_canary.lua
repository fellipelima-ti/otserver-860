--[[
	FolgaOt - mais funcoes do Canary (opentibiabr) que o nosso servidor nao tem, usadas pelas quests portadas
	(principalmente a Soul War, data/scripts/quests_canary/soul_war):
	  - logger (info/debug/error/warn/trace com {} no texto);
	  - KV: dados guardados por chave (KV.scoped("x"):scoped("y"):get/set/remove), por jogador com player:kv();
	    fica na tabela folgaot_kv do banco;
	  - Zone: areas com nome (addArea/subtractArea, quem esta dentro, tirar jogadores/monstros...);
	  - Encounter: levas de monstros com intervalo (raids das quests);
	  - EventCallback no formato do Canary: EventCallback("nome") com creatureOnCombat e playerOnThink;
	  - metodos de criatura/jogador/monstro do Canary (isDead, getKillers, immune, setSpeed, addDefense, reflexo...).
]]

-- ------------------------------------------------------------------ logger
if not logger then
	local function formatar(msg, ...)
		local args = {...}
		local i = 0
		return (tostring(msg):gsub("{}", function()
			i = i + 1
			local v = args[i]
			if type(v) == "table" and v.x then
				return string.format("(%d, %d, %d)", v.x, v.y, v.z)
			end
			return tostring(v)
		end))
	end
	logger = {
		trace = function() end,
		debug = function() end,
		info = function(msg, ...) print(">> " .. formatar(msg, ...)) end,
		warn = function(msg, ...) print(">> [Aviso] " .. formatar(msg, ...)) end,
		error = function(msg, ...) print(">> [Erro] " .. formatar(msg, ...)) end,
	}
end

-- pasta de dados do Canary (usada para montar caminhos de mapas extras)
DATA_DIRECTORY = DATA_DIRECTORY or "data"

if not string.trim then
	function string.trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
end

if not Position.toString then
	function Position:toString() return string.format("(%d, %d, %d)", self.x, self.y, self.z) end
end

-- ------------------------------------------------------------------ KV
if not KV then
	local cache, tabelaOk = {}, false
	local function tabela()
		if tabelaOk then return end
		db.query([[CREATE TABLE IF NOT EXISTS `folgaot_kv` (`chave` varchar(190) NOT NULL, `valor` text NOT NULL,
			PRIMARY KEY (`chave`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
		tabelaOk = true
	end
	local function ler(chave)
		if cache[chave] ~= nil then
			return cache[chave]
		end
		tabela()
		local r = db.storeQuery("SELECT `valor` FROM `folgaot_kv` WHERE `chave` = " .. db.escapeString(chave))
		local v = false
		if r then
			local ok, dec = pcall(json.decode, result.getString(r, "valor"))
			result.free(r)
			if ok then v = dec end
		end
		cache[chave] = v
		return v
	end

	local Esc = {}
	Esc.__index = Esc
	function Esc:scoped(nome) return setmetatable({prefixo = self.prefixo .. "." .. nome}, Esc) end
	function Esc:get(k)
		local v = ler(self.prefixo .. "." .. k)
		if v == false then return nil end
		return v
	end
	-- KVGanchos: funcoes chamadas depois de cada set/remove (chave completa, valor)
	KVGanchos = KVGanchos or {}
	local function avisar(chave, v)
		for _, f in ipairs(KVGanchos) do
			local ok, err = pcall(f, chave, v)
			if not ok then print(">> [Erro] gancho do KV: " .. tostring(err)) end
		end
	end
	function Esc:set(k, v)
		tabela()
		local chave = self.prefixo .. "." .. k
		if v == nil then return self:remove(k) end
		cache[chave] = v
		db.asyncQuery(string.format("REPLACE INTO `folgaot_kv` (`chave`, `valor`) VALUES (%s, %s)", db.escapeString(chave), db.escapeString(json.encode(v))))
		avisar(chave, v)
		return true
	end
	function Esc:remove(k)
		tabela()
		local chave = self.prefixo .. "." .. k
		cache[chave] = false
		db.asyncQuery("DELETE FROM `folgaot_kv` WHERE `chave` = " .. db.escapeString(chave))
		avisar(chave, nil)
		return true
	end

	KV = {scoped = function(nome) return setmetatable({prefixo = nome}, Esc) end}
	kv = KV
	function Player:kv() return KV.scoped("player." .. self:getGuid()) end
end

-- ------------------------------------------------------------------ Zone
if not Zone then
	local zonas = {}
	local Z = {}
	Z.__index = Z

	local function dentro(a, pos)
		return pos.z >= math.min(a.de.z, a.ate.z) and pos.z <= math.max(a.de.z, a.ate.z)
			and pos.x >= math.min(a.de.x, a.ate.x) and pos.x <= math.max(a.de.x, a.ate.x)
			and pos.y >= math.min(a.de.y, a.ate.y) and pos.y <= math.max(a.de.y, a.ate.y)
	end

	Zone = setmetatable({}, {__call = function(_, nome)
		if not zonas[nome] then
			zonas[nome] = setmetatable({nome = nome, areas = {}, menos = {}}, Z)
		end
		return zonas[nome]
	end})
	function Zone.getByName(nome) return zonas[nome] end
	function Zone.getByPosition(pos)
		local lista = {}
		for _, z in pairs(zonas) do
			if z:isInZone(pos) then lista[#lista + 1] = z end
		end
		return lista
	end
	function Zone.getAll() local l = {} for _, z in pairs(zonas) do l[#l + 1] = z end return l end

	function Z:getName() return self.nome end
	function Z:addArea(de, ate)
		for _, a in ipairs(self.areas) do
			if a.de.x == de.x and a.de.y == de.y and a.de.z == de.z and a.ate.x == ate.x and a.ate.y == ate.y and a.ate.z == ate.z then
				return
			end
		end
		self.areas[#self.areas + 1] = {de = Position(de.x, de.y, de.z), ate = Position(ate.x, ate.y, ate.z)}
	end
	function Z:subtractArea(de, ate) self.menos[#self.menos + 1] = {de = Position(de.x, de.y, de.z), ate = Position(ate.x, ate.y, ate.z)} end
	function Z:isInZone(pos)
		if not pos then return false end
		local ok = false
		for _, a in ipairs(self.areas) do
			if dentro(a, pos) then ok = true break end
		end
		if not ok then return false end
		for _, a in ipairs(self.menos) do
			if dentro(a, pos) then return false end
		end
		return true
	end
	function Z:getPositions()
		local lista = {}
		for _, a in ipairs(self.areas) do
			for z = math.min(a.de.z, a.ate.z), math.max(a.de.z, a.ate.z) do
				for x = math.min(a.de.x, a.ate.x), math.max(a.de.x, a.ate.x) do
					for y = math.min(a.de.y, a.ate.y), math.max(a.de.y, a.ate.y) do
						local p = Position(x, y, z)
						if self:isInZone(p) and Tile(p) then lista[#lista + 1] = p end
					end
				end
			end
		end
		return lista
	end
	function Z:getCreatures()
		local lista, vistos = {}, {}
		for _, a in ipairs(self.areas) do
			local cx, cy = math.floor((a.de.x + a.ate.x) / 2), math.floor((a.de.y + a.ate.y) / 2)
			local rx, ry = math.ceil(math.abs(a.ate.x - a.de.x) / 2) + 1, math.ceil(math.abs(a.ate.y - a.de.y) / 2) + 1
			for z = math.min(a.de.z, a.ate.z), math.max(a.de.z, a.ate.z) do
				for _, c in ipairs(Game.getSpectators(Position(cx, cy, z), false, false, rx, rx, ry, ry)) do
					if not vistos[c:getId()] and self:isInZone(c:getPosition()) then
						vistos[c:getId()] = true
						lista[#lista + 1] = c
					end
				end
			end
		end
		return lista
	end
	function Z:getPlayers()
		local l = {}
		for _, p in ipairs(Game.getPlayers()) do
			if self:isInZone(p:getPosition()) then l[#l + 1] = p end
		end
		return l
	end
	function Z:getMonsters()
		local l = {}
		for _, c in ipairs(self:getCreatures()) do
			if c:isMonster() then l[#l + 1] = c end
		end
		return l
	end
	function Z:getNpcs()
		local l = {}
		for _, c in ipairs(self:getCreatures()) do
			if c:isNpc() then l[#l + 1] = c end
		end
		return l
	end
	function Z:countPlayers(filtro)
		local n = 0
		for _, p in ipairs(self:getPlayers()) do
			if not (filtro == IgnoredByMonsters and p:getGroup():getAccess()) then n = n + 1 end
		end
		return n
	end
	function Z:countMonsters() return #self:getMonsters() end
	function Z:setRemoveDestination(pos) self.saida = Position(pos.x, pos.y, pos.z) end
	function Z:removePlayers()
		for _, p in ipairs(self:getPlayers()) do
			p:teleportTo(self.saida or p:getTown():getTemplePosition())
			p:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		end
	end
	function Z:removeMonsters()
		for _, m in ipairs(self:getMonsters()) do m:remove() end
	end
	function Z:refresh() end
	function Z:getRandomPlayer()
		local l = self:getPlayers()
		return #l > 0 and l[math.random(#l)] or nil
	end
	IgnoredByMonsters = IgnoredByMonsters or 1
end

-- ------------------------------------------------------------------ Encounter (lutas por etapas do Canary)
-- Porte do data/libs/systems/encounters.lua do Canary. As etapas com tick (autoAdvance monstersKilled) e o
-- startOnEnter sao conferidos a cada segundo em data/scripts/quests_canary/extra_canary_eventos.lua.
-- (Set: no fim deste arquivo)

EncounterStage = {}
setmetatable(EncounterStage, {
	__call = function(self, config)
		return setmetatable({encounter = config.encounter, start = config.start, tick = config.tick, finish = config.finish}, {__index = EncounterStage})
	end,
})

function EncounterStage:autoAdvance(config)
	if type(config) == "number" or type(config) == "string" then
		config = {delay = config}
	end
	config = config or {}
	local originalStart = self.start
	local delay = config.delay
	local delayElapsed = false
	function self.start()
		delay = delay or 50
		delayElapsed = false
		if originalStart then originalStart() end
		self.encounter:addEvent(function()
			delayElapsed = true
			if not config.monstersKilled then
				self.encounter:nextStage()
			end
		end, delay)
	end
	if config.monstersKilled then
		local originalTick = self.tick
		function self.tick()
			if originalTick then originalTick() end
			if delayElapsed and self.encounter:countMonsters() == 0 then
				self.encounter:nextStage()
			end
		end
	end
	return self
end

Encounter = {registry = {}, unstarted = 0}
setmetatable(Encounter, {
	__call = function(self, name, config)
		local encounter = Encounter.registry[name] or setmetatable({name = name}, {__index = Encounter})
		if config then encounter:resetConfig(config) end
		return encounter
	end,
})

function Encounter:resetConfig(config)
	self.zone = config.zone:getName()
	self.spawnZone = config.spawnZone and config.spawnZone:getName() or config.zone:getName()
	self.stages = {}
	self.currentStage = Encounter.unstarted
	self.registered = false
	self.global = config.global or false
	self.timeToSpawnMonsters = ParseDuration(config.timeToSpawnMonsters or "3s")
	self.events = Set()
end

function Encounter:addEvent(callable, delay, ...)
	local event
	event = addEvent(function(c, ...)
		local ok, err = pcall(c, ...)
		if not ok then print(">> [Erro] Encounter " .. self.name .. ": " .. tostring(err)) end
		self.events:remove(event)
	end, ParseDuration(delay), callable, ...)
	self.events:insert(event)
end

function Encounter:cancelEvents()
	for event in self.events:iter() do stopEvent(event) end
	self.events = Set()
end

function Encounter:getStage(n) return self.stages[n or self.currentStage] end

function Encounter:enterStage(stageNumber, abort)
	if not abort then
		local atual = self:getStage(self.currentStage)
		if atual and atual.finish then atual:finish() end
	end
	self:cancelEvents()
	if stageNumber == Encounter.unstarted then
		self.currentStage = Encounter.unstarted
		return true
	end
	local stage = self:getStage(stageNumber)
	if not stage then
		logger.error("Encounter:enterStage - stage {} not found", stageNumber)
		return false
	end
	self.currentStage = stageNumber
	if stage.start then
		if stage:start() == false then
			-- etapa que nao conseguiu comecar (ex.: monstro que nao esta la): o Canary segue igual
		end
	end
	return true
end

function Encounter:spawnMonsters(config)
	local positions = config.positions
	if config.amount and config.amount > 0 then
		positions = {}
		for _ = 1, config.amount do
			positions[#positions + 1] = config.position or self:getSpawnZone():randomPosition()
		end
	elseif config.position and not positions then
		positions = {config.position}
	end
	for _, position in ipairs(positions or {}) do
		position = Position(position.x, position.y, position.z)
		if self.timeToSpawnMonsters >= 1000 then
			for i = 1, self.timeToSpawnMonsters / 1000 do
				self:addEvent(function(p) p:sendMagicEffect(CONST_ME_TELEPORT) end, i * 1000, position)
			end
		end
		local name = config.name
		if type(name) == "table" then name = name[math.random(#name)] end
		self:addEvent(function(nome, pos, event, spawn, timeLimit)
			local monster = Game.createMonster(nome, pos, true, true)
			if not monster then return false end
			if spawn then spawn(monster) end
			if event then
				if type(event) == "string" then event = {event} end
				for _, e in ipairs(event) do monster:registerEvent(e) end
			end
			if timeLimit then
				self:addEvent(function(mid) local m = Monster(mid) if m then m:remove() end end, timeLimit, monster:getId())
			end
		end, self.timeToSpawnMonsters, name, position, config.event, config.spawn, config.timeLimit)
	end
end

function Encounter:getZone() return Zone(self.zone) end
function Encounter:getSpawnZone() return Zone(self.spawnZone) end
function Encounter:broadcast(...)
	if self.global then
		for _, player in ipairs(Game.getPlayers()) do player:sendTextMessage(...) end
		return
	end
	self:getZone():sendTextMessage(...)
end
function Encounter:countMonsters(name) return self:getZone():countMonsters(name) end
function Encounter:countPlayers() return self:getZone():countPlayers(IgnoredByMonsters) end
function Encounter:removeMonsters() self:getZone():removeMonsters() end
function Encounter:removePlayers() self:getZone():removePlayers() end
function Encounter:reset()
	if self.currentStage == Encounter.unstarted then return true end
	if self.onReset then self:onReset() end
	return self:enterStage(Encounter.unstarted)
end
function Encounter:isInZone(position) return self:getZone():isInZone(position) end
function Encounter:previousStage() return self:enterStage(self.currentStage - 1, true) end
function Encounter:nextStage()
	if self.currentStage == #self.stages then return self:reset() end
	return self:enterStage(self.currentStage + 1)
end
function Encounter:start()
	if self.currentStage ~= Encounter.unstarted then return false end
	return self:enterStage(1)
end
function Encounter:addStage(config)
	local stage = EncounterStage(config or {})
	stage.encounter = self
	table.insert(self.stages, stage)
	return stage
end
function Encounter:addIntermission(interval)
	return self:addStage({start = function() self:addEvent(function() self:nextStage() end, interval) end})
end
function Encounter:addBroadcast(message, tipo)
	tipo = tipo or MESSAGE_EVENT_ADVANCE
	return self:addStage({start = function() self:broadcast(tipo, message) end})
end
function Encounter:addSpawnMonsters(configs)
	if not configs then return false end
	if not configs[1] then configs = {configs} end
	return self:addStage({start = function() for _, c in ipairs(configs) do self:spawnMonsters(c) end end})
end
function Encounter:addRemoveMonsters() return self:addStage({start = function() self:removeMonsters() end}) end
function Encounter:addRemovePlayers() return self:addStage({start = function() self:removePlayers() end}) end
function Encounter:startOnEnter() self.comecaAoEntrar = true end
function Encounter:register()
	Encounter.registry[self.name] = self
	self.registered = true
	return true
end
function Encounter:debug(...) logger.debug(...) end

-- ------------------------------------------------------------------ mais coisas de Zone/monstro que os encontros usam
if Zone then
	local Z = getmetatable(Zone("__folgaot_teste__")).__index
	local contarOriginal = Z.countMonsters
	function Z:countMonsters(nome)
		if not nome then return contarOriginal(self) end
		local n = 0
		for _, m in ipairs(self:getMonsters()) do
			if m:getName():lower() == nome:lower() then n = n + 1 end
		end
		return n
	end
	function Z:getMonstersByName(nome)
		local l = {}
		for _, m in ipairs(self:getMonsters()) do
			if m:getName():lower() == nome:lower() then l[#l + 1] = m end
		end
		return l
	end
	function Z:randomPosition()
		local ps = self:getPositions()
		return ps[math.random(#ps)]
	end
	function Z:sendTextMessage(...)
		for _, p in ipairs(self:getPlayers()) do p:sendTextMessage(...) end
	end
end
if not Monster.getID then
	function Monster:getID() return self:getId() end
end
-- invulneravel: o dano e zerado no evento CanaryExtraDano (como a imunidade)
if not Monster.setInvulnerable then
	function Monster:setInvulnerable(v) self:immune(v ~= false) end
	function Monster:removeInvulnerable() self:immune(false) end
	function Monster:isInvulnerable() return self:immune() end
end

-- ------------------------------------------------------------------ EventCallback no formato do Canary
-- EventCallback("nome") devolve um objeto em que se define a funcao do evento e se chama register().
-- Tipos aceitos: creatureOnCombat(caster, target, damage), playerOnThink(player, interval) e
-- monsterOnDropLoot(monster, corpse). Os outros (mapOnLoad...) sao aceitos e ignorados.
CanaryCallbacks = CanaryCallbacks or {creatureOnCombat = {}, playerOnThink = {}, monsterOnDropLoot = {}}
do
	local mt = getmetatable(EventCallback)
	local chamarOriginal = mt.__call
	mt.__call = function(self, a, ...)
		if type(a) == "string" then
			local cb = {nome = a}
			function cb:register()
				for tipo, lista in pairs(CanaryCallbacks) do
					if rawget(self, tipo) then
						for _, outro in ipairs(lista) do
							if outro == self then return true end
						end
						lista[#lista + 1] = self
					end
				end
				return true
			end
			function cb:unregister()
				for _, lista in pairs(CanaryCallbacks) do
					for i = #lista, 1, -1 do
						if lista[i] == self then table.remove(lista, i) end
					end
				end
			end
			return cb
		end
		return chamarOriginal(self, a, ...)
	end
end

-- (os eventos que disparam esses callbacks ficam em data/scripts/quests_canary/extra_canary_eventos.lua:
--  CreatureEvent/GlobalEvent nao podem ser registrados nos arquivos de lib)

-- ------------------------------------------------------------------ metodos de criatura / jogador / monstro
if not Creature.isDead then
	function Creature:isDead() return self:isRemoved() or self:getHealth() <= 0 end
end
if not Creature.getKillers then
	function Creature:getKillers(soJogadores)
		local l = {}
		for cid in pairs(self:getDamageMap() or {}) do
			local c = Creature(cid)
			if c and (not soJogadores or c:isPlayer()) then l[#l + 1] = c end
		end
		return l
	end
end
if not Creature.sendCreatureAppear then
	function Creature:sendCreatureAppear() end
end
if not Creature.setSpeed then
	function Creature:setSpeed(v)
		self:changeSpeed(v - self:getSpeed())
	end
end
CreatureIconCategory_Quests = CreatureIconCategory_Quests or 2
CreatureIconQuests_RedCross = CreatureIconQuests_RedCross or 1
CreatureIconQuests_Dove = CreatureIconQuests_Dove or 2
CreatureIconQuests_Hourglass = CreatureIconQuests_Hourglass or 3
CreatureIconQuests_ExclamationMark = CreatureIconQuests_ExclamationMark or 4
CreatureIconQuests_PurpleShield = CreatureIconQuests_PurpleShield or 5
CreatureIconCategory_Modifications = CreatureIconCategory_Modifications or 1
CreatureIconModifications_ReducedHealth = CreatureIconModifications_ReducedHealth or 1
CreatureIconModifications_Influenced = CreatureIconModifications_Influenced or 2
CanaryNomeIcone = CanaryNomeIcone or {["goshnars-hatred-damage"] = "Pavor (dread)"}
if not Creature.setIcon then
	-- o cliente 8.60 nao mostra icones de criatura: guarda o contador e, para jogador, avisa no console
	CanaryIcones = CanaryIcones or {}
	function Creature:getIcon(chave)
		local t = CanaryIcones[self:getId()]
		return t and t[chave] or nil
	end
	function Creature:setIcon(chave, cat, icone, contador)
		CanaryIcones[self:getId()] = CanaryIcones[self:getId()] or {}
		CanaryIcones[self:getId()][chave] = {category = cat, icon = icone, count = contador or 0}
		if self:isPlayer() and contador then
			self:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[%s] %d", CanaryNomeIcone[chave] or chave, contador))
		end
	end
	function Creature:removeIcon(chave)
		local t = CanaryIcones[self:getId()]
		if t then t[chave] = nil end
	end
end
for nome, base in pairs({isSorcerer = 1, isDruid = 2, isPaladin = 3, isKnight = 4, isMonk = 9}) do
	if not Player[nome] then
		Player[nome] = function(self) return self:getVocation():getBase():getId() == base end
	end
end
if not Player.canReceiveLoot then
	function Player:canReceiveLoot() return true end
end
if not MonsterType.isRewardBoss then
	function MonsterType:isRewardBoss() return false end
end
if not Monster.getTypeName then
	function Monster:getTypeName() return self:getType():name() end
end

-- imunidade, defesa extra e reflexo de dano (monstros): aplicados no evento CanaryExtraDano
CanaryMonstro = CanaryMonstro or {}
local function dados(m)
	local id = m:getId()
	if not CanaryMonstro[id] then
		CanaryMonstro[id] = {imune = false, defesa = 0, reflexo = {}}
		m:registerEvent("CanaryExtraDano")
		m:registerEvent("CanaryExtraLimpar")
	end
	return CanaryMonstro[id]
end
if not Monster.immune then
	function Monster:immune(v)
		if v == nil then return CanaryMonstro[self:getId()] and CanaryMonstro[self:getId()].imune or false end
		dados(self).imune = v
	end
end
if not Monster.addDefense then
	function Monster:getDefense() return (CanaryMonstro[self:getId()] and CanaryMonstro[self:getId()].defesa or 0) + self:getType():defense() end
	function Monster:addDefense(v) local d = dados(self) d.defesa = math.max(0, d.defesa + v) end
	function Monster:setDefense(v) dados(self).defesa = math.max(0, v - self:getType():defense()) end
end
if not Monster.addReflectElement then
	function Monster:addReflectElement(tipo, pct) local d = dados(self) d.reflexo[tipo] = (d.reflexo[tipo] or 0) + pct end
end
if not Monster.setType then
	-- troca a aparencia e o nome mostrado (o tipo do monstro, ataques e defesas, fica o mesmo)
	function Monster:setType(nome)
		local mt = MonsterType(nome)
		if mt then
			self:setOutfit(mt:outfit())
		end
		return mt ~= nil
	end
end

-- ------------------------------------------------------------------ mapas extras do Canary (Game.loadMap)
-- O Game.loadMap do nosso TFS soma itens no piso e nao avisa os clientes. Mapas extras convertidos por
-- tools/mapa_extra_lua.py viram tabelas Lua ({x, y, z, "chao item..."}) e aqui o conteudo de cada piso e refeito.
-- CanaryMapasExtra[caminho] = lista de pisos (cada arquivo gerado registra os seus).
CanaryMapasExtra = CanaryMapasExtra or {}

local function itensDoTexto(texto)
	local lista = {}
	for parte in texto:gmatch("%S+") do
		local id, resto = parte:match("^(%d+)(.*)$")
		local item = {id = tonumber(id), n = 1}
		item.n = tonumber(resto:match("x(%d+)") or 1)
		local x, y, z = resto:match(">(%d+),(%d+),(%d+)")
		if x then item.tele = Position(tonumber(x), tonumber(y), tonumber(z)) end
		item.aid = tonumber(resto:match("@(%d+)") or 0)
		lista[#lista + 1] = item
	end
	return lista
end

function CanaryRefazerPiso(pos, lista)
	local tile = Tile(pos)
	if not tile then return false end
	for _, it in ipairs(tile:getItems() or {}) do it:remove() end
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
			if novo then
				if item.tele then novo:setDestination(item.tele) end
				if item.aid > 0 then novo:setActionId(item.aid) end
			end
		end
	end
	return true
end

-- aplica uma lista de pisos {x, y, z, "texto"}; devolve quantos foram refeitos
function CanaryAplicarPisos(pisos)
	local n = 0
	for _, t in ipairs(pisos or {}) do
		t.lista = t.lista or itensDoTexto(t[4])
		if CanaryRefazerPiso(Position(t[1], t[2], t[3]), t.lista) then n = n + 1 end
	end
	return n
end

if Game.loadMap and not CanaryLoadMapC then
	CanaryLoadMapC = Game.loadMap
	function Game.loadMap(caminho)
		if CanaryMapasExtra[caminho] then
			CanaryAplicarPisos(CanaryMapasExtra[caminho])
			return true
		end
		local f = io.open(caminho, "rb")
		if not f then
			print(">> [Aviso] Game.loadMap: o mapa " .. caminho .. " nao existe aqui, ignorado.")
			return false
		end
		f:close()
		return CanaryLoadMapC(caminho)
	end
end

-- ------------------------------------------------------------------ onPeriodChange (dia/noite) do Canary
-- GlobalEvent.onPeriodChange nao existe aqui: CanaryPeriodChange("nome") devolve um objeto que guarda a funcao, e
-- extra_canary_eventos.lua confere getWorldTime() a cada 10 s e chama quando o periodo muda.
LIGHT_STATE_DAY = LIGHT_STATE_DAY or 1
LIGHT_STATE_NIGHT = LIGHT_STATE_NIGHT or 2
LIGHT_STATE_SUNSET = LIGHT_STATE_SUNSET or 3
LIGHT_STATE_SUNRISE = LIGHT_STATE_SUNRISE or 4
CanaryPeriodos = CanaryPeriodos or {}
function CanaryPeriodChange(nome)
	local o = {nome = nome}
	function o:register()
		CanaryPeriodos[#CanaryPeriodos + 1] = self
		return true
	end
	return o
end
function CanaryPeriodoAtual()
	local t = getWorldTime() -- minutos do dia do jogo (src/game.h: GAME_SUNRISE 360, GAME_DAYTIME 480, GAME_SUNSET 1080, GAME_NIGHTTIME 1200)
	if t >= 360 and t < 480 then return LIGHT_STATE_SUNRISE end
	if t >= 480 and t < 1080 then return LIGHT_STATE_DAY end
	if t >= 1080 and t < 1200 then return LIGHT_STATE_SUNSET end
	return LIGHT_STATE_NIGHT
end

-- ------------------------------------------------------------------ funcoes de texto/tabela do Canary
if not string.split then
	function string.split(s, sep)
		local out = {}
		for parte in string.gmatch(s, "([^" .. (sep or ",") .. "]+)") do
			out[#out + 1] = parte
		end
		return out
	end
end
if not table.find then
	function table.find(t, valor)
		for i, v in pairs(t) do
			if v == valor then return i end
		end
		return nil
	end
end
if not string.toPosition then
	function string.toPosition(s)
		local x, y, z = s:match("(%d+)%D+(%d+)%D+(%d+)")
		return x and Position(tonumber(x), tonumber(y), tonumber(z)) or nil
	end
end
if not TalkAction.groupType then
	-- "normal" = todos; "gamemaster", "god"... = so a equipe
	function TalkAction:groupType(g)
		if g ~= "normal" then self:access(true) end
	end
end

-- areas de magia do Canary (data/scripts/lib/register_spells.lua dele)
CrossBeamArea3X2 = CrossBeamArea3X2 or {
	{1, 1, 1},
	{0, 1, 0},
	{0, 3, 0},
}

-- efeitos do Tibia atual que o cliente 8.60 nao tem: um parecido
for nome, troca in pairs({
	CONST_ME_PINK_ENERGY_SPARK = CONST_ME_PURPLEENERGY, CONST_ME_BLACK_BLOOD = CONST_ME_MORTAREA, CONST_ME_GHOST_SMOKE = CONST_ME_SMOKE,
	CONST_ME_BLUE_GHOST = CONST_ME_YALAHARIGHOST, CONST_ME_ROOTS = CONST_ME_SMALLPLANTS, CONST_ME_YELLOW_ENERGY_SPARK = CONST_ME_YELLOWENERGY,
	CONST_ME_PURPLESMOKE = CONST_ME_SMOKE, CONST_ME_REDSMOKE = CONST_ME_SMOKE, CONST_ME_WHITE_ENERGY_SPARK = CONST_ME_HOLYAREA,
	CONST_ME_GREENSMOKE = CONST_ME_POISONAREA, CONST_ME_BLUESMOKE = CONST_ME_ICEAREA,
	CONST_ME_STORM = CONST_ME_ENERGYAREA, CONST_ME_BLACKSMOKE = CONST_ME_SMOKE, CONST_ME_GREEN_ENERGY_SPARK = CONST_ME_GREEN_RINGS,
}) do
	if _G[nome] == nil then _G[nome] = troca end
end

-- ------------------------------------------------------------------ mortes em party (tasks de quest: The First Dragon,
-- Cults of Tibia, Wrath of the Emperor, Bigfoot's Burden...)
if not Participants then
	function Participants(player, requireSharedExperience)
		local party = player:getParty()
		if not party then
			return {player}
		end
		if requireSharedExperience and not party:isSharedExperienceActive() then
			return {player}
		end
		local members = party:getMembers()
		table.insert(members, party:getLeader())
		return members
	end
end

if not onDeathForParty then
	function onDeathForParty(creature, player, func)
		if not player or not player:isPlayer() then
			return
		end
		for _, participant in ipairs(Participants(player, true)) do
			func(creature, participant)
		end
	end
end

if not onDeathForDamagingPlayers then
	function onDeathForDamagingPlayers(creature, func)
		for key in pairs(creature:getDamageMap()) do
			local player = Player(key)
			if player then
				func(creature, player)
			end
		end
	end
end

-- ------------------------------------------------------------------ Monster:setMoveLocked (Grave Danger: Earl Osam, Baeloc/Nictros)
-- o monstro para de andar (velocidade 0) e volta a velocidade de antes ao destravar
if not Monster.setMoveLocked then
	local travados = {}
	function Monster:setMoveLocked(travar)
		local id = self:getId()
		if travar then
			if not travados[id] then
				travados[id] = self:getSpeed()
				self:changeSpeed(-self:getSpeed())
			end
		elseif travados[id] then
			self:changeSpeed(travados[id] - self:getSpeed())
			travados[id] = nil
		end
		return true
	end
end

-- ------------------------------------------------------------------ Zone:getItems e ZoneEvent (Primal Ordeal: Magma Bubble)
if Zone then
	local Z = getmetatable(Zone("__folgaot_teste__")).__index
	if not Z.getItems then
		function Z:getItems()
			local l = {}
			for _, p in ipairs(self:getPositions()) do
				local t = Tile(p)
				for _, it in ipairs(t and t:getItems() or {}) do l[#l + 1] = it end
				local g = t and t:getGround()
				if g then l[#l + 1] = g end
			end
			return l
		end
	end
end

-- ZoneEvent(zona): afterEnter/afterLeave(zona, criatura) para jogadores, conferido a cada segundo
-- (data/scripts/quests_canary/extra_canary_eventos.lua chama folgaotZoneEventsTick)
if not ZoneEvent then
	local eventos = {}
	local ZE = {}
	ZE.__index = ZE
	function ZE:register() end
	ZoneEvent = function(zona)
		local e = setmetatable({zona = zona, dentro = {}}, ZE)
		eventos[#eventos + 1] = e
		return e
	end
	function folgaotZoneEventsTick()
		for _, e in ipairs(eventos) do
			local agora = {}
			for _, p in ipairs(e.zona:getPlayers()) do
				agora[p:getId()] = true
				if not e.dentro[p:getId()] and e.afterEnter then
					pcall(e.afterEnter, e.zona, p)
				end
			end
			for cid in pairs(e.dentro) do
				if not agora[cid] and e.afterLeave then
					local p = Player(cid)
					if p then pcall(e.afterLeave, e.zona, p) end
				end
			end
			e.dentro = agora
		end
	end
end

-- icones de criatura do cliente do Canary (o nosso cliente nao tem): nao fazem nada
CreatureIconCategory_Quests = CreatureIconCategory_Quests or 0
CreatureIconQuests_GreenShield = CreatureIconQuests_GreenShield or 0
CreatureIconQuests_RedShield = CreatureIconQuests_RedShield or 0
if not Player.setIcon then
	function Player:setIcon() return true end
	function Player:removeIcon() return true end
	function Player:getIcon() return nil end
end
if not Creature.setIcon then
	function Creature:setIcon() return true end
	function Creature:removeIcon() return true end
end

-- ------------------------------------------------------------------ Set (conjunto) do Canary: insert, remove, contains, union e iter
-- (usado pelos Encounters e pelo Killing in the Name of)
if not Set then
	local SetMeta = {}
	SetMeta.__index = SetMeta
	function Set(lista, opcoes)
		local s = setmetatable({itens = {}, insensivel = opcoes and opcoes.insensitive}, SetMeta)
		for _, v in ipairs(lista or {}) do
			s:insert(v)
		end
		return s
	end
	function SetMeta:insert(v)
		if self.insensivel and type(v) == "string" then
			v = v:lower()
		end
		self.itens[v] = true
	end
	function SetMeta:remove(v)
		if self.insensivel and type(v) == "string" then
			v = v:lower()
		end
		self.itens[v] = nil
	end
	function SetMeta:contains(v)
		if self.insensivel and type(v) == "string" then
			v = v:lower()
		end
		return self.itens[v] == true
	end
	function SetMeta:union(outro)
		local s = Set({}, {insensitive = self.insensivel})
		for v in pairs(self.itens) do
			s:insert(v)
		end
		if getmetatable(outro) == SetMeta then
			for v in pairs(outro.itens) do
				s:insert(v)
			end
		else
			for _, v in ipairs(outro or {}) do
				s:insert(v)
			end
		end
		return s
	end
	function SetMeta:iter()
		return pairs(self.itens)
	end
end

-- ------------------------------------------------------------------ Position.getFreePosition do Canary
-- um piso livre (com chao, sem bloqueio e sem criatura) sorteado entre duas posicoes; nil se nao achar
if not Position.getFreePosition then
	function Position.getFreePosition(de, ate)
		for _ = 1, 100 do
			local p = Position(math.random(math.min(de.x, ate.x), math.max(de.x, ate.x)),
				math.random(math.min(de.y, ate.y), math.max(de.y, ate.y)), math.random(math.min(de.z, ate.z), math.max(de.z, ate.z)))
			local t = Tile(p)
			if t and t:getGround() and not t:hasFlag(TILESTATE_BLOCKSOLID) and not t:hasFlag(TILESTATE_FLOORCHANGE) and not t:getTopCreature() then
				return p
			end
		end
		return nil
	end
end
