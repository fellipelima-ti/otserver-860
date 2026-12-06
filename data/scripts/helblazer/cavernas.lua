--[[
	FolgaOt - portais das hunts VIP (espalhados em volta de Rhyves)

	Cada portal tem o action id 47901 a 47906 (criados por tools/criar_folgaria.py).
	Para abrir uma hunt, edite data/lib/core/helblazer_cavernas.lua.
	Enquanto o destino for nil, o portal avisa "em breve" e devolve o jogador.
]]

-- a lista das hunts fica em data/lib/core/helblazer_cavernas.lua

local AID = 47900

-- entra na hunt n (portal ou bueiro). recusar(texto): o que fazer quando nao pode entrar
-- semEfeito: escada (sem fumaca nem brilho de teleporte, como uma escada de verdade)
local function entrar(player, n, recusar, semEfeito)
	local c = FOLGARIA_CAVERNAS[n]
	if not c or not c.destino then
		recusar(string.format("[Hunt] %s: em breve! Novos monstros estao chegando.", c and c.nome or ("Hunt " .. n)))
		return
	end
	if helblazerEhVip and not helblazerEhVip(player) and not player:getGroup():getAccess() then
		recusar(string.format("[VIP] %s e uma hunt VIP. Compre VIP com FolgaCoins: !vip", c.nome))
		return
	end
	if player:getLevel() < c.level and not player:getGroup():getAccess() then
		recusar(string.format("[Hunt] %s: precisa de level %d.", c.nome, c.level))
		return
	end
	if not semEfeito then
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
	end
	player:teleportTo(c.destino)
	if not semEfeito then
		c.destino:sendMagicEffect(CONST_ME_TELEPORT)
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Hunt] Bem-vindo a " .. c.nome .. ".")
end

local portal = MoveEvent()
portal:type("stepin")
function portal.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	local n = item:getActionId() - AID
	local b = FOLGARIA_BUEIROS and FOLGARIA_BUEIROS[n]
	local escada = b and b.tipo == "escada"
	entrar(player, n, function(texto)
		player:teleportTo(fromPosition, true)
		if not escada then
			fromPosition:sendMagicEffect(CONST_ME_POFF)
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
	end, escada)
	return true
end
for i = 1, #FOLGARIA_CAVERNAS do
	portal:aid(AID + i)
end
portal:register()

-- entradas por bueiro ou escada (FOLGARIA_BUEIROS em data/lib/core/helblazer_cavernas.lua)
--   bueiro: pisar ou usar leva para a hunt; volta com corda ou exani tera num rope spot perto da chegada
--   escada: descer a escada leva para a hunt; volta subindo uma escada perto da chegada
-- As escadas funcionam porque nao ha piso no andar de destino: o jogador fica em cima da escada e o
-- script dela leva para a hunt (ou de volta).
local BUEIRO = 430
local ESCADA_DESCE = 4834 -- escada de pedra (descer)
local ESCADA_SOBE = 1394 -- escada de pedra de caverna (subir)
local ROPE_SPOT = 384
local PLACA = 1438 -- street sign (de pe, da para ler de longe)
local AID_VOLTA = 47950 -- + numero da hunt: escada de volta

local function tipoDe(b)
	return b.tipo or "bueiro"
end

-- objetos que ja estao no mapa e se usa clicando (pisar nao leva)
local OBJETO = {tumulo = true, bau = true, trono = true}
local AID_BAU_VOLTA = 48600 -- + numero da hunt: bau de saida dentro da hunt (faixa livre; 47990+ e dos baus de quest)

-- bueiro (usar ou pisar) e tumulo (so usar): action id AID + n (bueiro) ou AID_TUMULO + n (tumulo, para pisar
-- nao levar)
local AID_TUMULO = 47970
local usarEntrada = Action()
function usarEntrada.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local p, b = player:getPosition(), item:getPosition()
	if p.z ~= b.z or math.abs(p.x - b.x) > 1 or math.abs(p.y - b.y) > 1 then
		player:sendCancelMessage("Chegue mais perto.")
		return true
	end
	local aid = item:getActionId()
	local n = aid >= AID_TUMULO and aid - AID_TUMULO or aid - AID
	entrar(player, n, function(texto)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, texto)
	end)
	return true
