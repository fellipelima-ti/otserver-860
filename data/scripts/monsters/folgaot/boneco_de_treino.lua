-- FolgaOt: boneco de treino da cidade VIP Folgaria (nao ataca, nao da experiencia, se cura sozinho)
local mType = Game.createMonsterType("Boneco de Treino")
local monster = {}
monster.description = "um boneco de treino"
monster.experience = 0
monster.outfit = {lookTypeEx = 1442}

monster.health = 1000000
monster.maxHealth = monster.health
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

monster.voices = {
	interval = 15000,
	chance = 10,
	{text = "Bata mais forte!", yell = false},
	{text = "So isso?", yell = false},
}

monster.attacks = {}

monster.defenses = {
	defense = 0,
	armor = 0,
	{name = "combat", interval = 2000, chance = 100, type = COMBAT_HEALING, minDamage = 5000, maxDamage = 5000},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "outfit", condition = true},
	{type = "drunk", condition = true},
}

mType:register(monster)
