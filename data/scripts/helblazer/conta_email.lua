--[[
	FolgaOt - lembrete de confirmar o e-mail da conta
	Quem tem e-mail na conta e ainda nao confirmou ve um aviso ao entrar no jogo
	(confirmando, recebe a chave de recuperacao da conta).
]]
local temColuna = nil

local login = CreatureEvent("FolgaOtLembreteEmail")
function login.onLogin(player)
	if temColuna == nil then
		local c = db.storeQuery("SELECT 1 FROM `information_schema`.`columns` WHERE `table_schema` = DATABASE() AND `table_name` = 'accounts' AND `column_name` = 'email_verified'")
		temColuna = c ~= false and c ~= nil
		if c then
			result.free(c)
		end
	end
	if not temColuna then
		return true -- site (MyAAC) ainda nao instalado
	end
	local r = db.storeQuery("SELECT `email`, `email_verified` FROM `accounts` WHERE `id` = " .. player:getAccountId())
	if r then
		local email, ok = result.getString(r, "email"), result.getNumber(r, "email_verified")
		result.free(r)
		if email ~= "" and ok == 0 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Conta] Sua conta ainda nao foi confirmada. No site, entre na conta e va em Conta > Confirmar conta: voce recebe a chave de recuperacao (32 letras e numeros).")
		end
	end
	return true
end
login:register()
