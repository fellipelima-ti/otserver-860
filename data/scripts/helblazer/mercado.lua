--[[
	FolgaOt - Mercado (marketplace) no depot

	Perto de um depot (armario a 1 sqm), o jogador abre o Mercado: no OTClient FolgaOt pelo botao "Mercado"
	(janela do mod cliente/mods/folgaot_mercado, opcode 203) ou dizendo !mercado (abre a janela, ou mostra a ajuda
	em outro cliente).
	As ofertas sao as mesmas da loja de jogador (tabela player_shop_items, data/lib/core/helblazer_loja.lua):
	o que a pessoa poe a venda no Mercado aparece tambem na "Loja de Fulano" dela, e vice-versa.
	  - Comprar: procura qualquer item a venda de todos os jogadores (loja aberta ou nao). Gold sai da mochila
	    e do banco; coins da conta. O vendedor recebe no banco (gold) ou na conta (coins), menos a taxa da loja.
	  - Vender: escolhe um item da mochila, quantidade e preco (gold ou coins). Mesmo limite e regras da loja.
	  - Minhas ofertas: ver e retirar (o item volta para a mochila).
	Comandos para outros clientes: !mercado buscar <item>, !mercado comprar <numero> [quantidade].
]]

local OPCODE = 203
local LOCKERS = {[2589] = true, [2590] = true, [2591] = true, [2592] = true}
local POR_PAGINA = 40
local comJanela = {}

local function pertoDoDepot(player)
	local p = player:getPosition()
	for dx = -1, 1 do
		for dy = -1, 1 do
			local tile = Tile(Position(p.x + dx, p.y + dy, p.z))
			if tile then
				for _, item in ipairs(tile:getItems() or {}) do
					if LOCKERS[item:getId()] then
						return true
					end
				end
			end
		end
	end
	return false
end

local function enviar(player, acao, dados)
	player:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados or {}}))
end

local function avisar(player, texto, erro)
	if comJanela[player:getId()] then
		enviar(player, "msg", {texto = texto, erro = erro and true or false})
	end
	if erro then
		player:sendCancelMessage(texto)
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Mercado] " .. texto)
	end
end

local function saldo(player)
	return {gold = player:getMoney() + player:getBankBalance(), coins = Loja.getCoins(player:getAccountId())}
end

local function linhaOferta(id, itemid, subtype, count, price, currency, vendedor)
	local it = ItemType(itemid)
	return {id = id, item = it:getClientId(), nome = it:getName(), qtd = count, preco = price,
		moeda = currency == LOJA_COINS and "coins" or "gold", vendedor = vendedor, sub = subtype}
end

