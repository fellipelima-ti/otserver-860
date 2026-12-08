--[[
	FolgaOt - quest "A Cripta dos Lendarios" (premio: os sets lendarios, lendarios.lua)

	Uma jornada longa, em 6 alas (estilo Inquisition / Pits of Inferno), feita em grupo:
	  A entrada e um portal no templo de Rhyves (cidade VIP): level 600+. Leva ao Saguao (!cripta mostra o progresso). La ficam 10 tapetes vermelhos e 6 alavancas, uma por ala.
	  Com CRIPTA.minJogadores jogadores level 600+ nos tapetes, puxar a alavanca de uma ala leva o grupo para ela,
	  se todos ja venceram as alas anteriores (o progresso fica salvo em cada jogador, como na Inquisition).
	  Uma ala por grupo de cada vez; tempo maximo CRIPTA.minutosAla minutos por ala.

	Cada ala tem tema, monstros fortes (hunt), uma mecanica e um chefe:
	  1. Catacumbas Esquecidas  - quatro selos: um guardiao em cada sala; mortos os quatro, aparece o chefe.
	  2. Salao das Engrenagens   - oito alavancas numeradas, em ordem, em ate CRIPTA.minutosAlavancas minutos.
	  3. Sala dos Tronos         - cinco tronos: pisar no tapete do trono chama o guardiao dele; morto, o trono e purificado.
	  4. Ponte do Abismo         - quatro jogadores nas quatro placas ao mesmo tempo por CRIPTA.segundosPlacas segundos.
	  5. Forja Arcana            - seis cristais destruidos com no maximo CRIPTA.janelaCristais segundos de diferenca.
	  6. Camara do Lendario      - O Lendario Esquecido: a 75/50/25% fica invulneravel e chama quatro fragmentos
	                               que precisam morrer quase juntos (CRIPTA.janelaFragmentos segundos).
	Vencer o chefe de uma ala libera a seguinte para quem estiver dentro. Vencer a ultima da CRIPTA.fragmentos
	Fragmentos Lendarios (troca: !lendario), recomeca a jornada pela ala 1 e comeca a espera de CRIPTA.esperaDias dias.
	GM: /cripta (estado), /cripta parar <ala>, /cripta ala <n> <nome> (poe o progresso de um jogador).
]]

CRIPTA = {
	minJogadores = 10,
	level = 600,
	esperaDias = 3,
	minutosAla = 45,
	minutosAlavancas = 4,
	segundosPlacas = 10,
	janelaCristais = 15,
	janelaFragmentos = 10,
	fragmentos = 3,
	stProgresso = 48477, -- ultima ala vencida na jornada atual
	stEspera = 48478,
	stFragmentos = 48479,
}
local C = CRIPTA
local PAREDE_H, PAREDE_V, CANTO, PILAR, TAPETE, TELEPORTE, ALAVANCA, TRONO = 1049, 1050, 1051, 1515, 1798, 1387, 1945, 1646
local AID_ALA = 48600 -- 48601..48606: alavancas do saguao (uma por ala)
local AID_ENGRENAGEM = 48610 -- 48611..48618: alavancas da ala 2

