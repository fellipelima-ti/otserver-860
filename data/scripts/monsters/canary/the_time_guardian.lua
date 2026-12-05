-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Time Guardian")
local monster = {}

monster.description = "The Time Guardian"
monster.experience = 50000
monster.outfit = {
	lookType = 945,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}


monster.health = 150000
monster.maxHealth = 150000
monster.race = "undead"
monster.corpse = 45085
monster.speed = 170
monster.manaCost = 0

monster.changeTarget = {
	interval = 2000,
	chance = 5,
}

monster.bosstiary = {
	bossRaceId = 1290,
	bossRace = RARITY_ARCHFOE,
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
	{ text = "This place is sacred!", yell = false },
}

monster.loot = {
	{ id = 2148, chance = 100000, maxCount = 100 }, -- gold coin
	{ id = 2148, chance = 100000, maxCount = 100 }, -- gold coin
	{ id = 2152, chance = 100000, maxCount = 25 }, -- platinum coin
	{ id = 2150, chance = 100000, maxCount = 10 }, -- small amethyst
	{ id = 2145, chance = 100000, maxCount = 10 }, -- small diamond
	{ id = 2149, chance = 100000, maxCount = 10 }, -- small emerald
	{ id = 2147, chance = 100000, maxCount = 10 }, -- small ruby
	{ id = 9970, chance = 100000, maxCount = 10 }, -- small topaz
	{ id = 7590, chance = 100000, maxCount = 5 }, -- great mana potion
	{ id = 8472, chance = 100000, maxCount = 10 }, -- great spirit potion
	{ id = 8473, chance = 100000, maxCount = 10 }, -- ultimate health potion
	{ id = 36119, chance = 100000, maxCount = 3 }, -- blue crystal shard
	{ id = 36121, chance = 100000, maxCount = 3 }, -- green crystal shard
	{ id = 36120, chance = 100000, maxCount = 3 }, -- violet crystal shard
	{ id = 7439, chance = 100000 }, -- berserk potion
	{ id = 2158, chance = 100000 }, -- blue gem
	{ id = 2155, chance = 100000 }, -- green gem
	{ id = 32306, chance = 2000 }, -- leather whip
	{ id = 12410, chance = 2000 }, -- luminous orb
	{ id = 5904, chance = 2000 }, -- magic sulphur
	{ id = 7894, chance = 1000 }, -- magma legs
	{ id = 7440, chance = 2000 }, -- mastermind potion
	{ id = 2214, chance = 2000 }, -- ring of healing
	{ id = 2153, chance = 2000 }, -- violet gem
	{ id = 2154, chance = 2000 }, -- yellow gem
	{ id = 11240, chance = 1000 }, -- guardian boots
	{ id = 2436, chance = 1000 }, -- skull staff
	{ id = 2197, chance = 1000 }, -- stone skin amulet
	{ id = 11240, chance = 1000 }, -- guardian boots
	{ id = 44956, chance = 500, unique = true }, -- part of a rune
	{ id = 8904, chance = 1000 }, -- spellscroll of prophecies
	{ id = 5809, chance = 100, unique = true }, -- soul stone
	{ id = 2539, chance = 100 }, -- phoenix shield
	{ id = 7417, chance = 100 }, -- runed sword
	{ id = 42721, chance = 100000 }, -- gold token
	{ id = 42516, chance = 100000 }, -- silver token
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, skill = 190, attack = 300 },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = -600, maxDamage = -780, range = 7, radius = 4, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYHIT, target = true },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_ENERGYDAMAGE, minDamage = -600, maxDamage = -780, length = 9, spread = 0, effect = CONST_ME_ENERGYHIT, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_ENERGYDAMAGE, minDamage = -600, maxDamage = -780, length = 9, spread = 0, effect = CONST_ME_ENERGYAREA, target = false },
	-- energy damage
	{ name = "condition", type = CONDITION_ENERGY, interval = 2000, chance = 20, minDamage = -2000, maxDamage = -2000, radius = 7, effect = CONST_ME_BLOCKHIT, target = false },
	-- bleed
	{ name = "condition", type = CONDITION_BLEEDING, interval = 2000, chance = 20, minDamage = -2000, maxDamage = -2000, length = 9, spread = 0, effect = CONST_ME_BLOCKHIT, target = false },
}

monster.defenses = {
	defense = 70,
	armor = 70,
	--	mitigation = ???,
	{ name = "time guardian", interval = 2000, chance = 10, target = false },
	{ name = "time guardiann", interval = 2000, chance = 10, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 80 },
	{ type = COMBAT_EARTHDAMAGE, percent = 80 },
	{ type = COMBAT_FIREDAMAGE, percent = 80 },
	{ type = COMBAT_LIFEDRAIN, percent = 80 },
	{ type = COMBAT_MANADRAIN, percent = 80 },
	{ type = COMBAT_DROWNDAMAGE, percent = 80 },
	{ type = COMBAT_ICEDAMAGE, percent = 80 },
	{ type = COMBAT_HOLYDAMAGE, percent = 80 },
	{ type = COMBAT_DEATHDAMAGE, percent = 80 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
