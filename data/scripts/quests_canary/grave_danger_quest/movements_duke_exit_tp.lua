-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local duke_exit_tp = MoveEvent()

function duke_exit_tp.onStepIn(creature, item, position, fromPosition)
	if not creature:isPlayer() then
		return false
	end

	creature:removeCondition(CONDITION_OUTFIT)

	return true
end

QC.aid_M(duke_exit_tp, 14561)
duke_exit_tp:register()
