-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Goshnar's Megalomania Blue")
local monster = {}

monster.name = "Goshnar's Megalomania"
monster.description = "Goshnar's Megalomania"
monster.experience = 3000000
monster.outfit = {
	lookType = 1337,
}

monster.health = 620000
monster.maxHealth = 620000
monster.race = "undead"
monster.corpse = 53889
monster.speed = 0
monster.manaCost = 0
monster.maxSummons = 4

monster.bosstiary = {
	bossRaceId = 1969,
	bossRace = RARITY_NEMESIS,
}

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 80,
	health = 10,
	damage = 10,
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
	staticAttackChance = 80,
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
	{ id = "crystal coin", chance = 55000, minCount = 70, maxCount = 75 },
	{ id = 7632, chance = 1150 }, -- giant shimmering pearl (green)
	{ id = "giant sapphire", chance = 10000, maxCount = 1 },
	{ id = "giant topaz", chance = 10000, maxCount = 1 },
	{ id = "violet gem", chance = 6000, maxCount = 1 },
	{ id = "blue gem", chance = 10000, maxCount = 3 },
	{ id = 2156, chance = 10000, maxCount = 3 }, -- red gem
	{ id = "green gem", chance = 10000, maxCount = 3 },
	{ id = "yellow gem", chance = 10000, maxCount = 3 },
	{ id = "white gem", chance = 6000, maxCount = 3 },
	{ id = "dragon figurine", chance = 10000, maxCount = 1 },
	{ id = "bullseye potion", chance = 15000, minCount = 10, maxCount = 25 },
	{ id = "mastermind potion", chance = 15000, minCount = 10, maxCount = 25 },
	{ id = "berserk potion", chance = 15000, minCount = 10, maxCount = 25 },
	{ id = "ultimate mana potion", chance = 18000, minCount = 50, maxCount = 100 },
	{ id = "supreme health potion", chance = 18000, minCount = 50, maxCount = 100 },
	{ id = "ultimate spirit potion", chance = 18000, minCount = 50, maxCount = 100 },
	{ id = "figurine of malice", chance = 400 },
	{ id = "figurine of cruelty", chance = 400 },
	{ id = "figurine of hatred", chance = 400 },
	{ id = "figurine of greed", chance = 400 },
	{ id = "figurine of spite", chance = 400 },
	{ id = "figurine of megalomania", chance = 400 },
	{ id = "megalomania's skull", chance = 400 },
	{ id = "megalomania's essence", chance = 400 },
	{ id = "bag you desire", chance = 100 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -400, maxDamage = -2225 },
	{ name = "megalomania blue", interval = 6000, chance = 100, target = true },
	{ name = "combat", interval = 30000, chance = 100, type = COMBAT_LIFEDRAIN, minDamage = -1000, maxDamage = -1500, length = 8, radius = 5, spread = 0, effect = CONST_ME_PINK_ENERGY_SPARK, target = true },
}

monster.defenses = {
	defense = 55,
	armor = 55,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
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

local intervalBetweenExecutions = 10000

local zone = Zone.getByName("boss.goshnar's-megalomania-purple")
local zonePositions = zone:getPositions()



mType:register(monster)
