-- FolgaOt: eventos da camada de compatibilidade do Canary (data/scripts/lib/extra_canary.lua)
-- CreatureEvent, GlobalEvent e EventCallback ficam aqui porque nao podem ser registrados nos arquivos de lib.

-- creatureOnCombat: dano em jogador (onHealthChange registrado no login) e ataque de jogador em monstro (onTargetCombat)
-- damage segue o Canary: valores negativos para dano
function CanaryCombate(caster, alvo, pd, pt, sd, st)
	local lista = CanaryCallbacks.creatureOnCombat
	if #lista == 0 then return pd, pt, sd, st end
	local damage = {primary = {value = -pd, type = pt}, secondary = {value = -sd, type = st}}
	for _, cb in ipairs(lista) do
		local ok, err = pcall(cb.creatureOnCombat, caster, alvo, damage)
		if not ok then print(">> [Erro] creatureOnCombat " .. cb.nome .. ": " .. tostring(err)) end
	end
	return -damage.primary.value, damage.primary.type, -damage.secondary.value, damage.secondary.type
end

local danoJogador = CreatureEvent("CanaryCombateJogador")
function danoJogador.onHealthChange(creature, attacker, pd, pt, sd, st, origin)
	if attacker and attacker:isMonster() and (pd > 0 or sd > 0) and pt ~= COMBAT_HEALING then
		return CanaryCombate(attacker, creature, pd, pt, sd, st)
	end
	return pd, pt, sd, st
end
danoJogador:register()

local loginCombate = CreatureEvent("CanaryCombateLogin")
function loginCombate.onLogin(player)
	player:registerEvent("CanaryCombateJogador")
	return true
end
loginCombate:register()

local ataqueJogador = EventCallback
ataqueJogador.onTargetCombat = function(creature, target)
	if creature and target and creature:isPlayer() and target:isMonster() and #CanaryCallbacks.creatureOnCombat > 0 then
		CanaryCombate(creature, target, 0, COMBAT_NONE, 0, COMBAT_NONE)
	end
	return RETURNVALUE_NOERROR
end
ataqueJogador:register()

-- monsterOnDropLoot: junto com o onDropLoot nosso
local largarLoot = EventCallback
largarLoot.onDropLoot = function(monster, corpse)
	for _, cb in ipairs(CanaryCallbacks.monsterOnDropLoot) do
		local ok, err = pcall(cb.monsterOnDropLoot, monster, corpse)
		if not ok then print(">> [Erro] monsterOnDropLoot " .. cb.nome .. ": " .. tostring(err)) end
	end
	return nil
end
largarLoot:register()

-- playerOnThink: a cada segundo para cada jogador online
local pensar = GlobalEvent("CanaryPlayerOnThink")
function pensar.onThink(interval)
	local lista = CanaryCallbacks.playerOnThink
	if #lista == 0 then return true end
	for _, player in ipairs(Game.getPlayers()) do
		for _, cb in ipairs(lista) do
			local ok, err = pcall(cb.playerOnThink, player, 1000)
			if not ok then print(">> [Erro] playerOnThink " .. cb.nome .. ": " .. tostring(err)) end
		end
	end
	return true
end
pensar:interval(1000)
pensar:register()

-- dano nos monstros: imunidade, defesa extra (1% a menos de dano por ponto, ate 80%) e reflexo por elemento
local extraDano = CreatureEvent("CanaryExtraDano")
function extraDano.onHealthChange(creature, attacker, pd, pt, sd, st, origin)
	local d = CanaryMonstro[creature:getId()]
	if not d or pt == COMBAT_HEALING then
		return pd, pt, sd, st
	end
	if d.imune then
		return 0, pt, 0, st
	end
	if d.defesa > 0 then
		local fator = 1 - math.min(d.defesa, 80) / 100
		pd, sd = math.floor(pd * fator), math.floor(sd * fator)
	end
	if attacker and attacker ~= creature then
		local refl = math.floor(pd * (d.reflexo[pt] or 0) / 100 + sd * (d.reflexo[st] or 0) / 100)
		if refl > 0 then
			doTargetCombatHealth(creature, attacker, COMBAT_UNDEFINEDDAMAGE or COMBAT_PHYSICALDAMAGE, -refl, -refl, CONST_ME_NONE)
		end
	end
	return pd, pt, sd, st
end
extraDano:register()

local limpar = CreatureEvent("CanaryExtraLimpar")
function limpar.onDeath(creature) CanaryMonstro[creature:getId()] = nil return true end
limpar:register()

