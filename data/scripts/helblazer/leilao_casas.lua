--[[
	FolgaOt - leilao de casas (os lances sao dados no site: pagina Leilao de casas)

	Usa as colunas do proprio TFS na tabela houses: bid (lance mais alto), bid_end (fim do leilao), last_bid (lance
	anterior) e highest_bidder (personagem do lance mais alto).
	Regras (as mesmas do site, site/templates/folgaot/pages/leilao.php):
	  - so casas sem dono; o 1o lance abre o leilao por 24 horas; um lance nos ultimos 10 minutos estica para 10 minutos;
	  - lance minimo: o preco da casa (metros x housePriceEachSQM) e depois 5% acima do lance atual;
	  - o personagem nao pode ter casa nem estar ganhando outro leilao, e precisa ter o valor no banco.
	Quando o leilao acaba, o servidor cobra do banco do vencedor e entrega a casa. Sem dinheiro no banco, o leilao e
	cancelado e a casa volta a ficar livre.
	!leilao   mostra os leiloes abertos (e o que voce esta ganhando)
]]

LEILAO_CASAS = {horas = 24, prorrogarMin = 10, aumentoPct = 5}

local function moeda(n)
	local s = tostring(math.floor(n))
	local r
	repeat s, r = s:gsub("^(%d+)(%d%d%d)", "%1.%2") until r == 0
	return s
end

local function fechar(casaId, vencedor, lance)
	local casa = House(casaId)
	local limpar = "UPDATE `houses` SET `bid` = 0, `bid_end` = 0, `last_bid` = 0, `highest_bidder` = 0 WHERE `id` = " .. casaId
	if not casa or casa:getOwnerGuid() ~= 0 then
		db.query(limpar)
		return
	end
	local nome = casa:getName()
	local p = Player(vencedor)
	local pago = false
	if p then
		if p:getBankBalance() >= lance then
			p:setBankBalance(p:getBankBalance() - lance)
			pago = true
		end
	else
		local r = db.storeQuery("SELECT `balance` FROM `players` WHERE `id` = " .. vencedor)
		if r then
			local saldo = result.getNumber(r, "balance")
			result.free(r)
			if saldo >= lance then
				db.query(string.format("UPDATE `players` SET `balance` = `balance` - %d WHERE `id` = %d", lance, vencedor))
				pago = true
			end
		end
	end
	if not pago then
		db.query(limpar)
		if p then
			p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Leilao] Voce ganhou o leilao de %s, mas nao tinha %s gold no banco. O leilao foi cancelado.", nome, moeda(lance)))
		end
		print(string.format(">> [Leilao] %s: vencedor %d sem dinheiro no banco, cancelado", nome, vencedor))
		return
	end
	casa:setOwnerGuid(vencedor) -- o TFS ja zera as colunas do leilao
	if p then
		p:save()
		p:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("[Leilao] Parabens! A casa %s agora e sua (%s gold saiu do seu banco).", nome, moeda(lance)))
		p:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	end
	Game.broadcastMessage(string.format("[Leilao] A casa %s foi arrematada por %s gold.", nome, moeda(lance)), MESSAGE_EVENT_ADVANCE)
	print(string.format(">> [Leilao] %s -> jogador %d por %d", nome, vencedor, lance))
end

-- casas que sairam do mapa (ex.: pedacos do mapa do Canary tirados) somem do banco, do site e do leilao
local limpar = GlobalEvent("FolgaOtCasasSemMapa")
function limpar.onStartup()
	local r = db.storeQuery("SELECT `id`, `owner` FROM `houses`")
	local fora = {}
	if r then
		repeat
			local id = result.getNumber(r, "id")
			if not House(id) then
				fora[#fora + 1] = id
			end
		until not result.next(r)
		result.free(r)
	end
	for _, id in ipairs(fora) do
		db.query("DELETE FROM `house_lists` WHERE `house_id` = " .. id)
		db.query("DELETE FROM `houses` WHERE `id` = " .. id)
	end
	if #fora > 0 then
		print(string.format(">> [Casas] %d casas que nao existem mais no mapa tiradas do banco", #fora))
	end
	return true
end
limpar:register()

local verificar = GlobalEvent("FolgaOtLeilaoCasas")
function verificar.onThink(interval)
	local r = db.storeQuery("SELECT `id`, `highest_bidder`, `bid` FROM `houses` WHERE `bid_end` > 0 AND `bid_end` <= " .. os.time())
	local fim = {}
	if r then
		repeat
			fim[#fim + 1] = {result.getNumber(r, "id"), result.getNumber(r, "highest_bidder"), result.getNumber(r, "bid")}
		until not result.next(r)
		result.free(r)
	end
	for _, f in ipairs(fim) do
		fechar(f[1], f[2], f[3])
	end
	return true
end
verificar:interval(60 * 1000)
verificar:register()

local cmd = TalkAction("!leilao")
function cmd.onSay(player, words, param)
	local r = db.storeQuery("SELECT `name`, `bid`, `bid_end`, `highest_bidder` FROM `houses` WHERE `owner` = 0 AND `bid_end` > 0 ORDER BY `bid_end` LIMIT 10")
	local l = {}
	if r then
		repeat
			local resta = math.max(0, result.getNumber(r, "bid_end") - os.time())
			l[#l + 1] = string.format("%s: %s gold, acaba em %dh%02d%s", result.getString(r, "name"), moeda(result.getNumber(r, "bid")),
				math.floor(resta / 3600), math.floor(resta % 3600 / 60), result.getNumber(r, "highest_bidder") == player:getGuid() and " (voce esta ganhando)" or "")
		until not result.next(r)
		result.free(r)
	end
	if #l == 0 then
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Leilao] Nenhum leilao aberto. De um lance numa casa livre no site (Comunidade > Leilao de casas).")
	else
		player:sendTextMessage(MESSAGE_INFO_DESCR, "[Leilao] " .. table.concat(l, " | ") .. ". Lances no site (Comunidade > Leilao de casas).")
	end
	return false
end
cmd:register()
