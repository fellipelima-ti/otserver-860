-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Yirkas Blue Scales")
local monster = {}

monster.description = "Yirkas Blue Scales"
monster.experience = 4900
monster.outfit = {
	lookType = 1196,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 1982,
	bossRace = RARITY_ARCHFOE,
}

monster.health = 6300
monster.maxHealth = 6300
monster.race = "blood"
monster.corpse = 51409
monster.speed = 190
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
	staticAttackChance = 90,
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
	{ id = 51559, chance = 100000, minCount = 1, maxCount = 6 }, -- blue goanna scale
	{ id = 2152, chance = 100000, minCount = 1, maxCount = 17 }, -- platinum coin
	{ id = 8473, chance = 100000, minCount = 1, maxCount = 5 }, -- ultimate health potion
	{ id = 9971, chance = 11540 }, -- gold ingot
	{ id = 44392, chance = 8790 }, -- gemmed figurine
	{ id = 54102, chance = 8240 }, -- yirkas' egg
	{ id = 51340, chance = 6590 }, -- lizard heart
	{ id = 2155, chance = 3850 }, -- green gem
	{ id = 2158, chance = 3300 }, -- blue gem
	{ id = 7894, chance = 3300 }, -- magma legs
	{ id = 5741, chance = 3300 }, -- skull helmet
	{ id = 2393, chance = 2750 }, -- giant sword
	{ id = 7422, chance = 2750 }, -- jade hammer
	{ id = 2454, chance = 2750 }, -- war axe
	{ id = 7404, chance = 2200 }, -- assassin dagger
	{ id = 2179, chance = 2200 }, -- gold ring
	{ id = 43531, chance = 2200 }, -- ring of green plasma
	{ id = 2472, chance = 1650 }, -- magic plate armor
	{ id = 2520, chance = 1100 }, -- demon shield
	{ id = 7440, chance = 1100 }, -- mastermind potion
	{ id = 34247, chance = 1100 }, -- ornate crossbow
	{ id = 11355, chance = 1100 }, -- spellweaver's robe
	{ id = 7382, chance = 550 }, -- demonrage sword
	{ id = 8902, chance = 550 }, -- spellbook of mind control
	{ id = 41168, chance = 550 }, -- alloy legs
	{ id = 53778, chance = 360 }, -- raw watermelon tourmaline
	{ id = 54258, chance = 360 }, -- red silk flower
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -100, condition = { type = CONDITION_POISON, totalDamage = 15, interval = 4000 } },
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_EARTHDAMAGE, minDamage = -400, maxDamage = -500, length = 3, spread = 0, effect = CONST_ME_POISONAREA, target = false },
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_ENERGYDAMAGE, minDamage = -250, maxDamage = -350, range = 3, radius = 3, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYHIT, target = true },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ENERGYDAMAGE, minDamage = -400, maxDamage = -500, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYAREA, target = true },
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_ENERGYDAMAGE, minDamage = -200, maxDamage = -300, radius = 4, effect = CONST_ME_ENERGYAREA, target = false },
}

monster.defenses = {
	defense = 78,
	armor = 78,
	--	mitigation = ???,
	{ name = "speed", interval = 2000, chance = 5, speedChange = 350, effect = CONST_ME_MAGIC_RED, target = false, duration = 5000 },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 15 },
	{ type = COMBAT_EARTHDAMAGE, percent = 40 },
	{ type = COMBAT_FIREDAMAGE, percent = 10 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