local SAGUAO = {de = {x = 1500, y = 2000}, ate = {x = 1530, y = 2040}, z = 7}
local tapetes = {}
for i = 0, 9 do
	tapetes[#tapetes + 1] = Position(1510 + i, 2030, 7)
end
local chegadaSaguao = Position(1515, 2034, 7)
local ENTRADA_RHYVES = Position(164, 386, 6) -- portal no templo de Rhyves
local TEMPLO_RHYVES = Position(159, 387, 6)
local AID_PORTAL = 48620

-- as alas: area, piso, monstros da hunt e o chefe
local ALAS = {
	{nome = "Catacumbas Esquecidas", de = {x = 1540, y = 1985}, ate = {x = 1600, y = 2035}, z = 7, piso = 407, mecanica = "selos",
		monstros = {"Cloak of Terror", "Many Faces", "Courage Leech"}, chefe = "Carcereiro Lendario"},
	{nome = "Salao das Engrenagens", de = {x = 1610, y = 1985}, ate = {x = 1670, y = 2035}, z = 7, piso = 406, mecanica = "alavancas",
		monstros = {"Falcon Knight", "Falcon Paladin", "Brachiodemon"}, chefe = "Mestre das Engrenagens"},
	{nome = "Sala dos Tronos", de = {x = 1680, y = 1985}, ate = {x = 1740, y = 2035}, z = 7, piso = 9024, mecanica = "tronos",
		monstros = {"True Midnight Asura", "True Dawnfire Asura", "Feral Sphinx"}, chefe = "Rei Corrompido"},
	{nome = "Ponte do Abismo", de = {x = 1540, y = 1985}, ate = {x = 1600, y = 2035}, z = 8, piso = 4405, mecanica = "placas",
		monstros = {"Infernal Demon", "Infernal Phantom", "Guzzlemaw"}, chefe = "Senhor do Abismo"},
	{nome = "Forja Arcana", de = {x = 1610, y = 1985}, ate = {x = 1670, y = 2035}, z = 8, piso = 406, mecanica = "cristais",
		monstros = {"Turbulent Elemental", "Choking Fear", "Retching Horror"}, chefe = "Arquimago Arcano"},
	{nome = "Camara do Lendario", de = {x = 1680, y = 1985}, ate = {x = 1740, y = 2035}, z = 8, piso = 407, mecanica = "final",
		monstros = {"Frazzlemaw", "Cobra Assassin"}, chefe = "O Lendario Esquecido"},
}

local function meio(a)
	return Position(math.floor((a.de.x + a.ate.x) / 2), math.floor((a.de.y + a.ate.y) / 2), a.z)
end
local function chegada(a)
	return Position(meio(a).x, a.ate.y - 2, a.z)
end
local function rel(a, dx, dy)
	return Position(a.de.x + dx, a.de.y + dy, a.z)
end
local function dentroDe(pos, a)
	return pos.z == a.z and pos.x >= a.de.x and pos.x <= a.ate.x and pos.y >= a.de.y and pos.y <= a.ate.y
end
local function alaDe(pos)
	for i, a in ipairs(ALAS) do
		if dentroDe(pos, a) then return i end
	end
	return nil
end

-- posicoes das mecanicas (relativas a cada ala)
local SALAS_SELOS = {{2, 2}, {46, 2}, {2, 34}, {46, 34}} -- canto superior esquerdo de cada sala 12x12
local ENGRENAGENS = {{3, 3}, {57, 46}, {30, 3}, {3, 46}, {57, 3}, {3, 25}, {57, 25}, {30, 46}}
local TRONOS = {{8, 8}, {52, 8}, {30, 20}, {8, 40}, {52, 40}}
local PLACAS = {{6, 6}, {54, 6}, {6, 44}, {54, 44}}
local CRISTAIS = {{15, 10}, {45, 10}, {10, 25}, {50, 25}, {15, 40}, {45, 40}}
local CANTOS_FINAL = {{8, 8}, {52, 8}, {8, 42}, {52, 42}}

-- ------------------------------------------------------------------ construcao
local function construirSala(a, piso, pz)
	for x = a.de.x, a.ate.x do
		for y = a.de.y, a.ate.y do
			local pos = Position(x, y, a.z)
			local tile = Game.createTile(pos)
			if tile and not tile:getGround() then
				Game.createItem(piso, 1, pos)
				local h = y == a.de.y or y == a.ate.y
				local v = x == a.de.x or x == a.ate.x
				if h or v then
					Game.createItem(h and v and CANTO or (h and PAREDE_H or PAREDE_V), 1, pos)
				end
			end
			tile = Tile(pos)
			if tile and pz then
				tile:setFlag(TILESTATE_PROTECTIONZONE)
			end
		end
	end
end

local function salinha(a, dx, dy, tam, portaSul)
	for x = dx, dx + tam do
		for _, y in ipairs({dy, dy + tam}) do
			local porta = (portaSul and y == dy + tam or not portaSul and y == dy) and math.abs(x - (dx + tam / 2)) <= 1
			if not porta then Game.createItem(PAREDE_H, 1, rel(a, x, y)) end
		end
	end
	for y = dy + 1, dy + tam - 1 do
		for _, x in ipairs({dx, dx + tam}) do
			Game.createItem(PAREDE_V, 1, rel(a, x, y))
		end
	end
end

local function descrever(item, texto)
	if item then item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, texto) end
	return item
end

