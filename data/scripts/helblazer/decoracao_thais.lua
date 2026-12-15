--[[
	FolgaOt - Thais decorada para a inauguracao do servidor.
	Os enfeites sao criados quando o servidor liga (nada e gravado no mapa) e saem com DECORACAO.ativa = false
	ou com /decoracao off (GM). Ficam so em pisos livres: nao bloqueiam passagem, nao entram em casas nem em escadas,
	e os jogadores nao conseguem move-los nem pega-los.
	  - varais de bandeirinhas coloridas e estandartes reais por cima das ruas e pracas (so onde e ceu aberto);
	  - serpentinas, fitas de papel e fogos espalhados pelo chao (ruas, templo, depot e lojas);
	  - baloes, lampioes e festoes pendurados nas paredes viradas para as ruas.
]]

DECORACAO = {
	ativa = true,
	de = Position(32292, 32162, 7),
	ate = Position(32432, 32290, 7),
	aid = 46990, -- marca dos enfeites (bloqueia mover)
	-- varais (por cima, nao bloqueiam): horizontais em linhas, verticais em colunas
	varalH = {44442, 44443},
	varalV = {44444, 44445},
	estandarteH = {44446, 44447},
	linhaVaral = 6,      -- um varal colorido a cada 6 linhas
	linhaEstandarte = 12, -- estandartes reais a cada 12 linhas (deslocados)
	colunaVaral = 10,    -- varal vertical a cada 10 colunas
	chao = {33914, 33918, 44496, 33902, 33905, 44495, 44491},
	chaoPorMil = 55,     -- 5,5% dos pisos livres com algo no chao
	parede = {6575, 6577, 34025, 34026, 34027, 34028},
	paredePorMil = 300,  -- 30% das paredes viradas para a rua
}
local D = DECORACAO

local function sorte(x, y, n)
	-- numero fixo por piso (0 a 999): a cidade fica igual a cada vez que o servidor liga
	return (x * 92821 + y * 68917 + n * 7919) % 1000
end

local function aberto(x, y)
	for z = 0, 6 do
		if Tile(Position(x, y, z)) then
			return false
		end
	end
	return true
end

local function livre(tile)
	if not tile or not tile:getGround() or tile:getHouse() then
		return false
	end
	if tile:hasFlag(TILESTATE_BLOCKSOLID) or tile:hasFlag(TILESTATE_FLOORCHANGE) or tile:hasFlag(TILESTATE_TELEPORT) then
		return false
	end
	return tile:getDownItemCount() == 0
end

local function criar(id, pos)
	local it = Game.createItem(id, 1, pos)
	if it then
		it:setActionId(D.aid)
	end
	return it
end

function folgaotDecorar()
	local n = {varais = 0, chao = 0, parede = 0}
	for x = D.de.x, D.ate.x do
		for y = D.de.y, D.ate.y do
			local pos = Position(x, y, D.de.z)
			local tile = Tile(pos)
			if livre(tile) then
				local ceu = aberto(x, y)
				local feito = false
				if ceu and y % D.linhaVaral == 0 then
					criar(D.varalH[(x % #D.varalH) + 1], pos)
					n.varais, feito = n.varais + 1, true
				elseif ceu and y % D.linhaEstandarte == 9 then
					criar(D.estandarteH[(math.floor(x / 4) % #D.estandarteH) + 1], pos)
					n.varais, feito = n.varais + 1, true
				elseif ceu and x % D.colunaVaral == 5 then
					criar(D.varalV[(y % #D.varalV) + 1], pos)
					n.varais, feito = n.varais + 1, true
				end
				if not feito and sorte(x, y, 1) < D.chaoPorMil then
					criar(D.chao[(sorte(x, y, 2) % #D.chao) + 1], pos)
					n.chao = n.chao + 1
				end
			elseif tile and tile:hasFlag(TILESTATE_SUPPORTS_HANGABLE) and not tile:getHouse() then
				-- parede de pendurar com a rua na frente (ao sul ou a leste)
				local sul, leste = Tile(Position(x, y + 1, D.de.z)), Tile(Position(x + 1, y, D.de.z))
				if (livre(sul) or livre(leste)) and sorte(x, y, 3) < D.paredePorMil then
					criar(D.parede[(sorte(x, y, 4) % #D.parede) + 1], pos)
					n.parede = n.parede + 1
				end
			end
		end
	end
	return n
end

function folgaotTirarDecoracao()
	local t = 0
	for x = D.de.x, D.ate.x do
		for y = D.de.y, D.ate.y do
			local tile = Tile(Position(x, y, D.de.z))
			if tile then
				for _, it in ipairs(tile:getItems() or {}) do
					if it:getActionId() == D.aid then
						it:remove()
						t = t + 1
					end
				end
			end
		end
	end
	return t
end

local inicio = GlobalEvent("FolgaOtDecoracaoThais")
function inicio.onStartup()
	if D.ativa then
		local n = folgaotDecorar()
		print(string.format(">> [Decoracao] Thais em festa: %d varais e estandartes, %d enfeites no chao, %d nas paredes", n.varais, n.chao, n.parede))
	end
	return true
end
inicio:register()

-- ninguem move nem pega os enfeites
local mover = EventCallback
mover.onMoveItem = function(player, item, count, fromPosition, toPosition, fromCylinder, toCylinder)
	if item:getActionId() == D.aid then
		player:sendCancelMessage("Este enfeite faz parte da decoracao da cidade.")
		return false
	end
	return true
end
mover:register()

local cmd = TalkAction("/decoracao")
function cmd.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	param = param:lower()
	if param == "off" then
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Decoracao] %d enfeites tirados.", folgaotTirarDecoracao()))
	elseif param == "on" then
		folgaotTirarDecoracao()
		local n = folgaotDecorar()
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, string.format("[Decoracao] Thais decorada: %d varais, %d no chao, %d nas paredes.", n.varais, n.chao, n.parede))
	else
		player:sendTextMessage(MESSAGE_STATUS_CONSOLE_BLUE, "Use /decoracao on ou /decoracao off")
	end
	return false
end
cmd:separator(" ")
cmd:register()
