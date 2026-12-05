-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local setting = {
	[23698] = {
		storage = QS["Storage.Quest.U8_4.InServiceOfYalahar.WarGolemsMachine2"],
		destination = Position(32869, 31312, 11),
	},
	[23699] = {
		storage = QS["Storage.Quest.U8_4.InServiceOfYalahar.WarGolemsMachine1"],
		destination = Position(32881, 31312, 11),
	},
	[23702] = {
		destination = Position(32876, 31321, 10),
	},
	[23703] = {
		destination = Position(32875, 31321, 10),
	},
}

local yalaharMachineWarGolems = MoveEvent()

function yalaharMachineWarGolems.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	local machine = setting[QC.aid_of(item)]
	if not machine then
		return true
	end

	if machine.storage and QC.gsv(machine.storage) ~= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The machines are not activated.")
		player:teleportTo(Position(32875, 31321, 10))
		position:sendMagicEffect(CONST_ME_POFF)
		return true
	end

	player:teleportTo(machine.destination)
	position:sendMagicEffect(CONST_ME_ENERGYHIT)
	machine.destination:sendMagicEffect(CONST_ME_ENERGYHIT)
	return true
end

yalaharMachineWarGolems:type("stepin")

for index, value in pairs(setting) do
	QC.aid_M(yalaharMachineWarGolems, index)
end

yalaharMachineWarGolems:register()