local function construir()
	construirSala(SAGUAO, 407, true)
	for _, p in ipairs(tapetes) do
		Game.createItem(TAPETE, 1, p)
	end
	for i, a in ipairs(ALAS) do
		local alav = Game.createItem(ALAVANCA, 1, Position(1503 + i * 4, 2010, 7))
		if alav then
			alav:setActionId(AID_ALA + i)
			descrever(alav, string.format("Ala %d: %s. %d jogadores level %d+ (quem puxa e o resto nos tapetes vermelhos); todos precisam ter vencido as alas anteriores.",
				i, a.nome, C.minJogadores, C.level))
		end
	end
	local tp = Game.createItem(TELEPORTE, 1, Position(1515, 2038, 7))
	if tp then
		Teleport(tp.uid):setDestination(TEMPLO_RHYVES)
		descrever(tp, "Volta para o templo de Rhyves.")
	end
	-- portal de entrada no templo de Rhyves
	local t = Tile(ENTRADA_RHYVES)
	local portal = t and (t:getItemById(TELEPORTE) or Game.createItem(TELEPORTE, 1, ENTRADA_RHYVES))
	if portal then
		portal:setActionId(AID_PORTAL)
		descrever(portal, string.format("Portal da Cripta dos Lendarios (level %d+). Uma jornada de 6 alas para grupos de %d herois.", C.level, C.minJogadores))
	end
	for _, a in ipairs(ALAS) do
		construirSala(a, a.piso)
		-- pilares espalhados (sem tapar as mecanicas)
		for x = 6, 54, 8 do
			for y = 6, 44, 7 do
				if (x + y) % 3 == 0 then
					Game.createItem(PILAR, 1, rel(a, x, y))
				end
			end
		end
	end
	-- ala 1: quatro salas de selos
	for i, s in ipairs(SALAS_SELOS) do
		salinha(ALAS[1], s[1], s[2], 12, i <= 2)
	end
	-- ala 2: oito alavancas numeradas
	for i, p in ipairs(ENGRENAGENS) do
		local pos = rel(ALAS[2], p[1], p[2])
		for _, it in ipairs(Tile(pos):getItems() or {}) do it:remove() end
		local alav = Game.createItem(ALAVANCA, 1, pos)
		if alav then
			alav:setActionId(AID_ENGRENAGEM + i)
			descrever(alav, string.format("Engrenagem %d de 8.", i))
		end
	end
	-- ala 3: cinco tronos com tapete na frente
	for _, p in ipairs(TRONOS) do
		local pos = rel(ALAS[3], p[1], p[2])
		for _, it in ipairs(Tile(pos):getItems() or {}) do it:remove() end
		descrever(Game.createItem(TRONO, 1, pos), "Um trono corrompido. Pise no tapete na frente dele.")
		Game.createItem(TAPETE, 1, Position(pos.x, pos.y + 1, pos.z))
	end
	-- ala 4: quatro placas
	for _, p in ipairs(PLACAS) do
		local pos = rel(ALAS[4], p[1], p[2])
		for _, it in ipairs(Tile(pos):getItems() or {}) do it:remove() end
		Game.createItem(TAPETE, 1, pos)
	end
end

-- luz para o grupo dentro das alas (as do andar de baixo sao escuras)
local luz = Condition(CONDITION_LIGHT)
luz:setParameter(CONDITION_PARAM_SUBID, 8641)
luz:setParameter(CONDITION_PARAM_LIGHT_LEVEL, 8)
luz:setParameter(CONDITION_PARAM_LIGHT_COLOR, 215)
luz:setParameter(CONDITION_PARAM_TICKS, 50 * 60 * 1000)

-- ------------------------------------------------------------------ estado das alas
local alas = {} -- [i] = {grupo = {[guid]=true}, inicio, etapa, ...}

local function avisar(i, texto, tipo)
	local e = alas[i]
	if not e then return end
	for guid in pairs(e.grupo) do
		local p = Player(guid)
		if p then p:sendTextMessage(tipo or MESSAGE_EVENT_ADVANCE, string.format("[Cripta - %s] %s", ALAS[i].nome, texto)) end
	end
end

local function criar(nome, pos, evento, i)
	local m = Game.createMonster(nome, pos, true, true)
	if m then
		if evento then m:registerEvent(evento) end
		if i then m:setStorageValue(1, i) end
	end
	return m
end

local function limpar(i)
	local a = ALAS[i]
	for x = a.de.x, a.ate.x do
		for y = a.de.y, a.ate.y do
			local t = Tile(Position(x, y, a.z))
			if t then
				for _, c in ipairs(t:getCreatures() or {}) do
					if c:isMonster() then
						c:remove()
					elseif c:isPlayer() then
						c:teleportTo(chegadaSaguao)
						c:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
					end
				end
				for _, it in ipairs(t:getItems() or {}) do
					if it:getId() == TELEPORTE then it:remove() end
					if it:getId() == 1946 then it:transform(1945) end
				end
			end
		end
	end
end

function folgaotEncerrarAla(i, motivo)
	if not alas[i] then return end
	if motivo then avisar(i, motivo, MESSAGE_STATUS_WARNING) end
	alas[i] = nil
	limpar(i)
end

