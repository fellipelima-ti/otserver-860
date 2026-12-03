-- FolgaOt: Saco de Pancada do Centro de Treino VIP (parado, nao bate, nao da experiencia nem loot e nao morre)
local mType = Game.createMonsterType("Saco de Pancada")
local monster = {}
monster.description = "um saco de pancada"
monster.experience = 0
monster.outfit = {lookTypeEx = 5787}
monster.health = 1000000
monster.maxHealth = 1000000
monster.race = "undead"
monster.corpse = 0
monster.speed = 0
monster.changeTarget = {interval = 60000, chance = 0}
monster.flags = {
	summonable = false,
	attackable = true,
	hostile = false,
	illusionable = false,
	convinceable = false,
	pushable = false,
	canpushitems = false,
	canpushcreatures = false,
	targetDistance = 1,
	staticAttackChance = 100,
}
monster.loot = {}
monster.attacks = {}
monster.defenses = {
	defense = 0,
	armor = 0,
	-- volta a vida toda o tempo: nunca morre
	{name = "combat", interval = 1000, chance = 100, type = COMBAT_HEALING, minDamage = 1000000, maxDamage = 1000000},
}
monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
	{type = "drunk", condition = true},
	{type = "outfit", condition = true},
}
mType:register(monster)
