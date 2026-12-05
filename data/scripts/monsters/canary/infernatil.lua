-- FolgaOt: monstro do Canary (opentibiabr), convertido por tools/importar_monstros.py
local mType = Game.createMonsterType("Infernatil")
local monster = {}

monster.description = "Infernatil"
monster.experience = 30000
monster.outfit = {
	lookType = 35,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.health = 110000
monster.maxHealth = 110000
monster.race = "fire"
monster.corpse = 2916
monster.speed = 330
monster.manaCost = 0

monster.changeTarget = {
	interval = 2000,
	chance = 15,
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
	staticAttackChance = 95,
	targetDistance = 1,
	runHealth = 3000,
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
	maxSummons = 4,
	summons = {
		{ name = "hellfire fighter", chance = 8, interval = 1000, count = 3 },
	},
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Worship Zathroth pathetic mortal!", yell = false },
	{ text = "Your soul will be mine!", yell = false },
	{ text = "ASHES TO ASHES!", yell = true },
	{ text = "YOU WILL ALL BURN!", yell = true },
	{ text = "THE DAY OF RECKONING IS AT HAND!", yell = true },
	{ text = "BOW TO THE POWER OF THE RUTHLESS SEVEN!", yell = true },
}

monster.loot = {
	{ id = 2142, chance = 3500 }, -- ancient amulet
	{ id = 2231, chance = 9000 }, -- big bone
	{ id = 2144, chance = 15000, maxCount = 15 }, -- black pearl
	{ id = 2158, chance = 1500 }, -- blue gem
	{ id = 2195, chance = 4000 }, -- boots of haste
	{ id = 2192, chance = 2500 }, -- crystal ball
	{ id = 2125, chance = 1500 }, -- crystal necklace
	{ id = 2124, chance = 5500 }, -- crystal ring
	{ id = 2520, chance = 15500 }, -- demon shield
	{ id = 2462, chance = 11000 }, -- devil helmet
	{ id = 2387, chance = 20000 }, -- double axe
	{ id = 2434, chance = 4500 }, -- dragon hammer
	{ id = 2167, chance = 13500 }, -- energy ring
	{ id = 2432, chance = 17000 }, -- fire axe
	{ id = 2393, chance = 12500 }, -- giant sword
	{ id = 2148, chance = 99900, maxCount = 100 }, -- gold coin
	{ id = 2148, chance = 88800, maxCount = 100 }, -- gold coin
	{ id = 2148, chance = 77700, maxCount = 100 }, -- gold coin
	{ id = 2148, chance = 66600, maxCount = 100 }, -- gold coin
	{ id = 2179, chance = 8000 }, -- gold ring
	{ id = 2470, chance = 5000 }, -- golden legs
	{ id = 2033, chance = 7500 }, -- golden mug
	{ id = 2418, chance = 4500 }, -- golden sickle
	{ id = 2155, chance = 1500 }, -- green gem
	{ id = 2396, chance = 7500 }, -- ice rapier
	{ id = 2177, chance = 1000 }, -- life crystal
	{ id = 2162, chance = 11500 }, -- magic light wand
	{ id = 2472, chance = 3000 }, -- magic plate armor
	{ id = 2514, chance = 7500 }, -- mastermind shield
	{ id = 2164, chance = 5000 }, -- might ring
	{ id = 2178, chance = 4000 }, -- mind stone
	{ id = 2186, chance = 3500 }, -- moonlight rod
	{ id = 2176, chance = 12000 }, -- orb
	{ id = 2171, chance = 4500 }, -- platinum amulet
	{ id = 2200, chance = 4500 }, -- protection amulet
	{ id = 1982, chance = 2600 }, -- purple tome
	{ id = 2214, chance = 13000 }, -- ring of healing
	{ id = 2123, chance = 3500 }, -- ring of the sky
	{ id = 2170, chance = 13000 }, -- silver amulet
	{ id = 2402, chance = 15500 }, -- silver dagger
	{ id = 2436, chance = 5000 }, -- skull staff
	{ id = 2150, chance = 13500, maxCount = 20 }, -- small amethyst
	{ id = 2145, chance = 9500, maxCount = 5 }, -- small diamond
	{ id = 2149, chance = 15500, maxCount = 10 }, -- small emerald
	{ id = 2146, chance = 13500, maxCount = 10 }, -- small sapphire
	{ id = 2182, chance = 3500 }, -- snakebite rod
	{ id = 2165, chance = 9500 }, -- stealth ring
	{ id = 2197, chance = 4000 }, -- stone skin amulet
	{ id = 2174, chance = 2500 }, -- strange symbol
	{ id = 2151, chance = 14000, maxCount = 7 }, -- talon
	{ id = 2112, chance = 14500 }, -- teddy bear
	{ id = 2421, chance = 13500 }, -- thunder hammer
	{ id = 2377, chance = 20000 }, -- two handed sword
	{ id = 2185, chance = 3500 }, -- necrotic rod
	{ id = 10018, chance = 100 }, -- voodoo doll
	{ id = 2188, chance = 2500 }, -- wand of decay
	{ id = 2143, chance = 12500, maxCount = 15 }, -- white pearl
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, skill = 210, attack = 260 },
	-- fire
	{ name = "condition", type = CONDITION_FIRE, interval = 1000, chance = 7, minDamage = -800, maxDamage = -1200, range = 2, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_BLOCKHIT, target = false },
	{ name = "combat", interval = 1000, chance = 7, type = COMBAT_PHYSICALDAMAGE, minDamage = -250, maxDamage = -750, radius = 6, effect = CONST_ME_EXPLOSIONHIT, target = false },
	{ name = "combat", interval = 1000, chance = 50, type = COMBAT_FIREDAMAGE, minDamage = -200, maxDamage = -500, radius = 5, effect = CONST_ME_BLOCKHIT, target = false },
	{ name = "firefield", interval = 1000, chance = 4, radius = 8, effect = CONST_ME_EXPLOSIONHIT, target = false },
	{ name = "combat", interval = 1000, chance = 34, type = COMBAT_FIREDAMAGE, minDamage = -350, maxDamage = -850, range = 7, radius = 7, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREAREA, target = true },
	{ name = "combat", interval = 1000, chance = 13, type = COMBAT_FIREDAMAGE, minDamage = -500, maxDamage = -1000, length = 8, spread = 3, effect = CONST_ME_EXPLOSIONHIT, target = false },
	{ name = "combat", interval = 1000, chance = 10, type = COMBAT_FIREDAMAGE, minDamage = -300, maxDamage = -1500, length = 8, spread = 3, effect = CONST_ME_FIREAREA, target = false },
}

monster.defenses = {
	defense = 150,
	armor = 165,
	--	mitigation = ???,
	{ name = "combat", interval = 1000, chance = 15, type = COMBAT_HEALING, minDamage = 5000, maxDamage = 10000, effect = CONST_ME_MAGIC_BLUE, target = false },
	{ name = "combat", interval = 1000, chance = 25, type = COMBAT_HEALING, minDamage = 2000, maxDamage = 3000, effect = CONST_ME_MAGIC_BLUE, target = false },
	{ name = "speed", interval = 1000, chance = 10, speedChange = 1800, effect = CONST_ME_MAGIC_RED, target = false, duration = 4000 },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 100 },
	{ type = COMBAT_EARTHDAMAGE, percent = 100 },
	{ type = COMBAT_FIREDAMAGE, percent = 100 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = -5 },
	{ type = COMBAT_DEATHDAMAGE, percent = 100 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
