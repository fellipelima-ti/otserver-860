--[[
	FolgaOt - salas de boss com tempo de espera e bau de recompensa

	Os portais dos bosses ficam em volta de Rhyves (cidade VIP) e ao lado do templo das cidades do Tibia atual. O lider do grupo (ou quem estiver sozinho)
	pisa no portal e leva junto os membros do grupo que estiverem perto. Na sala, o boss aparece em
	poucos segundos e o grupo tem um tempo limite para matar. Quando o boss morre, aparece um bau:
	cada participante abre uma vez e recebe a recompensa (FOC, itens e talvez um equipamento Epico
	ou Lendario). Depois disso cada um espera o tempo de espera para enfrentar o boss de novo.

	As salas sao criadas pelo servidor ao ligar, numa area vazia do mapa (nao precisa editar o mapa).

	!bosses    lista os bosses, onde ficam e quanto falta do seu tempo de espera
]]

HELBLAZER_BOSSES = {
	{
		nome = "Cavaleiro Caido",
		cidade = "Rhyves",
		entrada = Position(158, 488, 13),     -- portal na caverna ao sul de Rhyves
		saida = Position(157, 488, 13),       -- para onde volta ao sair da sala
		arena = {de = {x = 1000, y = 1000}, ate = {x = 1012, y = 1010}, z = 7},
		piso = 407, -- black marble floor
		levelMin = 100,
		maxJogadores = 5,
		vip = true,
		esperaHoras = 20,
		tempoLimiteMin = 15,
		recompensa = {
			foc = 5,
			itens = { -- {nome, minimo, maximo, chance %}
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"small diamond", 3, 8, 50},
				{"gold ingot", 1, 2, 25},
			},
			chanceEquipamento = 35, -- % de vir um equipamento com raridade (so itens com armadura, ataque ou defesa)
			chanceLendario = 20,    -- % desse equipamento ser Lendario (senao Epico)
			equipamentos = {"demon helmet", "magic plate armor", "golden legs", "mastermind shield", "magic sword", "fire axe", "crown armor"},
		},
	},
	{
		nome = "Capitao Mare Negra",
		cidade = "Rhyves",
		entrada = Position(241, 371, 7),      -- portal na pontinha de areia a leste de Rhyves
		saida = Position(240, 371, 7),
		arena = {de = {x = 1030, y = 1000}, ate = {x = 1042, y = 1010}, z = 7},
		piso = 231, -- sand
		levelMin = 80,
		maxJogadores = 5,
		vip = true,
		esperaHoras = 20,
		tempoLimiteMin = 15,
		recompensa = {
			foc = 4,
			itens = {
				{"crystal coin", 8, 20, 100},
				{"great health potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 70},
				{"small sapphire", 3, 8, 50},
				{"gold ingot", 1, 2, 20},
			},
			chanceEquipamento = 35,
			chanceLendario = 20,
			equipamentos = {"royal crossbow", "paladin armor", "royal helmet", "spellbook of mind control", "focus cape", "knight legs", "golden legs"},
		},
	},
	{
		nome = "Glooth Fairy",
		cidade = "Rathleton",
		entrada = Position(33597, 31899, 6),   -- ao lado do templo de Rathleton
		saida = Position(33597, 31900, 6),
		arena = {de = {x = 1060, y = 1000}, ate = {x = 1072, y = 1010}, z = 7},
		piso = 407,
		levelMin = 200,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 5,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small diamond", 3, 8, 50},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			-- equipamentos do Tibia atual (vem com raridade Epica ou Lendaria)
			equipamentos = {"glooth spear", "glooth cape", "glooth whip", "glooth club", "glooth blade", "glooth axe"},
		},
	},
	{
		nome = "Lisa",
		cidade = "Krailos",
		entrada = Position(33660, 31665, 8),   -- ao lado do templo de Krailos
		saida = Position(33659, 31664, 8),
		arena = {de = {x = 1090, y = 1000}, ate = {x = 1102, y = 1010}, z = 7},
		piso = 407,
		levelMin = 200,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 5,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small emerald", 3, 8, 50},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			-- equipamentos do Tibia atual (vem com raridade Epica ou Lendaria)
			equipamentos = {"mino lance", "mino shield", "depth galea", "depth lorica", "depth ocrea", "depth calcei", "depth scutum"},
		},
	},
	{
		nome = "Bragrumol",
		cidade = "Issavi",
		entrada = Position(33923, 31476, 5),   -- ao lado do templo de Issavi
		saida = Position(33923, 31478, 5),
		arena = {de = {x = 1120, y = 1000}, ate = {x = 1132, y = 1010}, z = 7},
		piso = 231,
		levelMin = 300,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 6,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small ruby", 3, 8, 50},
				{"gold ingot", 1, 2, 25},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			-- equipamentos do Tibia atual (vem com raridade Epica ou Lendaria)
			equipamentos = {"cobra crossbow", "cobra boots", "cobra club", "cobra axe", "cobra hood", "cobra sword", "cobra amulet"},
		},
	},
	{
		nome = "Faceless Bane",
		cidade = "Roshamuul",
		entrada = Position(33515, 32362, 6),   -- ao lado do templo de Roshamuul
		saida = Position(33515, 32364, 6),
		arena = {de = {x = 1150, y = 1000}, ate = {x = 1162, y = 1010}, z = 7},
		piso = 407,
		levelMin = 300,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 6,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small amethyst", 3, 8, 50},
				{"gold ingot", 1, 2, 25},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			-- equipamentos do Tibia atual (vem com raridade Epica ou Lendaria)
			equipamentos = {"ornate chestplate", "ornate legs", "ornate shield", "ornate mace", "ornate crossbow", "dream shroud", "pair of dreamwalkers"},
		},
	},
	{
		nome = "Grand Master Oberon",
		cidade = "Gray Beach",
		entrada = Position(33447, 31326, 9),   -- ao lado do templo de Gray Beach
		saida = Position(33446, 31325, 9),
		arena = {de = {x = 1180, y = 1000}, ate = {x = 1192, y = 1010}, z = 7},
		piso = 407,
		levelMin = 350,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 7,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small sapphire", 3, 8, 50},
				{"gold ingot", 1, 3, 30},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			-- equipamentos do Tibia atual (vem com raridade Epica ou Lendaria)
			equipamentos = {"falcon circlet", "falcon coif", "falcon bow", "falcon plate", "falcon greaves", "falcon shield", "falcon escutcheon", "falcon longsword", "falcon battleaxe", "falcon mace"},
		},
	},
	{
		nome = "Drume",
		cidade = "Bounac",
		entrada = Position(32425, 32448, 7),   -- perto do templo de Bounac
		saida = Position(32425, 32449, 7),
		arena = {de = {x = 1210, y = 1000}, ate = {x = 1222, y = 1010}, z = 7},
		piso = 407,
		levelMin = 250,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 6,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small diamond", 3, 8, 50},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"lion spangenhelm", "lion plate", "lion shield", "lion longsword", "lion hammer", "lion axe", "lion longbow", "lion spellbook", "lion amulet"},
		},
	},
	{
		nome = "Scarlett Etzel",
		cidade = "Cobra Bastion",
		entrada = Position(33399, 32651, 7),   -- perto do templo de Cobra Bastion
		saida = Position(33399, 32652, 7),
		arena = {de = {x = 1240, y = 1000}, ate = {x = 1252, y = 1010}, z = 7},
		piso = 231,
		levelMin = 250,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 6,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small ruby", 3, 8, 50},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"cobra crossbow", "cobra boots", "cobra club", "cobra axe", "cobra hood", "cobra sword", "cobra amulet"},
		},
	},
	{
		nome = "Deathstrike",
		cidade = "Farmine",
		entrada = Position(33026, 31524, 11),   -- perto do templo de Farmine
		saida = Position(33026, 31525, 11),
		arena = {de = {x = 1270, y = 1000}, ate = {x = 1282, y = 1010}, z = 7},
		piso = 407,
		levelMin = 300,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 20,
		recompensa = {
			foc = 7,
			itens = {
				{"crystal coin", 10, 25, 100},
				{"great health potion", 20, 50, 70},
				{"great mana potion", 20, 50, 70},
				{"great spirit potion", 20, 50, 50},
				{"small topaz", 3, 8, 50},
				{"gold ingot", 1, 2, 25},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"shiny blade", "mycological mace", "crystalline sword", "crystal crossbow", "crystalline axe", "mycological bow"},
		},
	},
	{
		nome = "Maxxenius",
		cidade = "Feyrist",
		entrada = Position(33488, 32222, 7),   -- perto do templo de Feyrist
		saida = Position(33488, 32223, 7),
		arena = {de = {x = 1300, y = 1000}, ate = {x = 1312, y = 1010}, z = 7},
		piso = 407,
		levelMin = 400,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 30,
		recompensa = {
			foc = 10,
			itens = {
				{"crystal coin", 20, 40, 100},
				{"supreme health potion", 20, 50, 70},
				{"ultimate mana potion", 20, 50, 70},
				{"ultimate spirit potion", 20, 50, 50},
				{"gold ingot", 2, 4, 40},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"collar of blue plasma", "ring of blue plasma", "ornate locket", "abyss hammer", "chaos mace", "pair of nightmare boots"},
		},
	},
	{
		nome = "The Baron from Below",
		cidade = "Gnomprona",
		entrada = Position(33515, 32856, 14),   -- perto do templo de Gnomprona
		saida = Position(33515, 32857, 14),
		arena = {de = {x = 1330, y = 1000}, ate = {x = 1342, y = 1010}, z = 7},
		piso = 407,
		levelMin = 400,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 30,
		recompensa = {
			foc = 10,
			itens = {
				{"crystal coin", 20, 40, 100},
				{"supreme health potion", 20, 50, 70},
				{"ultimate mana potion", 20, 50, 70},
				{"ultimate spirit potion", 20, 50, 50},
				{"gold ingot", 2, 4, 40},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"calopteryx cape", "badger boots", "spellbook of warding", "gnome sword", "gnome armor", "depth galea", "depth lorica"},
		},
	},
	{
		-- Jardins Primais: a luta usa o nivel de hazard (data/scripts/helblazer/hazard.lua) e libera o proximo nivel
		nome = "The Primal Menace",
		cidade = "Gnomprona",
		entrada = Position(33519, 32854, 14),   -- saguao de Gnomprona (chegada do portal de Rhyves)
		saida = Position(33518, 32856, 14),
		arena = {de = {x = 1360, y = 1000}, ate = {x = 1372, y = 1010}, z = 7}, -- igual a HAZARD.areas[2]
		piso = 407,
		levelMin = 400,
		maxJogadores = 5,
		vip = false,
		esperaHoras = 20,
		tempoLimiteMin = 30,
		recompensa = {
			foc = 10,
			itens = {
				{"crystal coin", 20, 40, 100},
				{"supreme health potion", 20, 50, 70},
				{"ultimate mana potion", 20, 50, 70},
				{"ultimate spirit potion", 20, 50, 50},
				{"giant emerald", 1, 2, 30},
				{"gold ingot", 2, 4, 40},
			},
			chanceEquipamento = 40,
			chanceLendario = 20,
			equipamentos = {"jungle bow", "jungle flail", "jungle quiver", "jungle rod", "jungle wand", "mortal mace", "throwing axe"},
		},
	},
}

