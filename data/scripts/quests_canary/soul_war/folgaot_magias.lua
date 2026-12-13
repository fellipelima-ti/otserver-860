-- FolgaOt: magias de monstro da Soul War que o Canary faz com recursos que o nosso TFS nao tem
-- (corrente de dano COMBAT_PARAM_CHAIN_EFFECT, CONDITION_ROOTED, CONDITION_FEARED) e "Heal Malice",
-- que o Soul Cage usa mas nao existe nem no Canary. O dano de cada uma vem do arquivo do monstro (minDamage/maxDamage).

-- corrente: acerta o alvo e pula para ate (maxAlvos - 1) jogadores perto do ultimo acertado
local function corrente(creature, var, combat, maxAlvos, distancia, efeitoPulo)
	local alvo = Creature(variantToNumber(var)) or creature:getTarget()
	if not alvo then
		return false
	end
	local acertados = {[alvo:getId()] = true}
	local atual = alvo
	combat:execute(creature, numberToVariant(alvo:getId()))
	for _ = 2, maxAlvos do
		local proximo
		local pos = atual:getPosition()
		for _, c in ipairs(Game.getSpectators(pos, false, true, distancia, distancia, distancia, distancia)) do
			if not acertados[c:getId()] and not Tile(c:getPosition()):hasFlag(TILESTATE_PROTECTIONZONE)
					and pos:isSightClear(c:getPosition()) then
				proximo = c
				break
			end
		end
		if not proximo then
			break
		end
		pos:sendDistanceEffect(proximo:getPosition(), CONST_ANI_ENERGY)
		proximo:getPosition():sendMagicEffect(efeitoPulo)
		acertados[proximo:getId()] = true
		combat:execute(creature, numberToVariant(proximo:getId()))
		atual = proximo
	end
	return true
end

local correntes = {
	{"death chain", COMBAT_DEATHDAMAGE, CONST_ME_MORTAREA, CONST_ME_MORTAREA, 2, 3},
	{"energy chain", COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ME_PURPLEENERGY, 2, 3},
	{"extended energy chain", COMBAT_ENERGYDAMAGE, CONST_ME_ENERGYHIT, CONST_ME_PURPLEENERGY, 3, 3},
	{"extended fire chain", COMBAT_FIREDAMAGE, CONST_ME_FIREATTACK, CONST_ME_FIREATTACK, 3, 3},
	{"extended holy chain", COMBAT_HOLYDAMAGE, CONST_ME_HOLYDAMAGE, CONST_ME_HOLYDAMAGE, 3, 3},
	{"ice chain", COMBAT_ICEDAMAGE, CONST_ME_ICEATTACK, CONST_ME_ICEAREA, 2, 3},
	{"poison chain", COMBAT_EARTHDAMAGE, CONST_ME_GREEN_RINGS, CONST_ME_GREEN_RINGS, 2, 3},
}
for i, c in ipairs(correntes) do
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_TYPE, c[2])
	combat:setParameter(COMBAT_PARAM_EFFECT, c[3])
	local spell = Spell("instant")
	function spell.onCastSpell(creature, var)
		return corrente(creature, var, combat, c[5], c[6], c[4])
	end
	spell:name(c[1])
	spell:words("###folgaot_corrente_" .. i)
	spell:needLearn(true)
	spell:needTarget(true)
	spell:isAggressive(true)
	spell:blockWalls(true)
	spell:register()
end

-- root: prende o alvo no lugar por 3 segundos
do
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_SMALLPLANTS)
	combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_EARTH)
	local preso = Condition(CONDITION_PARALYZE)
	preso:setParameter(CONDITION_PARAM_TICKS, 3000)
	preso:setFormula(-1, 0, -1, 0)
	combat:addCondition(preso)
	local spell = Spell("instant")
	function spell.onCastSpell(creature, var)
		return combat:execute(creature, var)
	end
	spell:name("root")
	spell:words("###folgaot_root")
	spell:blockWalls(true)
	spell:needTarget(true)
	spell:needLearn(true)
	spell:register()
end

-- soulwars fear: depois de 2 s o alvo corre sozinho para longe do monstro por 3 s
do
	local function fugir(pid, cid, passos)
		local p = Player(pid)
		local c = Creature(cid)
		if not p or passos <= 0 then
			return
		end
		local pos = p:getPosition()
		local origem = c and c:getPosition() or pos
		local opcoes = {}
		for _, d in ipairs({DIRECTION_NORTH, DIRECTION_EAST, DIRECTION_SOUTH, DIRECTION_WEST}) do
			local alvo = Position(pos)
			alvo:getNextPosition(d)
			local tile = Tile(alvo)
			if tile and not tile:hasFlag(TILESTATE_BLOCKSOLID) and not tile:getTopCreature() and alvo:getDistance(origem) > pos:getDistance(origem) then
				opcoes[#opcoes + 1] = d
			end
		end
		if #opcoes > 0 then
			p:move(opcoes[math.random(#opcoes)])
		end
		addEvent(fugir, 500, pid, cid, passos - 1)
	end
	local spell = Spell("instant")
	function spell.onCastSpell(creature, var)
		local alvo = Player(variantToNumber(var)) or (creature:getTarget() and creature:getTarget():getPlayer())
		if not alvo then
			return false
		end
		creature:getPosition():sendMagicEffect(CONST_ME_SMOKE)
		local pid, cid = alvo:getId(), creature:getId()
		addEvent(function()
			local p = Player(pid)
			if p then
				p:getPosition():sendMagicEffect(CONST_ME_YALAHARIGHOST)
				p:sendTextMessage(MESSAGE_STATUS_SMALL, "Voce esta apavorado!")
				fugir(pid, cid, 6)
			end
		end, 2000)
		return true
	end
	spell:name("soulwars fear")
	spell:words("###folgaot_fear")
	spell:blockWalls(true)
	spell:needTarget(true)
	spell:needLearn(true)
	spell:register()
end

-- Heal Malice: o Soul Cage cura o Goshnar's Malice enquanto estiver vivo
do
	local spell = Spell("instant")
	function spell.onCastSpell(creature, var)
		local malice = Creature("Goshnar's Malice")
		if not malice then
			return false
		end
		local cura = math.floor(malice:getMaxHealth() * 0.005)
		malice:addHealth(cura)
		creature:getPosition():sendDistanceEffect(malice:getPosition(), CONST_ANI_HOLY)
		malice:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		return true
	end
	spell:name("Heal Malice")
	spell:words("###folgaot_heal_malice")
	spell:needLearn(true)
	spell:register()
end
