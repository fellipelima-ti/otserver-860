--[[
	FolgaOt - equipe (GMs)

	Os personagens da equipe ficam na tabela folgaot_equipe do banco (nao se perde nas atualizacoes).
	Ao logar, o servidor deixa o personagem como God (grupo 6) e a conta como tipo God, sem precisar
	mexer no banco com o personagem deslogado.

	Na VPS:   ./virar-gm.sh "Nome Do Personagem"        (poe na equipe)
	No jogo:  /equipe                                   (God: lista a equipe)
	          /equipe add Nome   |   /equipe tirar Nome  (God)
]]

local GRUPO_GOD = 6

local instalar = GlobalEvent("FolgaOtEquipeInstalar")
function instalar.onStartup()
	db.query("CREATE TABLE IF NOT EXISTS `folgaot_equipe` (`name` varchar(255) NOT NULL, PRIMARY KEY (`name`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4")
	return true
end
instalar:register()

local function naEquipe(nome)
	local r = db.storeQuery("SELECT 1 FROM `folgaot_equipe` WHERE `name` = " .. db.escapeString(nome))
	if r then
		result.free(r)
		return true
	end
	return false
end

local login = CreatureEvent("FolgaOtEquipeLogin")
function login.onLogin(player)
	if not naEquipe(player:getName()) then
		return true
	end
	if player:getGroup():getId() ~= GRUPO_GOD then
		player:setGroup(Group(GRUPO_GOD))
	end
	if player:getAccountType() < ACCOUNT_TYPE_GOD then
		player:setAccountType(ACCOUNT_TYPE_GOD)
		db.query("UPDATE `accounts` SET `type` = " .. ACCOUNT_TYPE_GOD .. " WHERE `id` = " .. player:getAccountId())
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, "[Equipe] Voce esta como GM God. Comandos: /kit, /speed 2000, /vip Nome, dias, /coins Nome, qtd, /i item, qtd")
	return true
end
login:register()

local cmd = TalkAction("/equipe")
function cmd.onSay(player, words, param)
	if player:getGroup():getId() < GRUPO_GOD then
		return true
	end
	local acao, nome = (param or ""):match("^%s*(%S*)%s*(.-)%s*$")
	acao = (acao or ""):lower()
	if (acao == "add" or acao == "tirar") and nome ~= "" then
		if acao == "add" then
			db.query("INSERT IGNORE INTO `folgaot_equipe` (`name`) VALUES (" .. db.escapeString(nome) .. ")")
			local alvo = Player(nome)
			if alvo then
				alvo:setGroup(Group(GRUPO_GOD))
				alvo:setAccountType(ACCOUNT_TYPE_GOD)
				alvo:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Equipe] Agora voce e GM God.")
			end
			player:sendTextMessage(MESSAGE_INFO_DESCR, nome .. " entrou na equipe (vale a partir de agora / do proximo login).")
		else
			db.query("DELETE FROM `folgaot_equipe` WHERE `name` = " .. db.escapeString(nome))
			db.query("UPDATE `players` SET `group_id` = 1 WHERE `name` = " .. db.escapeString(nome))
			player:sendTextMessage(MESSAGE_INFO_DESCR, nome .. " saiu da equipe (vale no proximo login).")
		end
		return false
	end
	local lista = {}
	local r = db.storeQuery("SELECT `name` FROM `folgaot_equipe` ORDER BY `name`")
	if r then
		repeat
			lista[#lista + 1] = result.getString(r, "name")
		until not result.next(r)
		result.free(r)
	end
	player:sendTextMessage(MESSAGE_INFO_DESCR, "Equipe: " .. (#lista > 0 and table.concat(lista, ", ") or "(ninguem)") .. ". Use /equipe add Nome ou /equipe tirar Nome.")
	return false
end
cmd:separator(" ")
cmd:register()
