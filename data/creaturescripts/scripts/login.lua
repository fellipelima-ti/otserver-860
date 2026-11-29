function onLogin(player)
	local serverName = configManager.getString(configKeys.SERVER_NAME)
	local loginStr = "Bem-vindo ao " .. serverName .. "!"
	if player:getLastLoginSaved() <= 0 then
		loginStr = loginStr .. " Escolha o seu outfit. Para viajar entre cidades, fale com o Marinheiro Folga no porto. !tp leva as hunts."
		player:sendOutfitWindow()
	else
		if loginStr ~= "" then
			player:sendTextMessage(MESSAGE_STATUS_DEFAULT, loginStr)
		end

		loginStr = string.format("Sua ultima visita ao %s: %s. Viagens: Marinheiro Folga no porto. Hunts: !tp.", serverName, os.date("%d/%m/%Y %X", player:getLastLoginSaved()))
	end
	player:sendTextMessage(MESSAGE_STATUS_DEFAULT, loginStr)

	-- FolgaOt: promocao nao depende de premium, a vocacao fica como esta salva.

	-- Events
	player:registerEvent("PlayerDeath")
	player:registerEvent("DropLoot")
	return true
end