end
local temUsar = false
for i, b in pairs(FOLGARIA_BUEIROS or {}) do
	if tipoDe(b) == "bueiro" then
		usarEntrada:aid(AID + i)
		temUsar = true
	elseif OBJETO[tipoDe(b)] then
		usarEntrada:aid(AID_TUMULO + i)
		temUsar = true
	end
end
if temUsar then
	usarEntrada:register()
end

-- escada de volta: leva para o lado da entrada
local escadaVolta = MoveEvent()
escadaVolta:type("stepin")
function escadaVolta.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	local b = FOLGARIA_BUEIROS and FOLGARIA_BUEIROS[item:getActionId() - AID_VOLTA]
	if not player or not b or not b.volta then
		return true
	end
	player:teleportTo(b.volta)
	return true
end
local temEscada = false
for i, b in pairs(FOLGARIA_BUEIROS or {}) do
	if tipoDe(b) == "escada" then
		escadaVolta:aid(AID_VOLTA + i)
		temEscada = true
	end
end
if temEscada then
	escadaVolta:register()
end

-- bau de saida (dentro da hunt): clicar volta para o lado do bau de entrada
local bauSaida = Action()
function bauSaida.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local p, q = player:getPosition(), item:getPosition()
	if p.z ~= q.z or math.abs(p.x - q.x) > 1 or math.abs(p.y - q.y) > 1 then
		player:sendCancelMessage("Chegue mais perto.")
		return true
	end
	local b = FOLGARIA_BUEIROS and FOLGARIA_BUEIROS[item:getActionId() - AID_BAU_VOLTA]
	if b and b.volta then
		p:sendMagicEffect(CONST_ME_POFF)
		player:teleportTo(b.volta)
		b.volta:sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end
local temBau = false
for i, b in pairs(FOLGARIA_BUEIROS or {}) do
	if tipoDe(b) == "bau" then
		bauSaida:aid(AID_BAU_VOLTA + i)
		temBau = true
	end
end
if temBau then
	bauSaida:register()
end

-- ninguem empurra nem leva os objetos de entrada/saida das hunts (o bau de entrada se move no Tibia)
local travados = {}
for i in pairs(FOLGARIA_CAVERNAS) do
	for _, base in ipairs({AID, AID_TUMULO, AID_VOLTA, AID_BAU_VOLTA}) do
		travados[base + i] = true
	end
end
local naoMover = EventCallback
naoMover.onMoveItem = function(player, item, count, fromPosition, toPosition, fromCylinder, toCylinder)
	if travados[item:getActionId()] and not player:getGroup():getAccess() then
		player:sendCancelMessage(RETURNVALUE_NOTMOVEABLE)
		return false
	end
	return true
end
naoMover:register()

