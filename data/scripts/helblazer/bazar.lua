--[[
	FolgaOt - Bazar de personagens (como o Char Bazaar do Tibia atual), pago em FolgaCoins (FOC)

	O site (pagina "Bazar", site/templates/folgaot/pages/bazar.php) cria os leiloes e recebe os lances.
	O servidor:
	  - cria a tabela folgaot_bazar;
	  - nao deixa entrar no jogo o personagem que esta a venda;
	  - quando o leilao acaba, entrega o personagem a conta de quem deu o maior lance e paga o vendedor
	    (o lance menos a taxa); sem lances, o personagem volta para o vendedor.
	As FOC do lance ja sairam da conta de quem deu o lance (o site devolve quando alguem cobre o lance).
]]

FOLGAOT_BAZAR = {
	taxa = 10, -- % do valor de venda que fica com o servidor
}

local ABERTO, VENDIDO, SEM_LANCE, CANCELADO = 0, 1, 2, 3

local function instalar()
	db.query([[CREATE TABLE IF NOT EXISTS `folgaot_bazar` (
		`id` int NOT NULL AUTO_INCREMENT,
		`player_id` int NOT NULL,
		`vendedor` int NOT NULL,
		`minimo` int NOT NULL,
		`lance` int NOT NULL DEFAULT 0,
		`comprador` int NOT NULL DEFAULT 0,
		`inicio` int NOT NULL,
		`fim` int NOT NULL,
		`estado` tinyint NOT NULL DEFAULT 0,
		`descricao` varchar(255) NOT NULL DEFAULT '',
		PRIMARY KEY (`id`), KEY (`player_id`), KEY (`estado`, `fim`)) ENGINE=InnoDB DEFAULT CHARSET=utf8]])
end

local function finalizar()
	local r = db.storeQuery("SELECT `id`, `player_id`, `vendedor`, `lance`, `comprador` FROM `folgaot_bazar` WHERE `estado` = " .. ABERTO .. " AND `fim` <= " .. os.time())
	if not r then
		return
	end
	local fins = {}
	repeat
		fins[#fins + 1] = {id = result.getNumber(r, "id"), pid = result.getNumber(r, "player_id"), vendedor = result.getNumber(r, "vendedor"),
			lance = result.getNumber(r, "lance"), comprador = result.getNumber(r, "comprador")}
	until not result.next(r)
	result.free(r)

	for _, l in ipairs(fins) do
		local online = Player(l.pid)
		if online then
			online:remove() -- nao deveria estar online (o login e bloqueado), mas por garantia
		end
		if l.comprador > 0 and l.lance > 0 then
			-- marca primeiro (so um servidor/rodada processa), depois entrega
			db.query(string.format("UPDATE `folgaot_bazar` SET `estado` = %d WHERE `id` = %d AND `estado` = %d", VENDIDO, l.id, ABERTO))
			local recebe = math.floor(l.lance * (100 - FOLGAOT_BAZAR.taxa) / 100)
			db.query(string.format("UPDATE `players` SET `account_id` = %d WHERE `id` = %d", l.comprador, l.pid))
			db.query(string.format("DELETE FROM `guild_membership` WHERE `player_id` = %d", l.pid))
			db.query(string.format("UPDATE `accounts` SET `coins` = `coins` + %d WHERE `id` = %d", recebe, l.vendedor))
			print(string.format(">> [Bazar] personagem %d vendido por %d FOC (vendedor recebe %d)", l.pid, l.lance, recebe))
		else
			db.query(string.format("UPDATE `folgaot_bazar` SET `estado` = %d WHERE `id` = %d AND `estado` = %d", SEM_LANCE, l.id, ABERTO))
		end
	end
end

local iniciar = GlobalEvent("FolgaOtBazarInstalar")
function iniciar.onStartup()
	instalar()
	finalizar()
	return true
end
iniciar:register()

local tempo = GlobalEvent("FolgaOtBazar")
function tempo.onThink(interval)
	finalizar()
	return true
end
tempo:interval(60000)
tempo:register()

-- personagem a venda nao entra no jogo
local login = CreatureEvent("FolgaOtBazarLogin")
function login.onLogin(player)
	local r = db.storeQuery("SELECT `fim` FROM `folgaot_bazar` WHERE `player_id` = " .. player:getGuid() .. " AND `estado` = " .. ABERTO)
	if r then
		local fim = result.getNumber(r, "fim")
		result.free(r)
		if not player:getGroup():getAccess() then
			player:popupFYI(string.format("Este personagem esta a venda no Bazar do site ate %s.\nEnquanto o leilao estiver aberto ele nao pode entrar no jogo.",
				os.date("%d/%m/%Y %H:%M", fim)))
			addEvent(function(cid)
				local p = Player(cid)
				if p then
					p:remove()
				end
			end, 500, player:getId())
		end
	end
	return true
end
login:register()