local function hunt(i)
	local e = alas[i]
	if not e then return end
	local a = ALAS[i]
	local vivos = 0
	for x = a.de.x, a.ate.x, 4 do
		for y = a.de.y, a.ate.y, 4 do
			local t = Tile(Position(x, y, a.z))
			for _, c in ipairs(t and t:getCreatures() or {}) do
				if c:isMonster() then vivos = vivos + 1 end
			end
		end
	end
	for _ = vivos + 1, 18 do
		local pos = rel(a, math.random(3, 57), math.random(3, 47))
		criar(a.monstros[math.random(#a.monstros)], pos)
	end
	addEvent(hunt, 60000, i)
end

local function soltarChefe(i)
	local e = alas[i]
	if not e or e.chefe then return end
	e.chefe = true
	local m = criar(ALAS[i].chefe, meio(ALAS[i]), "FolgaOtCriptaChefeAla", i)
	if ALAS[i].mecanica == "final" and m then
		m:registerEvent("FolgaOtCriptaFinalDano")
		e.limiares = {75, 50, 25}
	end
	avisar(i, string.format("%s apareceu no centro da ala!", ALAS[i].chefe), MESSAGE_STATUS_WARNING)
end

-- inicio de cada mecanica
local INICIAR = {}
INICIAR.selos = function(i)
	local e = alas[i]
	e.selos = 0
	local nomes = {"Guardiao Lendario das Chamas", "Guardiao Lendario do Gelo", "Guardiao Lendario da Terra", "Guardiao Lendario do Trovao"}
	for k, s in ipairs(SALAS_SELOS) do
		criar(nomes[k], rel(ALAS[i], s[1] + 6, s[2] + 6), "FolgaOtCriptaSelo", i)
	end
	avisar(i, "Quatro selos guardam esta ala: derrotem o guardiao de cada sala para chamar o Carcereiro.")
end
INICIAR.alavancas = function(i)
	alas[i].engrenagem = 0
	avisar(i, string.format("Puxem as oito engrenagens em ordem (olhe cada alavanca: 'Engrenagem N de 8') em ate %d minutos, contando da primeira.", C.minutosAlavancas))
end
INICIAR.tronos = function(i)
	alas[i].tronos = {}
	alas[i].purificados = 0
	avisar(i, "Cinco tronos corrompidos: pisem no tapete na frente de cada trono e derrotem o guardiao que aparece.")
end
INICIAR.placas = function(i)
	alas[i].placasSeg = 0
	avisar(i, string.format("A ponte so se firma com quatro herois nas quatro placas (tapetes nos cantos) ao mesmo tempo, por %d segundos.", C.segundosPlacas))
end
INICIAR.cristais = function(i)
	local e = alas[i]
	e.cristais = {}
	e.mortosCristal = {}
	for k, p in ipairs(CRISTAIS) do
		local m = criar("Cristal Arcano", rel(ALAS[i], p[1], p[2]), "FolgaOtCriptaCristal", i)
		if m then e.cristais[m:getId()] = k end
	end
	avisar(i, string.format("Seis cristais alimentam a forja: destruam os seis com no maximo %d segundos de diferenca entre o primeiro e o ultimo.", C.janelaCristais))
end
INICIAR.final = function(i)
	avisar(i, "A Camara do Lendario. Ele ja sabe que voces chegaram...")
	addEvent(soltarChefe, 5000, i)
end

-- ------------------------------------------------------------------ eventos de morte
local function alaDoMonstro(c)
	local v = c:getStorageValue(1)
	return v and v > 0 and v or alaDe(c:getPosition())
end

local selo = CreatureEvent("FolgaOtCriptaSelo")
function selo.onDeath(creature)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if e and e.selos then
		e.selos = e.selos + 1
		avisar(i, string.format("Selo %d de 4 quebrado (%s).", e.selos, creature:getName()))
		if e.selos >= 4 then soltarChefe(i) end
	end
	return true
end
selo:register()

local tronoGuarda = CreatureEvent("FolgaOtCriptaTrono")
function tronoGuarda.onDeath(creature)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if e and e.tronos then
		for k, id in pairs(e.tronos) do
			if id == creature:getId() then
				e.tronos[k] = true
				e.purificados = e.purificados + 1
				local p = rel(ALAS[i], TRONOS[k][1], TRONOS[k][2])
				p:sendMagicEffect(CONST_ME_HOLYAREA)
				avisar(i, string.format("Trono %d purificado (%d de 5).", k, e.purificados))
				if e.purificados >= 5 then soltarChefe(i) end
			end
		end
	end
	return true
end
tronoGuarda:register()

local cristal = CreatureEvent("FolgaOtCriptaCristal")
function cristal.onDeath(creature)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if not e or not e.cristais then return true end
	local k = e.cristais[creature:getId()]
	if not k then return true end
	e.cristais[creature:getId()] = nil
	e.mortosCristal[#e.mortosCristal + 1] = k
	if #e.mortosCristal == 1 then
		local id = e.id
		addEvent(function()
			local e2 = alas[i]
			if e2 and e2.id == id and #e2.mortosCristal < #CRISTAIS and not e2.chefe then
				avisar(i, "Os cristais nao cairam juntos: os destruidos se refizeram!", MESSAGE_STATUS_WARNING)
				for _, kk in ipairs(e2.mortosCristal) do
					local m = criar("Cristal Arcano", rel(ALAS[i], CRISTAIS[kk][1], CRISTAIS[kk][2]), "FolgaOtCriptaCristal", i)
					if m then e2.cristais[m:getId()] = kk end
				end
				e2.mortosCristal = {}
			end
		end, C.janelaCristais * 1000)
	end
	if #e.mortosCristal >= #CRISTAIS then
		avisar(i, "Os seis cristais cairam juntos: a forja se apagou!")
		soltarChefe(i)
	end
	return true
end
cristal:register()

local fragmento = CreatureEvent("FolgaOtCriptaFragmento")
function fragmento.onDeath(creature)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if not e or not e.fragmentos then return true end
	local k = e.fragmentos[creature:getId()]
	if not k then return true end
	e.fragmentos[creature:getId()] = nil
	e.mortosFrag[#e.mortosFrag + 1] = k
	if #e.mortosFrag == 1 then
		local id = e.id
		addEvent(function()
			local e2 = alas[i]
			if e2 and e2.id == id and e2.invulneravel and #e2.mortosFrag < 4 then
				avisar(i, "Os fragmentos nao morreram juntos: os mortos renasceram!", MESSAGE_STATUS_WARNING)
				for _, kk in ipairs(e2.mortosFrag) do
					local m = criar("Fragmento do Lendario", rel(ALAS[i], CANTOS_FINAL[kk][1], CANTOS_FINAL[kk][2]), "FolgaOtCriptaFragmento", i)
					if m then e2.fragmentos[m:getId()] = kk end
				end
				e2.mortosFrag = {}
			end
		end, C.janelaFragmentos * 1000)
	end
	if #e.mortosFrag >= 4 then
		e.invulneravel = false
		avisar(i, "Os quatro fragmentos cairam juntos: O Lendario Esquecido pode ser ferido de novo!")
	end
	return true
end
fragmento:register()

local finalDano = CreatureEvent("FolgaOtCriptaFinalDano")
function finalDano.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType, origin)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if not e or primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	if e.invulneravel then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	if e.limiares and #e.limiares > 0 then
		local vida = creature:getHealth() - math.abs(primaryDamage) - math.abs(secondaryDamage)
		if vida * 100 / creature:getMaxHealth() <= e.limiares[1] then
			table.remove(e.limiares, 1)
			e.invulneravel = true
			e.fragmentos = {}
			e.mortosFrag = {}
			for k, p in ipairs(CANTOS_FINAL) do
				local m = criar("Fragmento do Lendario", rel(ALAS[i], p[1], p[2]), "FolgaOtCriptaFragmento", i)
				if m then e.fragmentos[m:getId()] = k end
			end
			avisar(i, string.format("O Lendario Esquecido ficou invulneravel! Matem os quatro fragmentos com no maximo %d segundos de diferenca.", C.janelaFragmentos), MESSAGE_STATUS_WARNING)
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
finalDano:register()

local chefeAla = CreatureEvent("FolgaOtCriptaChefeAla")
function chefeAla.onDeath(creature)
	local i = alaDoMonstro(creature)
	local e = i and alas[i]
	if not e then return true end
	local nomes = {}
	for guid in pairs(e.grupo) do
		local p = Player(guid)
		if p and dentroDe(p:getPosition(), ALAS[i]) then
			nomes[#nomes + 1] = p:getName()
			if i < #ALAS then
				if math.max(0, p:getStorageValue(C.stProgresso)) < i then
					p:setStorageValue(C.stProgresso, i)
				end
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Cripta] %s vencida! A ala %d (%s) esta liberada para voce.", ALAS[i].nome, i + 1, ALAS[i + 1].nome))
			else
				local tem = math.max(0, p:getStorageValue(C.stFragmentos)) + C.fragmentos
				p:setStorageValue(C.stFragmentos, tem)
				p:setStorageValue(C.stProgresso, 0)
				p:setStorageValue(C.stEspera, os.time() + C.esperaDias * 86400)
				p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Cripta] Voce venceu A Cripta dos Lendarios! +%d Fragmentos Lendarios (agora tem %d). Troque pelo seu set: !lendario", C.fragmentos, tem))
				p:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
			end
		end
	end
	if i == #ALAS then
		Game.broadcastMessage(string.format("[Cripta] %s derrotaram O Lendario Esquecido e venceram A Cripta dos Lendarios!", table.concat(nomes, ", ")), MESSAGE_STATUS_WARNING)
		if folgaotAvisoDiscord then
			folgaotAvisoDiscord(":crown: **A Cripta dos Lendarios** foi vencida por " .. table.concat(nomes, ", ") .. "!")
		end
		db.asyncQuery(string.format("INSERT INTO `folgaot_cripta` (`quando`, `jogadores`) VALUES (%d, %s)", os.time(), db.escapeString(table.concat(nomes, ", "))))
	else
		Game.broadcastMessage(string.format("[Cripta] Um grupo venceu a ala %d da Cripta dos Lendarios: %s.", i, ALAS[i].nome), MESSAGE_STATUS_WARNING)
	end
	local tp = Game.createItem(TELEPORTE, 1, meio(ALAS[i]))
	if tp then
		Teleport(tp.uid):setDestination(chegadaSaguao)
		descrever(tp, "Volta para o Saguao da Cripta.")
	end
	local id = e.id
	e.vencida = true
	addEvent(function()
		if alas[i] and alas[i].id == id then folgaotEncerrarAla(i, "A ala se fechou.") end
	end, 3 * 60 * 1000)
	return true
end
chefeAla:register()

-- ------------------------------------------------------------------ alavancas
local entrada = Action()
function entrada.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local i = item:getActionId() - AID_ALA
	local a = ALAS[i]
	if not a then return true end
	if alas[i] then
		player:sendCancelMessage(string.format("Outro grupo esta na ala %d (%s). Espere terminar.", i, a.nome))
		return true
	end
	-- o grupo: quem esta nos tapetes vermelhos e quem puxou a alavanca
	local grupo = {player}
	for _, p in ipairs(tapetes) do
		local c = Tile(p) and Tile(p):getTopCreature()
		if c and c:isPlayer() and c:getId() ~= player:getId() then grupo[#grupo + 1] = c end
	end
	if #grupo < C.minJogadores then
		player:sendCancelMessage(string.format("Sao precisos %d jogadores: quem puxa a alavanca e o resto nos tapetes vermelhos (agora: %d).", C.minJogadores, #grupo))
		return true
	end
	for _, c in ipairs(grupo) do
		if c:getLevel() < C.level then
			player:sendCancelMessage(string.format("%s precisa de level %d.", c:getName(), C.level))
			return true
		end
		local volta = c:getStorageValue(C.stEspera)
		if i == 1 and volta > os.time() then
			player:sendCancelMessage(string.format("%s so pode comecar outra jornada em %d hora(s).", c:getName(), math.ceil((volta - os.time()) / 3600)))
			return true
		end
		if math.max(0, c:getStorageValue(C.stProgresso)) < i - 1 then
			player:sendCancelMessage(string.format("%s ainda nao venceu a ala %d (%s).", c:getName(), i - 1, ALAS[i - 1].nome))
			return true
		end
	end
	alas[i] = {id = os.time() + i, grupo = {}, inicio = os.time()}
	local nomes = {}
	local ch = chegada(a)
	for k, c in ipairs(grupo) do
		alas[i].grupo[c:getGuid()] = true
		nomes[#nomes + 1] = c:getName()
		c:teleportTo(Position(ch.x - 4 + (k - 1) % 9, ch.y - math.floor((k - 1) / 9), a.z))
		c:addCondition(luz)
		c:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	end
	item:transform(1946)
	addEvent(function() local t = Tile(toPosition) local x = t and t:getItemById(1946) if x then x:transform(1945) end end, 3000)
	Game.broadcastMessage(string.format("[Cripta] %d herois entraram na ala %d da Cripta dos Lendarios (%s).", #grupo, i, a.nome), MESSAGE_STATUS_WARNING)
	INICIAR[a.mecanica](i)
	hunt(i)
	local id = alas[i].id
	addEvent(function()
		if alas[i] and alas[i].id == id and not alas[i].vencida then
			folgaotEncerrarAla(i, string.format("O tempo acabou (%d minutos): a cripta expulsou o grupo.", C.minutosAla))
		end
	end, C.minutosAla * 60 * 1000)
	return true
end
for i = 1, #ALAS do
	entrada:aid(AID_ALA + i)
end
entrada:register()

local engrenagem = Action()
function engrenagem.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local i = alaDe(toPosition)
	local e = i and alas[i]
	if not e or e.engrenagem == nil or e.chefe then
		player:sendCancelMessage("A engrenagem esta travada.")
		return true
	end
	if item:getId() ~= 1945 then return true end
	local n = item:getActionId() - AID_ENGRENAGEM
	local function resetar()
		for _, p in ipairs(ENGRENAGENS) do
			local t = Tile(rel(ALAS[i], p[1], p[2]))
			local x = t and t:getItemById(1946)
			if x then x:transform(1945) end
		end
		e.engrenagem = 0
	end
	if n ~= e.engrenagem + 1 then
		avisar(i, string.format("%s puxou a engrenagem %d fora de ordem! Todas voltaram.", player:getName(), n), MESSAGE_STATUS_WARNING)
		resetar()
		return true
	end
	if n == 1 then
		local id = e.id
		e.rodada = (e.rodada or 0) + 1
		local rodada = e.rodada
		addEvent(function()
			local e2 = alas[i]
			if e2 and e2.id == id and e2.rodada == rodada and e2.engrenagem < 8 and not e2.chefe then
				avisar(i, "O tempo das engrenagens acabou! Recomecem pela 1.", MESSAGE_STATUS_WARNING)
				resetar()
			end
		end, C.minutosAlavancas * 60 * 1000)
	end
	item:transform(1946)
	e.engrenagem = n
	avisar(i, string.format("Engrenagem %d de 8 (%s).", n, player:getName()))
	if n == 8 then soltarChefe(i) end
	return true
end
for i = 1, #ENGRENAGENS do
	engrenagem:aid(AID_ENGRENAGEM + i)
end
engrenagem:register()

-- ------------------------------------------------------------------ vigia: tronos, placas e alas vazias
local vigia = GlobalEvent("FolgaOtCripta")
function vigia.onThink(interval)
	for i, e in pairs(alas) do
		local a = ALAS[i]
		local dentro = 0
		for guid in pairs(e.grupo) do
			local p = Player(guid)
			if p and dentroDe(p:getPosition(), a) then dentro = dentro + 1 end
		end
		if dentro == 0 and os.time() - e.inicio > 20 then
			folgaotEncerrarAla(i)
		elseif a.mecanica == "tronos" and e.tronos and not e.chefe then
			for k, p in ipairs(TRONOS) do
				if e.tronos[k] == nil then
					local t = Tile(rel(a, p[1], p[2] + 1))
					local c = t and t:getTopCreature()
					if c and c:isPlayer() then
						local m = criar("Guardiao do Trono", rel(a, p[1] + 1, p[2] + 2), "FolgaOtCriptaTrono", i)
						if m then
							e.tronos[k] = m:getId()
							avisar(i, string.format("%s despertou o guardiao do trono %d!", c:getName(), k))
						end
					end
				end
			end
		elseif a.mecanica == "placas" and e.placasSeg and not e.chefe then
			local cheias = 0
			for _, p in ipairs(PLACAS) do
				local t = Tile(rel(a, p[1], p[2]))
				local c = t and t:getTopCreature()
				if c and c:isPlayer() then cheias = cheias + 1 end
			end
			if cheias == #PLACAS then
				e.placasSeg = e.placasSeg + 2
				avisar(i, string.format("A ponte esta se firmando... %d/%d s", e.placasSeg, C.segundosPlacas), MESSAGE_STATUS_CONSOLE_BLUE)
				if e.placasSeg >= C.segundosPlacas then
					avisar(i, "A ponte se firmou!")
					soltarChefe(i)
				end
			elseif e.placasSeg > 0 then
				e.placasSeg = 0
				avisar(i, "Alguem saiu da placa: a ponte balancou e voltou ao comeco.", MESSAGE_STATUS_WARNING)
			end
		end
	end
	return true
end
vigia:interval(2000)
vigia:register()

local portalEntrada = MoveEvent()
portalEntrada:type("stepin")
function portalEntrada.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if player:getLevel() < C.level then
		player:teleportTo(fromPosition, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Cripta] O portal da Cripta dos Lendarios so aceita herois level %d+.", C.level))
		position:sendMagicEffect(CONST_ME_POFF)
		return true
	end
	local prog = math.max(0, player:getStorageValue(C.stProgresso))
	player:teleportTo(chegadaSaguao)
	chegadaSaguao:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Cripta] Saguao da Cripta dos Lendarios. Voce venceu %d de %d alas. Juntem %d herois nos tapetes vermelhos e puxem a alavanca da proxima ala. !cripta mostra tudo.",
		prog, #ALAS, C.minJogadores))
	return true
end
portalEntrada:aid(AID_PORTAL)
portalEntrada:register()

local login = CreatureEvent("FolgaOtCriptaLogin")
function login.onLogin(player)
	local i = alaDe(player:getPosition())
	if i and (not alas[i] or not alas[i].grupo[player:getGuid()]) then
		player:teleportTo(chegadaSaguao)
	end
	return true
end
login:register()

-- ------------------------------------------------------------------ comandos
local cmd = TalkAction("!cripta")
function cmd.onSay(player, words, param)
	local prog = math.max(0, player:getStorageValue(C.stProgresso))
	local volta = player:getStorageValue(C.stEspera)
	do
		local linhas = {"A Cripta dos Lendarios", "", string.format("Seu progresso: %d de %d alas.", prog, #ALAS)}
		for i, a in ipairs(ALAS) do
			linhas[#linhas + 1] = string.format("  %s Ala %d: %s (chefe: %s)", i <= prog and "[ok]" or (i == prog + 1 and "[->]" or "[  ]"), i, a.nome, a.chefe)
		end
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = string.format("Grupo de %d jogadores level %d+. Vencer a ultima ala da %d Fragmentos Lendarios (!lendario)", C.minJogadores, C.level, C.fragmentos)
		linhas[#linhas + 1] = string.format("e recomeca a jornada; uma jornada nova so depois de %d dias.", C.esperaDias)
		if volta > os.time() then
			linhas[#linhas + 1] = string.format("Voce pode comecar outra jornada em %d hora(s).", math.ceil((volta - os.time()) / 3600))
		end
		player:showTextDialog(1950, table.concat(linhas, "\n"))
		return false
	end
end
cmd:separator(" ")
cmd:register()

local lend = TalkAction("!lendario")
function lend.onSay(player, words, param)
	local chave, set = folgaotSetDaVocacao(player)
	if not set then
		player:sendCancelMessage("Sua vocacao nao tem set lendario.")
		return false
	end
	local frag = math.max(0, player:getStorageValue(C.stFragmentos))
	local acao, peca = param:lower():match("^%s*(%S*)%s*(%S*)")
	if acao == "trocar" then
		for _, p in ipairs(set.pecas) do
			if p.slot == peca then
				if frag < p.custo then
					player:sendCancelMessage(string.format("Precisa de %d Fragmentos Lendarios (voce tem %d).", p.custo, frag))
					return false
				end
				local item = Game.createItem(p.id, 1)
				if not item or player:addItemEx(item) ~= RETURNVALUE_NOERROR then
					if item then item:remove() end
					player:sendCancelMessage("Voce nao tem espaco ou capacidade para a peca.")
					return false
				end
				player:setStorageValue(C.stFragmentos, frag - p.custo)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Lendario] Voce recebeu %s! Restam %d Fragmentos Lendarios.", ItemType(p.id):getName(), frag - p.custo))
				player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
				Game.broadcastMessage(string.format("[Lendario] %s forjou %s!", player:getName(), ItemType(p.id):getName()), MESSAGE_STATUS_WARNING)
				return false
			end
		end
		player:sendCancelMessage("Peca nao encontrada no seu set. Veja: !lendario")
		return false
	end
	local linhas = {set.nome .. " (level " .. LENDARIOS.level .. "+)", string.format("Fragmentos Lendarios: %d", frag), ""}
	for _, p in ipairs(set.pecas) do
		linhas[#linhas + 1] = string.format("  %-9s %s - %d fragmentos", p.slot, ItemType(p.id):getName(), p.custo)
	end
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = "Trocar: !lendario trocar <peca> (ex.: !lendario trocar elmo)."
	linhas[#linhas + 1] = string.format("Set completo (elmo, armadura, pernas e botas): +%d%% de vida e mana.", LENDARIOS.bonusVida)
	linhas[#linhas + 1] = string.format("Fragmentos: %d por jornada completa na Cripta dos Lendarios (!cripta).", C.fragmentos)
	player:showTextDialog(1950, table.concat(linhas, "\n"))
	return false
end
lend:separator(" ")
lend:register()

local gm = TalkAction("/cripta")
function gm.onSay(player, words, param)
	if not player:getGroup():getAccess() then return true end
	local partes = {}
	for p in param:gmatch("%S+") do partes[#partes + 1] = p end
	if partes[1] == "parar" then
		local i = tonumber(partes[2])
		if i then folgaotEncerrarAla(i, "Um GM encerrou a ala.") else for k in pairs(alas) do folgaotEncerrarAla(k, "Um GM encerrou a ala.") end end
	elseif partes[1] == "ala" then
		local n = tonumber(partes[2]) or 0
		local alvo = Player(table.concat(partes, " ", 3))
		if alvo then
			alvo:setStorageValue(C.stProgresso, n)
			alvo:setStorageValue(C.stEspera, 0)
			player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Cripta] %s agora tem %d ala(s) vencida(s).", alvo:getName(), n))
		end
	else
		local t = {}
		for i, e in pairs(alas) do t[#t + 1] = string.format("ala %d (%s) ha %d min", i, ALAS[i].nome, math.floor((os.time() - e.inicio) / 60)) end
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Cripta] " .. (#t > 0 and table.concat(t, "; ") or "nenhuma ala ocupada"))
	end
	return false
end
gm:separator(" ")
gm:register()

local iniciar = GlobalEvent("FolgaOtCriptaConstruir")
function iniciar.onStartup()
	construir()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_cripta` (`id` int NOT NULL AUTO_INCREMENT, `quando` int NOT NULL,
		`jogadores` varchar(500) NOT NULL, PRIMARY KEY (`id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
	return true
end
iniciar:register()