local bueiros = GlobalEvent("FolgaOtBueirosHunts")
function bueiros.onStartup()
	for _, pos in ipairs(FOLGARIA_REMOVER_PORTAIS or {}) do
		local tl = Tile(pos)
		local velho = tl and tl:getItemById(1387)
		if velho then
			velho:remove()
		end
	end
	for i, b in pairs(FOLGARIA_BUEIROS or {}) do
		local c = FOLGARIA_CAVERNAS[i]
		local escada = tipoDe(b) == "escada"
		-- tira o portal antigo
		local t = b.portalAntigo and Tile(b.portalAntigo)
		local velho = t and t:getItemById(1387)
		if velho then
			velho:remove()
		end
		-- poe o bueiro ou a escada (o tumulo ja esta no mapa)
		local tile = Tile(b.pos)
		if tile and OBJETO[tipoDe(b)] then
			for _, pos in ipairs({b.pos, b.pos2}) do
				local tl = Tile(pos)
				local obj = tl and tl:getItemById(b.item or 1406)
				if obj then
					-- objetos soltos em cima (flores) pegariam o clique no lugar do objeto
					for _, it in ipairs(tl:getItems() or {}) do
						if it:getId() ~= obj:getId() and it:getType():isMovable() then
							it:remove()
						end
					end
					obj:setActionId(AID_TUMULO + i)
					if c then
						local txt = ({
							bau = "Este bau esconde uma passagem... (clique para entrar: %s, hunt VIP, level %d+).",
							trono = "Quem se senta neste trono desce para outro lugar... (clique para entrar: %s, hunt VIP, level %d+).",
						})[tipoDe(b)] or "Algo range embaixo deste tumulo... (clique para descer: %s, hunt VIP, level %d+)."
						obj:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format(txt, c.nome, c.level))
					end
				else
					print(">> [Hunts] objeto de entrada da hunt " .. i .. " nao encontrado em " .. pos.x .. "," .. pos.y .. "," .. pos.z)
				end
			end
		elseif tile and tipoDe(b) == "portal" then
			local portal = tile:getItemById(1387) or Game.createItem(1387, 1, b.pos)
			if portal then
				portal:setActionId(AID + i)
				if c then
					portal:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("Portal VIP para %s (level %d+).", c.nome, c.level))
				end
			end
		elseif tile then
			local id = escada and (b.escadaDesce or ESCADA_DESCE) or BUEIRO
			local entrada = tile:getItemById(id) or Game.createItem(id, 1, b.pos)
			if entrada then
				entrada:setActionId(AID + i)
				if c then
					entrada:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("%s para %s (hunt VIP, level %d+).",
						escada and "Escada" or "Bueiro", c.nome, c.level))
				end
			end
		end
		-- placa indicando a entrada
		local tp = b.placa and Tile(b.placa)
		if tp and c then
			local placa = tp:getItemById(PLACA) or Game.createItem(PLACA, 1, b.placa)
			if placa then
				local entradaTxt = ({escada = "pela escada", tumulo = "clicando no tumulo", bau = "clicando no bau", trono = "clicando no trono",
					portal = "pelo portal"})[tipoDe(b)] or "pelo bueiro"
				placa:setAttribute(ITEM_ATTRIBUTE_TEXT, string.format("Hunt %d: %s\nLevel %d+ (VIP)\n\nEntrada %s %s.\nPara voltar: %s.",
					i, c.nome, c.level, entradaTxt, b.direcao or "aqui perto",
					escada and "suba a escada perto da chegada" or (b.voltaPortal and "entre no portal perto da chegada")
						or (tipoDe(b) == "bau" and "clique no bau perto da chegada") or "corda ou exani tera no ponto marcado, perto da chegada"))
			end
		end
		-- volta: o portal de volta da hunt (ao lado da chegada) vira um rope spot (bueiro) ou uma escada de subir
		if c and c.destino and b.volta and not b.voltaManual then
			for dx = -6, 6 do
				for dy = -6, 6 do
					local p2 = Position(c.destino.x + dx, c.destino.y + dy, c.destino.z)
					local t2 = Tile(p2)
					local tp2 = t2 and t2:getItemById(1387)
					if tp2 and b.voltaPortal then
						if tp2.setDestination then
							tp2:setDestination(b.volta)
							tp2:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Portal de volta para Rhyves.")
						end
					elseif tp2 then
						tp2:remove()
						if tipoDe(b) == "bau" then
							local saida = Game.createItem(b.itemVolta or b.item or 1753, 1, p2)
							if saida then
								saida:setActionId(AID_BAU_VOLTA + i)
								saida:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Clique para voltar a Rhyves.")
							end
						elseif escada then
							local sobe = Game.createItem(b.escadaSobe or ESCADA_SOBE, 1, p2)
							if sobe then
								sobe:setActionId(AID_VOLTA + i)
								sobe:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Suba para voltar a Rhyves.")
							end
						else
							local chao = t2:getGround()
							if chao then
								chao:transform(ROPE_SPOT)
								chao:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Use uma corda ou exani tera para voltar a Rhyves.")
							end
							FOLGARIA_SAIDAS_CORDA[p2.x .. "," .. p2.y .. "," .. p2.z] = b.volta
						end
					end
				end
			end
		end
	end
	return true
end
bueiros:register()

-- ao ligar: a descricao de cada portal diz a hunt e o level (no look)
local descricao = GlobalEvent("FolgaOtPortaisHunts")
function descricao.onStartup()
	for i, pos in pairs(FOLGARIA_PORTAIS_POS) do
		local tile = Tile(pos)
		local item = tile and tile:getItemById(1387)
		local c = FOLGARIA_CAVERNAS[i]
		if item and c then
			item:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, string.format("Portal VIP para %s (level %d+).", c.nome, c.level))
		end
	end
	return true
end
descricao:register()
