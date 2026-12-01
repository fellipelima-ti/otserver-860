--[[
	FolgaOt - Montarias (compradas com FolgaCoins - FOC)

	!montarias                 mostra as suas montarias e como comprar
	!montarias loja [pagina]   lista as montarias a venda
	!montaria comprar <nome>   compra uma montaria com FOC (ex.: !montaria comprar war bear)
	!montar                    monta / desmonta (no OTClient tambem da para usar Ctrl+R)
	/montaria Nome, Montaria   (grupo God) da uma montaria de presente

	As montarias so APARECEM no OTClient com o mod folgaot e o pacote de sprites estendido.
	A lista fica em data/XML/mounts.xml. Precos abaixo.
]]

local PRECO_PADRAO = 50  -- FOC por montaria
local PRECOS = {         -- precos especiais (nome em minusculas)
	["war horse"] = 30, ["donkey"] = 20, ["rented horse"] = 15, ["rented horse 2"] = 15, ["rented horse 3"] = 15,
	["midnight panther"] = 80, ["draptor"] = 80, ["shadow draptor"] = 120, ["crystal wolf"] = 100,
	["blazebringer"] = 100, ["titanica"] = 120, ["ironblight"] = 100, ["magma crawler"] = 100,
}
local POR_PAGINA = 30

function helblazerPrecoMontariaPadrao(m)
	return PRECOS[m.name:lower()] or PRECO_PADRAO
end

-- preco atual: o mudado pelo GM (/preco), se houver
function helblazerPrecoMontaria(m)
	local padrao = helblazerPrecoMontariaPadrao(m)
	return folgaotPreco and folgaotPreco(m.name, padrao) or padrao
end
local preco = helblazerPrecoMontaria

local function acharMontaria(nome)
	nome = nome:lower():gsub("^%s+", ""):gsub("%s+$", "")
	for _, m in ipairs(Game.getMounts()) do
		if m.name:lower() == nome then
			return m
		end
	end
	return nil
end

local montarias = TalkAction("!montarias")

function montarias.onSay(player, words, param)
	local args = param:lower():gsub("^%s+", "")
	if args:sub(1, 4) == "loja" then
		local pagina = math.max(1, tonumber(args:match("%d+")) or 1)
		local todas = Game.getMounts()
		local linhas = {string.format("Montarias a venda (pagina %d de %d). Compre com: !montaria comprar <nome>", pagina, math.ceil(#todas / POR_PAGINA)), ""}
		for i = (pagina - 1) * POR_PAGINA + 1, math.min(#todas, pagina * POR_PAGINA) do
			local m = todas[i]
			linhas[#linhas + 1] = string.format("%s - %d FOC%s", m.name, preco(m), player:hasMount(m.id) and " (sua)" or "")
		end
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = string.format("Proxima pagina: !montarias loja %d", pagina + 1)
		player:showTextDialog(2160, table.concat(linhas, "\n"))
		return false
	end

	local minhas = {}
	for _, m in ipairs(Game.getMounts()) do
		if player:hasMount(m.id) then
			minhas[#minhas + 1] = m.name
		end
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format(
		"Suas montarias (%d): %s. Voce tem %d FOC. Veja as montarias a venda com !montarias loja. Para montar: !montar (ou Ctrl+R no OTClient).",
		#minhas, #minhas > 0 and table.concat(minhas, ", ") or "nenhuma", Loja.getCoins(player:getAccountId())))
	return false
end

montarias:separator(" ")
montarias:register()

local montaria = TalkAction("!montaria")

function montaria.onSay(player, words, param)
	local nome = param:match("^%s*[Cc]omprar%s+(.+)$")
	if not nome then
		player:sendCancelMessage("Use: !montaria comprar <nome>. Veja a lista com !montarias loja.")
		return false
	end
	local m = acharMontaria(nome)
	if not m then
		player:sendCancelMessage("Montaria nao encontrada. Veja os nomes com !montarias loja.")
		return false
	end
	if player:hasMount(m.id) then
		player:sendCancelMessage("Voce ja tem essa montaria.")
		return false
	end
	local custo = preco(m)
	if not Loja.removeCoins(player:getAccountId(), custo) then
		player:sendCancelMessage(string.format("Voce precisa de %d FOC (tem %d).", custo, Loja.getCoins(player:getAccountId())))
		return false
	end
	player:addMount(m.id)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(
		"Voce comprou a montaria %s por %d FOC! Escolha-a na janela de roupa (Set Outfit) e monte com !montar ou Ctrl+R.", m.name, custo))
	return false
end

montaria:separator(" ")
montaria:register()

local montar = TalkAction("!montar")

function montar.onSay(player, words, param)
	player:toggleMount(not player:isMounted())
	return false
end

montar:register()

local darMontaria = TalkAction("/montaria")

function darMontaria.onSay(player, words, param)
	if player:getGroup():getId() < 6 then
		return true
	end
	local nome, mNome = param:match("^%s*(.-)%s*,%s*(.-)%s*$")
	local alvo = nome and Player(nome)
	local m = mNome and acharMontaria(mNome)
	if not alvo or not m then
		player:sendCancelMessage("Use: /montaria Nome do jogador (online), Nome da montaria")
		return false
	end
	alvo:addMount(m.id)
	alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce ganhou a montaria " .. m.name .. "!")
	player:sendTextMessage(MESSAGE_INFO_DESCR, alvo:getName() .. " ganhou a montaria " .. m.name .. ".")
	return false
end

darMontaria:separator(" ")
darMontaria:register()
