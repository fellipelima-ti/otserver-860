-- FolgaOt: familiares invocados pelas magias "Summon ... Familiar" (data/scripts/spells/tibia_atual.lua)
local FAMILIARES = {
	-- aparencias oficiais do Tibia atual: Grovebeast, Skullfrost, Emberwing e Thundergiant
	{"Familiar do Druida", 993, COMBAT_ICEDAMAGE, CONST_ANI_SMALLICE, CONST_ME_ICEATTACK},
	{"Familiar do Cavaleiro", 991, COMBAT_PHYSICALDAMAGE, nil, CONST_ME_DRAWBLOOD},
	{"Familiar do Paladino", 992, COMBAT_HOLYDAMAGE, CONST_ANI_SMALLHOLY, CONST_ME_HOLYDAMAGE},
	{"Familiar do Feiticeiro", 994, COMBAT_FIREDAMAGE, CONST_ANI_FIRE, CONST_ME_FIREATTACK},
}

for _, f in ipairs(FAMILIARES) do
	local nome, look, tipo, projetil, efeito = unpack(f)
	local mType = Game.createMonsterType(nome)
	local monster = {}
	monster.description = "um " .. nome:lower()
	monster.experience = 0
	monster.outfit = {lookType = look}
	monster.health = 3000
	monster.maxHealth = 3000
	monster.race = "blood"
	monster.corpse = 0
	monster.speed = 260
	monster.changeTarget = {interval = 4000, chance = 20}
	monster.flags = {
		summonable = false, attackable = true, hostile = true, illusionable = false,
		convinceable = false, pushable = false, canpushitems = true, canpushcreatures = true,
		targetDistance = projetil and 3 or 1, staticAttackChance = 90,
	}
	monster.attacks = {
		{name = "melee", interval = 2000, attack = 60, skill = 60},
		{name = "combat", interval = 2000, chance = 40, minDamage = -80, maxDamage = -220, range = 7, target = true, type = tipo, shootEffect = projetil, effect = efeito},
	}
	monster.defenses = {
		defense = 30,
		armor = 30,
		{name = "combat", interval = 3000, chance = 20, type = COMBAT_HEALING, minDamage = 100, maxDamage = 250, effect = CONST_ME_MAGIC_BLUE},
	}
	mType:register(monster)
end
