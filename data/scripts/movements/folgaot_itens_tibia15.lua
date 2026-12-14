-- FolgaOt: equipar os itens do Tibia atual (gerado por tools/estender_itens.py; nao edite a mao)
local function registrar(tipo, slot, level, vocacoes, ids)
	local ev = MoveEvent()
	ev:type(tipo)
	if tipo == "equip" then
		function ev.onEquip(player, item, s, isCheck) return true end
	else
		function ev.onDeEquip(player, item, s, isCheck) return true end
	end
	ev:slot(slot)
	if tipo == "equip" and level > 0 then ev:level(level) end
	if tipo == "equip" then
		for i, v in ipairs(vocacoes) do ev:vocation(v, true, i == #vocacoes) end
	end
	ev:id(unpack(ids))
	ev:register()
end

registrar("equip", "hand", 0, {}, {20171})
registrar("deequip", "hand", 0, {}, {20171})
registrar("equip", "hand", 300, {"Druid", "Elder Druid"}, {19529})
registrar("deequip", "hand", 300, {"Druid", "Elder Druid"}, {19529})
registrar("equip", "hand", 300, {"Knight", "Elite Knight"}, {19523, 19524, 19525, 19526, 19527})
registrar("deequip", "hand", 300, {"Knight", "Elite Knight"}, {19523, 19524, 19525, 19526, 19527})
registrar("equip", "hand", 300, {"Sorcerer", "Master Sorcerer"}, {19528})
registrar("deequip", "hand", 300, {"Sorcerer", "Master Sorcerer"}, {19528})
registrar("equip", "legs", 210, {}, {20185})
registrar("deequip", "legs", 210, {}, {20185})
registrar("equip", "ring", 400, {"Knight", "Elite Knight"}, {59177})
registrar("deequip", "ring", 400, {"Knight", "Elite Knight"}, {59177})
