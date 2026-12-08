--[[
	FolgaOt - bencaos por comando
	  !bless          compra as 5 bencaos que faltam (paga do inventario e do banco)
	  !bless ver      mostra as bencaos que voce tem e o preco
	  !bless twist    compra a Twist of Fate (protege as bencaos quando morre para player)
	Preco de cada bencao: 2.000 gp ate o level 30, +200 por level, no maximo 20.000 (level 120+), como no Tibia.
	VIP tem 20% de desconto. Ao entrar sem bencao, o jogo avisa.
]]

BENCAOS = {
	nomes = {"The Spiritual Shielding", "The Embrace of Tibia", "The Fire of the Suns", "The Spark of the Phoenix", "The Wisdom of Solitude"},
	descontoVip = 20, -- %
	twist = 6,
}

local function precoUma(player)
	local preco = math.min(20000, 2000 + math.max(0, player:getLevel() - 30) * 200)
	if helblazerEhVip and helblazerEhVip(player) then
		preco = math.floor(preco * (100 - BENCAOS.descontoVip) / 100)
	end
	return preco
end

local function faltando(player)
	local lista = {}
	for i = 1, #BENCAOS.nomes do
		if not player:hasBlessing(i) then
			lista[#lista + 1] = i
		end
	end
	return lista
end

local function cobrar(player, valor)
	return player:removeTotalMoney(valor)
end

local function fmt(n)
	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (s:gsub("^%.", ""))
end

local cmd = TalkAction("!bless")
function cmd.onSay(player, words, param)
	local acao = param:lower():gsub("^%s+", ""):gsub("%s+$", "")
	local preco = precoUma(player)
	local vip = helblazerEhVip and helblazerEhVip(player)

	if acao == "ver" then
		local linhas = {"Suas bencaos:"}
		for i, nome in ipairs(BENCAOS.nomes) do
			linhas[#linhas + 1] = string.format("  %s %s", player:hasBlessing(i) and "[sim]" or "[nao]", nome)
		end
		linhas[#linhas + 1] = string.format("  %s Twist of Fate", player:hasBlessing(BENCAOS.twist) and "[sim]" or "[nao]")
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = string.format("Preco de cada bencao para voce: %s gp%s.", fmt(preco), vip and " (com 20% de desconto VIP)" or "")
		linhas[#linhas + 1] = "Com as 5 bencaos voce perde bem menos experiencia e nao perde itens ao morrer."
		linhas[#linhas + 1] = "Comprar: !bless (as que faltam) e !bless twist."
		player:showTextDialog(1950, table.concat(linhas, "\n"))
		return false
	end

	if acao == "twist" then
		if player:hasBlessing(BENCAOS.twist) then
			player:sendCancelMessage("Voce ja tem a Twist of Fate.")
			return false
		end
		if not cobrar(player, preco) then
			player:sendCancelMessage(string.format("Voce precisa de %s gp (inventario + banco) para a Twist of Fate.", fmt(preco)))
			return false
		end
		player:addBlessing(BENCAOS.twist)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bencaos] Voce recebeu a Twist of Fate por %s gp.", fmt(preco)))
		player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		return false
	end

	local falta = faltando(player)
	if #falta == 0 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Bencaos] Voce ja tem as 5 bencaos. Veja com !bless ver.")
		return false
	end
	local total = preco * #falta
	if not cobrar(player, total) then
		player:sendCancelMessage(string.format("Voce precisa de %s gp (inventario + banco) para as %d bencaos que faltam.", fmt(total), #falta))
		return false
	end
	for _, i in ipairs(falta) do
		player:addBlessing(i)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Bencaos] Voce recebeu %d bencao(oes) por %s gp%s. Agora tem as 5!",
		#falta, fmt(total), vip and " (desconto VIP)" or ""))
	player:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	return false
end
cmd:separator(" ")
cmd:register()

local login = CreatureEvent("FolgaOtBencaosLogin")
function login.onLogin(player)
	if player:getLevel() >= 30 and #faltando(player) == #BENCAOS.nomes then
		addEvent(function(cid)
			local p = Player(cid)
			if p then
				p:sendTextMessage(MESSAGE_STATUS_WARNING, string.format("[Bencaos] Voce esta sem bencaos! Se morrer perde mais experiencia e itens. Compre todas com !bless (%s gp).",
					fmt(precoUma(p) * #BENCAOS.nomes)))
			end
		end, 5000, player:getId())
	end
	return true
end
login:register()
