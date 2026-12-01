-- FolgaOt: Retching Horror (Hunt 4 - Vem pra Melhor, level 400+). Aparencia 588 (a original).
local mType = Game.createMonsterType("Retching Horror")
local monster = {}
monster.description = "a retching horror"
monster.experience = 4100
monster.outfit = {lookType = 588}

monster.health = 5300
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 180

monster.changeTarget = {interval = 4000, chance = 10}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	illusionable = false,
	convinceable = false,
	pushable = false,
	canpushitems = true,
	canpushcreatures = true,
	targetDistance = 3,
	staticAttackChance = 90,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{text = "Espere por nos, vermezinho...", yell = false},
	{text = "Nos vamos te devorar...", yell = false},
	{text = "Horrraa!", yell = true},
	{text = "Meus besourinhos, vao, comam, festejem.", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 100000, maxCount = 6},
	{id = "great mana potion", chance = 18000, maxCount = 2},
	{id = "great health potion", chance = 18000, maxCount = 2},
	{id = "brown mushroom", chance = 15000, maxCount = 3},
	{id = "fire sword", chance = 4000},
	{id = "beastslayer axe", chance = 4000},
	{id = "crown shield", chance = 4000},
	{id = "mercenary sword", chance = 3000},
	{id = "spiked squelcher", chance = 3000},
	{id = "underworld rod", chance = 3000},
	{id = "wand of starstorm", chance = 3000},
	{id = "tower shield", chance = 1200},
	{id = "onyx flail", chance = 1200},
	{id = "steel boots", chance = 400},
	{id = "butcher's axe", chance = 400},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 60, skill = 120, effect = CONST_ME_DRAWBLOOD},
	-- arrow
	{name = "combat", interval = 2000, chance = 15, minDamage = 0, maxDamage = -200, range = 7, target = true, type = COMBAT_PHYSICALDAMAGE, shootEffect = CONST_ANI_ARROW, effect = CONST_ME_DRAWBLOOD},
	-- green stars: fogo
	{name = "combat", interval = 2000, chance = 15, minDamage = -200, maxDamage = -400, range = 7, target = true, type = COMBAT_FIREDAMAGE, shootEffect = CONST_ANI_GREENSTAR, effect = CONST_ME_FIREAREA},
	-- ball: roubo de vida em area no alvo
	{name = "combat", interval = 2000, chance = 12, minDamage = -100, maxDamage = -300, range = 7, radius = 3, target = true, type = COMBAT_LIFEDRAIN, effect = CONST_ME_GREEN_RINGS},
	-- paralisa
	{name = "speed", interval = 2000, chance = 8, speed = -600, range = 7, target = true, duration = 4000, effect = CONST_ME_MAGIC_RED},
}

monster.defenses = {
	defense = 40,
	armor = 74,
	{name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 100, maxDamage = 200, effect = CONST_ME_MAGIC_BLUE},
}

-- dano recebido da imagem: fisico 95%, fogo 15%, morte 78%, energia 103%, gelo 85% (terra: imune)
monster.elements = {
	{type = COMBAT_PHYSICALDAMAGE, percent = 5},
	{type = COMBAT_FIREDAMAGE, percent = 85},
	{type = COMBAT_DEATHDAMAGE, percent = 22},
	{type = COMBAT_ENERGYDAMAGE, percent = -3},
	{type = COMBAT_ICEDAMAGE, percent = 15},
}

monster.immunities = {
	{type = "earth", combat = true, condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