local AID_ENTRADA = 47700  -- + indice do boss
local AID_SAIDA = 47720
local AID_BAU = 47740
local STORAGE_ESPERA = 47800 -- + indice: quando pode enfrentar de novo (os.time())
local PORTAL, BAU, BRASEIRO, BOLSA = 1387, 1746, 1484, 1987
local TEMPO_BAU = 3 * 60 * 1000 -- depois de matar, a sala fecha em 3 minutos
local RAIO_GRUPO = 6

local estado = {} -- por indice: {ativa, participantes = {guid = true}, boss = id, pegou = {guid = true}, eventos}

local function centro(b)
	local a = b.arena
	return Position(math.floor((a.de.x + a.ate.x) / 2), math.floor((a.de.y + a.ate.y) / 2), a.z)
end

local function dentro(b, pos)
	local a = b.arena
	return pos.z == a.z and pos.x >= a.de.x and pos.x <= a.ate.x and pos.y >= a.de.y and pos.y <= a.ate.y
end

local function posBau(b)
	local c = centro(b)
	return Position(c.x, c.y - 2, c.z)
end

local function posSaida(b)
	return Position(b.arena.de.x + 1, b.arena.ate.y - 1, b.arena.z)
end

local function jogadoresNaSala(b)
	local lista = {}
	for _, p in ipairs(Game.getPlayers()) do
		if dentro(b, p:getPosition()) then
			lista[#lista + 1] = p
		end
	end
	return lista
end

local function avisar(i, texto, tipo)
	for _, p in ipairs(jogadoresNaSala(HELBLAZER_BOSSES[i])) do
		p:sendTextMessage(tipo or MESSAGE_EVENT_ADVANCE, texto)
	end
end

local function pararEventos(st)
	for _, ev in pairs(st.eventos or {}) do
		stopEvent(ev)
	end
	st.eventos = {}
end

-- Fecha a sala: tira o boss, o bau, os corpos e manda quem estiver la para a saida
local function fecharSala(i)
	local b = HELBLAZER_BOSSES[i]
	local st = estado[i]
	pararEventos(st)
	if st.boss then
		local m = Monster(st.boss)
		if m then
			m:remove()
		end
	end
	for _, p in ipairs(jogadoresNaSala(b)) do
		p:teleportTo(b.saida)
		b.saida:sendMagicEffect(CONST_ME_TELEPORT)
	end
	-- limpa a sala (bau, corpos, summons), deixando piso, braseiros e o portal de saida
	local a = b.arena
	for x = a.de.x, a.ate.x do
		for y = a.de.y, a.ate.y do
			local tile = Tile(Position(x, y, a.z))
			if tile then
				for _, c in ipairs(tile:getCreatures() or {}) do
					if c:isMonster() then
						c:remove()
					end
				end
				for _, item in ipairs(tile:getItems() or {}) do
					local id = item:getId()
					if id ~= BRASEIRO and not (id == PORTAL and item:getActionId() == AID_SAIDA + i) then
						item:remove()
					end
				end
			end
		end
	end
	estado[i] = {ativa = false, participantes = {}, pegou = {}, eventos = {}}
end

-- Confere de tempos em tempos se ainda tem alguem na sala
local function vigiar(i)
	local st = estado[i]
	if not st.ativa then
		return
	end
	if #jogadoresNaSala(HELBLAZER_BOSSES[i]) == 0 then
		fecharSala(i)
		return
	end
	st.eventos.vigia = addEvent(vigiar, 5000, i)
end

local function criarSala(i, b)
	local a = b.arena
	for x = a.de.x, a.ate.x do
		for y = a.de.y, a.ate.y do
			local pos = Position(x, y, a.z)
			local tile = Game.createTile(pos)
			if tile and not tile:getGround() then
				Game.createItem(b.piso, 1, pos)
			end
		end
	end
	for _, canto in ipairs({{a.de.x, a.de.y}, {a.ate.x, a.de.y}, {a.de.x, a.ate.y}, {a.ate.x, a.ate.y}}) do
		Game.createItem(BRASEIRO, 1, Position(canto[1], canto[2], a.z))
	end
	local saida = Game.createItem(PORTAL, 1, posSaida(b))
	if saida then
		saida:setActionId(AID_SAIDA + i)
	end
	local tile = Tile(b.entrada)
	if tile then
		local entrada = Game.createItem(PORTAL, 1, b.entrada)
		if entrada then
			entrada:setActionId(AID_ENTRADA + i)
		end
	else
		print(string.format(">> [Bosses] posicao da entrada de %s nao existe no mapa", b.nome))
	end
	estado[i] = {ativa = false, participantes = {}, pegou = {}, eventos = {}}
end

local iniciar = GlobalEvent("FolgaOtBossesSalas")
function iniciar.onStartup()
	for i, b in ipairs(HELBLAZER_BOSSES) do
		criarSala(i, b)
	end
	return true
end
iniciar:register()

local function textoTempo(seg)
	local h, m = math.floor(seg / 3600), math.floor((seg % 3600) / 60)
	if h > 0 then
		return string.format("%dh%02dmin", h, m)
	end
	return string.format("%d min", math.max(1, m))
end

-- Quem entra com o lider: ele e os membros do grupo perto do portal
local function montarGrupo(player, b)
	local party = player:getParty()
	if not party then
		return {player}
	end
	if party:getLeader():getId() ~= player:getId() then
		return nil, "So o lider do grupo pode levar o grupo para o boss."
	end
	local grupo = {player}
	local pos = b.entrada
	for _, m in ipairs(party:getMembers()) do
		local mp = m:getPosition()
		if mp.z == pos.z and math.max(math.abs(mp.x - pos.x), math.abs(mp.y - pos.y)) <= RAIO_GRUPO then
			grupo[#grupo + 1] = m
		end
	end
	return grupo
end

local function podeEntrar(p, b, i)
	if p:getGroup():getAccess() then
		return nil -- GM entra sempre (sem level, VIP ou tempo de espera)
	end
	if p:getLevel() < b.levelMin then
		return string.format("%s precisa de level %d.", p:getName(), b.levelMin)
	end
	if b.vip and helblazerEhVip and not helblazerEhVip(p) and not p:getGroup():getAccess() then
		return string.format("%s nao e VIP.", p:getName())
	end
	local espera = p:getStorageValue(STORAGE_ESPERA + i) - os.time()
	if espera > 0 then
		return string.format("%s ainda espera %s para enfrentar o %s de novo.", p:getName(), textoTempo(espera), b.nome)
	end
	return nil
end

local function voltar(player, fromPosition, texto)
	player:teleportTo(fromPosition, true)
	player:sendCancelMessage(texto)
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
end

local entrada = MoveEvent()
entrada:type("stepin")
function entrada.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local i = item:getActionId() - AID_ENTRADA
	local b, st = HELBLAZER_BOSSES[i], estado[i]
	if not b or not st then
		return true
	end
	if st.ativa then
		voltar(player, fromPosition, string.format("Ja tem um grupo enfrentando o %s. Espere a sala liberar.", b.nome))
		return true
	end
	local grupo, erro = montarGrupo(player, b)
	if not grupo then
		voltar(player, fromPosition, erro)
		return true
	end
	if #grupo > b.maxJogadores then
		voltar(player, fromPosition, string.format("No maximo %d jogadores por vez.", b.maxJogadores))
		return true
	end
	for _, p in ipairs(grupo) do
		local motivo = podeEntrar(p, b, i)
		if motivo then
			voltar(player, fromPosition, motivo)
			return true
		end
	end

	-- entra
	st.ativa = true
	st.participantes, st.pegou, st.eventos = {}, {}, {}
	local c = centro(b)
	for n, p in ipairs(grupo) do
		st.participantes[p:getGuid()] = true
		p:setStorageValue(STORAGE_ESPERA + i, os.time() + b.esperaHoras * 3600)
		local destino = Position(c.x - 2 + ((n - 1) % 5), b.arena.ate.y - 1, c.z)
		p:teleportTo(destino)
		destino:sendMagicEffect(CONST_ME_TELEPORT)
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Boss] O %s chega em 5 segundos! Voces tem %d minutos. Para fugir, use o portal no canto da sala.",
			b.nome, b.tempoLimiteMin))
	end

	st.eventos.boss = addEvent(function(idx)
		local s = estado[idx]
		if not s.ativa then
			return
		end
		local bb = HELBLAZER_BOSSES[idx]
		local m = Game.createMonster(bb.nome, centro(bb), false, true)
		if not m then
			avisar(idx, "[Boss] O boss nao conseguiu aparecer. Avise um GM.")
			fecharSala(idx)
			return
		end
		m:registerEvent("FolgaOtBossMorte")
		s.boss = m:getId()
		centro(bb):sendMagicEffect(CONST_ME_MORTAREA)
	end, 5000, i)

	st.eventos.limite = addEvent(function(idx)
		local s = estado[idx]
		if s.ativa and s.boss then
			avisar(idx, "[Boss] O tempo acabou! O " .. HELBLAZER_BOSSES[idx].nome .. " venceu desta vez.")
			fecharSala(idx)
		end
	end, b.tempoLimiteMin * 60 * 1000, i)

	st.eventos.vigia = addEvent(vigiar, 10000, i)
	return true
