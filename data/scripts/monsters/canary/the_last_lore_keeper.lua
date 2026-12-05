-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("The Last Lore Keeper")
local monster = {}

monster.description = "the last lore keeper"
monster.experience = 45000
monster.outfit = {
	lookType = 939,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}


monster.health = 750000
monster.maxHealth = 750000
monster.race = "undead"
monster.corpse = 6028
monster.speed = 225
monster.manaCost = 0

monster.changeTarget = {
	interval = 2000,
	chance = 8,
}

monster.bosstiary = {
	bossRaceId = 1304,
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
	runHealth = 340,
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

monster.summon = {
	maxSummons = 6,
	summons = {
		{ name = "sword of vengeance", chance = 50, interval = 2000, count = 6 },
	},
}

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ id = 36119, chance = 3000, maxCount = 3 }, -- blue crystal shard
	{ id = 2148, chance = 50320, maxCount = 200 }, -- gold coin
	{ id = 2152, chance = 50320, maxCount = 35 }, -- platinum coin
	{ id = 42721, chance = 3000, maxCount = 3 }, -- gold token
	{ id = 5909, chance = 3000, maxCount = 4 }, -- white piece of cloth
	{ id = 36120, chance = 3000, maxCount = 3 }, -- violet crystal shard
	{ id = 7632, chance = 500 }, -- giant shimmering pearl (green)
	{ id = 2154, chance = 1000 }, -- yellow gem
	{ id = 2149, chance = 3000, maxCount = 20 }, -- small emerald
	{ id = 7450, chance = 150, unique = true }, -- hammer of prophecy
	{ id = 5880, chance = 3000, maxCount = 2 }, -- iron ore
	{ id = 10549, chance = 1000 }, -- ancient stone
	{ id = 2466, chance = 1000 }, -- golden armor
	{ id = 8472, chance = 3000, maxCount = 10 }, -- great spirit potion
	{ id = 40079, chance = 400 }, -- crude umbral hammer
	{ id = 42193, chance = 3000 }, -- onyx chip
	{ id = 10577, chance = 1000 }, -- mystical hourglass
	{ id = 5887, chance = 1000 }, -- piece of royal steel
	{ id = 43533, chance = 3000 }, -- ring of red plasma
	{ id = 8473, chance = 3000, maxCount = 5 }, -- ultimate health potion
	{ id = 42516, chance = 10000, maxCount = 4 }, -- silver token
	{ id = 7590, chance = 70000, maxCount = 10 }, -- great mana potion
	{ id = 2146, chance = 250, maxCount = 20 }, -- small sapphire
	{ id = 2156, chance = 9300, maxCount = 1 }, -- red gem
	{ id = 9971, chance = 7692, maxCount = 2 }, -- gold ingot
	{ id = 42194, chance = 2200, maxCount = 2 }, -- opal
	{ id = 2155, chance = 12800, maxCount = 2 }, -- green gem
	{ id = 9970, chance = 2680, maxCount = 20 }, -- small topaz
	{ id = 2147, chance = 2030, maxCount = 20 }, -- small ruby
	{ id = 5904, chance = 3000 }, -- magic sulphur
	{ id = 2150, chance = 14700, maxCount = 20 }, -- small amethyst
	{ id = 5891, chance = 7692 }, -- enchanted chicken wing
	{ id = 2436, chance = 8300 }, -- skull staff
	{ id = 2153, chance = 2340, maxCount = 1 }, -- violet gem
	{ id = 7437, chance = 14000 }, -- sapphire hammer
	{ id = 8857, chance = 700 }, -- silkweaver bow
	{ id = 8879, chance = 200 }, -- voltage armor
	{ id = 2518, chance = 900 }, -- bonelord shield
	{ id = 8904, chance = 2500 }, -- spellscroll of prophecies
	{ id = 7418, chance = 380 }, -- nightmare blade
	{ id = 36160, chance = 620 }, -- crystalline sword
	{ id = 5809, chance = 820 }, -- soul stone
	{ id = 44971, chance = 500 }, -- forbidden tome
	{ id = 44972, chance = 800 }, -- key to knowledge
	{ id = 40080, chance = 400 }, -- umbral hammer
	{ id = 44954, chance = 400 }, -- part of a rune
	{ id = 43375, chance = 3000, maxCount = 5 }, -- supreme health potion
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, skill = 140, attack = 80 },
	{ name = "combat", interval = 2000, chance = 7, type = COMBAT_PHYSICALDAMAGE, minDamage = -650, maxDamage = -900, length = 8, spread = 0, effect = CONST_ME_EXPLOSIONAREA, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_LIFEDRAIN, minDamage = -850, maxDamage = -2260, length = 10, spread = 0, effect = CONST_ME_MAGIC_RED, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_LIFEDRAIN, minDamage = -640, maxDamage = -800, radius = 5, effect = CONST_ME_SMALLCLOUDS, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ENERGYDAMAGE, minDamage = -420, maxDamage = -954, length = 8, spread = 0, effect = CONST_ME_PURPLEENERGY, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = -640, maxDamage = -800, radius = 5, effect = CONST_ME_STONES, target = true },
	{ name = "medusa paralyze", interval = 2000, chance = 20, target = false },
}

monster.defenses = {
	defense = 50,
	armor = 50,
	{ name = "combat", interval = 2000, chance = 25, type = COMBAT_HEALING, minDamage = 1500, maxDamage = 3000, effect = CONST_ME_MAGIC_GREEN, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 20 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 20 },
	{ type = COMBAT_EARTHDAMAGE, percent = 20 },
	{ type = COMBAT_FIREDAMAGE, percent = 20 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 20 },
	{ type = COMBAT_HOLYDAMAGE, percent = 20 },
	{ type = COMBAT_DEATHDAMAGE, percent = 20 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
