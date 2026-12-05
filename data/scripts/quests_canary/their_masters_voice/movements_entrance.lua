-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local entrance = MoveEvent()

function entrance.onStepIn(creature, item, toPosition, fromPosition)
	return Entrance_onStepIn(creature, item, toPosition, fromPosition)
end

entrance:type("stepin")
QC.aid_M(entrance, 47710)
entrance:register()
