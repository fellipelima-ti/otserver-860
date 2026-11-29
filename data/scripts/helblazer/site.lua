--[[
	FolgaOt - ajustes para o site MyAAC (instalar-site.sh)
	O MyAAC cria os personagens-modelo ("Sorcerer Sample" etc.) na posicao 1000, 1000, que nao
	existe no nosso mapa. Personagens criados pelo site copiam o modelo, entao ao ligar o servidor
	os modelos vao para a posicao 0, 0, 0 (= templo da cidade, igual ao criar-conta.sh).
]]

local ajuste = GlobalEvent("FolgaOtSiteModelos")

function ajuste.onStartup()
	db.query("UPDATE `players` SET `posx` = 0, `posy` = 0, `posz` = 0, `town_id` = 1 " ..
		"WHERE `name` IN ('Rook Sample', 'Sorcerer Sample', 'Druid Sample', 'Paladin Sample', 'Knight Sample') AND `posx` <> 0")
	return true
end

ajuste:register()
