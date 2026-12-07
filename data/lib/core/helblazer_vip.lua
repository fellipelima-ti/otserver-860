--[[
	FolgaOt - VIP (comprado so com FolgaCoins)
	O VIP fica na conta (coluna accounts.vip_ate, data de fim em segundos) e vale para todos os
	personagens dela. Quem e VIP entra nas cidades VIP so pelo Guia VIP Valentim, no barco VIP do porto de
	Thais (data/scripts/helblazer/barco_vip.lua); elas nao estao no Marinheiro Folga. Quem nao e VIP e
	devolvido para Thais.
	Comandos: data/scripts/helblazer/vip.lua
]]

HELBLAZER_VIP = {
	-- pacotes: dias e preco em FOC
	pacotes = {
		{dias = 30, preco = 30},
		{dias = 90, preco = 80},
	},

	-- experiencia de todos (free): o servidor ajusta para este rate, qualquer que seja o rateExp do config.lua
	rateExpFree = 70,

	-- vantagens
	bonusExp = 30,           -- % a mais de experiencia de monstros
	bonusExpCidadeVip = 20,  -- % a mais (alem do bonusExp) para VIP que caca dentro das cidades VIP e das hunts VIP
	bonusRaridade = 1.10,    -- chance de item com raridade x1.10 (+10%)
	viagemGratis = true,     -- Marinheiro Folga nao cobra

	-- recompensa VIP (!vip recompensa): uma por dia por conta, enquanto o VIP estiver ativo
	recompensa = {
		gold = 20000,          -- no banco
		pocoes = 30,           -- health (knight) ou mana potion
		coringas = 1,          -- coringa de prey
		cada = 7,              -- a cada 7 recompensas pegas...
		coinsExtra = 5,        -- ... mais 5 FolgaCoins
	},

	-- onde ficava o portal do templo de Thais (andar 6; o servidor tira o portal ao ligar) e o piso ao lado
	portal = Position(32369, 32246, 6),
	portalVolta = Position(32369, 32245, 6),
	-- para onde quem nao e VIP e mandado se estiver numa cidade VIP
	expulsar = Position(32369, 32241, 7),
	cidadeExpulsar = 7, -- Thais

	-- cidades VIP: area = retangulo (todos os andares) que conta como "dentro da cidade VIP"
	cidades = {
		-- Rhyves: cidade VIP (tools/vip_rhyves.py). A area e a cidade; as hunts e os bosses ficam
		-- espalhados em volta e os portais deles tambem exigem VIP.
		{nome = "Rhyves", ativa = true, cidadeId = 2, chegada = Position(159, 387, 6),
			de = {x = 104, y = 350}, ate = {x = 206, y = 420}},
		-- Gnomprona e tudo o que liga a ela (Jardins Primais/Hazard, vulcao do Magma Bubble, sala do The Primal Menace,
		-- minas e carrinhos): subsolo (andares 10 a 15) da regiao. O andar 7 em cima e outra coisa (Cobra Bastion etc.).
		{nome = "Gnomprona", ativa = true, chegada = Position(33518, 32854, 14),
			de = {x = 33380, y = 32620}, ate = {x = 33920, y = 33000}, zDe = 10, zAte = 15},
		-- cidades que tem transporte para Gnomprona (como no Tibia atual): tambem so para VIP.
		-- Kazordoon: a cidade inteira (todos os andares; o Outlaw Camp, mais ao sul, fica de fora).
		{nome = "Kazordoon", ativa = true, cidadeId = 8, chegada = Position(32649, 31925, 11),
			de = {x = 32570, y = 31860}, ate = {x = 32720, y = 32000}},
		-- Farmine: a cidade dos anoes (andares 8 a 15); a superficie em cima (Zao) fica de fora.
		{nome = "Farmine", ativa = true, chegada = Position(33020, 31520, 11),
			de = {x = 32970, y = 31470}, ate = {x = 33060, y = 31575}, zDe = 8, zAte = 15},
		-- Cormaya: a ilha a leste de Edron, com a estacao dos anoes embaixo.
		{nome = "Cormaya", ativa = true, chegada = Position(33310, 31988, 15),
			de = {x = 33260, y = 31940}, ate = {x = 33340, y = 32020}},
	},
}

HELBLAZER_STORAGE_VIP = 47050     -- copia da data de fim do VIP (carregada da conta ao logar)
HELBLAZER_STORAGE_VIP_DEST = 47051 -- cidade VIP escolhida para o portal (indice em cidades)

function helblazerVipInstalar()
	local r = db.storeQuery("SELECT 1 FROM `information_schema`.`columns` WHERE `table_schema` = DATABASE() AND `table_name` = 'accounts' AND `column_name` = 'vip_ate'")
	if r then
		result.free(r)
	else
		db.query("ALTER TABLE `accounts` ADD `vip_ate` int unsigned NOT NULL DEFAULT 0")
	end
end

function helblazerVipFimConta(accountId)
	local r = db.storeQuery("SELECT `vip_ate` FROM `accounts` WHERE `id` = " .. accountId)
	if not r then
		return 0
	end
	local fim = result.getNumber(r, "vip_ate")
	result.free(r)
	return fim
end

-- Recarrega o VIP da conta no personagem (ao logar e depois de comprar)
function helblazerVipCarregar(player)
	player:setStorageValue(HELBLAZER_STORAGE_VIP, helblazerVipFimConta(player:getAccountId()))
end

function helblazerEhVip(player)
	return player:getStorageValue(HELBLAZER_STORAGE_VIP) > os.time()
end

function helblazerVipDiasRestantes(player)
	local resta = player:getStorageValue(HELBLAZER_STORAGE_VIP) - os.time()
	if resta <= 0 then
		return 0
	end
	return math.ceil(resta / 86400)
end

-- Soma dias ao VIP da conta (se ainda estiver ativo, soma no fim) e atualiza quem estiver online
function helblazerVipAdicionar(accountId, dias)
	local agora = os.time()
	local fim = math.max(helblazerVipFimConta(accountId), agora) + dias * 86400
	db.query(string.format("UPDATE `accounts` SET `vip_ate` = %d WHERE `id` = %d", fim, accountId))
	for _, p in ipairs(Game.getPlayers()) do
		if p:getAccountId() == accountId then
			p:setStorageValue(HELBLAZER_STORAGE_VIP, fim)
		end
	end
	return fim
end

-- Cidade VIP (tabela) em que a posicao esta, ou nil
function helblazerCidadeVipEm(pos)
	for _, c in ipairs(HELBLAZER_VIP.cidades) do
		if c.ativa and pos.x >= c.de.x and pos.x <= c.ate.x and pos.y >= c.de.y and pos.y <= c.ate.y
			and pos.z >= (c.zDe or 0) and pos.z <= (c.zAte or 15) then
			return c
		end
	end
	return nil
end

function helblazerCidadeVipPorNome(nome)
	local limpa = nome:lower():gsub("[^a-z]", "")
	if limpa == "" then
		return nil, nil
	end
	for i, c in ipairs(HELBLAZER_VIP.cidades) do
		local n = c.nome:lower():gsub("[^a-z]", "")
		if limpa:find(n, 1, true) or n:find(limpa, 1, true) then
			return c, i
		end
	end
	return nil, nil
end

function helblazerCidadesVipTexto()
	local nomes = {}
	for _, c in ipairs(HELBLAZER_VIP.cidades) do
		nomes[#nomes + 1] = c.ativa and c.nome or (c.nome .. " (em breve)")
	end
	return table.concat(nomes, ", ")
end
