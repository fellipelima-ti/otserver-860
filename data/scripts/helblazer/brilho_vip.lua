--[[
	FolgaOt - brilho VIP: o servidor manda ao OTClient FolgaOt (opcode 213) os nomes de quem esta online com VIP;
	o cliente desenha uma aura dourada em volta deles (cliente/mods/folgaot_montarias). A lista vai ao entrar no jogo
	e sempre que muda (alguem entra, sai, compra VIP ou o VIP acaba).
]]

local OPCODE = 213
local ultima = nil

local function listaVips()
	local nomes = {}
	for _, p in ipairs(Game.getPlayers()) do
		if helblazerEhVip and helblazerEhVip(p) and not p:getGroup():getAccess() then
			nomes[#nomes + 1] = p:getName()
		end
	end
	table.sort(nomes)
	return table.concat(nomes, ";")
end

local function enviarTodos(lista)
	for _, p in ipairs(Game.getPlayers()) do
		p:sendExtendedOpcode(OPCODE, lista)
	end
end

local function atualizar(forcar)
	local lista = listaVips()
	if forcar or lista ~= ultima then
		ultima = lista
		enviarTodos(lista)
	end
end

local tempo = GlobalEvent("FolgaOtBrilhoVip")
function tempo.onThink(interval)
	atualizar(false)
	return true
end
tempo:interval(5000)
tempo:register()

local login = CreatureEvent("FolgaOtBrilhoVipLogin")
function login.onLogin(player)
	addEvent(function(cid)
		local p = Player(cid)
		if p then
			ultima = listaVips()
			p:sendExtendedOpcode(OPCODE, ultima)
			enviarTodos(ultima)
		end
	end, 1500, player:getId())
	return true
end
login:register()
