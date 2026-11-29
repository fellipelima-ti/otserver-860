--[[
	FolgaOt - ajustes para o site MyAAC (instalar-site.sh)
	O MyAAC cria os personagens-modelo ("Sorcerer Sample" etc.) na posicao 1000, 1000, que nao
	existe no nosso mapa. Personagens criados pelo site copiam o modelo, entao ao ligar o servidor
	os modelos vao para a posicao 0, 0, 0 (= templo da cidade, igual ao criar-conta.sh).
]]

local ajuste = GlobalEvent("FolgaOtSiteModelos")

function ajuste.onStartup()
	-- Thais (cidade 7) e a cidade principal
	db.query("UPDATE `players` SET `posx` = 0, `posy` = 0, `posz` = 0, `town_id` = 7 " ..
		"WHERE `name` IN ('Rook Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample') AND (`posx` <> 0 OR `town_id` <> 7)")

	-- personagens criados pelo site tambem nascem em Thais (configuracao "Towns List" do MyAAC)
	local r = db.storeQuery("SELECT 1 FROM `information_schema`.`tables` WHERE `table_schema` = DATABASE() AND `table_name` = 'myaac_settings'")
	if r then
		result.free(r)
		local s = db.storeQuery("SELECT `id` FROM `myaac_settings` WHERE `name` = 'core' AND `key` = 'character_towns'")
		if s then
			result.free(s)
			db.query("UPDATE `myaac_settings` SET `value` = '7' WHERE `name` = 'core' AND `key` = 'character_towns'")
		else
			db.query("INSERT INTO `myaac_settings` (`name`, `key`, `value`) VALUES ('core', 'character_towns', '7')")
		end

		-- tema do site: folgaot (so se ninguem escolheu outro tema no painel do MyAAC)
		local t = db.storeQuery("SELECT `id` FROM `myaac_settings` WHERE `name` = 'core' AND `key` = 'template'")
		if t then
			result.free(t)
		else
			db.query("INSERT INTO `myaac_settings` (`name`, `key`, `value`) VALUES ('core', 'template', 'folgaot')")
		end
	end
	return true
end

ajuste:register()