end
for i = 1, #HELBLAZER_BOSSES do
	entrada:aid(AID_ENTRADA + i)
end
entrada:register()

local saida = MoveEvent()
saida:type("stepin")
function saida.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	local b = HELBLAZER_BOSSES[item:getActionId() - AID_SAIDA]
	if not player or not b then
		return true
	end
	player:teleportTo(b.saida)
	b.saida:sendMagicEffect(CONST_ME_TELEPORT)
	return true
end
for i = 1, #HELBLAZER_BOSSES do
	saida:aid(AID_SAIDA + i)
end
saida:register()

-- Boss morreu: aparece o bau
local morte = CreatureEvent("FolgaOtBossMorte")
function morte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	for i, st in pairs(estado) do
		if st.boss == creature:getId() then
			local b = HELBLAZER_BOSSES[i]
			st.boss = nil
			if st.eventos.limite then
				stopEvent(st.eventos.limite)
				st.eventos.limite = nil
			end
			local bau = Game.createItem(BAU, 1, posBau(b))
			if bau then
				bau:setActionId(AID_BAU + i)
			end
			posBau(b):sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			avisar(i, string.format("[Boss] O %s foi derrotado! Cada participante pode abrir o bau uma vez. A sala fecha em 3 minutos.", b.nome))
			Game.broadcastMessage(string.format("[FolgaOt] O %s foi derrotado em %s!", b.nome, b.cidade), MESSAGE_STATUS_WARNING)
			st.eventos.fim = addEvent(function(idx)
				if estado[idx].ativa then
					avisar(idx, "[Boss] A sala esta fechando.")
					fecharSala(idx)
				end
			end, TEMPO_BAU, i)
			break
		end
	end
	return true
