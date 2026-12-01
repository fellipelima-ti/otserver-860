-- FolgaOt: Feral Sphinx (Hunt 5 - Sou de Isave). Aparencia 1188 pintada de preto e vermelho.
local mType = Game.createMonsterType("Feral Sphinx")
local monster = {}
monster.description = "a feral sphinx"
monster.experience = 8450
monster.outfit = {lookType = 1188, lookHead = 57, lookBody = 94, lookLegs = 114, lookFeet = 0}

monster.health = 9800
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 6080
monster.speed = 160

monster.changeTarget = {interval = 4000, chance = 10}

monster.flags = {
	summonable = false, attackable = true, hostile = true, illusionable = false,
	convinceable = false, pushable = false, canpushitems = true, canpushcreatures = true,
	targetDistance = 1, staticAttackChance = 90,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{text = "Eu nao sou tao gentil quanto as minhas irmas!", yell = false},
}

monster.loot = {
	{id = "platinum coin", chance = 100000, maxCount = 3},
	{id = "small sapphire", chance = 12000, maxCount = 2},
	{id = "dragon necklace", chance = 8000},
	{id = "magma amulet", chance = 8000},
	{id = "red gem", chance = 8000},
	{id = "wand of inferno", chance = 8000},
	{id = "small enchanted emerald", chance = 5000, maxCount = 2},
	{id = "fire axe", chance = 3000},
	{id = "magma boots", chance = 3000},
	{id = "magma legs", chance = 3000},
	{id = "magma monocle", chance = 3000},
	{id = "green gem", chance = 3000},
	{id = "blue gem", chance = 3000},
	{id = "wand of draconia", chance = 3000},
}

monster.attacks = {
	{name = "melee", interval = 2000, attack = 70, skill = 115, effect = CONST_ME_DRAWBLOOD},
	{name = "combat", interval = 2000, chance = 14, minDamage = -350, maxDamage = -550, range = 7, target = true, type = COMBAT_FIREDAMAGE, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREATTACK},
	{name = "combat", interval = 2000, chance = 12, minDamage = -350, maxDamage = -500, length = 7, spread = 3, type = COMBAT_FIREDAMAGE, effect = CONST_ME_FIREAREA},
	{name = "combat", interval = 2000, chance = 12, minDamage = -300, maxDamage = -500, range = 7, radius = 3, target = true, type = COMBAT_ENERGYDAMAGE, shootEffect = CONST_ANI_ENERGYBALL, effect = CONST_ME_ENERGYAREA},
	{name = "combat", interval = 2000, chance = 10, minDamage = -100, maxDamage = -460, length = 7, spread = 0, type = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYAREA},
}

monster.defenses = {
	defense = 45,
	armor = 90,
	{name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 200, maxDamage = 450, effect = CONST_ME_MAGIC_BLUE},
}

-- dano recebido da imagem: fogo 80%, morte 115%, sagrado 80%, gelo 115%
monster.elements = {
	{type = COMBAT_FIREDAMAGE, percent = 20},
	{type = COMBAT_DEATHDAMAGE, percent = -15},
	{type = COMBAT_HOLYDAMAGE, percent = 20},
	{type = COMBAT_ICEDAMAGE, percent = -15},
}

monster.immunities = {
	{type = "paralyze", condition = true},
	{type = "invisible", condition = true},
}

mType:register(monster)
