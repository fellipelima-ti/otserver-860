--[[
	FolgaOt - acoes de quest em itens comuns (relogio, waterskin, garrafas, portas...)
	O TFS so aceita um script por item. A quest chama folgaotAcaoQuest({ids}, funcao) em vez de registrar o item, e o
	script comum do item (fluids, watch, doors) chama folgaotTentarAcaoQuest primeiro: se a funcao da quest devolver
	true ela cuidou do uso; senao o item faz o que sempre fez.
]]
ACOES_QUEST = ACOES_QUEST or {}

function folgaotAcaoQuest(ids, fn)
	for _, id in ipairs(ids) do
		ACOES_QUEST[id] = ACOES_QUEST[id] or {}
		table.insert(ACOES_QUEST[id], fn)
	end
end

function folgaotTentarAcaoQuest(player, item, fromPosition, target, toPosition, isHotkey)
	for _, fn in ipairs(ACOES_QUEST[item:getId()] or {}) do
		if fn(player, item, fromPosition, target, toPosition, isHotkey) then
			return true
		end
	end
	return false
end
