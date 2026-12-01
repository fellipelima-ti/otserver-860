-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Maxxenius")
local monster = {}

monster.description = "Maxxenius"
monster.experience = 55000
monster.outfit = {
	lookType = 1142,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 320000
monster.maxHealth = 320000
monster.race = "blood"
monster.corpse = 50151
monster.speed = 125
monster.manaCost = 0


monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.bosstiary = {
	bossRaceId = 1697,
	bossRace = RARITY_NEMESIS,
}

monster.strategiesTarget = {
	nearest = 70,
	health = 10,
	damage = 10,
	random = 10,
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
	{ id = 43529, chance = 14290 }, -- ring of blue plasma
	{ id = 43529, chance = 3570 }, -- ring of blue plasma
	{ id = 43531, chance = 10710 }, -- ring of green plasma
	{ id = 43533, chance = 14290 }, -- ring of red plasma
	{ id = 43533, chance = 7140 }, -- ring of red plasma
	{ id = 43542, chance = 14290 }, -- collar of blue plasma
	{ id = 43542, chance = 3570 }, -- collar of blue plasma
	{ id = 43543, chance = 10710 }, -- collar of green plasma
	{ id = 43544, chance = 17860 }, -- collar of red plasma
	{ id = 2156, chance = 28570 }, -- red gem
	{ id = "abyss hammer", chance = 3570 },
	{ id = "berserk potion", chance = 28570, maxCount = 19 },
	{ id = "blue gem", chance = 10710 },
	{ id = "bullseye potion", chance = 10710 },
	{ id = "chaos mace", chance = 7140 },
	{ id = "crystal coin", chance = 14290, maxCount = 3 },
	{ id = "energized limb", chance = 3570 },
	{ id = "energy bar", chance = 82140 },
	{ id = "giant ruby", chance = 17860 },
	{ id = 7633, chance = 21430 }, -- giant shimmering pearl
	{ id = "gold ingot", chance = 14290 },
	{ id = "gold token", chance = 60710 },
	{ id = "green gem", chance = 28570 },
	{ id = "huge chunk of crude iron", chance = 42860 },
	{ id = "magic sulphur", chance = 3570 },
	{ id = "mastermind potion", chance = 42860, maxCount = 6 },
	{ id = "maxxenius head", chance = 7140 },
	{ id = "mysterious remains", chance = 85710 },
	{ id = "ornate locket", chance = 14290 },
	{ id = "piggy bank", chance = 89290 },
	{ id = "platinum coin", chance = 100000, maxCount = 6 },
	{ id = "pomegranate", chance = 21430 },
	{ id = "ring of the sky", chance = 7140 },
	{ id = "royal star", chance = 57140, maxCount = 194 },
	{ id = "silver token", chance = 96430, maxCount = 3 },
	{ id = "skull staff", chance = 21430 },
	{ id = "soul stone", chance = 14290 },
	{ id = "supreme health potion", chance = 85710, maxCount = 32 },
	{ id = "ultimate mana potion", chance = 42860, maxCount = 14 },
	{ id = "ultimate spirit potion", chance = 64290, maxCount = 20 },
	{ id = "violet gem", chance = 3570 },
	{ id = "yellow gem", chance = 50000, maxCount = 2 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -500, maxDamage = -1000 },
	{ name = "energy beam", interval = 2000, chance = 10, minDamage = -500, maxDamage = -1200, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYAREA, target = false },
	{ name = "energy wave", interval = 2000, chance = 10, minDamage = -500, maxDamage = -1200, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYAREA, target = false },
}

monster.defenses = {
	defense = 60,
	armor = 60,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 600 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 15 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 20 },
}

monster.heals = {
	{ type = COMBAT_ENERGYDAMAGE, percent = 500 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
