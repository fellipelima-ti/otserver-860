--[[
	FolgaOt - janela Store do OTClient (modulo game_shop), paga com FolgaCoins (FOC)

	O cliente conversa pelo extended opcode 201 em JSON. Aqui ficam as categorias e as ofertas.
	O preco que vale e sempre o daqui (o que o cliente manda e ignorado).
	O botao "Get" abre o site (LOJA_JANELA.site). O botao de presente transfere FOC para outro jogador.
]]

LOJA_JANELA = {
	site = "http://" .. configManager.getString(configKeys.IP) .. "/",
	xpBoost = {porcento = 30, minutos = 60, storage = 47060},
}

local OPCODE = 201
local CAT_VIP, CAT_ITEM, CAT_BENCAO, CAT_MONTARIA, CAT_EXTRA = 0, 1, 2, 4, 5

-- precos mudados pelo GM no jogo (/preco), guardados no banco: [chave do nome] = preco
FOLGAOT_PRECOS = FOLGAOT_PRECOS or {}

function folgaotChavePreco(t)
	return tostring(t or ""):lower():gsub("[^a-z0-9]", "")
end

-- preco final de uma oferta: o do GM (/preco), senao o da planilha (helblazer_precos.lua), senao o do codigo
function folgaotPreco(nome, padrao)
	local k = folgaotChavePreco(nome)
	return FOLGAOT_PRECOS[k] or (FOLGAOT_PRECOS_PADRAO or {})[k] or padrao
end

local categorias = {}   -- lista enviada ao cliente
local ofertas = {}      -- [categoria] = {oferta, ...}
local montado = false

