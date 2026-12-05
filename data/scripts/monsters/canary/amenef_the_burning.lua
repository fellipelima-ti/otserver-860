-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Amenef the Burning")
local monster = {}

monster.description = "Amenef the Burning"
monster.experience = 21500
monster.outfit = {
	lookType = 541,
	lookHead = 113,
	lookBody = 114,
	lookLegs = 113,
	lookFeet = 113,
	lookAddons = 1,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 2103,
	bossRace = RARITY_ARCHFOE,
}

monster.health = 26000
monster.maxHealth = 26000
monster.race = "blood"
monster.corpse = 51646
monster.speed = 115
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 100,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = true,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 70,
	targetDistance = 1,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = true,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.light = {
	level = 0,
	color = 0,
}

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ id = "crystal coin", chance = 4494, maxCount = 1 },
	{ id = 9813, chance = 1392 },
	{ id = 9810, chance = 1203 },
	{ id = "guardian halberd", chance = 1139 },
	{ id = 2213, chance = 886 }, -- dwarven ring
	{ id = "mastermind potion", chance = 823 },
	{ id = "doublet", chance = 633 },
	{ id = "knight armor", chance = 570 },
	{ id = 43529, chance = 506 }, -- ring of blue plasma
	{ id = "epee", chance = 443 },
	{ id = "underworld rod", chance = 443 },
	{ id = "knight axe", chance = 380 },
	{ id = "springsprout rod", chance = 380 },
	{ id = "wand of cosmic energy", chance = 316 },
	{ id = "wand of inferno", chance = 316 },
	{ id = 7632, chance = 253 }, -- giant shimmering pearl (green)
	{ id = "spellbook of warding", chance = 253 },
	{ id = "violet gem", chance = 253 },
	{ id = "wand of starstorm", chance = 253 },
	{ id = "amber staff", chance = 190 },
	{ id = "assassin dagger", chance = 190 },
	{ id = "blue gem", chance = 190 },
	{ id = "eye-embroidered veil", chance = 190 },
	{ id = "warrior's axe", chance = 190 },
	{ id = "focus cape", chance = 127 },
	{ id = "noble axe", chance = 127 },
	{ id = "sacred tree amulet", chance = 127 },
	{ id = "golden mask", chance = 63 },
	{ id = "mercenary sword", chance = 63 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -150, maxDamage = -510 },
	{ name = "firering", interval = 2000, chance = 10, minDamage = -300, maxDamage = -600, target = false },
	{ name = "firex", interval = 2000, chance = 15, minDamage = -450, maxDamage = -750, target = false },
	{ name = "combat", interval = 2000, chance = 17, type = COMBAT_FIREDAMAGE, minDamage = -300, maxDamage = -600, radius = 2, effect = CONST_ME_FIREATTACK, target = false },
	{ name = "combat", interval = 2000, chance = 10, type = COMBAT_ENERGYDAMAGE, minDamage = -500, maxDamage = -750, length = 3, spread = 0, effect = CONST_ME_ENERGYHIT, target = false },
}

monster.defenses = {
	defense = 60,
	armor = 82,
	--	mitigation = ???,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 15 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -20 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
