-- FolgaOt: varinhas e cajados do Tibia atual (gerado por tools/estender_itens.py; nao edite a mao)
local function varinha(id, level, mana, minimo, maximo, elemento, vocacoes)
	local w = Weapon(WEAPON_WAND)
	w:id(id)
	w:level(level)
	w:mana(mana)
	w:damage(minimo, maximo)
	if elemento ~= "" then w:element(elemento) end
	for i, v in ipairs(vocacoes) do w:vocation(v, true, i == #vocacoes) end
	w:register()
end

varinha(19528, 300, 21, 95, 115, "death", {"Sorcerer", "Master Sorcerer"})
varinha(19529, 300, 20, 90, 110, "earth", {"Druid", "Elder Druid"})