-- todas as ofertas (de todos os jogadores), filtradas pelo nome do item
local function buscar(texto, pagina, deJogador)
	local onde = deJogador and (" WHERE `i`.`player_id` = " .. deJogador) or ""
	local r = db.storeQuery("SELECT `i`.`id`, `i`.`itemid`, `i`.`subtype`, `i`.`count`, `i`.`price`, `i`.`currency`, `p`.`name` FROM `player_shop_items` `i` INNER JOIN `players` `p` ON `p`.`id` = `i`.`player_id`" .. onde .. " ORDER BY `i`.`id` DESC LIMIT 5000")
	local todas = {}
	texto = (texto or ""):lower()
	if r then
		repeat
			local o = linhaOferta(result.getNumber(r, "id"), result.getNumber(r, "itemid"), result.getNumber(r, "subtype"),
				result.getNumber(r, "count"), result.getNumber(r, "price"), result.getNumber(r, "currency"), result.getString(r, "name"))
			if texto == "" or o.nome:lower():find(texto, 1, true) then
				todas[#todas + 1] = o
			end
		until not result.next(r)
		result.free(r)
	end
	table.sort(todas, function(a, b)
		if a.nome ~= b.nome then
			return a.nome < b.nome
		end
		return a.preco < b.preco
	end)
	pagina = math.max(1, tonumber(pagina) or 1)
	local lista = {}
	for i = (pagina - 1) * POR_PAGINA + 1, math.min(#todas, pagina * POR_PAGINA) do
		lista[#lista + 1] = todas[i]
	end
	return lista, #todas, pagina
end

local function oferta(id)
	local r = db.storeQuery("SELECT `i`.*, `p`.`name`, `p`.`account_id` FROM `player_shop_items` `i` INNER JOIN `players` `p` ON `p`.`id` = `i`.`player_id` WHERE `i`.`id` = " .. tonumber(id))
	if not r then
		return nil
	end
	local o = {id = result.getNumber(r, "id"), itemid = result.getNumber(r, "itemid"), subtype = result.getNumber(r, "subtype"),
		count = result.getNumber(r, "count"), price = result.getNumber(r, "price"), currency = result.getNumber(r, "currency"),
		dono = {id = result.getNumber(r, "player_id"), nome = result.getString(r, "name"), conta = result.getNumber(r, "account_id")}}
	result.free(r)
	return o
end

-- itens da mochila que podem ir a venda, agrupados por item e subtipo
local function itensVendaveis(player)
	local grupos, ordem = {}, {}
	local function varrer(container, prof)
		if prof > 6 then
			return
		end
		for i = 0, container:getSize() - 1 do
			local item = container:getItem(i)
			if item then
				if item:isContainer() and item:getSize() > 0 then
					varrer(item, prof + 1)
				elseif Loja.podeVender(item) then
					local chave = item:getId() .. ":" .. Loja.subtipo(item)
					if not grupos[chave] then
						grupos[chave] = {itemid = item:getId(), sub = Loja.subtipo(item), qtd = 0, itens = {}}
						ordem[#ordem + 1] = chave
					end
					local g = grupos[chave]
					g.qtd = g.qtd + item:getCount()
					g.itens[#g.itens + 1] = item
				end
			end
		end
	end
	local mochila = player:getSlotItem(CONST_SLOT_BACKPACK)
	if mochila and mochila:isContainer() then
		varrer(mochila, 0)
	end
	return grupos, ordem
end

local function enviarVenda(player)
	local grupos, ordem = itensVendaveis(player)
	local lista = {}
	for _, chave in ipairs(ordem) do
		local g = grupos[chave]
		local it = ItemType(g.itemid)
		lista[#lista + 1] = {chave = chave, item = it:getClientId(), nome = it:getName(), qtd = g.qtd}
	end
	enviar(player, "venda", {itens = lista, max = HELBLAZER_LOJA.maxItens, taxa = HELBLAZER_LOJA.taxa})
end

local function enviarMinhas(player)
	local lista = buscar("", 1, player:getGuid())
	enviar(player, "minhas", {ofertas = lista, max = HELBLAZER_LOJA.maxItens})
end

local function abrir(player)
	if not pertoDoDepot(player) then
		avisar(player, "Va ate o depot (fique ao lado de um armario) para usar o Mercado.", true)
		return
	end
	if comJanela[player:getId()] then
		local lista, total, pagina = buscar("", 1)
		enviar(player, "abrir", {saldo = saldo(player), ofertas = lista, total = total, pagina = pagina, porPagina = POR_PAGINA,
			taxa = HELBLAZER_LOJA.taxa})
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Mercado] Comandos: !mercado buscar <item>, !mercado comprar <numero> [quantidade]. Para vender: !loja vender <preco>. Com o OTClient FolgaOt abre a janela do Mercado.")
	end
end

local function comprar(player, id, qtd)
	if not pertoDoDepot(player) then
		return avisar(player, "Va ate o depot para comprar no Mercado.", true)
	end
	local o = oferta(id or 0)
	if not o then
		return avisar(player, "Essa oferta nao existe mais.", true)
	end
	if o.dono.id == player:getGuid() then
		return avisar(player, "Essa oferta e sua. Para tirar, use Minhas ofertas.", true)
	end
	qtd = math.max(1, math.min(tonumber(qtd) or 1, o.count))
	local total = o.price * qtd
	local s = saldo(player)
	if (o.currency == LOJA_COINS and s.coins or s.gold) < total then
		return avisar(player, string.format("Voce nao tem %d %s.", total, Loja.nomeMoeda(o.currency)), true)
	end
	local entregue = Loja.entregar(player, o.itemid, o.subtype, qtd)
	if entregue == 0 then
		return avisar(player, "Voce nao tem espaco ou capacidade para esse item.", true)
	end
	total = o.price * entregue
	if o.currency == LOJA_COINS then
		Loja.removeCoins(player:getAccountId(), total)
	else
		player:removeTotalMoney(total)
	end
	Loja.baixarEstoque(o, entregue)
	local recebido = total - math.floor(total * HELBLAZER_LOJA.taxa / 100)
	Loja.creditar(o.dono, recebido, o.currency)
	local vendedor = Player(o.dono.nome)
	Loja.registrarVenda(o.dono, player:getName(), o.itemid, entregue, total, recebido, o.currency, vendedor and 1 or 0)
	if vendedor then
		vendedor:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Mercado] %s comprou %s por %d %s (voce recebeu %d).",
			player:getName(), Loja.nomeItem(o.itemid, entregue), total, Loja.nomeMoeda(o.currency), recebido))
	end
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	avisar(player, string.format("Voce comprou %s por %d %s.", Loja.nomeItem(o.itemid, entregue), total, Loja.nomeMoeda(o.currency)))
	if comJanela[player:getId()] then
		enviar(player, "saldo", saldo(player))
	end
	return true
end

local function contarOfertas(player)
	local r = db.storeQuery("SELECT COUNT(*) AS `n` FROM `player_shop_items` WHERE `player_id` = " .. player:getGuid())
	local n = r and result.getNumber(r, "n") or 0
	if r then
		result.free(r)
	end
	return n
end

local function vender(player, chave, qtd, preco, moeda)
	if not pertoDoDepot(player) then
		return avisar(player, "Va ate o depot para vender no Mercado.", true)
	end
	moeda = moeda == "coins" and LOJA_COINS or LOJA_GOLD
	preco = math.floor(tonumber(preco) or 0)
	if preco < 1 or preco > HELBLAZER_LOJA.precoMax[moeda] then
		return avisar(player, string.format("Preco invalido (de 1 a %d %s por unidade).", HELBLAZER_LOJA.precoMax[moeda], Loja.nomeMoeda(moeda)), true)
	end
	if contarOfertas(player) >= HELBLAZER_LOJA.maxItens then
		return avisar(player, string.format("Voce ja tem %d ofertas (o maximo). Retire alguma em Minhas ofertas.", HELBLAZER_LOJA.maxItens), true)
	end
	local grupos = itensVendaveis(player)
	local g = grupos[chave or ""]
	if not g then
		return avisar(player, "Esse item nao esta mais na sua mochila.", true)
	end
	qtd = math.max(1, math.min(math.floor(tonumber(qtd) or 1), g.qtd))
	-- tira os itens da mochila (so os que podem ser vendidos; itens raros ficam)
	local falta = qtd
	for _, item in ipairs(g.itens) do
		if falta <= 0 then
			break
		end
		local n = math.min(item:getCount(), falta)
		if item:remove(n) then
			falta = falta - n
		end
	end
	local tirados = qtd - falta
	if tirados <= 0 then
		return avisar(player, "Nao foi possivel tirar o item da mochila.", true)
	end
	db.query(string.format("INSERT INTO `player_shop_items` (`player_id`, `itemid`, `subtype`, `count`, `price`, `currency`) VALUES (%d, %d, %d, %d, %d, %d)",
		player:getGuid(), g.itemid, g.sub, tirados, preco, moeda))
	avisar(player, string.format("%s a venda por %d %s cada (taxa de %d%% na venda).", Loja.nomeItem(g.itemid, tirados), preco, Loja.nomeMoeda(moeda), HELBLAZER_LOJA.taxa))
	if comJanela[player:getId()] then
		enviarVenda(player)
		enviarMinhas(player)
	end
end

local function retirar(player, id)
	local o = oferta(id or 0)
	if not o or o.dono.id ~= player:getGuid() then
		return avisar(player, "Essa oferta nao e sua ou nao existe mais.", true)
	end
	local entregue = Loja.entregar(player, o.itemid, o.subtype, o.count)
	if entregue == 0 then
		return avisar(player, "Voce nao tem espaco ou capacidade para receber o item.", true)
	end
	Loja.baixarEstoque(o, entregue)
	avisar(player, string.format("%s voltou para a sua mochila.", Loja.nomeItem(o.itemid, entregue)))
	if comJanela[player:getId()] then
		enviarMinhas(player)
	end
end

-- ------------------------------------------------------------------ ponte para o Market oficial do cliente (game_market)
-- O mod folgaot_mercado troca as mensagens de Market do protocolo novo (que o 8.60 nao tem) por acoes mk_* deste
-- opcode. As ofertas de venda do Market sao as ofertas em gold das lojas de jogador; "criar oferta de venda" poe a venda
-- um item da mochila; nao ha ofertas de compra. Cada oferta vai com counter = id da oferta.
local VALIDADE = 30 * 24 * 60 * 60 -- so para mostrar uma data de fim na janela
local function mkEntrar(player)
	local grupos = itensVendaveis(player)
	local porCliente = {}
	for _, g in pairs(grupos) do
		local cid = ItemType(g.itemid):getClientId()
		porCliente[cid] = (porCliente[cid] or 0) + g.qtd
	end
	local itens = {}
	for cid, n in pairs(porCliente) do
		itens[#itens + 1] = {cid, n}
	end
	enviar(player, "mk_entrar", {itens = itens, ofertas = contarOfertas(player), mao = player:getMoney(),
		banco = player:getBankBalance(), voc = player:getVocation():getClientId()})
end

local function mkOfertas(player, clienteId, deJogador)
	local onde = deJogador and (" AND `i`.`player_id` = " .. player:getGuid()) or ""
	local r = db.storeQuery("SELECT `i`.`id`, `i`.`itemid`, `i`.`count`, `i`.`price`, `p`.`name` FROM `player_shop_items` `i` INNER JOIN `players` `p` ON `p`.`id` = `i`.`player_id` WHERE `i`.`currency` = " .. LOJA_GOLD .. onde .. " ORDER BY `i`.`price` ASC LIMIT 300")
	local l = {}
	if r then
		repeat
			local it = ItemType(result.getNumber(r, "itemid"))
			if deJogador or it:getClientId() == clienteId then
				l[#l + 1] = {result.getNumber(r, "id"), it:getClientId(), result.getNumber(r, "count"), result.getNumber(r, "price"), result.getString(r, "name")}
			end
		until not result.next(r)
		result.free(r)
	end
	return l
end

local function mkHistorico(player)
	local r = db.storeQuery("SELECT `itemid`, `count`, `total`, `date` FROM `player_shop_sales` WHERE `currency` = " .. LOJA_GOLD .. " AND `player_id` = " .. player:getGuid() .. " ORDER BY `date` DESC LIMIT 100")
	local l = {}
	if r then
		repeat
			local n = math.max(1, result.getNumber(r, "count"))
			l[#l + 1] = {ItemType(result.getNumber(r, "itemid")):getClientId(), n, math.floor(result.getNumber(r, "total") / n), result.getNumber(r, "date")}
		until not result.next(r)
		result.free(r)
	end
	return l
end

local function mkVender(player, clienteId, qtd, preco)
	local grupos = itensVendaveis(player)
	for chave, g in pairs(grupos) do
		if ItemType(g.itemid):getClientId() == clienteId then
			vender(player, chave, qtd, preco, "gold")
			return
		end
	end
	avisar(player, "Esse item nao esta na sua mochila (o Mercado vende o que esta na mochila).", true)
end

local evento = CreatureEvent("FolgaOtMercadoOpcode")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE then
		return true
	end
	local ok, p = pcall(json.decode, buffer)
	if not ok or type(p) ~= "table" then
		return true
	end
	local d = type(p.data) == "table" and p.data or {}
	if p.action == "ola" then
		comJanela[player:getId()] = true
	elseif p.action == "abrir" then
		abrir(player)
	elseif p.action == "buscar" then
		local lista, total, pagina = buscar(d.texto, d.pagina)
		enviar(player, "lista", {ofertas = lista, total = total, pagina = pagina, porPagina = POR_PAGINA})
	elseif p.action == "comprar" then
		comprar(player, d.id, d.qtd)
	elseif p.action == "venda" then
		enviarVenda(player)
	elseif p.action == "vender" then
		vender(player, d.chave, d.qtd, d.preco, d.moeda)
	elseif p.action == "minhas" then
		enviarMinhas(player)
	elseif p.action == "retirar" then
		retirar(player, d.id)
	-- Market oficial (mod folgaot_mercado)
	elseif p.action == "mk_abrir" then
		if not pertoDoDepot(player) then
			avisar(player, "Va ate o depot (fique ao lado de um armario) para usar o Mercado.", true)
		else
			mkEntrar(player)
		end
	elseif p.action == "mk_item" then
		enviar(player, "mk_ofertas", {item = tonumber(d.item) or 0, ofertas = mkOfertas(player, tonumber(d.item) or 0, false)})
	elseif p.action == "mk_minhas" then
		enviar(player, "mk_minhas", {ofertas = mkOfertas(player, 0, true)})
	elseif p.action == "mk_historico" then
		enviar(player, "mk_historico", {vendas = mkHistorico(player)})
	elseif p.action == "mk_comprar" then
		local antes = oferta(d.id or 0)
		comprar(player, d.id, d.qtd)
		mkEntrar(player)
		-- a janela oficial so atualiza a oferta que mudou: manda a quantidade que sobrou (0 = acabou)
		if antes then
			local depois = oferta(antes.id)
			enviar(player, "mk_atualiza", {oferta = {antes.id, ItemType(antes.itemid):getClientId(), depois and depois.count or 0, antes.price, antes.dono.nome}})
		end
	elseif p.action == "mk_vender" then
		mkVender(player, tonumber(d.item) or 0, d.qtd, d.preco)
		mkEntrar(player)
		enviar(player, "mk_ofertas", {item = tonumber(d.item) or 0, ofertas = mkOfertas(player, tonumber(d.item) or 0, false)})
	elseif p.action == "mk_retirar" then
		retirar(player, d.id)
		mkEntrar(player)
		enviar(player, "mk_minhas", {ofertas = mkOfertas(player, 0, true)})
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtMercadoLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtMercadoOpcode")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtMercadoLogout")
function logout.onLogout(player)
	comJanela[player:getId()] = nil
	return true
end
logout:register()

-- ao abrir o depot: lembra do Mercado (uma vez por sessao); o depot abre normalmente
local lembrou = {}
local depot = Action()
function depot.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not lembrou[player:getId()] then
		lembrou[player:getId()] = true
		player:sendTextMessage(MESSAGE_INFO_DESCR, comJanela[player:getId()]
			and "[Mercado] Aqui no depot voce pode comprar e vender itens de outros jogadores: botao Mercado (ou !mercado)."
			or "[Mercado] Aqui no depot voce pode comprar e vender itens de outros jogadores: diga !mercado.")
	end
	return false
end
for id in pairs(LOCKERS) do
	depot:id(id)
end
depot:register()

-- !mercado (abre a janela; em outro cliente: buscar e comprar por comando)
local cmd = TalkAction("!mercado")
function cmd.onSay(player, words, param)
	local acao, resto = param:match("^%s*(%S*)%s*(.-)%s*$")
	acao = (acao or ""):lower()
	if acao == "buscar" then
		if not pertoDoDepot(player) then
			avisar(player, "Va ate o depot para usar o Mercado.", true)
			return false
		end
		local lista, total = buscar(resto, 1)
		if total == 0 then
			player:sendTextMessage(MESSAGE_INFO_DESCR, "[Mercado] Nada a venda com esse nome.")
			return false
		end
		local linhas = {}
		for _, o in ipairs(lista) do
			linhas[#linhas + 1] = string.format("%d) %dx %s - %d %s cada (%s)", o.id, o.qtd, o.nome, o.preco, o.moeda, o.vendedor)
		end
		player:showTextDialog(1950, "Mercado: " .. total .. " oferta(s)\nCompre com !mercado comprar <numero> [quantidade]\n\n" .. table.concat(linhas, "\n"))
	elseif acao == "comprar" then
		local id, qtd = resto:match("^(%d+)%s*(%d*)")
		comprar(player, tonumber(id), tonumber(qtd) or 1)
	else
		abrir(player)
	end
	return false
end
cmd:separator(" ")
cmd:register()