end
morte:register()

-- Boss do dia: um dos bosses, sorteado a cada dia (muda a meia-noite, igual a Criatura do dia).
-- No bau dele: FOC em dobro, itens sorteados duas vezes e uma segunda chance de equipamento.
function helblazerBossDoDia()
	return helblazerSorteio(helblazerDia() + 13, #HELBLAZER_BOSSES)
end

-- Bau de recompensa
local function montarRecompensa(b, dobro)
	local bolsa = Game.createItem(BOLSA, 1)
	if not bolsa then
		return nil
	end
	bolsa:setAttribute(ITEM_ATTRIBUTE_NAME, "bolsa de recompensa")
	bolsa:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Recompensa por derrotar o " .. b.nome .. ".")
	local r = b.recompensa
	local texto = {}
	local itens = r.itens
	if dobro then
		itens = {}
		for _, it in ipairs(r.itens) do
			itens[#itens + 1] = it
			itens[#itens + 1] = it
		end
	end
	for _, it in ipairs(itens) do
		local tipo = ItemType(it[1])
		if tipo and tipo:getId() ~= 0 and math.random(100) <= it[4] then
			local qtd = math.random(it[2], it[3])
			if tipo:isStackable() then
				bolsa:addItem(tipo:getId(), qtd)
			else
				for _ = 1, qtd do
					bolsa:addItem(tipo:getId(), 1)
				end
			end
			texto[#texto + 1] = string.format("%d %s", qtd, qtd > 1 and tipo:getPluralName() or tipo:getName())
		end
	end
	for _ = 1, dobro and 2 or 1 do
	if math.random(100) <= r.chanceEquipamento then
		local tipo = ItemType(r.equipamentos[math.random(#r.equipamentos)])
		if tipo and tipo:getId() ~= 0 then
			local equip = bolsa:addItem(tipo:getId(), 1)
			if equip and helblazerAplicarRaridade then
				local raridade = math.random(100) <= r.chanceLendario and "Lendario" or "Epico"
				helblazerAplicarRaridade(equip, raridade)
				texto[#texto + 1] = equip:getName()
			end
		end
	end
	end
	return bolsa, texto
end

local bau = Action()
function bau.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local i = item:getActionId() - AID_BAU
	local b, st = HELBLAZER_BOSSES[i], estado[i]
	if not b or not st then
		return true
	end
	local guid = player:getGuid()
	if not st.participantes[guid] then
		player:sendCancelMessage("Este bau e so de quem enfrentou o boss.")
		return true
	end
	if st.pegou[guid] then
		player:sendCancelMessage("Voce ja pegou a sua recompensa.")
		return true
	end
	local doDia = helblazerBossDoDia() == i
	local bolsa, texto = montarRecompensa(b, doDia)
	if not bolsa then
		return true
	end
	if player:addItemEx(bolsa) ~= RETURNVALUE_NOERROR then
		bolsa:remove()
		player:sendCancelMessage("Sem espaco ou capacidade para a recompensa. Libere e abra o bau de novo.")
		return true
	end
	st.pegou[guid] = true
	local foc = b.recompensa.foc * (doDia and 2 or 1)
	if foc > 0 then
		Loja.addCoins(player:getAccountId(), foc)
		texto[#texto + 1] = foc .. " FOC" .. (doDia and " (Boss do dia: recompensa em dobro)" or "")
	end
	player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Boss] Sua recompensa: " .. table.concat(texto, ", ") .. ".")
	return true
end
for i = 1, #HELBLAZER_BOSSES do
	bau:aid(AID_BAU + i)
end
bau:register()

-- Quem deslogou dentro de uma sala volta para a saida
local login = CreatureEvent("FolgaOtBossesLogin")
function login.onLogin(player)
	for i, b in ipairs(HELBLAZER_BOSSES) do
		if dentro(b, player:getPosition()) then
			local st = estado[i]
			if not (st and st.ativa and st.participantes[player:getGuid()]) then
				player:teleportTo(b.saida)
			end
		end
	end
	return true
end
login:register()

local cmd = TalkAction("!bosses")
function cmd.onSay(player, words, param)
	local linhas = {"Bosses do FolgaOt", ""}
	for i, b in ipairs(HELBLAZER_BOSSES) do
		local espera = player:getStorageValue(STORAGE_ESPERA + i) - os.time()
		linhas[#linhas + 1] = string.format("%s - %s%s%s", b.nome, b.cidade, b.vip and " (VIP)" or "", helblazerBossDoDia() == i and "  << BOSS DO DIA: recompensa em dobro" or "")
		linhas[#linhas + 1] = string.format("  Portal %s. Level %d+, ate %d jogadores, %d min para matar.", b.vip and ("perto de " .. b.cidade .. " (VIP)") or ("ao lado do templo de " .. b.cidade), b.levelMin, b.maxJogadores, b.tempoLimiteMin)
		linhas[#linhas + 1] = "  " .. (espera > 0 and ("Voce pode enfrentar de novo em " .. textoTempo(espera) .. ".") or "Voce ja pode enfrentar.")
		linhas[#linhas + 1] = "  " .. (estado[i] and estado[i].ativa and "Sala ocupada agora." or "Sala livre.")
		linhas[#linhas + 1] = ""
	end
	linhas[#linhas + 1] = "Em grupo: o lider pisa no portal e leva quem estiver perto."
	linhas[#linhas + 1] = "Ao matar, cada um abre o bau uma vez: FOC, itens e chance de equipamento Epico ou Lendario."
	player:showTextDialog(BAU, table.concat(linhas, "\n"))
	return false
end
cmd:register()
