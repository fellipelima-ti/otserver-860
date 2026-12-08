-- FolgaOt: monstros da quest A Cripta dos Lendarios (data/scripts/helblazer/cripta_lendaria.lua)
-- Feitos para grupos de 10+ jogadores level 600+: os guardioes e o chefe batem forte, curam e resistem.

local function criar(nome, cfg)
	local mType = Game.createMonsterType(nome)
	local monster = {}
	monster.description = cfg.descricao or nome
	monster.experience = cfg.exp or 0
	monster.outfit = cfg.outfit
	monster.health = cfg.vida
	monster.maxHealth = cfg.vida
	monster.race = cfg.raca or "undead"
	monster.corpse = cfg.corpo or 0
	monster.speed = cfg.velocidade or 230
	monster.manaCost = 0
	monster.changeTarget = {interval = 3000, chance = 25}
	monster.strategiesTarget = {nearest = 60, health = 20, damage = 10, random = 10}
	monster.flags = {
		summonable = false, attackable = true, hostile = true, convinceable = false, pushable = false,
		rewardBoss = false, illusionable = false, canPushItems = true, canPushCreatures = true,
		staticAttackChance = 90, targetDistance = cfg.distancia or 1, runHealth = 0, healthHidden = false,
		isBlockable = false, canWalkOnEnergy = true, canWalkOnFire = true, canWalkOnPoison = true,
	}
	monster.light = {level = 4, color = cfg.luz or 215}
	monster.voices = {interval = 5000, chance = 10}
	for _, v in ipairs(cfg.falas or {}) do
		monster.voices[#monster.voices + 1] = {text = v, yell = true}
	end
	monster.loot = cfg.loot or {}
	monster.attacks = cfg.ataques
	monster.defenses = cfg.defesas or {defense = 150, armor = 150}
	monster.elements = cfg.elementos or {}
	monster.immunities = {
		{type = "paralyze", condition = true}, {type = "outfit", condition = true},
		{type = "invisible", condition = true}, {type = "drunk", condition = true},
		{type = "bleed", condition = false},
	}
	mType:register(monster)
end

local function elementos(forte, fraco)
	local t = {}
	for _, c in ipairs({COMBAT_PHYSICALDAMAGE, COMBAT_ENERGYDAMAGE, COMBAT_EARTHDAMAGE, COMBAT_FIREDAMAGE, COMBAT_ICEDAMAGE,
		COMBAT_HOLYDAMAGE, COMBAT_DEATHDAMAGE, COMBAT_LIFEDRAIN, COMBAT_MANADRAIN, COMBAT_DROWNDAMAGE}) do
		local p = 0
		if c == forte then p = 60 elseif c == fraco then p = -15 end
		t[#t + 1] = {type = c, percent = p}
	end
	return t
end

-- os 4 guardioes do Salao dos Selos (um por sala)
local GUARDIOES = {
	{nome = "Guardiao Lendario das Chamas", look = 1304, el = COMBAT_FIREDAMAGE, fraco = COMBAT_ICEDAMAGE, efeito = CONST_ME_FIREAREA, tiro = CONST_ANI_FIRE, luz = 199},
	{nome = "Guardiao Lendario do Gelo", look = 1305, el = COMBAT_ICEDAMAGE, fraco = COMBAT_FIREDAMAGE, efeito = CONST_ME_ICEAREA, tiro = CONST_ANI_ICE, luz = 71},
	{nome = "Guardiao Lendario da Terra", look = 1306, el = COMBAT_EARTHDAMAGE, fraco = COMBAT_ENERGYDAMAGE, efeito = CONST_ME_GREEN_RINGS, tiro = CONST_ANI_EARTH, luz = 30},
	{nome = "Guardiao Lendario do Trovao", look = 1307, el = COMBAT_ENERGYDAMAGE, fraco = COMBAT_EARTHDAMAGE, efeito = CONST_ME_ENERGYAREA, tiro = CONST_ANI_ENERGY, luz = 143},
}
for _, g in ipairs(GUARDIOES) do
	criar(g.nome, {
		descricao = g.nome:lower(), exp = 400000, vida = 1200000, luz = g.luz,
		outfit = {lookType = g.look},
		falas = {"NINGUEM PASSA PELO SELO!", "A CRIPTA E ETERNA!"},
		ataques = {
			{name = "melee", interval = 2000, chance = 100, minDamage = -900, maxDamage = -3200},
			{name = "combat", interval = 2000, chance = 30, type = g.el, minDamage = -1400, maxDamage = -2300, range = 7, radius = 4, shootEffect = g.tiro, effect = g.efeito, target = true},
			{name = "combat", interval = 3000, chance = 20, type = g.el, minDamage = -1800, maxDamage = -2800, length = 8, spread = 3, effect = g.efeito, target = false},
			{name = "combat", interval = 4000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = -1200, maxDamage = -2000, radius = 6, effect = CONST_ME_MORTAREA, target = false},
		},
		defesas = {defense = 160, armor = 160,
			{name = "combat", interval = 3000, chance = 20, type = COMBAT_HEALING, minDamage = 6000, maxDamage = 12000, effect = CONST_ME_MAGIC_BLUE, target = false},
		},
		elementos = elementos(g.el, g.fraco),
	})
end

-- Sentinelas do Labirinto (ondas enquanto o grupo puxa as alavancas)
criar("Sentinela da Cripta", {
	exp = 25000, vida = 60000, outfit = {lookType = 229, lookHead = 0, lookBody = 94, lookLegs = 79, lookFeet = 79},
	ataques = {
		{name = "melee", interval = 2000, chance = 100, minDamage = -300, maxDamage = -1400},
		{name = "combat", interval = 2000, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -600, maxDamage = -1100, range = 7, radius = 3, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA, target = true},
	},
	elementos = elementos(COMBAT_DEATHDAMAGE, COMBAT_HOLYDAMAGE),
})

-- chefe final e os fragmentos dele
criar("O Lendario Esquecido", {
	descricao = "o Lendario Esquecido", exp = 3000000, vida = 6000000, velocidade = 260, luz = 180,
	outfit = {lookType = 229, lookHead = 79, lookBody = 114, lookLegs = 114, lookFeet = 79},
	falas = {"EU FUI O PRIMEIRO HEROI DESTE MUNDO!", "VOCES NAO SAO DIGNOS DO MEU LEGADO!", "AS ARMAS LENDARIAS SAO MINHAS!"},
	ataques = {
		{name = "melee", interval = 2000, chance = 100, minDamage = -1500, maxDamage = -4500},
		{name = "combat", interval = 2000, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -2000, maxDamage = -3200, range = 7, radius = 5, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA, target = true},
		{name = "combat", interval = 3000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = -2200, maxDamage = -3500, length = 9, spread = 3, effect = CONST_ME_FIREAREA, target = false},
		{name = "combat", interval = 3000, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = -1800, maxDamage = -3000, radius = 7, effect = CONST_ME_ICETORNADO, target = false},
		{name = "combat", interval = 4000, chance = 15, type = COMBAT_MANADRAIN, minDamage = -1500, maxDamage = -2500, radius = 8, effect = CONST_ME_MAGIC_BLUE, target = false},
	},
	defesas = {defense = 180, armor = 180,
		{name = "combat", interval = 3000, chance = 20, type = COMBAT_HEALING, minDamage = 15000, maxDamage = 30000, effect = CONST_ME_MAGIC_GREEN, target = false},
		{name = "speed", interval = 2000, chance = 15, speedChange = 450, effect = CONST_ME_MAGIC_RED, target = false, duration = 6000},
	},
	elementos = elementos(COMBAT_DEATHDAMAGE, COMBAT_HOLYDAMAGE),
})

criar("Fragmento do Lendario", {
	exp = 60000, vida = 250000, velocidade = 200, outfit = {lookType = 229, lookHead = 0, lookBody = 114, lookLegs = 0, lookFeet = 0},
	falas = {"RENASCO SE NAO MORRERMOS JUNTOS!"},
	ataques = {
		{name = "melee", interval = 2000, chance = 100, minDamage = -500, maxDamage = -1800},
		{name = "combat", interval = 2000, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -700, maxDamage = -1300, range = 7, radius = 3, shootEffect = CONST_ANI_DEATH, effect = CONST_ME_MORTAREA, target = true},
	},
	elementos = elementos(COMBAT_DEATHDAMAGE, COMBAT_HOLYDAMAGE),
})

-- chefes das alas (um por ala; o da ultima e O Lendario Esquecido)
local CHEFES_ALAS = {
	{nome = "Carcereiro Lendario", look = 1306, el = COMBAT_DEATHDAMAGE, efeito = CONST_ME_MORTAREA, tiro = CONST_ANI_SUDDENDEATH},
	{nome = "Mestre das Engrenagens", look = 1305, el = COMBAT_ENERGYDAMAGE, efeito = CONST_ME_ENERGYAREA, tiro = CONST_ANI_ENERGY},
	{nome = "Rei Corrompido", look = 1307, el = COMBAT_EARTHDAMAGE, efeito = CONST_ME_GREEN_RINGS, tiro = CONST_ANI_EARTH},
	{nome = "Senhor do Abismo", look = 1304, el = COMBAT_FIREDAMAGE, efeito = CONST_ME_FIREAREA, tiro = CONST_ANI_FIRE},
	{nome = "Arquimago Arcano", look = 229, el = COMBAT_ICEDAMAGE, efeito = CONST_ME_ICEAREA, tiro = CONST_ANI_ICE},
}
for _, g in ipairs(CHEFES_ALAS) do
	criar(g.nome, {
		descricao = g.nome:lower(), exp = 1200000, vida = 2000000, velocidade = 250, luz = 180,
		outfit = {lookType = g.look, lookHead = 79, lookBody = 94, lookLegs = 79, lookFeet = 94},
		falas = {"VOCES NAO VAO PASSAR DESTA ALA!", "O LENDARIO ESQUECIDO ME DEU ESTE PODER!"},
		ataques = {
			{name = "melee", interval = 2000, chance = 100, minDamage = -1200, maxDamage = -3800},
			{name = "combat", interval = 2000, chance = 30, type = g.el, minDamage = -1600, maxDamage = -2700, range = 7, radius = 5, shootEffect = g.tiro, effect = g.efeito, target = true},
			{name = "combat", interval = 3000, chance = 20, type = g.el, minDamage = -2000, maxDamage = -3000, length = 9, spread = 3, effect = g.efeito, target = false},
			{name = "combat", interval = 4000, chance = 15, type = COMBAT_LIFEDRAIN, minDamage = -1200, maxDamage = -2200, radius = 7, effect = CONST_ME_MAGIC_RED, target = false},
		},
		defesas = {defense = 170, armor = 170,
			{name = "combat", interval = 3000, chance = 20, type = COMBAT_HEALING, minDamage = 10000, maxDamage = 20000, effect = CONST_ME_MAGIC_BLUE, target = false},
		},
		elementos = elementos(g.el, COMBAT_HOLYDAMAGE),
	})
end

criar("Guardiao do Trono", {
	exp = 150000, vida = 400000, outfit = {lookType = 1306, lookHead = 0, lookBody = 0, lookLegs = 0, lookFeet = 0},
	falas = {"O TRONO E DO REI!"},
	ataques = {
		{name = "melee", interval = 2000, chance = 100, minDamage = -700, maxDamage = -2600},
		{name = "combat", interval = 2000, chance = 25, type = COMBAT_EARTHDAMAGE, minDamage = -1000, maxDamage = -1800, range = 7, radius = 4, shootEffect = CONST_ANI_EARTH, effect = CONST_ME_GREEN_RINGS, target = true},
	},
	elementos = elementos(COMBAT_EARTHDAMAGE, COMBAT_FIREDAMAGE),
})

criar("Cristal Arcano", {
	exp = 0, vida = 200000, velocidade = 0, outfit = {lookTypeEx = 8633},
	ataques = {
		{name = "combat", interval = 3000, chance = 40, type = COMBAT_ICEDAMAGE, minDamage = -800, maxDamage = -1500, radius = 5, effect = CONST_ME_ICEAREA, target = false},
	},
	elementos = elementos(COMBAT_ICEDAMAGE, COMBAT_FIREDAMAGE),
})
