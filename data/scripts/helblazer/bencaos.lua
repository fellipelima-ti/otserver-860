--[[
	FolgaOt - bencaos como no Tibia
	  Cada bencao e comprada no NPC dela (Norf, Kawill/Pydar, Edala, Humphrey, Eremo). Todas de uma vez so com o
	  Henricus (Thais), para quem terminou a quest The Inquisition (VIP com 20% de desconto).
	  !bless / !bless ver   mostra as bencaos que voce tem e onde comprar cada uma
	  !bless twist          compra a Twist of Fate (protege as bencaos quando morre para player)
	Preco de cada bencao: 2.000 gp ate o level 30, +200 por level, no maximo 20.000 (level 120+), como no Tibia.
	VIP tem 20% de desconto. Ao entrar sem bencao, o jogo avisa.
]]

BENCAOS = {
	nomes = {"The Wisdom of Solitude", "The Spark of the Phoenix", "The Fire of the Suns", "The Spiritual Shielding", "The Embrace of Tibia"}, -- numeracao dos NPCs
	descontoVip = 20, -- %
	twist = 6,
	ondeComprar = {"Eremo (Cormaya)", "Kawill (Kazordoon) ou Pydar (Kazordoon)", "Edala (Ab'Dendriel)", "Norf (Thais)", "Humphrey (Thais/Venore)"},
}

local function precoUma(player)
	return folgaotPrecoBencao and folgaotPrecoBencao(player) or math.min(20000, 2000 + math.max(0, player:getLevel() - 30) * 200)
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

	if false and acao == "ver" then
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

	-- como no Tibia: as 5 de uma vez so no Henricus (Thais), depois da The Inquisition; cada uma no NPC dela
	local linhas = {"Suas bencaos:"}
	for i, nome in ipairs(BENCAOS.nomes) do
		linhas[#linhas + 1] = string.format("  %s %s - %s", player:hasBlessing(i) and "[sim]" or "[nao]", nome, BENCAOS.ondeComprar[i])
	end
	linhas[#linhas + 1] = string.format("  %s Twist of Fate - !bless twist", player:hasBlessing(BENCAOS.twist) and "[sim]" or "[nao]")
	linhas[#linhas + 1] = ""
	linhas[#linhas + 1] = string.format("Preco de cada bencao para voce: %s gp (diga 'hi' e o nome da bencao ao NPC).", fmt(precoUma(player)))
	linhas[#linhas + 1] = "Todas de uma vez: Henricus, em Thais (diga 'blessing'), so para quem terminou a quest The Inquisition."
	linhas[#linhas + 1] = "VIP tem 20% de desconto no Henricus."
	player:showTextDialog(1950, table.concat(linhas, "\n"))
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
				p:sendTextMessage(MESSAGE_STATUS_WARNING, string.format("[Bencaos] Voce esta sem bencaos! Se morrer perde mais experiencia e itens. Compre nos NPCs de bencao (veja !bless).",
					fmt(precoUma(p) * #BENCAOS.nomes)))
			end
		end, 5000, player:getId())
	end
	return true
end
login:register()
