--[[
	FolgaOt - Gnomprona como no Tibia atual (Primal Ordeal), a partir dos scripts do Canary

	- Jardins Primais (Hazard): data/scripts/helblazer/hazard.lua. Acesso pelo barco de Gnomprona.
	- Carrinhos de mina (ore wagon): clique para viajar entre as partes de Gnomprona.
	- Magma Bubble: alavanca na entrada do vulcao (andar 15). Derrota-lo libera o caminho para o The Primal Menace.
	- The Primal Menace: alavanca da sala do boss (andar 14; o teleporte ate ela so deixa passar quem derrotou o Magma Bubble).
	  A luta usa o nivel de hazard (hazard.lua) e libera o proximo nivel.
	As salas usam a alavanca de boss do Tibia atual (BossLever, data/scripts/lib/quests_canary.lua): o grupo fica nos
	pisos em frente da alavanca e quem puxa leva todos. O loot vai para cada participante (recompensa_boss.lua).
]]

local STORAGE_MAGMA = 61990 -- derrotou o Magma Bubble (libera o The Primal Menace)

-- ------------------------------------------------------------------ teleportes
local TELEPORTES = {
	{de = Position(33660, 32895, 14), para = Position(33669, 32933, 15)}, -- descida para a entrada do vulcao
	{de = Position(33671, 32933, 15), para = Position(33660, 32897, 14)},
	{de = Position(33658, 32919, 15), para = Position(33669, 32933, 15)}, -- saida da sala do Magma Bubble
	{de = Position(33714, 32797, 14), para = Position(33556, 32754, 14), precisa = STORAGE_MAGMA}, -- ate a alavanca do The Primal Menace
	{de = Position(33558, 32754, 14), para = Position(33714, 32799, 14)},
	{de = Position(33567, 32758, 15), para = Position(33520, 32871, 15)}, -- saida da sala do The Primal Menace
}

local teleporte = MoveEvent()
teleporte:type("stepin")
function teleporte.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	for _, t in ipairs(TELEPORTES) do
		if position == t.de then
			if t.precisa and player:getStorageValue(t.precisa) < 1 and not player:getGroup():getAccess() then
				player:teleportTo(fromPosition, true)
				fromPosition:sendMagicEffect(CONST_ME_POFF)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Voce ainda nao pode passar: derrote o Magma Bubble primeiro (alavanca na entrada do vulcao).")
				return true
			end
			player:teleportTo(t.para)
			t.para:sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end
	end
	return true
end
for _, t in ipairs(TELEPORTES) do
	teleporte:position(t.de)
end
teleporte:register()

-- ------------------------------------------------------------------ carrinhos de mina
local CARRINHOS = {
	{Position(33543, 32912, 15), Position(33637, 32841, 15)},
	{Position(33637, 32840, 15), Position(33543, 32913, 15)},
	{Position(33546, 32911, 15), Position(33765, 32909, 15)},
	{Position(33765, 32908, 15), Position(33546, 32912, 15)},
	{Position(33549, 32912, 15), Position(33563, 32862, 15)},
	{Position(33562, 32862, 15), Position(33549, 32913, 15)},
	{Position(33571, 32868, 15), Position(33592, 32909, 15)},
	{Position(33591, 32909, 15), Position(33571, 32869, 15)},
	{Position(33597, 32914, 15), Position(33662, 32976, 15)},
	{Position(33661, 32976, 15), Position(33597, 32913, 15)},
}

for _, c in ipairs(CARRINHOS) do
	local carrinho = Action()
	local destino = c[2]
	function carrinho.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		player:teleportTo(destino)
		destino:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
	QC.pos_A(carrinho, c[1])
	carrinho:register()
end

-- ------------------------------------------------------------------ Magma Bubble
local magma = BossLever({
	boss = {name = "Magma Bubble", position = Position(33654, 32909, 15)},
	requiredLevel = 500,
	playerPositions = {
		{pos = Position(33669, 32926, 15), teleport = Position(33655, 32917, 15), effect = CONST_ME_TELEPORT},
		{pos = Position(33669, 32927, 15), teleport = Position(33655, 32917, 15), effect = CONST_ME_TELEPORT},
		{pos = Position(33669, 32928, 15), teleport = Position(33655, 32917, 15), effect = CONST_ME_TELEPORT},
		{pos = Position(33669, 32929, 15), teleport = Position(33655, 32917, 15), effect = CONST_ME_TELEPORT},
		{pos = Position(33669, 32930, 15), teleport = Position(33655, 32917, 15), effect = CONST_ME_TELEPORT},
	},
	monsters = {
		{name = "Magma Crystal", pos = Position(33647, 32891, 15)},
		{name = "Magma Crystal", pos = Position(33647, 32926, 15)},
		{name = "Magma Crystal", pos = Position(33670, 32898, 15)},
	},
	specPos = {from = Position(33630, 32887, 15), to = Position(33672, 32921, 15)},
	exit = Position(33659, 32897, 14),
	timeToDefeat = 30 * 60,
})
magma:position(Position(33669, 32925, 15))
magma:register()

local magmaMorte = CreatureEvent("FolgaOtMagmaBubbleMorte")
function magmaMorte.onDeath(creature, corpse, killer, mostDamageKiller, lastHitUnjustified, mostDamageUnjustified)
	for cid in pairs(creature:getDamageMap()) do
		local player = Player(cid)
		if player and player:getStorageValue(STORAGE_MAGMA) < 1 then
			player:setStorageValue(STORAGE_MAGMA, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "[Gnomprona] Voce derrotou o Magma Bubble: o caminho para o The Primal Menace esta aberto.")
		end
	end
	return true
end
magmaMorte:register()

-- ------------------------------------------------------------------ The Primal Menace (sem tempo de espera, como no Tibia atual)
local menace = BossLever({
	boss = {name = "The Primal Menace", position = Position(33558, 32759, 15)},
	requiredLevel = 500,
	playerPositions = {
		{pos = Position(33548, 32752, 14), teleport = Position(33565, 32758, 15)},
		{pos = Position(33549, 32752, 14), teleport = Position(33565, 32758, 15)},
		{pos = Position(33550, 32752, 14), teleport = Position(33565, 32758, 15)},
		{pos = Position(33551, 32752, 14), teleport = Position(33565, 32758, 15)},
		{pos = Position(33552, 32752, 14), teleport = Position(33565, 32758, 15)},
	},
	specPos = {from = Position(33547, 32749, 15), to = Position(33570, 32769, 15)},
	exit = Position(33520, 32871, 15),
	timeToFightAgain = 1,
	timeToDefeat = 30 * 60,
})
menace:position(Position(33547, 32752, 14))
menace:register()

local iniciar = GlobalEvent("FolgaOtGnompronaIniciar")
function iniciar.onStartup()
	local mt = MonsterType("Magma Bubble")
	if mt then
		mt:registerEvent("FolgaOtMagmaBubbleMorte")
	end
	return true
end
iniciar:register()