local function categoria(titulo, icone, tipo, pai)
	categorias[#categorias + 1] = {title = titulo, iconId = icone, categoryId = tipo, parent = pai}
	ofertas[titulo] = ofertas[titulo] or {}
end

-- id: numero = item (id do servidor) ou montaria (id do cliente); texto = imagem do modulo game_shop
local function oferta(cat, tipo, nome, id, preco, qtd, descricao, entregar)
	local clientId = id
	if type(id) == "number" and (tipo == CAT_ITEM or tipo == CAT_EXTRA) then
		clientId = ItemType(id):getClientId()
	end
	table.insert(ofertas[cat], {
		parent = cat, name = nome, id = clientId, price = folgaotPreco(nome, preco), padrao = (FOLGAOT_PRECOS_PADRAO or {})[folgaotChavePreco(nome)] or preco, count = qtd or 1,
		isSecondPrice = false, categoryId = tipo,
		descricao = descricao, entregar = entregar, serverId = id,
	})
end

local function darItemId(id, qtd)
	return function(player)
		local item = Game.createItem(id, qtd)
		if not item then
			return false, "Nao foi possivel criar o item."
		end
		if player:addItemEx(item) ~= RETURNVALUE_NOERROR then
			item:remove()
			return false, "Voce nao tem espaco ou capacidade. Libere e tente de novo."
		end
		return true
	end
end

-- runas: no 8.60 a runa nao empilha e cada uma leva no maximo 100 cargas (250 cargas = 100 + 100 + 50)
local function darRuna(id, cargas)
	return function(player)
		local feitos, resta = {}, cargas
		while resta > 0 do
			local n = math.min(100, resta)
			local item = Game.createItem(id, n)
			if not item or player:addItemEx(item) ~= RETURNVALUE_NOERROR then
				if item then item:remove() end
				for _, f in ipairs(feitos) do f:remove() end
				return false, "Voce nao tem espaco ou capacidade. Libere e tente de novo."
			end
			feitos[#feitos + 1] = item
			resta = resta - n
		end
		return true
	end
end

-- itens que empilham: pilhas de 100
local function darPilhas(id, qtd)
	return function(player)
		local t = ItemType(id)
		if player:getFreeCapacity() < t:getWeight(qtd) then
			return false, "Voce nao tem capacidade para levar tudo. Libere e tente de novo."
		end
		local feitos = {}
		local resta = qtd
		while resta > 0 do
			local n = math.min(100, resta)
			local item = Game.createItem(id, n)
			if not item or player:addItemEx(item) ~= RETURNVALUE_NOERROR then
				if item then item:remove() end
				for _, f in ipairs(feitos) do f:remove() end
				return false, "Voce nao tem espaco na mochila. Libere e tente de novo."
			end
			feitos[#feitos + 1] = item
			resta = resta - n
		end
		return true
	end
end

-- kit de casa: o item vira o movel quando usado no chao da casa (kits_casa.lua)
local function darKit(id, nome, extra)
	return function(player)
		if not folgaotCriarKit then
			return false, "Kits indisponiveis. Avise um GM."
		end
		local kit = folgaotCriarKit(id, nome, extra)
		if not kit then
			return false, "Nao foi possivel criar o kit."
		end
		if player:addItemEx(kit) ~= RETURNVALUE_NOERROR then
			kit:remove()
			return false, "Voce nao tem espaco na mochila. Libere e tente de novo."
		end
		return true
	end
end

local function darItem(nome, qtd)
	return function(player)
		local it = ItemType(nome)
		if not it or it:getId() == 0 then
			return false, "Item indisponivel. Avise um GM."
		end
		local item = Game.createItem(it:getId(), qtd)
		if not item then
			return false, "Nao foi possivel criar o item."
		end
		if player:addItemEx(item) ~= RETURNVALUE_NOERROR then
			item:remove()
			return false, "Voce nao tem espaco ou capacidade. Libere e tente de novo."
		end
		return true
	end
end

local function montar()
	if montado then
		return
	end
	montado = true

	-- VIP
	categoria("VIP", 20, CAT_VIP)
	local imagens = {[30] = "vip30", [90] = "vip90", [180] = "180_days", [360] = "360_days"}
	for _, p in ipairs(HELBLAZER_VIP.pacotes) do
		p.precoPadrao = p.precoPadrao or p.preco
		p.preco = folgaotPreco(string.format("VIP %d dias", p.dias), p.precoPadrao)
		oferta("VIP", CAT_VIP, string.format("VIP %d dias", p.dias), imagens[p.dias] or "vip30", p.precoPadrao, 1,
			string.format("%d dias de VIP para todos os personagens da conta.\n\nEntrada na cidade VIP (%s) pelo portal do templo de Thais, +%d%% de experiência, +%d%% de chance de item com raridade e barco grátis.\n\nComprar com o VIP ativo soma os dias.",
				p.dias, helblazerCidadesVipTexto(), HELBLAZER_VIP.bonusExp, math.floor((HELBLAZER_VIP.bonusRaridade - 1) * 100 + 0.5)),
			function(player)
				helblazerVipAdicionar(player:getAccountId(), p.dias)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[VIP] Agora voce tem %d dia(s) de VIP.", helblazerVipDiasRestantes(player)))
				return true
			end)
	end

	-- Itens exclusivos
	categoria("Itens FolgaOt", 9, CAT_ITEM)
	LOOTFOC.precoPadrao = LOOTFOC.precoPadrao or LOOTFOC.preco
	LOOTFOC.preco = folgaotPreco("LootFOC", LOOTFOC.precoPadrao)
	oferta("Itens FolgaOt", CAT_ITEM, "LootFOC", LOOTFOC.itemId, LOOTFOC.precoPadrao, 1,
		"Bolsa mágica que NÃO PESA e tem 1.017 espaços (4 páginas de bolsa: a principal e mais 3 dentro dela).\n\nCom ela no inventário, os itens da sua lista do !autoloot vão direto para ela. Para vender o loot, vá a um NPC.",
		function(player)
			local bolsa = helblazerCriarLootFoc()
			if not bolsa then
				return false, "Nao foi possivel criar a LootFOC."
			end
			if player:addItemEx(bolsa) ~= RETURNVALUE_NOERROR then
				bolsa:remove()
				return false, "Voce nao tem espaco para a LootFOC. Libere um espaco e tente de novo."
			end
			return true
		end)

	-- Servicos
	categoria("Serviços", 17, CAT_EXTRA)
	local xb = LOJA_JANELA.xpBoost
	oferta("Serviços", CAT_EXTRA, "XP Boost", "XP_Boost", 15, 1,
		string.format("+%d%% de experiência de monstros por %d minutos. Comprar de novo soma o tempo.", xb.porcento, xb.minutos),
		function(player)
			local fim = math.max(player:getStorageValue(xb.storage), os.time()) + xb.minutos * 60
			player:setStorageValue(xb.storage, fim)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Store] XP Boost ativo por mais %d minutos.", math.ceil((fim - os.time()) / 60)))
			return true
		end)
	oferta("Serviços", CAT_EXTRA, "Todas as bênçãos", "All_regular_Blessings", 15, 1,
		"As 5 bênçãos de uma vez: ao morrer você perde bem menos experiência e itens.",
		function(player)
			local falta = false
			for b = 1, 5 do
				if not player:hasBlessing(b) then
					falta = true
				end
			end
			if not falta then
				return false, "Voce ja tem todas as bencaos."
			end
			for b = 1, 5 do
				if not player:hasBlessing(b) then
					player:addBlessing(b)
				end
			end
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
			return true
		end)
	oferta("Serviços", CAT_EXTRA, "5 coringas de prey", "Prey_Wildcard", 5, 1,
		"Coringas do Prey: 1 troca o bônus de um prey (e renova as 2 horas), 5 escolhem qualquer monstro. Use na janela do Prey ou com !prey.",
		function(player)
			if not folgaotDarCoringas then
				return false, "Prey indisponivel. Avise um GM."
			end
			folgaotDarCoringas(player, 5)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Store] +5 coringas de prey. Use na janela do Prey ou com !prey.")
			return true
		end)
	oferta("Serviços", CAT_EXTRA, "Teleporte para o templo", "Temple_Teleport", 3, 1,
		"Leva você na hora para o templo da sua cidade. Não funciona com battle.",
		function(player)
			if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
				return false, "Nao da para usar com battle."
			end
			local town = player:getTown()
			if not town then
				return false, "Voce nao tem cidade."
			end
			player:getPosition():sendMagicEffect(CONST_ME_POFF)
			player:teleportTo(town:getTemplePosition())
			town:getTemplePosition():sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end)

	-- Do Canary (data/lib/core/helblazer_store_canary.lua, gerado por tools/gerar_store_canary.py)
	local SC = HELBLAZER_STORE_CANARY or {}

	-- Pocoes (100 e 250, em pilhas de 100)
	categoria("Po\231\245es", 10, CAT_ITEM)
	for _, p in ipairs(SC.pocoes or {}) do
		oferta("Po\231\245es", CAT_ITEM, string.format("%s (%d)", p[1], p[3]), p[2], p[4], p[3],
			string.format("%d %s, direto na sua mochila.", p[3], ItemType(p[2]):getPluralName()), darPilhas(p[2], p[3]))
	end

	-- Runas (uma runa com 250 cargas)
	categoria("Runas", 10, CAT_ITEM)
	for _, r in ipairs(SC.runas or {}) do
		oferta("Runas", CAT_ITEM, r[1], r[2], r[4], 1,
			string.format("%s: %d cargas (em %d runas), direto na sua mochila.", r[1], r[3], math.ceil(r[3] / 100)), darRuna(r[2], r[3]))
	end

	-- Treino com armas de exercicio (data/scripts/helblazer/exercicio.lua)
	categoria("Treino", 9, CAT_ITEM)
	for _, a in ipairs(SC.exercicio or {}) do
		oferta("Treino", CAT_ITEM, a[1], a[2], a[4], 1,
			a[1] .. ".\n\nUse a arma num boneco de exercicio (Centro de Treino, cidade VIP ou o boneco da sua casa) para treinar a skill dela sem parar, ate as cargas acabarem. Funciona so em area protegida.",
			darItemId(a[2], math.max(1, ItemType(a[2]):getCharges())))
	end

	-- Casa: decoracoes, moveis e upgrades vem num kit (use o kit no chao da sua casa: data/scripts/helblazer/kits_casa.lua)
	categoria("Casa", 13, CAT_ITEM)
	local function casa(titulo, lista, texto)
		categoria(titulo, 13, CAT_ITEM, "Casa")
		for _, k in ipairs(lista) do
			oferta(titulo, CAT_ITEM, k[1], k[2], k[4], 1,
				k[1] .. ".\n\n" .. texto .. "\n\nVem num kit: coloque o kit no chao da sua casa e use para montar. Para guardar de novo, use !embrulhar olhando para o movel.",
				darKit(k[2], k[1]))
		end
	end
	-- a mensagem de cada categoria tem tamanho maximo: listas grandes viram faixas de letras (ate 45 ofertas)
	local function emFaixas(base, lista, texto)
		local ord = {}
		for _, k in ipairs(lista) do ord[#ord + 1] = k end
		table.sort(ord, function(a, b) return a[1]:lower() < b[1]:lower() end)
		local n = math.max(1, math.ceil(#ord / 45))
		local por = math.ceil(#ord / n)
		for c = 1, n do
			local parte = {}
			for x = (c - 1) * por + 1, math.min(#ord, c * por) do parte[#parte + 1] = ord[x] end
			if #parte > 0 then
				local titulo = n == 1 and base or string.format("%s %s-%s", base, parte[1][1]:sub(1, 1):upper(), parte[#parte][1]:sub(1, 1):upper())
				casa(titulo, parte, texto)
			end
		end
	end
	emFaixas("Decora\231\245es", SC.decoracoes or {}, "Decoracao para a sua casa.")
	emFaixas("M\243veis", SC.moveis or {}, "Movel para a sua casa.")
	casa("Upgrades da casa", SC.upgrades or {}, "Funciona de verdade: caixa de correio, santuario de imbuement e bonecos de exercicio (+10% de treino).")
	categoria("Casks e kegs", 13, CAT_ITEM, "Casa")
	for _, lista in ipairs({SC.casks or {}, SC.kegs or {}}) do
		for _, k in ipairs(lista) do
			oferta("Casks e kegs", CAT_ITEM, k[1], k[2], k[4], 1,
				string.format("%s com %d cargas.\n\nMonte na sua casa e use para encher os frascos vazios (empty potion flask) da sua mochila: cada carga vira uma pocao. Vem num kit; !embrulhar guarda de novo com as cargas que sobraram.", k[1], k[3]),
				darKit(k[2], k[1], {cargas = k[3]}))
		end
	end
	categoria("Camas", 13, CAT_ITEM, "Casa")
	for _, k in ipairs(SC.camas or {}) do
		oferta("Camas", CAT_ITEM, k[1], k[2], k[4], 1,
			k[1] .. ".\n\nDurma para recuperar vida, mana e soul e treinar enquanto estiver fora. Vem num kit que monta as 2 partes: olhe para um piso livre da casa com outro piso livre depois dele.",
			darKit(k[2], k[1], {par = k[3], dir = k[5]}))
	end
	ofertas["Casa"] = nil

	-- Outfits completos (com os 2 addons, para os dois sexos)
	categoria("Outfits", 14, CAT_MONTARIA)
	for _, o in ipairs(SC.outfits or {}) do
		oferta("Outfits", CAT_MONTARIA, "Outfit " .. o[1], o[2], o[4], 1,
			"Outfit " .. o[1] .. " completo, com os 2 addons, para personagem masculino e feminino.\n\nTroque na janela de outfits (Ctrl+O).",
			function(player)
				if player:hasOutfit(o[2], 3) and player:hasOutfit(o[3], 3) then
					return false, "Voce ja tem esse outfit completo."
				end
				player:addOutfitAddon(o[2], 3)
				player:addOutfitAddon(o[3], 3)
				player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
				return true
			end)
	end

	-- Utilidades
	categoria("Utilidades", 17, CAT_EXTRA)
	local conv = ItemType("gold converter")
	if conv and conv:getId() ~= 0 then
		oferta("Utilidades", CAT_EXTRA, "Gold Converter", conv:getId(), 2, 1,
			"Use para trocar o seu dinheiro: 100 gold viram 1 platinum, 100 platinum viram 1 crystal (e o contrario se usar numa pilha). 500 usos.",
			darItemId(conv:getId(), math.max(1, conv:getCharges())))
	end
	oferta("Utilidades", CAT_EXTRA, "Espa\231o de prey permanente", "Prey_Wildcard", 300, 1,
		"Libera para sempre o 3o espaco do Prey neste personagem, mesmo sem VIP.",
		function(player)
			if player:getStorageValue(PREY and PREY.storageSlotPermanente or 48310) == 1 then
				return false, "Voce ja tem o espaco de prey permanente."
			end
			player:setStorageValue(PREY and PREY.storageSlotPermanente or 48310, 1)
			return true
		end)
	oferta("Utilidades", CAT_EXTRA, "Troca de sexo", "Temple_Teleport", 40, 1,
		"Troca o sexo do personagem (os outfits continuam seus).",
		function(player)
			local novo = player:getSex() == PLAYERSEX_FEMALE and PLAYERSEX_MALE or PLAYERSEX_FEMALE
			player:setSex(novo)
			local o = player:getOutfit()
			o.lookType = novo == PLAYERSEX_FEMALE and 136 or 128
			o.lookAddons = 0
			player:setOutfit(o)
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			return true
		end)
	oferta("Utilidades", CAT_EXTRA, "Troca de nome", "Temple_Teleport", 85, 1,
		"Da direito a trocar o nome do personagem uma vez: depois da compra, digite !nome <nome novo>. O personagem sai do jogo e entra com o nome novo.",
		function(player)
			player:setStorageValue(47220, math.max(0, player:getStorageValue(47220)) + 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Store] Digite !nome <nome novo> para trocar o nome do personagem.")
			return true
		end)

	-- Hirelings (hirelings.lua)
	categoria("Hirelings", 17, CAT_EXTRA)
	oferta("Hirelings", CAT_EXTRA, "Contrato de hireling", "Temple_Teleport", 50, 1,
		"Um ajudante que mora na sua casa (ate 2 por casa). Use o contrato dentro da casa, olhando para um piso livre. Sem habilidades ele so conversa: compre banqueiro, vendedor e cozinheiro abaixo (valem para todos os seus hirelings).",
		function(player)
			if not folgaotHirelingContrato then
				return false, "Hirelings indisponiveis. Avise um GM."
			end
			local kit = folgaotHirelingContrato()
			if not kit then
				return false, "Nao foi possivel criar o contrato."
			end
			if player:addItemEx(kit) ~= RETURNVALUE_NOERROR then
				kit:remove()
				return false, "Voce nao tem espaco na mochila. Libere e tente de novo."
			end
			return true
		end)
	for _, h in ipairs({
		{"Hireling: banqueiro", 1, "O seu hireling passa a guardar e sacar dinheiro do banco (depositar, sacar, saldo)."},
		{"Hireling: vendedor", 2, "O seu hireling passa a vender pocoes, runas e comida, e compra frascos vazios (trade)."},
		{"Hireling: cozinheiro", 4, "Uma vez por dia o seu hireling serve uma refeicao (refeicao): vida e mana cheias, regeneracao por 1 hora e presuntos."},
	}) do
		oferta("Hirelings", CAT_EXTRA, h[1], "Temple_Teleport", 84, 1, h[3],
			function(player)
				if not folgaotHirelingHabilidade then
					return false, "Hirelings indisponiveis. Avise um GM."
				end
				return folgaotHirelingHabilidade(player, h[2])
			end)
	end

	-- Montarias (divididas por letra: a mensagem para o cliente tem tamanho maximo)
	categoria("Montarias", 14, CAT_MONTARIA)
	local faixas = {{"Montarias A-D", "a", "d"}, {"Montarias E-L", "e", "l"}, {"Montarias M-R", "m", "r"}, {"Montarias S-Z", "s", "z"}}
	for _, f in ipairs(faixas) do
		categoria(f[1], 14, CAT_MONTARIA, "Montarias")
	end
	local lista = Game.getMounts()
	table.sort(lista, function(a, b) return a.name:lower() < b.name:lower() end)
	for _, m in ipairs(lista) do
		local letra = m.name:sub(1, 1):lower()
		for _, f in ipairs(faixas) do
			if letra >= f[2] and letra <= f[3] then
				oferta(f[1], CAT_MONTARIA, m.name, m.clientId, helblazerPrecoMontariaPadrao(m), 1,
					"Montaria " .. m.name .. ".\n\nMonte com Ctrl+R ou !montar. So aparece no cliente FolgaOt.",
					function(player)
						if player:hasMount(m.id) then
							return false, "Voce ja tem essa montaria."
						end
						player:addMount(m.id)
						return true
					end)
				break
			end
		end
	end
	-- a categoria "Montarias" so agrupa as subcategorias
	ofertas["Montarias"] = nil
end

-- ============ banco: historico ============
local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_store_precos` (
		`chave` varchar(120) NOT NULL,
		`nome` varchar(120) NOT NULL,
		`preco` int NOT NULL,
		PRIMARY KEY (`chave`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
	FOLGAOT_PRECOS = {}
	local r = db.storeQuery("SELECT `chave`, `preco` FROM `folgaot_store_precos`")
	if r then
		repeat
			FOLGAOT_PRECOS[result.getString(r, "chave")] = result.getNumber(r, "preco")
		until not result.next(r)
		result.free(r)
	end
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_store_historico` (
		`id` int NOT NULL AUTO_INCREMENT,
		`account_id` int NOT NULL,
		`player_id` int NOT NULL,
		`data` bigint NOT NULL,
		`titulo` varchar(120) NOT NULL,
		`preco` int NOT NULL,
		PRIMARY KEY (`id`), KEY `account_id` (`account_id`)
	) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8]])
end

local function registrarHistorico(player, titulo, preco)
	db.query(string.format("INSERT INTO `folgaot_store_historico` (`account_id`, `player_id`, `data`, `titulo`, `preco`) VALUES (%d, %d, %d, %s, %d)",
		player:getAccountId(), player:getGuid(), os.time(), db.escapeString(titulo), preco))
end

-- ============ envio ao cliente ============
local function enviar(player, acao, dados)
	player:sendExtendedOpcode(OPCODE, json.encode({action = acao, data = dados}))
end

local function enviarPontos(player)
	enviar(player, "points", {points = Loja.getCoins(player:getAccountId()), secondPoints = -1})
end

local function enviarHistorico(player)
	local lista = {}
	local r = db.storeQuery("SELECT `data`, `titulo`, `preco` FROM `folgaot_store_historico` WHERE `account_id` = " .. player:getAccountId() .. " ORDER BY `id` DESC LIMIT 50")
	if r then
		repeat
			lista[#lista + 1] = {
				date = os.date("%d/%m/%Y %H:%M", result.getNumber(r, "data")),
				price = result.getNumber(r, "preco"),
				isSecondPrice = false,
				name = result.getString(r, "titulo"),
			}
		until not result.next(r)
		result.free(r)
	end
	enviar(player, "history", lista)
end

local function msg(player, tipo, texto, fechar)
	enviar(player, "msg", {type = tipo, msg = texto, close = fechar})
end

local function enviarTudo(player)
	montar()
	enviarPontos(player)
	enviarHistorico(player)
	enviar(player, "fetchBase", {categories = categorias, url = LOJA_JANELA.site})
	for cat, lista in pairs(ofertas) do
		local semDescricao = {}
		for _, o in ipairs(lista) do
			semDescricao[#semDescricao + 1] = {parent = o.parent, name = o.name, id = o.id, price = o.price,
				count = o.count, isSecondPrice = false, categoryId = o.categoryId}
		end
		enviar(player, "fetchOffers", {category = cat, offers = semDescricao})
	end
end

-- compara nomes so pelas letras e numeros basicos: o cliente pode devolver os acentos em
-- outra codificacao (UTF-8 ou latin-1)
local function chave(t)
	return tostring(t or ""):lower():gsub("[^a-z0-9]", "")
end

local function acharOferta(cat, nome)
	local kc, kn = chave(cat), chave(nome)
	for c, lista in pairs(ofertas) do
		if chave(c) == kc then
			for _, o in ipairs(lista) do
				if chave(o.name) == kn then
					return o
				end
			end
		end
	end
	-- busca: o cliente pode mandar a categoria "Search Results"
	for _, lista in pairs(ofertas) do
		for _, o in ipairs(lista) do
			if chave(o.name) == kn then
				return o
			end
		end
	end
	return nil
end

local exaustao = {}

local function comprar(player, dados)
	local agora = os.mtime()
	if exaustao[player:getId()] and agora - exaustao[player:getId()] < 1000 then
		return msg(player, "error", "Espere um pouco antes de comprar de novo.")
	end
	exaustao[player:getId()] = agora

	local o = acharOferta(dados.originalCategory or dados.parent, dados.name)
	if not o then
		return msg(player, "error", "Oferta nao encontrada.")
	end
	local acc = player:getAccountId()
	local foc = Loja.getCoins(acc)
	if foc < o.price then
		return msg(player, "error", string.format("%s custa %d FOC e voce tem %d FOC.", o.name, o.price, foc))
	end
	if not Loja.removeCoins(acc, o.price) then
		return msg(player, "error", "Nao foi possivel tirar as FOC. Tente de novo.")
	end
	local ok, erro = o.entregar(player)
	if not ok then
		Loja.addCoins(acc, o.price) -- devolve
		enviarPontos(player)
		return msg(player, "error", erro or "Nao foi possivel concluir a compra.")
	end
	local titulo = (o.count > 1 and o.categoryId == CAT_ITEM) and string.format("%dx %s", o.count, o.name) or o.name
	registrarHistorico(player, titulo, -o.price)
	player:getPosition():sendMagicEffect(CONST_ME_GIFT_WRAPS)
	enviarPontos(player)
	enviarHistorico(player)
	msg(player, "info", string.format("Voce comprou %s por %d FOC!", titulo, o.price), false)
end

local function transferir(player, dados)
	local quantidade = math.floor(tonumber(dados.amount) or 0)
	local alvoNome = tostring(dados.target or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if quantidade <= 0 then
		return msg(player, "error", "Escolha quantas FOC quer dar.")
	end
	if alvoNome == "" then
		return msg(player, "error", "Digite o nome do personagem que vai receber.")
	end
	local r = db.storeQuery("SELECT `id`, `account_id`, `name` FROM `players` WHERE `name` = " .. db.escapeString(alvoNome))
	if not r then
		return msg(player, "error", "Personagem nao encontrado.")
	end
	local alvoConta, alvoId, nomeReal = result.getNumber(r, "account_id"), result.getNumber(r, "id"), result.getString(r, "name")
	result.free(r)
	local acc = player:getAccountId()
	if alvoConta == acc then
		return msg(player, "error", "Nao da para dar FOC para a sua propria conta.")
	end
	if not Loja.removeCoins(acc, quantidade) then
		return msg(player, "error", string.format("Voce nao tem %d FOC.", quantidade))
	end
	Loja.addCoins(alvoConta, quantidade)
	registrarHistorico(player, "Presente para " .. nomeReal, -quantidade)
	db.query(string.format("INSERT INTO `folgaot_store_historico` (`account_id`, `player_id`, `data`, `titulo`, `preco`) VALUES (%d, %d, %d, %s, %d)",
		alvoConta, alvoId, os.time(), db.escapeString("Presente de " .. player:getName()), quantidade))
	local alvo = Player(nomeReal)
	if alvo then
		alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Store] %s te deu %d FOC!", player:getName(), quantidade))
		enviarPontos(alvo)
		enviarHistorico(alvo)
	end
	enviarPontos(player)
	enviarHistorico(player)
	msg(player, "info", string.format("Voce deu %d FOC para %s.", quantidade, nomeReal), false)
end

local evento = CreatureEvent("FolgaOtStore")
function evento.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE then
		return true
	end
	local ok, pacote = pcall(json.decode, buffer)
	if not ok or type(pacote) ~= "table" or type(pacote.data) ~= "table" then
		return true
	end
	montar()
	local acao, dados = pacote.action, pacote.data
	if acao == "fetch" then
		enviarTudo(player)
	elseif acao == "getDescription" then
		local o = acharOferta(dados.category, dados.name)
		if o then
			enviar(player, "fetchDescription", {category = dados.category, name = o.name, description = o.descricao})
		end
	elseif acao == "purchase" then
		comprar(player, dados)
	elseif acao == "transfer" then
		transferir(player, dados)
	end
	return true
end
evento:register()

local login = CreatureEvent("FolgaOtStoreLogin")
function login.onLogin(player)
	player:registerEvent("FolgaOtStore")
	return true
end
login:register()

local logout = CreatureEvent("FolgaOtStoreLogout")
function logout.onLogout(player)
	exaustao[player:getId()] = nil
	return true
end
logout:register()

local iniciar = GlobalEvent("FolgaOtStoreInstalar")
function iniciar.onStartup()
	instalar()
	return true
end
iniciar:register()

-- XP Boost
local exp = EventCallback
exp.onGainExperience = function(player, source, experiencia, rawExp)
	local xb = LOJA_JANELA.xpBoost
	if source and source:isMonster() and player:getStorageValue(xb.storage) > os.time() then
		return experiencia * (1 + xb.porcento / 100)
	end
	return experiencia
end
exp:register()


-- ============ /preco (GM): muda o preco de uma oferta dentro do jogo ============
local function remontar()
	montado = false
	for k in pairs(ofertas) do
		ofertas[k] = nil
	end
	for i = #categorias, 1, -1 do
		categorias[i] = nil
	end
	montar()
	for _, p in ipairs(Game.getPlayers()) do
		if p:isUsingOtClient() then
			enviarTudo(p)
		end
	end
end

local function procurar(nome)
	montar()
	local k = folgaotChavePreco(nome)
	local achadas = {}
	for _, lista in pairs(ofertas) do
		for _, o in ipairs(lista) do
			local ko = folgaotChavePreco(o.name)
			if ko == k then
				return {o}
			end
			if k ~= "" and ko:find(k, 1, true) then
				achadas[#achadas + 1] = o
			end
		end
	end
	return achadas
end

local preco = TalkAction("/preco")
function preco.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		return true
	end
	montar()
	param = param:gsub("^%s+", ""):gsub("%s+$", "")
	if param == "" then
		local linhas = {"Precos da Store (em FOC). * = mudado por GM", "",
			"Mudar:   /preco nome, valor     (ex.: /preco VIP 30 dias, 25)",
			"Voltar:  /preco nome, padrao", ""}
		local cats = {}
		for c in pairs(ofertas) do
			cats[#cats + 1] = c
		end
		table.sort(cats)
		for _, c in ipairs(cats) do
			if not c:find("Montarias") then
				linhas[#linhas + 1] = "== " .. c
				for _, o in ipairs(ofertas[c]) do
					linhas[#linhas + 1] = string.format("  %s: %d%s", o.name, o.price, o.price ~= o.padrao and (" * (padrao " .. o.padrao .. ")") or "")
				end
			end
		end
		linhas[#linhas + 1] = ""
		linhas[#linhas + 1] = "Montarias: /preco nome da montaria, valor (veja os nomes com !montarias loja)"
		player:showTextDialog(2160, table.concat(linhas, "\n"))
		return false
	end
	local nome, valor = param:match("^(.-)%s*,%s*(%S+)$")
	if not nome then
		player:sendCancelMessage("Uso: /preco nome, valor  (ou /preco nome, padrao). /preco sozinho lista tudo.")
		return false
	end
	local achadas = procurar(nome)
	if #achadas == 0 then
		player:sendCancelMessage("Nenhuma oferta com esse nome. Use /preco para ver a lista.")
		return false
	elseif #achadas > 1 then
		local n = {}
		for i = 1, math.min(6, #achadas) do
			n[#n + 1] = achadas[i].name
		end
		player:sendCancelMessage("Mais de uma oferta parecida: " .. table.concat(n, ", ") .. ". Escreva o nome inteiro.")
		return false
	end
	local o = achadas[1]
	local k = folgaotChavePreco(o.name)
	if valor:lower() == "padrao" then
		FOLGAOT_PRECOS[k] = nil
		db.query("DELETE FROM `folgaot_store_precos` WHERE `chave` = " .. db.escapeString(k))
		remontar()
		player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Store] %s voltou ao preco padrao: %d FOC.", o.name, o.padrao))
		return false
	end
	local v = tonumber(valor)
	if not v or v < 1 or v > 1000000 or v ~= math.floor(v) then
		player:sendCancelMessage("O valor precisa ser um numero inteiro de 1 a 1000000 (ou a palavra padrao).")
		return false
	end
	FOLGAOT_PRECOS[k] = v
	db.query(string.format("REPLACE INTO `folgaot_store_precos` (`chave`, `nome`, `preco`) VALUES (%s, %s, %d)", db.escapeString(k), db.escapeString(o.name), v))
	remontar()
	player:sendTextMessage(MESSAGE_INFO_DESCR, string.format("[Store] %s agora custa %d FOC (padrao %d). Ja vale na Store e nos comandos.", o.name, v, o.padrao))
	return false
end
preco:separator(" ")
preco:register()
