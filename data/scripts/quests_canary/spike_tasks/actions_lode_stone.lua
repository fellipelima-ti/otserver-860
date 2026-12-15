-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local area = {
	Position(32152, 32502, 11),
	Position(32365, 32725, 12),
}

local spikeTasksStone = Action()

function spikeTasksStone.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local currentProgress = player:getStorageValue(QS["Storage.Quest.U10_20.SpikeTaskQuest.Spike_Middle_Charge_Main"])
	if currentProgress == 3 then
		return false
	end

	if not target or type(target) ~= "userdata" or not target:isItem() or (target:getId() ~= 39217) then
		return false
	end

	if target:getId() == 39217 then
		target:transform(39379)
		target:decay()
	end

	local itemId = item:getId()

	if itemId == 39207 then -- FolgaOt: o Canary comparava com o id de cliente (19207)
		item:transform(39216)
		player:setStorageValue(QS["Storage.Quest.U10_20.SpikeTaskQuest.Spike_Middle_Charge_Main"], 1) -- Define o progresso inicial
	elseif itemId == 39216 then
		local useCount = player:getStorageValue(QS["Storage.Quest.U10_20.SpikeTaskQuest.Spike_Middle_Charge_Main"])
		if useCount == -1 then
			useCount = 0
		end

		useCount = useCount + 1
		player:setStorageValue(QS["Storage.Quest.U10_20.SpikeTaskQuest.Spike_Middle_Charge_Main"], useCount)

		if useCount == 3 then -- Corrigido para checar se o uso é 3
			item:transform(39218)
			player:setStorageValue(QS["Storage.Quest.U10_20.SpikeTaskQuest.Spike_Middle_Charge_Main"], 3) -- Finaliza a missão
			return true
		end
	end

	if math.random(100) > 60 then
		local livre = Position.getFreePosition(area[1], area[2])
		if livre then player:teleportTo(livre) end
	end

	return toPosition:sendMagicEffect(12)
end

local itemIds = { 39207, 39216 }

for _, id in ipairs(itemIds) do
	spikeTasksStone:id(id)
end

spikeTasksStone:register()
