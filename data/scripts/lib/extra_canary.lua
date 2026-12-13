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
	function Esc:set(k, v)
		tabela()
		local chave = self.prefixo .. "." .. k
		if v == nil then return self:remove(k) end
		cache[chave] = v
		db.asyncQuery(string.format("REPLACE INTO `folgaot_kv` (`chave`, `valor`) VALUES (%s, %s)", db.escapeString(chave), db.escapeString(json.encode(v))))
		return true
	end
	function Esc:remove(k)
		tabela()
		local chave = self.prefixo .. "." .. k
		cache[chave] = false
		db.asyncQuery("DELETE FROM `folgaot_kv` WHERE `chave` = " .. db.escapeString(chave))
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

-- ------------------------------------------------------------------ Encounter (raids)
if not Encounter then
	local E = {}
	E.__index = E
	Encounter = setmetatable({}, {__call = function(_, nome, cfg)
		return setmetatable({nome = nome, cfg = cfg or {}, etapas = {}, rodando = false}, E)
	end})
	function E:addSpawnMonsters(lista)
		self.etapas[#self.etapas + 1] = {monstros = lista, espera = 0}
		return self
	end
	function E:autoAdvance(ms)
		local ult = self.etapas[#self.etapas]
		if ult then ult.espera = (type(ms) == "number" and ms) or 10000 end
		return self
	end
	function E:addStage(cfg)
		self.etapas[#self.etapas + 1] = {monstros = {}, espera = 0, inicio = cfg and cfg.start}
		return self
	end
	function E:register() return true end
	function E:onReset() end
	function E:removeMonsters()
		local z = self.cfg.zone
		if z then z:removeMonsters() end
	end
	function E:reset()
		self.rodando = false
		self:onReset()
	end
	function E:start()
		if self.rodando then return false end
		self.rodando = true
		local t = 3000
		local id = os.time()
		self.id = id
		for _, etapa in ipairs(self.etapas) do
			addEvent(function()
				if not self.rodando or self.id ~= id then return end
				if etapa.inicio then pcall(etapa.inicio) end
				for _, m in ipairs(etapa.monstros) do
					for _, pos in ipairs(m.positions or {m.position}) do
						if pos then Game.createMonster(m.name, Position(pos.x, pos.y, pos.z), true, true) end
					end
				end
			end, t)
			t = t + etapa.espera
		end
		addEvent(function()
			if self.rodando and self.id == id then self:reset() end
		end, t)
		return true
	end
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
CreatureIconCategory_Modifications = CreatureIconCategory_Modifications or 1
CreatureIconModifications_ReducedHealth = CreatureIconModifications_ReducedHealth or 1
CreatureIconModifications_Influenced = CreatureIconModifications_Influenced or 2
CanaryNomeIcone = CanaryNomeIcone or {["goshnars-hatred-damage"] = "Pavor (dread)"}
if not Creature.setIcon then
	-- o cliente 8.60 nao mostra icones de criatura: guarda o contador e, para jogador, avisa no console
	function Creature:setIcon(chave, cat, icone, contador)
		if self:isPlayer() and contador then
			self:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[%s] %d", CanaryNomeIcone[chave] or chave, contador))
		end
	end
	function Creature:removeIcon() end
	function Creature:getIcon() return nil end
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
